pkgs:
let
  nordTmux = "${pkgs.tmuxPlugins.nord}/share/tmux-plugins/nord/src";
  prefixHighlight = "${pkgs.tmuxPlugins.prefix-highlight}/share/tmux-plugins/prefix-highlight/prefix_highlight.tmux";
  tmuxNord = pkgs.runCommand "tmux-nord.conf" { } ''
    cat ${nordTmux}/nord.conf ${nordTmux}/nord-status-content.conf |
      sed -e 's/''${NORD_TMUX_STATUS_DATE_FORMAT}/%Y-%m-%d/' \
          -e 's/''${NORD_TMUX_STATUS_TIME_FORMAT}/%I:%M %p/' > $out
  '';
  tmuxNordDay = pkgs.runCommand "tmux-nord-day.conf" { } ''
    sed -e 's/\bbrightblack\b/@7@/g' -e 's/\bblack\b/colour255/g' \
        -e 's/\bwhite\b/black/g' -e 's/@7@/colour252/g' ${tmuxNord} > $out
    echo 'set -g pane-border-style bg=default,fg=brightblack' >> $out
  '';
  # prefix-highlight fills #{prefix_highlight} into status-right once, so rerun it
  # after status-right is set.
  tmuxConf =
    nord:
    pkgs.writeText "tmux-colours.conf" ''
      source-file ${nord}
      run-shell ${prefixHighlight}
    '';
in
{
  dark = tmuxConf tmuxNord;
  light = tmuxConf tmuxNordDay;
}
