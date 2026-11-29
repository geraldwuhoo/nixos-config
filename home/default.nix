{ config, osConfig, pkgs, lib, ... }:
{
  imports = [
    ./btop.nix
    ./claude-code.nix
    ./codex.nix
    ./day-night.nix
    ./deskflow.nix
    ./direnv.nix
    ./easyeffects.nix
    ./eza.nix
    ./firefox.nix
    ./flameshot.nix
    ./gcloud.nix
    ./ghostty.nix
    ./git.nix
    ./gpg-agent.nix
    ./gtk-bounds.nix
    ./grafana-mcp.nix
    ./grok-build.nix
    ./hetzner-tunnel.nix
    ./joplin.nix
    ./kubectl.nix
    ./lf.nix
    ./mpv.nix
    ./ntfy.nix
    ./pim.nix
    ./plasma.nix
    ./pulumi.nix
    ./rofi.nix
    ./rsync.nix
    ./ssh.nix
    ./thunderbird.nix
    ./tmux.nix
    ./vim.nix
    ./vscode.nix
    ./zathura.nix
    ./zsh-abbr.nix
    ./zsh.nix
  ];

  easyeffects.enable = lib.mkDefault true;
  eza.enable = lib.mkDefault true;
  firefox.enable = lib.mkDefault true;
  thunderbird.enable = lib.mkDefault true;

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home = {
    username = "jerry";
    homeDirectory = "/home/jerry";

    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
    #
    # You should not change this value, even if you update Home Manager. If you do
    # want to update the value, then make sure to first check the Home Manager
    # release notes.
    stateVersion = "23.11"; # Please read the comment before changing.

    packages =
      with pkgs;
      [
        bubblewrap
        hyperfine
        jellyfin-mpv-shim
        kopia
      ]
      ++ (with unstable; [
        jellyfin-tui
      ]);

    # Home Manager can also manage your environment variables through
    # 'home.sessionVariables'. If you don't want to manage your shell through Home
    # Manager then you have to manually source 'hm-session-vars.sh' located at
    # either
    #
    #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
    #
    # or
    #
    #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
    #
    # or
    #
    #  /etc/profiles/per-user/jerry/etc/profile.d/hm-session-vars.sh
    #
    sessionVariables = {
      EDITOR = "vim";
      VISUAL = "vim";
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  sops = {
    defaultSopsFile = ../secrets/secrets.sops.yaml;
    age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
  };

  services.syncthing = {
    enable = true;
    tray = {
      enable = true;
    };
  };

  gtk = {
    enable = true;
    theme = {
      name = "Nordic";
      package = pkgs.nordic;
    };
    # A GTK4 theme would pin libadwaita apps to Nordic's dark CSS
    gtk4.theme = null;
    font = {
      name = "DejaVu Sans";
      size = 9;
    };
    cursorTheme = {
      name = "Nordic-cursors";
      size = 24;
      package = pkgs.nordic;
    };
  };

  programs.k9s = {
    enable = true;
    package = pkgs.unstable.k9s;
  };

  home.file.".kube/k3d.yaml".source = ./files/k3d.yaml;

  programs.obs-studio = {
    enable = true;
    package = pkgs.obs-studio.override { cudaSupport = osConfig.nvidia.enable; };
  };

  services.nextcloud-client = {
    enable = true;
    startInBackground = true;
  };
}
