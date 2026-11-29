{ pkgs, ... }:
let
  tmuxNord = import ./lib/tmux-nord.nix pkgs;
in
{
  # tmux asks the terminal for its theme on attach, and ghostty reports every switch.
  # client_theme is empty before the first report.
  programs.tmux.extraConfig = ''
    set-hook -g client-dark-theme 'source-file ${tmuxNord.dark}'
    set-hook -g client-light-theme 'source-file ${tmuxNord.light}'
    if -F '#{==:#{client_theme},light}' 'source-file ${tmuxNord.light}' 'source-file ${tmuxNord.dark}'
  '';

  # fzf can't detect the theme, so stick to ANSI colours, which ghostty swaps.
  # No ANSI background is light in Nord Day, hence reverse for the current line.
  programs.fzf.defaultOptions = [ "--color=16,fg+:-1:reverse,bg+:-1,gutter:-1" ];
}
