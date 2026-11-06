{ config, lib, pkgs, ... }:

{
  networking.hostName = "ceil";
  networking.networkmanager.enable = true;

  time.timeZone = "Pacific/Auckland";
}
