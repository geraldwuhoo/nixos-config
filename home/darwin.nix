{ ... }:
{
  imports = [
    ./btop.nix
    ./claude-code.nix
    ./codex.nix
    ./day-night-darwin.nix
    ./direnv.nix
    ./eza.nix
    ./gcloud.nix
    ./ghostty.nix
    ./kubectl.nix
    ./pulumi.nix
    ./tmux.nix
    ./vim.nix
    ./vscode.nix
    ./zsh-abbr.nix
    ./zsh.nix
  ];

  eza.enable = true;

  home = {
    username = "jerry";
    homeDirectory = "/Users/jerry";

    # Don't bump without reading the Home Manager release notes.
    stateVersion = "26.05";

    sessionVariables = {
      EDITOR = "vim";
      VISUAL = "vim";
    };
  };

  programs.home-manager.enable = true;
}
