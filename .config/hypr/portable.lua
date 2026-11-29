return function(mainMod)
    hl.bind(mainMod .. " + code:57", function()
        hl.dispatch(hl.dsp.submap("reset"))
        hl.exec_cmd("swaync-client --toggle-panel --skip-wait")
    end, { submap_universal = true, description = "Toggle notification center" })

    hl.bind(mainMod .. " + CTRL + code:39", hl.dsp.exec_cmd("screen-record-toggle"), {
        description = "Start or stop screen recording",
    })

    hl.bind(mainMod .. " + code:46", hl.dsp.exec_cmd("pidof hyprlock || /run/current-system/sw/bin/hyprlock --no-fade-in"), {
        submap_universal = true, description = "Lock screen",
    })

end
