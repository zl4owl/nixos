{ config, lib, pkgs, ... }:

let
  inherit (import ./shared.nix { inherit config lib pkgs; }) home wal font;
in
{
  programs.hyprlock = {
    enable = true;
    settings = {
      source = "${wal}/colors-hypr.conf";
      general.hide_cursor = true;

      background = [{
        path = "${home}/Pictures/nasa/current.jpg";
        blur_passes = 3;
        blur_size = 6;
        brightness = 0.6;
      }];

      input-field = [{
        size = "280, 50";
        position = "0, -80";
        halign = "center";
        valign = "center";
        outline_thickness = 2;
        rounding = 14;
        inner_color = "$bg";
        outer_color = "$accent";
        font_color = "$fg";
        placeholder_text = "";
        fade_on_empty = true;
        dots_center = true;
      }];

      label = [{
        text = "$TIME";
        font_size = 72;
        font_family = font;
        color = "$fg";
        position = "0, 120";
        halign = "center";
        valign = "center";
      }];
    };
  };

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "${pkgs.procps}/bin/pidof hyprlock || ${config.programs.hyprlock.package}/bin/hyprlock";
        before_sleep_cmd = "${pkgs.systemd}/bin/loginctl lock-session";
        after_sleep_cmd = "${pkgs.hyprland}/bin/hyprctl dispatch dpms on";
      };

      listener = [
        {
          timeout = 300;
          on-timeout = "${pkgs.brightnessctl}/bin/brightnessctl -s set 10%";
          on-resume = "${pkgs.brightnessctl}/bin/brightnessctl -r";
        }
        {
          timeout = 600;
          on-timeout = "${pkgs.systemd}/bin/loginctl lock-session";
        }
        {
          timeout = 660;
          on-timeout = "${pkgs.hyprland}/bin/hyprctl dispatch dpms off";
          on-resume = "${pkgs.hyprland}/bin/hyprctl dispatch dpms on";
        }
        {
          timeout = 1800;
          on-timeout = "${pkgs.systemd}/bin/systemctl suspend";
        }
      ];
    };
  };
}
