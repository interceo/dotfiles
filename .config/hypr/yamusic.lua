-- Dedicated native scratch bag: hiding the terminal keeps playback running.
hl.window_rule({
    name = "yamusic-floating",
    match = { class = "^shitty$", initial_title = "^yamusic$" },
    float = true,
    center = true,
    size = { 1100, 700 },
})

local adopted = {}
local launchUntil = 0

local function yamusicWindows()
    -- Keep already-open Kitty windows reachable until they close.
    local windows = hl.get_windows({ class = "yamusic" })
    for _, window in ipairs(hl.get_windows({ class = "shitty" })) do
        if window.initial_title == "yamusic" then
            windows[#windows + 1] = window
        end
    end
    return windows
end

local function adoptYamusic()
    for _, window in ipairs(yamusicWindows()) do
        if not adopted[window.pid] then
            adopted[window.pid] = true
            -- Adopt an already running tiled terminal as well as new windows.
            if not window.floating then
                hl.dispatch(hl.dsp.window.float({ window = window, action = "enable" }))
                hl.dispatch(hl.dsp.window.resize({ window = window, x = 1100, y = 700, relative = false }))
            end
            hl.dispatch(hl.dsp.scratch.stash({ bag = "yamusic", window = window }))
            if launchUntil > 0 then
                launchUntil = 0
                hl.dispatch(hl.dsp.scratch.show({ window = window }))
            end
        end
    end
end

-- Named callback also permits checking the actual binding through hyprctl eval.
function yamusic_toggle()
    local windows = yamusicWindows()
    if #windows > 0 then
        adoptYamusic()
        -- The window form toggles visibility even if another window has focus.
        hl.dispatch(hl.dsp.scratch.show({ window = windows[1] }))
    elseif os.time() >= launchUntil then
        -- Coalesce presses while the terminal is starting.
        launchUntil = os.time() + 5
        hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/yamusic-terminal")
    end
end

hl.on("window.open", adoptYamusic)
adoptYamusic()

-- Physical W works in both EN and RU keyboard layouts.
hl.bind("SUPER + code:25", yamusic_toggle, {
    description = "Toggle Yandex Music scratchpad",
})
