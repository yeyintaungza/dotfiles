-- Dashboard (NvChad nvdash) actions, wired to the same Snacks pickers as the
-- matching leader maps. Kept out of chadrc.lua so that file stays theme-only.
local M = {}

local function root()
  return vim.fs.root(0, { ".git", "go.mod", "pubspec.yaml", "package.json", "pyproject.toml" })
    or vim.fn.getcwd()
end

function M.find_files()
  require("snacks").picker.files { cwd = root() }
end

function M.recent_files()
  require("snacks").picker.recent()
end

function M.live_grep()
  require("snacks").picker.grep { cwd = root() }
end

function M.projects()
  require("snacks").picker.projects()
end

function M.themes()
  require("nvchad.themes").open()
end

function M.mappings()
  vim.cmd "NvCheatsheet"
end

-- Applied after nvconfig has loaded (called from options.lua), before nvdash
-- opens on startup.
local nvdash = require("nvconfig").nvdash
nvdash.buttons = {
  { txt = "  Find File", keys = "ff", cmd = "lua require('configs.nvdash').find_files()" },
  { txt = "  Recent Files", keys = "fo", cmd = "lua require('configs.nvdash').recent_files()" },
  { txt = "󰈭  Find Word", keys = "fw", cmd = "lua require('configs.nvdash').live_grep()" },
  { txt = "󰉋  Projects", keys = "fp", cmd = "lua require('configs.nvdash').projects()" },
  { txt = "󱥚  Themes", keys = "th", cmd = "lua require('configs.nvdash').themes()" },
  { txt = "  Mappings", keys = "ch", cmd = "lua require('configs.nvdash').mappings()" },

  { txt = "─", hl = "NvDashFooter", no_gap = true, rep = true },

  {
    txt = function()
      local stats = require("lazy").stats()
      local ms = math.floor(stats.startuptime) .. " ms"
      return "  Loaded " .. stats.loaded .. "/" .. stats.count .. " plugins in " .. ms
    end,
    hl = "NvDashFooter",
    no_gap = true,
    content = "fit",
  },

  { txt = "─", hl = "NvDashFooter", no_gap = true, rep = true },
}

return M
