return function(mainMod, terminal)
    hl.curve("easeOutCubic",   { type = "bezier", points = { {0.33, 1},  {0.68, 1} } })
    hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0},  {0.35, 1} } })
    hl.curve("smooth",         { type = "bezier", points = { {0.25, 0.1}, {0.25, 1} } })

    -- Fast initial response with a gentle finish; no overshoot.
    hl.curve("windowOpen",  { type = "bezier", points = { {0.18, 0.75}, {0.25, 1} } })
    hl.curve("windowMove",  { type = "bezier", points = { {0.25, 0.1},  {0.25, 1} } })
    hl.curve("windowClose", { type = "bezier", points = { {0.4, 0},    {1, 1} } })

    hl.animation({ leaf = "global",        enabled = true, speed = 2.2, bezier = "smooth" })
    hl.animation({ leaf = "border",        enabled = true, speed = 1.8, bezier = "smooth" })
    hl.animation({ leaf = "windows", enabled = true, speed = 3.0, bezier = "windowMove" })
    hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.0, bezier = "windowMove" })
    hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.8, bezier = "windowOpen", style = "popin 97%" })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.0, bezier = "windowClose", style = "popin 98%" })
    hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.8, bezier = "windowOpen" })
    hl.animation({ leaf = "fadeOut", enabled = true, speed = 2.0, bezier = "windowClose" })
    hl.animation({ leaf = "fade",          enabled = true, speed = 2,   bezier = "smooth" })
    hl.animation({ leaf = "layers",        enabled = true, speed = 1.8, bezier = "smooth" })
    hl.animation({ leaf = "layersIn",      enabled = true, speed = 1.8, bezier = "smooth", style = "fade" })
    hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.6, bezier = "smooth", style = "fade" })
    hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.8, bezier = "smooth" })
    hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.6, bezier = "smooth" })
    hl.animation({ leaf = "workspaces",    enabled = true, speed = 1,   bezier = "smooth", style = "fade" })
    hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1,   bezier = "smooth", style = "fade" })
    hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1,   bezier = "smooth", style = "fade" })
    hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 2.2, bezier = "easeInOutCubic" })

    -- Explicit layout switching also works under the lock screen and in submaps.
    hl.bind(mainMod .. " + space", hl.dsp.exec_cmd("/run/current-system/sw/bin/hyprctl switchxkblayout all next"), {
        locked = true,
        submap_universal = true,
        description = "Switch keyboard layout",
    })

    hl.bind(mainMod .. " + code:24", function()
        hl.dispatch(hl.dsp.submap("reset"))
        hl.exec_cmd("~/.config/rofi/bin/powermenu")
    end, { submap_universal = true, description = "Power menu" })

    -- Физическая R: работает в обеих раскладках и внутри режима ресайза.
    hl.bind(mainMod .. " + SHIFT + code:27", function()
        hl.dispatch(hl.dsp.submap("reset"))
        hl.exec_cmd("/run/current-system/sw/bin/hyprctl reload")
    end, { submap_universal = true, description = "Reload Hyprland config" })
    hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))

    -- Mod+R — режим ресайза: стрелки меняют размер, Esc/Enter — выход.
    hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))
    hl.define_submap("resize", function()
        hl.bind("left",  hl.dsp.window.resize({ x = -60, y = 0, relative = true }), { repeating = true })
        hl.bind("right", hl.dsp.window.resize({ x = 60, y = 0, relative = true }),  { repeating = true })
        hl.bind("up",    hl.dsp.window.resize({ x = 0, y = -60, relative = true }), { repeating = true })
        hl.bind("down",  hl.dsp.window.resize({ x = 0, y = 60, relative = true }),  { repeating = true })

        hl.bind("escape", hl.dsp.submap("reset"))
        hl.bind("RETURN", hl.dsp.submap("reset"))
        hl.bind(mainMod .. " + R", hl.dsp.submap("reset"))
    end)

    -- PiP остаётся плавающим поверх окон на всех рабочих столах текущего монитора.
    local pipTitle = "(?i)^(picture[ -]in[ -]picture|картинка[ -]в[ -]картинке)$"
    local function isPictureInPicture(window)
        if not window then return false end
        local title = window.title:gsub("-", " "):lower()
        return title == "picture in picture"
            or title == "Картинка в картинке" or title == "картинка в картинке"
    end

    hl.window_rule({
        name = "picture-in-picture",
        match = { title = pipTitle },
        float = true,
        pin = true,
    })

    -- Некоторые плееры выставляют заголовок PiP уже после открытия окна.
    local function pinPictureInPicture(window)
        if not isPictureInPicture(window) then return end
        if not window.floating then
            hl.dispatch(hl.dsp.window.float({ window = window, action = "enable" }))
        end
        if not window.pinned then
            hl.dispatch(hl.dsp.window.pin({ window = window, action = "enable" }))
        end
    end
    hl.on("window.open", pinPictureInPicture)
    hl.on("window.title", pinPictureInPicture)

    hl.on("hyprland.start", function()
        if #hl.get_windows({ class = "herdr" }) == 0 then
            hl.exec_cmd("command -v herdr >/dev/null 2>&1 && " .. terminal .. " --class herdr -e herdr", {
                workspace = "2 silent",
            })
        end
    end)
end
