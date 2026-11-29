{
  config,
  pkgs,
  ...
}:
{
  programs.codex = {
    enable = true;
    package = pkgs.unstable.codex;

    settings = {
      check_for_update_on_startup = false;

      approval_policy = "on-request";
      sandbox_mode = "workspace-write";
      # Escalations go to a reviewer model instead of prompting
      approvals_reviewer = "auto_review";

      # Nix store config is read-only, so the TUI can't persist folder trust
      projects."${config.home.homeDirectory}/git/contour".trust_level = "trusted";
      projects."${config.home.homeDirectory}/git/nixos-config".trust_level = "trusted";

      analytics.enabled = false;
      feedback.enabled = false;

      otel = {
        exporter = "none";
        trace_exporter = "none";
        # Defaults to statsig, not none
        metrics_exporter = "none";
        log_user_prompt = false;
      };

      allow_login_shell = false;

      memories = {
        generate_memories = false;
        use_memories = false;
      };

      tui = {
        show_tooltips = false;
        auto_recap = false;
        vim_mode_default = true;
      };

      features = {
        memories = false;
        external_agent_memory_import = false;
        chronicle = false;
        shell_snapshot = false;
        daemon_auto_start = false;
        tool_suggest = false;
        plugin_sharing = false;
        skill_mcp_dependency_install = false;
      };
    };
  };
}
