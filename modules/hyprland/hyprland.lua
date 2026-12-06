-- Hyprland config for JosefDesktop (Hyprland >= 0.57 is Lua-only).
--
-- Mirrors the Mac: holding Caps Lock is hyper (ctrl+alt+super via keyd in
-- system.nix, like agate's Caps Lock hyper key), so the window binds below match
-- modules/agate/init.lua. Super plays Cmd for apps (kitty/Rex splits and tabs).
-- When you change a bind here, change it in agate too.
--
-- API reference: <hyprland>/share/hypr/stubs/hl.meta.lua
-- luacheck: globals hl
---@diagnostic disable: undefined-global

local hyper = "CTRL + ALT + SUPER"
local hyper_shift = "CTRL + ALT + SUPER + SHIFT"
local cmd = "SUPER"
local cmd_shift = "SUPER + SHIFT"

-- ── Monitors ────────────────────────────────────────────────────────────────
-- Desktop: MSI (main, DP-2 on the RTX 5080) + Philips on the left. No built-in
-- panel, so agate's "right" monitor doesn't exist here.
local MAIN = "DP-2"
hl.monitor({ output = MAIN, mode = "highrr", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto-left", scale = 1 }) -- the left screen

-- ── Environment ─────────────────────────────────────────────────────────────
hl.env("HYPRCURSOR_THEME", "rose-pine-hyprcursor")
hl.env("HYPRCURSOR_SIZE", "24")

-- ── Options ─────────────────────────────────────────────────────────────────
hl.config({
    input = {
        kb_layout = "de",
        follow_mouse = 1,
        sensitivity = -0.5,
        scroll_factor = 1.0,
        touchpad = {
            natural_scroll = true,
            scroll_factor = 0.4,
        },
    },

    general = {
        -- agate: gaps = 4 (between tiles), outer_gaps = 4. gaps_in is per side.
        gaps_in = 2,
        gaps_out = 4,
        border_size = 2,
        col = {
            active_border = { colors = { "rgb(8aadf4)", "rgb(c6a0f6)" }, angle = 45 }, -- blue, mauve
            inactive_border = "rgb(363a4f)", -- surface0
        },
        layout = "dwindle",
        allow_tearing = false,
    },

    decoration = {
        rounding = 10,
        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            new_optimizations = true,
            xray = false,
        },
        shadow = {
            enabled = true,
            range = 20,
            render_power = 3,
            color = 0xee1a1a2e,
        },
    },

    animations = { enabled = true },

    dwindle = {
        preserve_split = true,
        force_split = 2, -- always split to the right/bottom
    },

    binds = {
        -- Focus moves through a group's tabs first, like agate's accordion.
        movefocus_cycles_groupfirst = true,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        vrr = 0, -- VRR flickers on NVIDIA
    },

    -- Kinetic scroll (macOS-like touchpad momentum)
    plugin = {
        kinetic_scroll = { -- Lua name for plugin:kinetic-scroll:*
            enabled = 1,
            decel = 0.92,
            min_velocity = 0.5,
            interval_ms = 16,
            delta_multiplier = 1.25,
            disable_in_browser = 1,
            stop_on_target_change = 1,
        },
    },
})

-- ── Animations ──────────────────────────────────────────────────────────────
hl.curve("ease", { type = "bezier", points = { { 0.25, 0.1 }, { 0.25, 1 } } })
hl.curve("easeOut", { type = "bezier", points = { { 0, 0 }, { 0.58, 1 } } })
hl.curve("easeInOut", { type = "bezier", points = { { 0.42, 0 }, { 0.58, 1 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "overshot", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "easeOut", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "ease" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "ease", style = "loop" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "ease" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "overshot", style = "slide" })

-- ── Smart gaps (agate: smart_gaps = true) ───────────────────────────────────
-- A lone tiled window gets no gaps, border or rounding.
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
hl.window_rule({
    name = "smart-gaps-single",
    match = { float = false, workspace = "w[tv1]" },
    border_size = 0,
    rounding = 0,
})
hl.window_rule({
    name = "smart-gaps-fullscreen",
    match = { float = false, workspace = "f[1]" },
    border_size = 0,
    rounding = 0,
})

-- ── Binds: mirrors agate ────────────────────────────────────────────────────

-- Focus movement (hyper+hjkl).
hl.bind(hyper .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(hyper .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(hyper .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(hyper .. " + L", hl.dsp.focus({ direction = "right" }))

-- Monitors (hyper+comma/period; +shift moves the window).
hl.bind(hyper .. " + comma", hl.dsp.focus({ monitor = "l" }))
hl.bind(hyper .. " + period", hl.dsp.focus({ monitor = "r" }))
hl.bind(hyper_shift .. " + comma", hl.dsp.window.move({ monitor = "l" }))
hl.bind(hyper_shift .. " + period", hl.dsp.window.move({ monitor = "r" }))

-- Fullscreen: hyper+f zoom (keeps bar), hyper+shift+f real fullscreen.
hl.bind(hyper .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(hyper_shift .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- Cycle through workspaces on this monitor (hyper+n / hyper+p).
hl.bind(hyper .. " + N", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(hyper .. " + P", hl.dsp.focus({ workspace = "m-1" }))

-- Cycle through windows (hyper+tab / hyper+shift+tab).
hl.bind(hyper .. " + Tab", hl.dsp.window.cycle_next())
hl.bind(hyper_shift .. " + Tab", hl.dsp.window.cycle_next({ next = false }))

-- Move the focused window to an adjacent slot (hyper+shift+hjkl).
hl.bind(hyper_shift .. " + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(hyper_shift .. " + J", hl.dsp.window.move({ direction = "down" }))
hl.bind(hyper_shift .. " + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(hyper_shift .. " + L", hl.dsp.window.move({ direction = "right" }))

-- Layout control. agate's h_tiles/v_tiles set a container's split; dwindle
-- splits per window, so b/v preselect where the next window opens instead.
hl.bind(hyper .. " + B", hl.dsp.layout("preselect r")) -- horizontal split
hl.bind(hyper .. " + V", hl.dsp.layout("preselect d")) -- vertical split
hl.bind(hyper .. " + E", hl.dsp.layout("togglesplit")) -- swap split orientation
hl.bind(hyper .. " + A", hl.dsp.window.float({ action = "toggle" })) -- float/unfloat
hl.bind(hyper .. " + C", hl.dsp.window.center()) -- center floating window
-- agate's accordion / h_stack ≈ a Hyprland group (tabbed stack).
hl.bind(hyper .. " + S", hl.dsp.group.toggle())
hl.bind(hyper_shift .. " + S", hl.dsp.group.toggle())
-- Join the right neighbour into a stack (hyper+g); +shift leaves the stack.
-- Like agate.join("right"): `into_group` only joins an existing group, so first
-- turn the neighbour into one if it is not already.
local function join_right()
    local me = hl.get_active_window()
    if not me then
        return
    end
    hl.dispatch(hl.dsp.focus({ direction = "right" }))
    local neighbour = hl.get_active_window()
    if not neighbour or neighbour.address == me.address then
        return
    end
    if not neighbour.group then
        hl.dispatch(hl.dsp.group.toggle())
    end
    -- The new group only exists once this call returns, so join on the next tick.
    hl.timer(function()
        hl.dispatch(hl.dsp.focus({ direction = "left" }))
        hl.dispatch(hl.dsp.window.move({ into_group = "r" }))
    end, { timeout = 1, type = "oneshot" })
end
hl.bind(hyper .. " + G", join_right)
hl.bind(hyper_shift .. " + G", hl.dsp.window.move({ out_of_group = true }))

-- Resize the focused tile (hyper+minus / hyper+plus).
hl.bind(hyper .. " + minus", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(hyper .. " + plus", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind(hyper_shift .. " + minus", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind(hyper_shift .. " + plus", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })

-- ── Per-monitor workspaces (agate's spaces are per-monitor) ─────────────────
-- Hyprland workspaces are global, so each monitor gets its own block of ten:
-- main = 1..9, left = 11..19. hyper+N picks N on the *focused* monitor and
-- never jumps displays, same as agate; hyper+comma/period changes monitor.
local function left_monitor()
    for _, m in ipairs(hl.get_monitors()) do
        if m.name ~= MAIN then
            return m
        end
    end
end

local function ws_for(i)
    local m = hl.get_active_monitor()
    if m and m.name ~= MAIN then
        return 10 + i
    end
    return i
end

for i = 1, 9 do
    hl.bind(hyper .. " + " .. i, function()
        hl.dispatch(hl.dsp.focus({ workspace = ws_for(i) }))
    end)
    hl.bind(hyper_shift .. " + " .. i, function()
        hl.dispatch(hl.dsp.window.move({ workspace = ws_for(i) }))
    end)
end

-- ── Binds: Cmd-style app shortcuts (Super = Cmd) ────────────────────────────
-- Keep clear of kitty's cmd+0-9, cmd+d, cmd+shift+d and cmd+left/right.
hl.bind(cmd .. " + Q", hl.dsp.window.close())
hl.bind("CTRL + SUPER + Q", hl.dsp.exec_cmd("caelestia shell lock lock"))
hl.bind(cmd .. " + Return", hl.dsp.exec_cmd("kitty"))
hl.bind(cmd .. " + space", hl.dsp.exec_cmd("caelestia shell drawers toggle launcher"))
hl.bind(cmd_shift .. " + 1", hl.dsp.exec_cmd("grim - | wl-copy"))
hl.bind(cmd_shift .. " + 2", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind(cmd_shift .. " + E", hl.dsp.exit())
hl.bind(cmd .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(cmd .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(cmd .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(cmd .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(hyper .. " + D", hl.dsp.workspace.toggle_special(""))

-- Cmd+key → Ctrl+key in apps. Terminals only get the keys below: anything else
-- would arrive as a control character (Cmd+Z → Ctrl+Z suspends the shell job).
local terminals = { kitty = true }
local terminal_keys = {
    C = { mods = "SUPER", key = "C" },
    V = { mods = "CTRL + SHIFT", key = "V" },
    T = { mods = "CTRL + SHIFT", key = "T" },
    W = { mods = "CTRL + SHIFT", key = "W" },
    N = { mods = "CTRL + SHIFT", key = "N" },
}
local function send_cmd(key, shift)
    return function()
        local w = hl.get_active_window()
        if not w then
            return
        end
        if terminals[w.class] then
            local t = not shift and terminal_keys[key]
            if t then
                hl.dispatch(hl.dsp.send_shortcut(t))
            end
            return
        end
        hl.dispatch(hl.dsp.send_shortcut({ mods = shift and "CTRL + SHIFT" or "CTRL", key = key }))
    end
end
for _, key in ipairs({ "C", "V", "X", "Z", "A", "S", "F", "T", "W", "N", "R", "L" }) do
    hl.bind(cmd .. " + " .. key, send_cmd(key, false))
end
hl.bind(cmd_shift .. " + Z", send_cmd("Z", true)) -- redo
hl.bind(cmd_shift .. " + T", send_cmd("T", true)) -- reopen closed tab
-- Little Zen from anywhere: Zen gets the shortcut even when another window has focus.
hl.bind(cmd_shift .. " + L", hl.dsp.send_shortcut({ mods = "CTRL + SHIFT", key = "L", window = "class:^zen-beta$" }))
-- Wayland apps can't grab global keys, so 1Password's own shortcut never fires.
hl.bind(cmd_shift .. " + P", hl.dsp.exec_cmd("1password --quick-access"))

-- macOS text editing. GUI apps get the Linux equivalents; terminals keep Alt for
-- the shell's word keys and get Home/End/Ctrl+U for Cmd, as kitty does on macOS.
local function sc(mods, key)
    return { mods = mods, key = key }
end
local function text_key(gui, term)
    return function()
        local w = hl.get_active_window()
        if not w then
            return
        end
        for _, s in ipairs(terminals[w.class] and term or gui) do
            hl.dispatch(hl.dsp.send_shortcut(s))
        end
    end
end
local text_keys = {
    ["ALT + BackSpace"] = { { sc("CTRL", "BackSpace") }, { sc("ALT", "BackSpace") } },
    ["ALT + Left"] = { { sc("CTRL", "Left") }, { sc("ALT", "Left") } },
    ["ALT + Right"] = { { sc("CTRL", "Right") }, { sc("ALT", "Right") } },
    ["ALT + SHIFT + Left"] = { { sc("CTRL + SHIFT", "Left") }, { sc("ALT + SHIFT", "Left") } },
    ["ALT + SHIFT + Right"] = { { sc("CTRL + SHIFT", "Right") }, { sc("ALT + SHIFT", "Right") } },
    [cmd .. " + Left"] = { { sc("", "Home") }, { sc("", "Home") } },
    [cmd .. " + Right"] = { { sc("", "End") }, { sc("", "End") } },
    [cmd_shift .. " + Left"] = { { sc("SHIFT", "Home") }, { sc("SHIFT", "Home") } },
    [cmd_shift .. " + Right"] = { { sc("SHIFT", "End") }, { sc("SHIFT", "End") } },
    [cmd .. " + BackSpace"] = { { sc("SHIFT", "Home"), sc("", "BackSpace") }, { sc("CTRL", "U") } },
}
for keys, t in pairs(text_keys) do
    hl.bind(keys, text_key(t[1], t[2]))
end

-- ── Window rules ────────────────────────────────────────────────────────────
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "float-pavucontrol", match = { class = "^(pavucontrol)$" }, float = true })
hl.window_rule({ name = "float-nm", match = { class = "^(nm-connection-editor)$" }, float = true })
hl.window_rule({ name = "float-open", match = { title = "^(Open File)$" }, float = true })
hl.window_rule({ name = "float-save", match = { title = "^(Save File)$" }, float = true })
-- Zen sets the page title later, so match the title it opens with.
hl.window_rule({ name = "float-little-zen", match = { initial_title = "^Little Zen$" }, float = true, size = "monitor_w*0.6 monitor_h*0.75", center = true })

-- App → workspace, same as agate.rule() + name_spaces(). `silent` = agate's
-- follow = false. The primary spaces always live on the main monitor:
--   1 web · 2 term · 3 notes · 4 stream
local fixed_spaces = {
    { "web", "(?i)^zen.*$", "1" },
    { "term", "^(kitty|Rex)$", "2" },
    { "notes", "(?i)^(obsidian|linear)$", "3" },
    { "stream", "(?i)^(com\\.moonlight_stream\\.)?moonlight$", "4" },
}
for _, r in ipairs(fixed_spaces) do
    -- Little Zen opens on the current workspace, like agate.
    hl.window_rule({
        name = "space-" .. r[1],
        match = { class = r[2], initial_title = "negative:^Little Zen$" },
        workspace = r[3],
    })
end

-- Side apps move with the display layout. Docked (left screen attached), they
-- get the left monitor: 11 watch · 12 comms · 13 music. Main-only, they
-- collapse onto main like agate's laptop-only layout: 5 comms · 6 music · 7 watch.
local side_apps = {
    { "comms", "(?i)^(vesktop|discord|signal|whatsapp.*)$", "12 silent", "5 silent" },
    { "music", "(?i)^spotify$", "13 silent", "6 silent" },
    { "watch", "(?i)^firefox$", "11 silent", "7 silent" },
}
local docked_rules, solo_rules = {}, {}
for _, r in ipairs(side_apps) do
    local match = { class = r[2] }
    table.insert(docked_rules, hl.window_rule({ name = "space-" .. r[1] .. "-docked", match = match, workspace = r[3] }))
    table.insert(solo_rules, hl.window_rule({ name = "space-" .. r[1] .. "-solo", match = match, workspace = r[4] }))
end

-- Re-run on every display change, like agate's name_spaces(): pin 1..9 to main,
-- 11..19 to the left screen, and switch the side-app rules.
local function name_spaces()
    local left = left_monitor()
    for i = 1, 9 do
        hl.workspace_rule({ workspace = tostring(i), monitor = MAIN })
        if left then
            hl.workspace_rule({ workspace = tostring(10 + i), monitor = left.name, default = i == 1 })
        end
    end
    for _, rule in ipairs(docked_rules) do
        rule:set_enabled(left ~= nil)
    end
    for _, rule in ipairs(solo_rules) do
        rule:set_enabled(left == nil)
    end
end

name_spaces()
hl.on("monitor.added", name_spaces)
hl.on("monitor.removed", name_spaces)

-- ── Autostart ───────────────────────────────────────────────────────────────
hl.on("hyprland.start", function()
    hl.exec_cmd("caelestia shell -d")
    hl.exec_cmd("systemctl --user start sunshine")
end)
