{ config, lib, pkgs, ... }:

let
  inherit (import ./shared.nix { inherit config lib pkgs; }) font wal;
in
{
  programs.kitty = {
    enable = true;
    font = {
      name = font;
      size = 11;
    };
    settings = {
      window_padding_width = 14;
      confirm_os_window_close = 0;
      cursor_shape = "beam";
      remember_window_size = false;
      cursor_blink_interval = 0;
      enable_audio_bell = "no";
      scrollback_lines = 10000;
      tab_bar_style = "hidden";
    };
    extraConfig = ''
      include ${wal}/colors-kitty.conf
      background_opacity 0.8
    '';
  };

  programs.zathura = {
    enable = true;
    options = {
      font = "${font} 11";
      selection-clipboard = "clipboard";
    };
    extraConfig = "include ${wal}/colors-zathura";
  };
}
