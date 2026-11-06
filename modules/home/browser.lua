-- Preload a real Wayland window so the browser is ready before Super+B.
-- This intentionally keeps Zen in memory until it is closed or the session ends.
local function zen_window()
  for _, window in ipairs(hl.get_windows({ mapped = true })) do
    if string.lower(window.class):match("^zen") then
      return window
    end
  end
end

hl.bind("SUPER + B", function()
  local window = zen_window()
  if window then
    -- Bring only the preloaded window to the current workspace. Existing
    -- browsing windows stay on their chosen workspace and are focused there.
    if window.workspace.name == "special:zen-preload" then
      hl.dispatch(hl.dsp.window.move({
        window = window,
        workspace = hl.get_active_workspace(),
        follow = false,
      }))
    end
    hl.dispatch(hl.dsp.focus({ window = window }))
  else
    hl.exec_cmd("zen-beta")
  end
end)

hl.on("hyprland.start", function()
  if not zen_window() then
    hl.exec_cmd("zen-beta", { workspace = "special:zen-preload silent" })
  end
end)
