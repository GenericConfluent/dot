{ pkgs, ... }:

{
  home.username = "generic";
  home.homeDirectory = "/home/generic";

  # Release this config was first written against. Don't bump it on upgrades;
  # it only gates backwards-incompatible changes to Home Manager's defaults.
  home.stateVersion = "26.05";

  # Pop!_OS host: sets up XDG_DATA_DIRS etc. for a non-NixOS system.
  targets.genericLinux.enable = true;

  # Dotfiles stay managed by stow for now; Home Manager only installs packages.
  # Phase 1: CLI tools that replace apt / snap / cargo-install copies.
  # Not yet: nushell + starship (alacritty launches `nu` from the desktop
  # session's PATH, which doesn't include Nix yet), GUI apps (need nixGL for
  # the NVIDIA driver), language runtimes (go in per-project flakes instead).
  home.packages = with pkgs; [
    # git
    git
    gh
    delta
    git-lfs
    lazygit

    # search / files
    ripgrep
    fd
    bat
    fzf
    eza
    jq
    yq-go
    stow

    # terminal
    tmux
    zellij
    neovim
    btop
    htop

    # build / misc
    just
    tokei
    parallel-disk-usage
    typst
    tree-sitter
    pandoc
    yt-dlp
  ];

  # direnv + nix-direnv: `use flake` in a project's .envrc loads its dev shell
  # on cd. The nushell hook lives in config.nu since stow owns that file.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.home-manager.enable = true;
}
