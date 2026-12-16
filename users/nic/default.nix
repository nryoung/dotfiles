{ inputs
, lib
, config
, pkgs
, ...
}: {
  imports = [
    ../../modules/bash.nix
    ../../modules/firefox.nix
    ../../modules/fish
    ../../modules/git.nix
    ../../modules/helix
    ../../modules/newsboat.nix
    ../../modules/noctalia
    ../../modules/umbriel.nix
    ../../modules/wezterm
    ../../modules/zellij
    inputs.omp.homeManagerModules.default
    ../../modules/omp.nix
    ../../modules/pegasus
  ];

  home = {
    username = "nic";
    homeDirectory = "/home/nic";
  };

  # Add stuff for your user as you see fit:
  home.packages = with pkgs; [
    bash
    bat
    delta
    eza
    fd
    fira-code
    firefox
    fish
    fzf
    fuzzel
    gh
    git
    jq
    lazygit
    pkgs._1password-cli
    pkgs._1password-gui
    pkgs.atuin
    pkgs.bun
    pkgs.calibre
    pkgs.ungoogled-chromium
    pkgs.clang
    pkgs.cryptomator
    pkgs.direnv
    pkgs.discord
    pkgs.exiftool
    pkgs.fastfetch
    pkgs.fluffychat
    pkgs.glow
    pkgs.gvfs
    pkgs.heroic
    pkgs.localsend
    pkgs.mediainfo
    pkgs.moonlight-qt
    pkgs.nicotine-plus
    pkgs.nil
    pkgs.nordzy-cursor-theme
    pkgs.papers
    pkgs.obsidian
    # pkgs.openmw
    pkgs.proton-vpn
    pkgs.qbittorrent
    pkgs.rustup
    pkgs.signal-desktop
    pkgs.slack
    pkgs.sshfs
    pkgs.vlc
    pkgs.zola
    ripgrep
    starship
    wezterm
    yazi
    zoxide
  ];

  # Enable programs that don't require extra config here
  programs.bat.enable = true;
  programs.eza.enable = true;
  programs.fd.enable = true;
  programs.fzf.enable = true;
  programs.gh.enable = true;
  programs.jq.enable = true;
  programs.lazygit.enable = true;
  programs.ripgrep.enable = true;
  programs.starship.enable = true;
  programs.yazi.enable = true;
  programs.yazi.shellWrapperName = "yy";
  programs.zoxide.enable = true;

  # switch touchpad scrolling to reverse
  dconf.settings = {
    "org/gnome/desktop/peripherals/touchpad" =
      {
        natural-scroll = false;
      };
  };

  # Enable font configuration
  fonts.fontconfig.enable = true;

  # Enable home-manager
  programs.home-manager.enable = true;

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "24.05";
}
