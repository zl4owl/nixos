{ config, lib, pkgs, ... }:

{
  users.users.nova = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
  };
}
