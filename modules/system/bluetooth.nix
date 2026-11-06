{ config, lib, pkgs, ... }:

{
  hardware.bluetooth = {
    enable = true; # enables support for Bluetooth
    powerOnBoot = true; # powers up default Bluetooth controller on boot
    settings = {
      General = {
        Experimental = true; # enables extra features like battery reporting
      };
    };
  };

  services.blueman.enable = true;
}
