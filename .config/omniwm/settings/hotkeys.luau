-- Built-in shortcut assignments, grouped by area and concatenated in order.
local groups = {
    require("./hotkeys/scratchpads"),
    require("./hotkeys/workspaces"),
    require("./hotkeys/focus"),
    require("./hotkeys/layout"),
    require("./hotkeys/media"),
    require("./hotkeys/modes"),
    require("./hotkeys/shell"),
    require("./hotkeys/palette"),
    require("./hotkeys/global"),
}

local hotkeys = {}
for _, group in ipairs(groups) do
    for _, binding in ipairs(group) do
        table.insert(hotkeys, binding)
    end
end

return { hotkeys = hotkeys }
