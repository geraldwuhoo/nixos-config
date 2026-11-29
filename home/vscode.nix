{ lib, pkgs, ... }:
{
  programs.vscodium = {
    enable = true;
    # Use unstable Codium package + extensions for latest versions
    package = pkgs.unstable.vscodium;
    profiles.default = {
      extensions = with pkgs.unstable.vscode-extensions; [
        # Vim keybindings
        vscodevim.vim

        # Nix
        jnoortheen.nix-ide
        arrterian.nix-env-selector
        mkhl.direnv

        # Rust
        rust-lang.rust-analyzer
        tamasfe.even-better-toml

        # GoLang
        golang.go

        # Python
        ms-python.python
        ms-python.isort
        ms-python.vscode-pylance # unfree
        ms-python.black-formatter

        # Containers/Kubernetes
        ms-kubernetes-tools.vscode-kubernetes-tools
        ms-azuretools.vscode-docker

        # IaC
        hashicorp.terraform
        redhat.vscode-yaml
        redhat.ansible
        signageos.signageos-vscode-sops # unfree (no LICENSE in upstream)

        # Enhanced text
        mechatroner.rainbow-csv
        yzhang.markdown-all-in-one

        # Theming
        arcticicestudio.nord-visual-studio-code
        huytd.nord-light
        pkief.material-icon-theme

        # Clanker
        anthropic.claude-code
      ];

      userSettings = {
        # Theming
        "window.autoDetectColorScheme" = true;
        "workbench.preferredDarkColorTheme" = "Nord";
        "workbench.preferredLightColorTheme" = "Nord Light";
        "workbench.iconTheme" = "material-icon-theme";

        # Mandatory for high refresh screens
        "editor.cursorBlinking" = "smooth";
        "editor.cursorSmoothCaretAnimation" = "on";
        "editor.smoothScrolling" = true;
        "workbench.list.smoothScrolling" = true;
        "terminal.integrated.smoothScrolling" = true;

        # D E N S I T Y
        "editor.fontSize" = 14;
        "editor.inlayHints.fontSize" = 10;
        "editor.minimap.enabled" = false;
        "editor.wordWrap" = "on";
        "window.menuBarVisibility" = "toggle";
        "window.titleBarStyle" = "native";
        "window.customTitleBarVisibility" = "never";

        # Clanker
        "claudeCode.useTerminal" = true;

        # Why does this even exist
        "terminal.integrated.stickyScroll.enabled" = false;

        # vim niceties
        "editor.lineNumbers" = "relative";
        "vim.smartRelativeLine" = true;
        "vim.easymotion" = true;
        "vim.leader" = "<space>";

        # nix
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nil";
        "nix.formatterPath" = "/run/current-system/sw/bin/nixfmt";

        # disable trash
        "files.enableTrash" = false;

        # Begone telemetry
        "redhat.telemetry.enabled" = false;
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        # tuned for the desktop monitor
        "window.zoomLevel" = -1.5;
      };
    };
  };
}
