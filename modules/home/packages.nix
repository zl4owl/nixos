{ config, lib, pkgs, ... }:

let
  inherit (import ./shared.nix { inherit config lib pkgs; }) pyEnv rEnv tex nasa-wallpaper wal-pkg;
in
{
  home.packages = with pkgs; [
    gh
    pyEnv
    rEnv
    tex
    sage
    uv
    nasa-wallpaper
    wal-pkg
    swaybg
    fuzzel
    grim
    slurp
    wl-clipboard
    brightnessctl
    wireplumber
  ];
}
