local terminal    = "kitty"
local filemanager = "nemo"

local leftMonitor = "desc:Xiaomi Corporation Mi Monitor 0x00000001"
local rightMonitor = "desc:Beihai Century Joint Innovation Technology Co.Ltd P27A2R 0000000000000"

-- Режим мониторов: "both" | "left" | "right" (какой монитор остаётся включённым).
-- Хранится в файле и переключается скриптом scripts/monitor-mode.sh, который
-- затем делает hyprctl reload. Нет файла -> both.
local monitorMode = "both"
do
    local f = io.open(os.getenv("HOME") .. "/.cache/hypr-monitor-mode", "r")
    if f then
        local m = f:read("l")
        f:close()
        if m == "left" or m == "right" then monitorMode = m end
    end
end

if monitorMode == "right" then
    hl.monitor({output = leftMonitor, disabled = true})
else
    hl.monitor({output = leftMonitor, mode = "3840x2160@160", position = "0x0", scale = 1.5, bitdepth=10})
end

if monitorMode == "left" then
    hl.monitor({output = rightMonitor, disabled = true})
else
    hl.monitor({output = rightMonitor, mode = "2560x1440@144", position = "2560x0", scale = 1,})
end


hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME","Bibata-Modern-Ice")

hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")  -- системный GTK-диалог выбора файлов в Qt-приложениях (Telegram и пр.)
hl.env("GDK_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")


hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 5,

    resize_on_border = false,
    allow_tearing = false,
    layout = "dwindle",

    col = {
      active_border = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
      inactive_border = "rgba(595959aa)",
    }
  },
  
  decoration = {
    rounding = 10,
    rounding_power = 2,
    
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    dim_special = 0,

    shadow = {
      enabled = true,
      range = 4,
      render_power = 3,
      color = 0xee1a1a1a,
    },

    blur = {
      enabled = true,
      size = 3,
      passes = 1,
      vibrancy = 0.1696,
    },
  },

  animations = {
    enabled = true,
  },

  dwindle = {
    -- не перевыбирать направление сплита по пропорциям контейнера:
    -- иначе при ресайзе, когда контейнер становится выше, чем шире,
    -- соседние плитки перестраиваются из бок-о-бок в стопку
    preserve_split = true,
  },

  ecosystem = {
    no_donation_nag = true,
  },
})


hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:win_space_toggle",
        kb_rules   = "",

	accel_profile = "flat",
	force_no_accel = true,
        follow_mouse = 1,
        -- ввод проходит к обычным окнам, пока открыт special-воркспейс.
        -- Скретчпаду больше не нужно (его мешки не показываются целиком),
        -- оставлено для special-воркспейсов, открытых вручную.
        special_fallthrough = true,

	numlock_by_default = true,
        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})




hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })


-- ═══ i3-подобный скретчпад ══════════════════════════════════════════
-- Нативный, из патча scratch (~/project/hyprland-scratch.patch). Мешок —
-- скрытый special:scratch:default, который никогда не показывается целиком;
-- окна достаются по одному на тот воркспейс, где ты сейчас, и помнят, где
-- лежали. Прежняя реализация на восьми слотах special:scratch_N — в
-- hyprland.lua.pre-native-scratch.
--
-- Именованные мешки: hl.dsp.scratch.show({ bag = "term" }).
-- Класть окно в мешок прямо при запуске:
--   hl.window_rule({ match = { class = "^(Telegram)$" }, scratch = "default" })


local mainMod = "SUPER"

hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(filemanager))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region"))
-- все мониторы одним кадром, сразу в буфер обмена (без выбора и без файла на диске)
hl.bind("Print", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot-all.sh"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("~/.config/rofi/bin/launcher"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("~/.config/rofi/bin/launcher_root"))

hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("wlopm --toggle '*'"))

hl.bind(mainMod .. " + R", hl.dsp.window.resize(), { key = true })
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))

-- скретчпад, как в ~/.config/i3/config:77-78
hl.bind(mainMod .. " + X",   hl.dsp.scratch.stash({}))  -- move scratchpad
hl.bind(mainMod .. " + TAB", hl.dsp.scratch.show({}))   -- scratchpad show

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })


-- odd workspaces -> left monitor, even -> right monitor;
-- в режиме одного монитора все воркспейсы привязаны к нему
local soleMonitor = (monitorMode == "left" and leftMonitor) or (monitorMode == "right" and rightMonitor) or nil
for ws = 1, 10 do
    local rule = {
        workspace = tostring(ws),
        monitor   = soleMonitor or ((ws % 2 == 1) and leftMonitor or rightMonitor),
    }
    if ws <= 2 then
        -- ws1/ws2 must exist up front and be the default for their monitor,
        -- otherwise whichever monitor comes up first falls back to
        -- "grab the first unbound workspace" and lands on 10
        -- (на одном мониторе default может быть только у одного воркспейса)
        rule.default    = (not soleMonitor) or ws == 1
        rule.persistent = true
    end
    hl.workspace_rule(rule)
end

for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i, follow = false }))
end

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })


hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })



local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

--hl.window_rule({
--    name  = "floating-throne",
--    match = { class = "^Throne$" },
--    float  = true,
--    center = true,
--    size   = { 1000, 600 },
--})

hl.window_rule({
    name  = "private-alacritty",
    match = { class = "^Alacritty$" },
    no_screen_share = true,
    no_anim = true,
    border_size = 0,
    no_shadow   = true,
    no_blur     = true,
    rounding    = 0,
    no_dim      = true,
    float  = true,
    center = true,
    size   = { 1100, 700 },
})

hl.window_rule({
    name  = "floating-nemo",
    match = { class = "^nemo$" },
    float  = true,
    center = true,
    size   = { 1200, 700 },
})

hl.window_rule({
    name  = "floating-feh",
    match = { class = "^feh$" },
    float  = true,
    center = true,
    size   = { 1200, 800 },
})


hl.on("hyprland.start", function()
  hl.exec_cmd("systemctl --user stop hyprland-session.target; systemctl --user start hyprland-session.target")
  -- при перелогине портал падает вместе со старым композитором и упирается в лимит
  -- рестартов systemd раньше, чем поднимется новый -> без этого захват экрана не работает
  hl.exec_cmd("systemctl --user reset-failed xdg-desktop-portal-hyprland.service; systemctl --user restart xdg-desktop-portal-hyprland.service")
  hl.exec_cmd("waybar")
  hl.exec_cmd("hyprpaper")
  hl.exec_cmd("firefox", { workspace = 2 })
end)
