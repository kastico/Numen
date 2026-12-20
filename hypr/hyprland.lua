-- Numen Hyprland configuration (Lua config provider, Hyprland 0.57+).
-- Keep the compositor setup here; the desktop UI is Numen under shell/.

local home = os.getenv("HOME") or ""

local function exists(path)
  local file = io.open(path, "r")
  if file then
    file:close()
    return true
  end
  return false
end

local function bind(keys, description, dispatcher, options)
  local opts = options or {}
  opts.description = description
  if type(dispatcher) == "string" then
    hl.bind(keys, hl.dsp.exec_cmd(dispatcher), opts)
  else
    hl.bind(keys, dispatcher, opts)
  end
end

-- Session environment -------------------------------------------------------
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- General look --------------------------------------------------------------
local active_border = { colors = { "rgba(9a9a9aee)", "rgba(f04a32ee)" }, angle = 35 }

hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 10,
    border_size = 2,
    col = {
      active_border = active_border,
      inactive_border = "rgba(333333ee)",
    },
    resize_on_border = true,
    extend_border_grab_area = 8,
    hover_icon_on_border = true,
    allow_tearing = false,
    layout = "dwindle",
  },
  decoration = {
    rounding = 0,
    shadow = { enabled = false },
    blur = { enabled = false },
  },
  animations = { enabled = true },
  input = {
    kb_layout = "us",
    follow_mouse = 1,
    sensitivity = -0.5,
    repeat_rate = 25,
    repeat_delay = 600,
    touchpad = {
      natural_scroll = false,
      clickfinger_behavior = true,
      scroll_factor = 0.4,
    },
  },
  misc = {
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
  },
  xwayland = {
    force_zero_scaling = true,
  },
  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
})

-- Disable blur for this Flutter remote-desktop client: Mesa/libgallium can
-- SIGBUS compiling a blur shader variant for it. Revisit after Mesa updates.
hl.window_rule({ match = { class = "^acessoremotosoftpackinternalout$" }, no_blur = true })

-- Monitors: keep hyprmoncfg's generated rules when present, otherwise let
-- Hyprland pick preferred modes and arrange outputs automatically.
if exists(home .. "/.config/hypr/hyprmoncfg-monitors.lua") then
  dofile(home .. "/.config/hypr/hyprmoncfg-monitors.lua")
else
  hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
end

-- Numen bindings ------------------------------------------------------------
bind("SUPER + SPACE", "Numen launcher", "numen run ui.launcher")
bind("SUPER + A", "Numen island", "numen run ui.island")
bind("SUPER + SHIFT + M", "Numen workbench", "numen run ui.workbench")
bind("SUPER + SHIFT + P", "Power menu", "numen run ui.power")
bind("SUPER + SHIFT + D", "Defaults menu", "numen run ui.defaults")
bind("SUPER + SHIFT + K", "Keybindings menu", "numen run ui.keybindings")
bind("SUPER + SHIFT + S", "Settings", "numen run ui.settings")
bind("SUPER + Q", "Close window", hl.dsp.window.close())
bind("SUPER + RETURN", "Terminal", "numen run app.terminal")
bind("SUPER + SHIFT + RETURN", "Browser", "numen run app.browser")
bind("SUPER + SHIFT + F", "Files", "numen run app.files")
bind("SUPER + SHIFT + N", "Editor", "numen run app.editor")

for i = 1, 5 do
  local key = "code:" .. tostring(9 + i)
  bind("SUPER + " .. key, "Workspace " .. i, hl.dsp.focus({ workspace = tostring(i) }))
  bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. i,
    hl.dsp.window.move({ workspace = tostring(i) }))
end

bind("SUPER + LEFT", "Focus left", hl.dsp.focus({ direction = "l" }))
bind("SUPER + RIGHT", "Focus right", hl.dsp.focus({ direction = "r" }))
bind("SUPER + UP", "Focus up", hl.dsp.focus({ direction = "u" }))
bind("SUPER + DOWN", "Focus down", hl.dsp.focus({ direction = "d" }))
bind("SUPER + SHIFT + LEFT", "Swap window left", hl.dsp.window.swap({ direction = "l" }))
bind("SUPER + SHIFT + RIGHT", "Swap window right", hl.dsp.window.swap({ direction = "r" }))
bind("SUPER + SHIFT + UP", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
bind("SUPER + SHIFT + DOWN", "Swap window down", hl.dsp.window.swap({ direction = "d" }))

bind("XF86AudioRaiseVolume", "Volume up", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+", { locked = true, repeating = true })
bind("XF86AudioLowerVolume", "Volume down", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", { locked = true, repeating = true })
bind("XF86AudioMute", "Mute audio", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
bind("XF86AudioMicMute", "Mute microphone", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
bind("XF86MonBrightnessUp", "Brightness up", "brightnessctl -q set 5%+", { locked = true, repeating = true })
bind("XF86MonBrightnessDown", "Brightness down", "brightnessctl -q set 5%-", { locked = true, repeating = true })

-- Startup -------------------------------------------------------------------
hl.on("hyprland.start", function()
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")
  if exists("/usr/bin/hyprpaper") or exists("/bin/hyprpaper") then hl.exec_cmd("hyprpaper") end
  if exists("/usr/bin/hypridle") or exists("/bin/hypridle") then hl.exec_cmd("hypridle") end
  if exists("/usr/bin/hyprsunset") or exists("/bin/hyprsunset") then hl.exec_cmd("hyprsunset") end
  hl.exec_cmd(home .. "/.local/bin/numen")
end)
