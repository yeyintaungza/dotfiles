--!strict
-- Split configuration; each module returns the settings table for its area.
local app_rules = require("./settings/app-rules")
local appearance = require("./settings/appearance")
local general = require("./settings/general")
local layout = require("./settings/layout")
local hotkeys = require("./settings/hotkeys")
local apps = require("./settings/apps")
local workspaces = require("./settings/workspaces")

local settings: OmniWMSettings = {
    appRules = app_rules,
    appTheming = appearance.appTheming,
    appearance = appearance.appearance,
    borders = appearance.borders,
    clipboard = general.clipboard,
    commandPalette = appearance.commandPalette,
    dwindle = layout.dwindle,
    focus = general.focus,
    gaps = layout.gaps,
    general = general.general,
    gestures = general.gestures,
    hiddenBar = appearance.hiddenBar,
    hotkeys = hotkeys.hotkeys,
    island = appearance.island,
    keyboardModes = general.keyboardModes,
    launcher = apps.launcher,
    monitorBarOverrides = workspaces.monitorBarOverrides,
    monitorDwindleOverrides = workspaces.monitorDwindleOverrides,
    monitorGapOverrides = workspaces.monitorGapOverrides,
    monitorNiriOverrides = workspaces.monitorNiriOverrides,
    monitorOrientationOverrides = workspaces.monitorOrientationOverrides,
    mouseWarp = general.mouseWarp,
    niri = layout.niri,
    overview = layout.overview,
    quakeTerminal = apps.quakeTerminal,
    routing = general.routing,
    scratchpads = apps.scratchpads,
    shellPermissions = apps.shellPermissions,
    statusBar = appearance.statusBar,
    statusMenu = appearance.statusMenu,
    windowSwitcher = general.windowSwitcher,
    workspaceBar = appearance.workspaceBar,
    workspaces = workspaces.workspaces,
}

return settings
