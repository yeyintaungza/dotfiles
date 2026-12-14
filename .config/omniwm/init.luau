-- Extra shortcuts that aren't part of the settings hotkey catalog.
-- Cmd+Enter opens a new Ghostty window.
omniwm.keymap.set("Command+Return", function()
    omniwm.launch({ "/usr/bin/osascript", "-e", 'tell application "Ghostty" to new window' })
end, { label = "New Ghostty Window" })
