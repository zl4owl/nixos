{ config, lib, pkgs, ... }:

{
  # Hyprland 0.57 uses its native Lua configuration.
  # The Lua source is kept with its Home Manager module.
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";
    settings = { };

    extraConfig = ''
      -- Monitor
      hl.monitor({
        output = "",
        mode = "preferred",
        position = "auto",
        scale = 1,
      })

      -- Environment
      hl.env("XCURSOR_SIZE", "24")
      hl.env("HYPRCURSOR_SIZE", "24")

      -- Main configuration
      hl.config({
        general = {
          gaps_in = 5,
          gaps_out = 12,
          border_size = 2,
          col = {
            active_border = {
              colors = { "rgba(88aaffee)", "rgba(cc88ffee)" },
              angle = 45,
            },
            inactive_border = "rgba(44445566)",
          },
          layout = "dwindle",
          resize_on_border = true,
        },

        decoration = {
          rounding = 12,
          blur = {
            enabled = true,
            size = 6,
            passes = 3,
            noise = 0.02,
            vibrancy = 0.15,
          },
          shadow = {
            enabled = true,
            range = 18,
            render_power = 3,
            color = 0x66000000,
          },
        },

        dwindle = {
          preserve_split = true,
        },

        misc = {
          disable_hyprland_logo = true,
          disable_splash_rendering = true,
          force_default_wallpaper = 0,
          background_color = 0x0005060d,
        },

        input = {
          kb_layout = "us",
          follow_mouse = 1,
          touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            disable_while_typing = true,
            clickfinger_behavior = false,
          },
        },
      })

      -- Animations
      hl.curve("ease", {
        type = "bezier",
        points = { { 0.22, 1 }, { 0.36, 1 } },
      })

      hl.animation({
        leaf = "windows",
        enabled = true,
        speed = 5,
        bezier = "ease",
        style = "popin 90%",
      })
      hl.animation({
        leaf = "fade",
        enabled = true,
        speed = 5,
        bezier = "ease",
      })
      hl.animation({
        leaf = "workspaces",
        enabled = true,
        speed = 6,
        bezier = "ease",
        style = "slide",
      })

      -- Three-finger horizontal workspace gesture
      hl.gesture({
        fingers = 3,
        direction = "horizontal",
        action = "workspace",
      })

      -- Keybindings
      local mod = "SUPER"

      hl.bind(mod .. " + Return", hl.dsp.exec_cmd("kitty"))
      hl.bind(mod .. " + D", hl.dsp.exec_cmd("fuzzel"))
      hl.bind(mod .. " + T", hl.dsp.exec_cmd("kitty"))
      hl.bind(mod .. " + Q", hl.dsp.window.close())
      hl.bind(mod .. " + F", hl.dsp.exec_cmd("hyprctl dispatch fullscreen"))
      hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mod .. " + P", hl.dsp.window.pseudo())
      hl.bind(mod .. " + Escape", hl.dsp.exec_cmd("hyprlock"))
      hl.bind(mod .. " + SHIFT + Escape", hl.dsp.exit())

      hl.bind("Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))

      -- Focus movement
      hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
      hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))
      hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
      hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))
      hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }))
      hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
      hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
      hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))

      -- Move windows
      hl.bind(mod .. " + SHIFT + H", hl.dsp.exec_cmd("hyprctl dispatch movewindow l"))
      hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprctl dispatch movewindow r"))
      hl.bind(mod .. " + SHIFT + K", hl.dsp.exec_cmd("hyprctl dispatch movewindow u"))
      hl.bind(mod .. " + SHIFT + J", hl.dsp.exec_cmd("hyprctl dispatch movewindow d"))

      -- Workspace navigation
      for i = 1, 9 do
        hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
        hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
      end

      hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
      hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
      hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

      -- Media and brightness keys
      hl.bind("XF86AudioRaiseVolume",
        hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
        { locked = true, repeating = true })
      hl.bind("XF86AudioLowerVolume",
        hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
        { locked = true, repeating = true })
      hl.bind("XF86AudioMute",
        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
        { locked = true })
      hl.bind("XF86MonBrightnessUp",
        hl.dsp.exec_cmd("brightnessctl set 5%+"),
        { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessDown",
        hl.dsp.exec_cmd("brightnessctl set 5%-"),
        { locked = true, repeating = true })

      -- Startup applications and wallpaper integration
      hl.on("hyprland.start", function()
        hl.exec_cmd("nasa-wallpaper restore")
        hl.exec_cmd("nasa-wallpaper borders")
        hl.exec_cmd("waybar")
      end)
    '';
  };
}
