-- ~/.config/hypr/hyprland.lua

-- ----- Monitors -----
-- Internal display (HiDPI)
hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 2 })

-- External monitor (ASUS)
hl.monitor({ output = "desc:ASUS VS228", mode = "preferred", position = "1440x0", scale = 1 })

-- Fallback for any other monitors
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- ----- Workspace Rules -----
hl.workspace_rule({ workspace = "7", monitor = "desc:ASUS VS228", persistent = true })
hl.workspace_rule({ workspace = "8", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "9", monitor = "desc:ASUS VS228", default = true, persistent = true })
hl.workspace_rule({ workspace = "10", monitor = "desc:ASUS VS228", persistent = true })

-- ----- Startup Applications -----
hl.on("hyprland.start", function()
    hl.exec_cmd("XCURSOR_THEME=Adwaita XCURSOR_SIZE=24 waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("gammastep")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("~/.local/bin/hypr-monitor-handler")
    hl.exec_cmd("handy") -- speech-to-text; toggled by the dictation keybind
end)

-- ----- Environment Variables -----
local home = os.getenv("HOME")
local path = os.getenv("PATH")
for _, directory in ipairs({ home .. "/.npm-packages/bin", home .. "/.local/bin" }) do
    if not (":" .. path .. ":"):find(":" .. directory .. ":", 1, true) then
        path = directory .. ":" .. path
    end
end
hl.env("PATH", path)
hl.env("NIXOS_OZONE_WL", "1")
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")

-- ----- Input Configuration -----
hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
        accel_profile = "flat",
        touchpad = {
            natural_scroll = false,
            tap_to_click = true,
        },
    },
})

-- Touchpad-specific overrides
hl.device({
    name = "pixa3854:00-093a:0274-touchpad",
    sensitivity = 0.2,
    accel_profile = "adaptive",
})

-- ----- General, Decoration, Layout, and Misc Settings -----
hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border = "rgb(7fc8ff)",
            inactive_border = "rgb(505050)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 8,
        blur = { enabled = false },
        shadow = { enabled = false },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_split = true,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        focus_on_activate = true,
    },
    cursor = {
        -- Adwaita is an XCursor theme; no Hyprcursor theme is installed.
        enable_hyprcursor = false,
    },
})

-- ----- Animations -----
hl.curve("ease", { type = "bezier", points = { { 0.25, 0.1 }, { 0.25, 1.0 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "ease" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "ease", style = "popin 80%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "ease" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "ease", style = "slide" })

-- ----- Window Rules -----
-- Brave Picture-in-Picture floats and pins
hl.window_rule({
    name = "brave-pip",
    match = { class = "brave-browser", title = "^Picture in Picture$" },
    float = true,
    pin = true,
})

-- Brave opens on workspace 8, maximized (excluding PiP)
hl.window_rule({
    name = "brave-main",
    match = { class = "brave-browser", title = "negative:^Picture in Picture$" },
    workspace = "8",
    maximize = true,
})

local grouped_apps = {
    { name = "discord", class = "discord", workspace = "9" },
    { name = "slack", class = "Slack", workspace = "9" },
    { name = "signal", class = "signal", workspace = "9" },
    { name = "todoist", class = "Todoist", workspace = "10" },
    { name = "kitty-lf", class = "kitty-lf", workspace = "2" },
    { name = "kitty-nvim", class = "kitty-nvim", workspace = "2" },
    { name = "zed", class = "dev.zed.Zed", workspace = "2" },
}

for _, app in ipairs(grouped_apps) do
    hl.window_rule({
        name = app.name,
        match = { class = app.class },
        workspace = app.workspace,
        maximize = true,
        group = "set",
    })
end

hl.window_rule({
    name = "flying-logic",
    match = { class = "install4j-FlyingLogic" },
    workspace = "3",
    maximize = true,
})

hl.window_rule({
    name = "emacs",
    match = { class = "emacs" },
    workspace = "1",
    maximize = true,
})

-- ----- Key Bindings -----
local mod = "SUPER"
local function bind(keys, dispatcher, flags)
    hl.bind(mod .. " + " .. keys, dispatcher, flags)
end

-- App launchers
bind("Return", hl.dsp.exec_cmd("kitty"))
bind("D", hl.dsp.exec_cmd("fuzzel"))
bind("B", hl.dsp.exec_cmd("brave"))
bind("period", hl.dsp.exec_cmd("ensure-emacs"))
bind("comma", hl.dsp.exec_cmd("ensure-kitty-lf"))

-- Window management
bind("Q", hl.dsp.window.close())
bind("V", hl.dsp.window.float())
bind("F", hl.dsp.window.fullscreen({ mode = "maximized" })) -- keep bar visible
bind("SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- Focus navigation (vim-style)
for key, direction in pairs({ H = "l", J = "d", K = "u", L = "r" }) do
    bind(key, hl.dsp.focus({ direction = direction }))
    bind("SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
end

-- Resize windows
bind("R", hl.dsp.layout("togglesplit"))
bind("CTRL + H", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
bind("CTRL + L", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
bind("CTRL + K", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
bind("CTRL + J", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })

-- Window groups (tabs)
bind("G", hl.dsp.group.toggle())
bind("Tab", hl.dsp.group.next())
bind("SHIFT + Tab", hl.dsp.group.prev())

-- Workspaces 1-10
for workspace = 1, 10 do
    local key = workspace % 10
    bind(tostring(key), hl.dsp.focus({ workspace = workspace }))
    bind("SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

-- Workspace cycling
bind("bracketleft", hl.dsp.focus({ workspace = "e-1" }))
bind("bracketright", hl.dsp.focus({ workspace = "e+1" }))
bind("mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind("mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("mouse:275", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("mouse:276", hl.dsp.focus({ workspace = "e-1" }))

-- Screenshots (grim + slurp + swappy)
hl.bind("Print", hl.dsp.exec_cmd([[grim - | swappy -f -]]))
bind("Print", hl.dsp.exec_cmd([[grim -g "$(hyprctl -j activewindow | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')" - | swappy -f -]]))
bind("SHIFT + Print", hl.dsp.exec_cmd([[grim -g "$(slurp)" - | swappy -f -]]))

-- Media keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })

-- Dictation (Handy STT): hold Right Alt to record, release to transcribe.
-- keyd maps Right Alt to KEY_F13 (evdev 183 = Hyprland keycode 191).
hl.bind("code:191", hl.dsp.exec_cmd("handy --toggle-transcription"))
hl.bind("code:191", hl.dsp.exec_cmd("handy --toggle-transcription"), { release = true })

-- Helpers, lock screen, and session exit
bind("Slash", hl.dsp.exec_cmd("~/.local/bin/hypr-keybinds"))
bind("Escape", hl.dsp.exec_cmd("hyprlock"))
bind("SHIFT + E", hl.dsp.exit())

-- ----- Mouse Bindings -----
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })
