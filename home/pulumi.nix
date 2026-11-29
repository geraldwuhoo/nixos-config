{ pkgs, ... }:
{
  # pulumi-bin bundles the language hosts; source-built pulumi lags upstream
  home.packages = [ pkgs.pulumi-bin ];

  home.sessionVariables.PULUMI_SKIP_UPDATE_CHECK = "true";
}
