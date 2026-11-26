{ lib, config, ... }:
{
  options = {
    easyeffects.enable = lib.mkEnableOption "enables easyeffects";
  };

  config = lib.mkIf config.easyeffects.enable {
    services.easyeffects = {
      enable = true;
      # hm doesn't quote this in ExecStart
      preset = ''"HD800S (Oratory1990)"'';
    };
  };
}
