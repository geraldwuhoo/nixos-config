{ osConfig, pkgs, ... }:
{
  programs.btop = {
    enable = true;
    package = pkgs.btop.override { cudaSupport = osConfig.nvidia.enable; };
    settings = {
      color_theme = "TTY";
      theme_background = false;
    };
  };
}
