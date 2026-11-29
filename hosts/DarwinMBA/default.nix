{ lib, pkgs, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "vim-trailing-whitespace"
      "vim-windowswap"
      "zsh-abbr"
    ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.primaryUser = "jerry";
  users.users.jerry.home = "/Users/jerry";

  # Auto appearance: macOS flips light/dark at sunrise and sunset, and
  # ghostty, VSCodium, tmux and vim follow it.
  system.defaults.NSGlobalDomain.AppleInterfaceStyleSwitchesAutomatically = true;

  fonts.packages = [ pkgs.nerd-fonts.dejavu-sans-mono ];

  # vscode.nix points at nil and /run/current-system/sw/bin/nixfmt
  environment.systemPackages = with pkgs; [
    bat
    nil
    nixfmt
  ];

  # home-manager's zsh runs its own cached compinit
  programs.zsh.enableCompletion = false;

  # Don't bump without reading the nix-darwin changelog.
  system.stateVersion = 7;
}
