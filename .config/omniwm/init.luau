-- Extra shortcuts that aren't part of the settings hotkey catalog.
-- Cmd+Enter opens Ghostty.
omniwm.keymap.set("Command+Return", function()
    omniwm.openApp("com.mitchellh.ghostty")
end, { label = "Open Ghostty" })
