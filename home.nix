{ ... }:

{
  imports = [
    ./modules/home/base.nix
    ./modules/home/packages.nix
    ./modules/home/appearance.nix
    ./modules/home/shell.nix
    ./modules/home/browser.nix
    ./modules/home/applications.nix
    ./modules/home/hyprland.nix
    ./modules/home/waybar.nix
    ./modules/home/lock-and-idle.nix
    ./modules/home/wallpaper.nix
    ./modules/home/theme-templates.nix
  ];
}
