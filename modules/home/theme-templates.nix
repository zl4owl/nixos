{ config, lib, pkgs, ... }:

let
  inherit (import ./shared.nix { inherit config lib pkgs; }) font wal;
in
{
  xdg.configFile = {
    "wal/templates/colors-fuzzel.ini".text = ''
      [colors]
      background={color0.strip}e6
      text={foreground.strip}ff
      match={color4.strip}ff
      selection={color8.strip}ff
      selection-text={foreground.strip}ff
      selection-match={color5.strip}ff
      border={color4.strip}ff
    '';

    "wal/templates/colors-zathura".text = ''
      set default-bg "{background}"
      set default-fg "{foreground}"
      set statusbar-bg "{color0}"
      set statusbar-fg "{foreground}"
      set inputbar-bg "{color0}"
      set inputbar-fg "{foreground}"
      set highlight-color "{color4}"
      set highlight-active-color "{color5}"
      set recolor-lightcolor "{background}"
      set recolor-darkcolor "{foreground}"
    '';

    "wal/templates/colors-hypr.conf".text = ''
      $bg = rgba({color0.strip}cc)
      $fg = rgba({foreground.strip}ff)
      $accent = rgba({color4.strip}ff)
      $accent2 = rgba({color5.strip}ff)
    '';

    "fuzzel/fuzzel.ini".text = ''
      [border]
      width=2
      radius=14

      [main]
      font=${font}:size=12
      prompt=>
      width=34
      lines=8
      horizontal-pad=24
      vertical-pad=18
      inner-pad=10
      icons-enabled=no
      terminal=kitty -e
      include=${wal}/colors-fuzzel.ini
    '';
  };
}
