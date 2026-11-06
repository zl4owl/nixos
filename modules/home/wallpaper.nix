{ config, lib, pkgs, ... }:

let
  inherit (import ./shared.nix { inherit config lib pkgs; }) nasa-wallpaper;
in
{
  systemd.user.services.nasa-wallpaper = {
    Unit = {
      Description = "Fetch a NASA photo, set it as wallpaper, retheme the desktop";
      StartLimitIntervalSec = 3600;
      StartLimitBurst = 6;
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${nasa-wallpaper}/bin/nasa-wallpaper fetch";
      Restart = "no";
      TimeoutStartSec = "20min";
    };
  };

  systemd.user.timers.nasa-wallpaper = {
    Unit.Description = "Daily NASA wallpaper";
    Timer = {
      OnCalendar = "*-*-* 02:00:00";
      RandomizedDelaySec = "15min";
      Persistent = true;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
