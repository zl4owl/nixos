{ config, lib, pkgs, ... }:

let
  inherit (import ./shared.nix { inherit config lib pkgs; }) font wal;
in
{
  programs.waybar = {
    enable = true;
    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 34;
      margin-top = 8;
      margin-left = 14;
      margin-right = 14;
      spacing = 10;

      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ "clock" ];
      modules-right = [ "custom/apod" "pulseaudio" "network" "battery" "tray" ];

      "hyprland/workspaces" = {
        format = "{icon}";
        format-icons = {
          default = "○";
          active = "●";
          urgent = "◉";
        };
        persistent-workspaces."*" = 5;
      };

      clock = {
        format = "{:%a %d %b   %H:%M}";
        tooltip-format = "{calendar}";
      };

      "custom/apod" = {
        exec = "cat $HOME/.local/state/nasa-wallpaper/title 2>/dev/null";
        interval = 600;
        format = "{}";
        max-length = 38;
        tooltip = false;
        on-click = "nasa-wallpaper fetch";
      };

      pulseaudio = {
        format = "vol {volume}%";
        format-muted = "muted";
        on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };

      network = {
        format-wifi = "{essid}";
        format-ethernet = "eth";
        format-disconnected = "offline";
        tooltip-format = "{ifname}  {ipaddr}";
        on-click = "kitty nmtui";
      };

      battery = {
        format = "bat {capacity}%";
        format-charging = "bat {capacity}% +";
        states = {
          warning = 25;
          critical = 12;
        };
      };

      tray.spacing = 8;
    };

    style = ''
      @import "${wal}/colors-waybar.css";

      * {
        font-family: "${font}", monospace;
        font-size: 13px;
        border: none;
        border-radius: 0;
        min-height: 0;
      }

      window#waybar {
        background: transparent;
        color: @foreground;
      }

      .modules-left, .modules-center, .modules-right {
        background: alpha(@background, 0.75);
        border-radius: 14px;
        padding: 4px 14px;
      }

      #clock, #custom-apod, #pulseaudio, #network, #battery, #tray {
        padding: 0 6px;
      }

      #workspaces button {
        padding: 0 5px;
        color: @color8;
        background: transparent;
      }
      #workspaces button:hover {
        background: alpha(@color4, 0.2);
        box-shadow: none;
        text-shadow: none;
      }
      #workspaces button.active { color: @color4; }
      #workspaces button.urgent { color: @color1; }

      #custom-apod { color: @color8; }
      #pulseaudio.muted, #network.disconnected { color: @color8; }
      #battery.warning { color: @color3; }
      #battery.critical { color: @color1; }
    '';
  };
}
