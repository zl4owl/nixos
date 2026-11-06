{ config, lib, pkgs, ... }:

{
  services.tailscale.enable = true;

  services.syncthing = {
    enable = true;
    user = "nova";
    group = "users";

    dataDir = "/home/nova";
    configDir = "/home/nova/.local/state/syncthing";
    databaseDir = "/home/nova/.local/state/syncthing";

    guiAddress = "127.0.0.1:33695";

    overrideDevices = false;
    overrideFolders = false;

    openDefaultPorts = true;
  };
}
