{ config, lib, pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    vim
    tmux
    nautilus
    thunderbird
    foliate
    localsend
    anki
    obsidian
    superfile
    kitty
    fastfetch
    htop
    wget
    tree
  ];
}
