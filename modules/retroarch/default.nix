{ config, lib, pkgs, ... }: {
  programs.retroarch = {
    enable = true;
    cores = {
      nestopia.enable = true;
      snes9x.enable = true;
      mupen64plus.enable = true;
      beetle-psx-hw.enable = true;
      pcsx2.enable = true;
      dolphin.enable = true;
      vice-x64.enable = true;
      dosbox-pure.enable = true;
      genesis-plus-gx.enable = true;
    };
    settings = {
      video_fullscreen = "true";
      frontend_log_level = "0";
      log_to_file = "true";
      log_verbosity = "true";
      input_menu_toggle_gamepad_combo = "4";
    };
  };

  # Kill Steam before RetroArch starts so Steam Input does not mirror
  # Sunshine's virtual gamepads as "Microsoft X-Box 360 pad" (28de:11ff)
  # devices. RetroArch assigns player ports per input node, so 3 controllers
  # produce 6 nodes and the third pad lands on ports 5-6 -- outside the
  # ports 1-4 Mupen64Plus-Next reads. With Steam gone, one node per
  # controller -> ports 1-3 -> all controllers visible.
  # Steam itself is unaffected: launch it manually any time, and
  # pegasus-wrapper.sh brings it back on the next Pegasus launch.
  home.file.".local/bin/retroarch".text = ''
    #!${pkgs.bash}/bin/bash

    # Never kill Steam while a Steam game is running (same check as pegasus-wrapper.sh)
    if pgrep -f 'steam.*AppId' > /dev/null 2>&1; then
      echo "retroarch-wrapper: Steam game in progress; leaving Steam running" >&2
    elif pgrep -x steam > /dev/null 2>&1; then
      pkill -TERM -x steam
      # Wait up to 10s for a clean exit
      for _ in $(seq 20); do
        pgrep -x steam > /dev/null 2>&1 || break
        sleep 0.5
      done
      pgrep -x steam > /dev/null 2>&1 && pkill -KILL -x steam
      # Wait until Steam Input's virtual pads (vendor 28de) are gone from the
      # input subsystem, so RetroArch enumerates exactly one node per
      # controller at startup
      for _ in $(seq 20); do
        grep -sq 28de /sys/class/input/*/device/id/vendor 2>/dev/null || break
        sleep 0.5
      done
    fi

    exec ${config.programs.retroarch.finalPackage}/bin/retroarch "$@"
  '';
  home.file.".local/bin/retroarch".executable = true;

  xdg.configFile."retroarch/config/LRPS2/LRPS2.opt".text = ''
    pcsx2_renderer = "Vulkan"
  '';
}
