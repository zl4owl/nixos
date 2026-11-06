{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/system/boot.nix
    ./modules/system/networking.nix
    ./modules/system/nix.nix
    ./modules/system/users.nix
    ./modules/system/hyprland.nix
    ./modules/system/sync.nix
    ./modules/system/login.nix
    ./modules/system/desktop.nix
    ./modules/system/audio.nix
    ./modules/system/bluetooth.nix
    ./modules/system/fonts.nix
    ./modules/system/packages.nix
    ./modules/system/remote-access.nix
    ./modules/system/state.nix
  ];
}
