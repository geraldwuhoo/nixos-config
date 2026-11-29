{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
  ghostty = "${config.programs.ghostty.package}/bin/ghostty";
  launch = pkgs.writeShellScript "ghostty-launch" ''
    ${ghostty} +new-window || exec ${ghostty} --gtk-single-instance=true
  '';
in
{
  programs.ghostty = {
    enable = true;
    # The from-source package is Linux-only; this is the signed upstream .app
    package = lib.mkIf isDarwin pkgs.ghostty-bin;

    settings = lib.mkMerge [
      {
        theme = "light:Nord Day,dark:Nord";
        font-family = "DejaVuSansM Nerd Font";
        background-opacity = 0.9;
        background-blur = true;

        # alacritty's defaults, where ghostty's differ.
        window-padding-x = 0;
        window-padding-y = 0;
        cursor-style-blink = false;
        confirm-close-surface = false;
        resize-overlay = "never";
        link-previews = false;
        scrollbar = "never";

        # no-cursor keeps the block cursor at the prompt.
        shell-integration-features = "no-cursor,no-sudo,title,no-ssh-env,no-ssh-terminfo,path";
      }

      (lib.mkIf isLinux {
        font-size = 9;

        # KWin draws the titlebar instead of ghostty drawing a GTK headerbar.
        window-decoration = "server";

        # ghostty ships these binds at 1pt.
        keybind = [
          "ctrl+equal=increase_font_size:0.5"
          "ctrl+plus=increase_font_size:0.5"
          "ctrl+minus=decrease_font_size:0.5"
        ];
      })

      (lib.mkIf isDarwin {
        font-size = 13;

        # zsh's alt-b/alt-f and tmux's M-h/M-l need option to send escape
        macos-option-as-alt = true;

        keybind = [
          "super+equal=increase_font_size:0.5"
          "super+plus=increase_font_size:0.5"
          "super+minus=decrease_font_size:0.5"
        ];
      })
    ];

    # Nord's hues darkened to 4.5:1 on nord4
    themes."Nord Day" = {
      background = "#d8dee9";
      foreground = "#2e3440";
      cursor-color = "#2e3440";
      cursor-text = "#d8dee9";
      selection-background = "#b8c2d3";
      selection-foreground = "#2e3440";
      palette = [
        "0=#3b4252"
        "1=#a73e48"
        "2=#4f6939"
        "3=#7f5b11"
        "4=#44648b"
        "5=#815379"
        "6=#2c687a"
        "7=#4c566a"
        "8=#616e88"
        "9=#a73e48"
        "10=#4f6939"
        "11=#7f5b11"
        "12=#44648b"
        "13=#815379"
        "14=#3c6968"
        "15=#2e3440"
        # Light surfaces for vim, tmux and claude-code
        "252=#c2cad8"
        "255=#eceff4"
      ];
    };
  };

  # Launched by Meta+Return, see plasma.nix.
  xdg.desktopEntries = lib.mkIf isLinux {
    "ghostty-launch" = {
      name = "ghostty +new-window";
      exec = "${launch}";
      noDisplay = true;
      startupNotify = false;
      settings."X-KDE-GlobalAccel-CommandShortcut" = "true";
    };
  };
}
