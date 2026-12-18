{ config, lib, pkgs, ... }:

let
  modelDir = "/var/lib/llama-cpp/models";

  llamaServer = lib.getExe' (pkgs.llama-cpp.override { cudaSupport = true; }) "llama-server";

  # Build the llama-server argv for one model.
  #
  # Mirrors of the old ollama env:
  #   -c <ctx>              <- OLLAMA_CONTEXT_LENGTH=65536
  #   --cache-type-k/v q8_0 <- OLLAMA_KV_CACHE_TYPE=q8_0
  #   -fa on                <- OLLAMA_FLASH_ATTENTION=1
  #
  # Layer offload (-ngl 99) keeps attention, router, norms and embeddings
  # on the GPU. For MoE models that don't fit in 12 GiB VRAM, expert
  # weights are split out separately via --n-cpu-moe N: the *_exps
  # weights of the first N layers stay in system RAM while everything
  # else runs on the GPU. This is much faster than lowering -ngl,
  # because only a few experts activate per token.
  #
  # Leave nCpuMoe unset for dense models / models that fit entirely
  # in VRAM (flag is simply omitted).
  mkModel = _id: m:
    let
      ctx = m.ctx or 65536;

      moeArgs =
        if m ? nCpuMoe
        then [ "--n-cpu-moe" (toString m.nCpuMoe) ]
        else [ ];

      serverArgs = [
        "-c"
        (toString ctx)
        "-ngl"
        "99"
        "--cache-type-k"
        "q8_0"
        "--cache-type-v"
        "q8_0"
        "-fa"
        "on"
        "--no-webui"

        # physical cores for decode GEMMs, SMT for batch/prefill
        "-t"
        "8"
        "--threads-batch"
        "16"

        # real chat template -> correct tool-call formatting for omp
        "--jinja"

        # reuse KV blocks across omp's repeated multi-turn prefixes
        "--cache-reuse"
        "256"
      ] ++ moeArgs ++ (m.extraArgs or [ ]);
    in
    {
      cmd = lib.concatStringsSep " " ([
        llamaServer
        "--model"
        (modelDir + "/" + m.file)
        # \${PORT} is a llama-swap runtime macro; escaped so Nix leaves it literal
        "--port"
        "\${PORT}"
      ] ++ serverArgs);

      # cold load costs ~10 min; don't pay it after a short coffee break
      ttl = 3600;
    };

  # Model IDs are the exact strings omp uses in modules/omp.nix,
  # so the consumer side needs zero changes.
  #
  # Per-model knobs:
  #   file       (required) GGUF filename inside modelDir
  #   ctx                   context length (default 65536)
  #   nCpuMoe               --n-cpu-moe value; omit to run fully on GPU
  #   extraArgs             extra llama-server args appended verbatim
  models = {
    "qwen4-merged" = {
      file = "qwen4-merged.gguf";

      # 28.8 GiB model on 12 GiB VRAM + 32 GB RAM. Attention/KV/compute
      # buffers need ~5-7 GiB VRAM, leaving slack for the experts of the
      # last few layers. Tune from the cold-load journal:
      #   cudaMalloc OOM           -> raise by 2-4
      #   loads with >2 GiB spare  -> lower by 2-4
      # Also drop `ctx` to 32768 first if VRAM runs short -- the KV cache
      # scales with context and freeing it is cheaper than more RAM offload.
      nCpuMoe = 36;

      # Optional experiment: cheaper KV frees VRAM, which lets you lower
      # nCpuMoe — faster on EVERY token, not just load time. A/B test:
      #   ctx = 32768;
      #   nCpuMoe = 32;
    };
    "gemma4-12b" = {
      file = "gemma-4-12B-it-qat-UD-Q4_K_XL.gguf";
      ctx = 32768;
      # Dense 12B, fits fully in VRAM — leave nCpuMoe unset.
      # Google's recommended sampling for Gemma 4:
      extraArgs = [
        "--temp"
        "1.0"
        "--top-p"
        "0.95"
        "--top-k"
        "64"

        # omp fires concurrent requests (main turn + speculative handoff
        # compaction); with auto -np the 32768-token unified KV pool splits
        # across 4 slots and concurrent prompts exhaust it -> 500 "Context
        # size has been exceeded". Serialize like qwen4-merged, whose auto
        # -np picks a single 65536 slot.
        "--parallel"
        "1"
      ];
    };
  };

  modelEntries = lib.mapAttrs mkModel models;
in
{
  services.llama-swap = {
    enable = true;
    listenAddress = "0.0.0.0";
    port = 11434;
    openFirewall = true;
    settings = {
      # generous health check: cold-loading ~26 GiB of experts into RAM
      # can far exceed the 120s default on this host
      healthCheckTimeout = 600;
      models = modelEntries;
    };
  };

  # GGUF files live outside the nix store; place them here manually.
  # World-readable dir so the llama-swap DynamicUser can read the models.
  systemd.tmpfiles.rules = [
    "d /var/lib/llama-cpp/models 0755 root root -"
  ];
}
