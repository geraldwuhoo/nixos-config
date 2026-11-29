{ pkgs, ... }:
{
  home.packages = [ pkgs.google-cloud-sdk ];

  # Env, since gcloud rewrites its own properties file
  home.sessionVariables = {
    CLOUDSDK_CORE_DISABLE_USAGE_REPORTING = "true";
    CLOUDSDK_SURVEY_DISABLE_PROMPTS = "true";
    CLOUDSDK_COMPONENT_MANAGER_DISABLE_UPDATE_CHECK = "true";
  };
}
