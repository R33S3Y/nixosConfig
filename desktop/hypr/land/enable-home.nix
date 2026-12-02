{
  pkgs,
  system,
  lib,
}:
{
  wayland.windowManager.hyprland = {
    enable = true;
    portalPackage = pkgs.xdg-desktop-portal-hyprland;
  };
}
