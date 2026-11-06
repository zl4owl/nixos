{ lib, zen-browser, ... }:

{
  imports = [ zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    profiles.default = {
      isDefault = true;
      settings = {
        "zen.widget.linux.transparency" = true;
        # Keep page backgrounds readable; transparency applies to browser chrome.
        "browser.tabs.allow_transparent_browser" = false;
        "zen.watermark.enabled" = false;
        "browser.sessionstore.restore_on_demand" = true;
      };
    };
  };

  home.sessionVariables = {
    BROWSER = "zen-beta";
    MOZ_ENABLE_WAYLAND = "1";
  };

  wayland.windowManager.hyprland.extraConfig =
    lib.mkAfter (builtins.readFile ./browser.lua);
}
