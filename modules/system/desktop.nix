{ config, lib, pkgs, ... }:

{
  security.pam.services.hyprlock = { };
  security.polkit.enable = true;
  programs.dconf.enable = true;

  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver ];
  };
  services.power-profiles-daemon.enable = true;
}
