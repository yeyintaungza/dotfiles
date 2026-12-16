-- Rex configuration: Zellij keybind port.
--
-- Source of truth: ~/.config/zellij/config.kdl
-- Reload:  rex config reload
-- Inspect: rex keymap
--
-- Zellij's "locked" home mode is the baseline: unbound keys go to the terminal,
-- bound keys are intercepted. Rex works the same way with no mode active, so
-- the Zellij `locked` block is ported as global bindings. Zellij's `normal`
-- and `session` modes are ported as Rex key modes.
--
-- Where Zellij plugins have no Rex equivalent, the closest built-in action is
-- used and marked with "closest:".

local function bind_all(keys, action, args)
  for _, key in ipairs(keys) do
    rex.bind(key, action, args)
  end
end

-- ─── Notes on defaults ───────────────────────────────────────────────
-- Zellij uses `clear-defaults=true`; Rex cannot clear all client defaults,
-- but binding a key replaces that key's default, which is enough for the
-- collisions here: Cmd+R, Cmd+F, and Cmd+Shift+N now do the Zellij actions.
-- Other Rex defaults (Cmd+T, Cmd+W, Ctrl+Tab, ...) are left in place.

-- Keep Find within reach after taking Cmd+F.
rex.bind("shift+cmd+f", "client.find.open")

-- ─── Locked (home) mode ──────────────────────────────────────────────

-- Mode switching
rex.bind("ctrl+g", "client.mode.enter", { name = "normal" })
rex.bind("ctrl+shift+o", "client.mode.enter", { name = "session", once = true })
bind_all({ "alt+r", "cmd+r" }, "client.tab.rename")

-- Pane creation
rex.bind("ctrl+shift+h", "pane.split", { direction = "left" })
rex.bind("ctrl+shift+j", "pane.split", { direction = "down" })
rex.bind("ctrl+shift+k", "pane.split", { direction = "up" })
rex.bind("ctrl+shift+l", "pane.split", { direction = "right" })

-- Pane / tab actions
rex.bind("ctrl+shift+f", "pane.zoom")
rex.bind("ctrl+q", "pane.close")
rex.bind("ctrl+shift+q", "client.tab.close")

-- Floating panes: Zellij toggles showing all floating panes.
bind_all({ "alt+f", "cmd+f" }, "pane.minimize_all_floating")

-- Tabs
bind_all({ "alt+i", "cmd+i" }, "client.tab.previous")
bind_all({ "alt+o", "cmd+o" }, "client.tab.next")
bind_all({ "alt+shift+n", "shift+cmd+n" }, "client.tab.new")
bind_all({ "alt+shift+i", "shift+cmd+i" }, "client.tab.move.backward")
bind_all({ "alt+shift+o", "shift+cmd+o" }, "client.tab.move.forward")

-- Focus. Zellij does not wrap at the layout edge, so neither does this.
-- Note: macOS may claim Cmd+H for "Hide Rex"; Alt+H is the reliable copy.
bind_all({ "alt+h", "cmd+h" }, "pane.focus", { direction = "left", wrap = false })
bind_all({ "alt+j", "cmd+j" }, "pane.focus", { direction = "down", wrap = false })
bind_all({ "alt+k", "cmd+k" }, "pane.focus", { direction = "up", wrap = false })
bind_all({ "alt+l", "cmd+l" }, "pane.focus", { direction = "right", wrap = false })

-- Session manager (Zellij: session-manager plugin)
bind_all({ "alt+s", "cmd+s" }, "session.switch")

-- ─── Normal mode ─────────────────────────────────────────────────────
-- Zellij `normal` mode: only the keys below do anything; other keys are
-- swallowed rather than typed, which `exclusive` reproduces.
rex.mode("normal", { exclusive = true })

rex.bind("normal/ctrl+g", "client.mode.exit_all")
rex.bind("normal/escape", "client.mode.exit_all")
rex.bind("normal/ctrl+shift+o", "client.mode.enter", { name = "session", once = true })
rex.bind("normal/ctrl+q", "session.close")

-- ─── Session mode ────────────────────────────────────────────────────
-- Entered with `once = true`, so the mode closes after one key performs, the
-- way each Zellij session binding switches back to `locked`.
rex.mode("session", { exclusive = true })

rex.bind("session/escape", "client.mode.exit_all")
rex.bind("session/ctrl+shift+o", "client.mode.exit_all")

-- Zellij Detach. Rex sessions keep running on the server; closing the client
-- window returns to the session list and leaves the session alive.
rex.bind("session/d", "client.window.close")

-- Zellij plugin keys, mapped to the closest Rex built-ins.
rex.bind("session/w", "session.switch")          -- session-manager
rex.bind("session/c", "client.settings")         -- configuration
rex.bind("session/p", "client.palette.toggle")   -- plugin-manager (closest: all commands)
rex.bind("session/a", "client.diagnostics")      -- about (closest: diagnostics)
rex.bind("session/l", "client.tab_style.toggle") -- layout-manager (closest: toolbar layout)
rex.bind("session/s", "client.pair_device")      -- share (closest: pair with another device)
