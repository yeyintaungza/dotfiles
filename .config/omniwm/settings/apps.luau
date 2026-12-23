-- Launcher entries, Quake terminal, scratchpads, and shell permissions.
return {
    launcher = {
        appFolders = {},
        cliFolders = {},
        entries = {},
        shell = "system",
        shellExecutable = "",
        terminal = "terminal",
    },
    quakeTerminal = {
        animationDuration = 0.2,
        autoHide = false,
        backgroundBlurRadius = 20, -- match Ghostty background-blur = true (radius 20)
        backgroundEffect = "standardBlur",
        enabled = true,
        heightPercent = 95,
        monitorMode = "focusedWindow",
        opacity = 0.99, -- match normal Ghostty 0.9 window + 0.9 surface opacity
        position = "center",
        provider = "ghostty",
        widthPercent = 95,
    },
    scratchpads = {
        labels = {},
    },
    shellPermissions = {
        programs = {},
        services = {
            lyrics = true,
            weather = true,
        },
        widgets = {},
    },
}
