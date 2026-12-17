-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

M.base46 = {
  -- matches the kanagawa theme used in the LazyVim config
  theme = "tokyodark",

  hl_override = {
    Comment = { italic = true },
    ["@comment"] = { italic = true },
  },
}

-- show the dashboard on startup (like the LazyVim dashboard)
M.nvdash = { load_on_startup = true }

M.ui = {
  statusline = {
    separator_style = "round",
  },
}

-- floating terminal: 90% x 90% centered, borderless (same as the LazyVim float)
M.term = {
  float = {
    width = 0.9,
    height = 0.9,
    row = 0.05,
    col = 0.05,
    border = "none",
  },
}

return M
