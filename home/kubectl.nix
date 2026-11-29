{ pkgs, ... }:
{
  home.packages = [ pkgs.unstable.kubectl ];
}
