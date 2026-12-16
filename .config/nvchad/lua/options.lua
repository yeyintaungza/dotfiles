require "nvchad.options"

-- dashboard buttons/actions (Snacks pickers instead of Telescope)
require "configs.nvdash"

-- Options ported from the LazyVim setup (~/.config/nvim/lua/config/settings.lua)
-- plus the LazyVim defaults (lazyvim/config/options.lua).

local o = vim.o
local opt = vim.opt

-- disable mouse
o.mouse = ""

-- relative line numbers (like LazyVim)
o.relativenumber = true

-- reload files changed outside of neovim
o.autoread = true

-- a bit of context when scrolling / searching
o.scrolloff = 4
o.sidescrolloff = 8

------------------------------- LazyVim defaults -------------------------------

-- vim.g.maplocalleader is set in init.lua (before lazy loads)
vim.g.autoformat = true
vim.g.markdown_recommended_style = 0

o.autowrite = true
o.confirm = true
o.conceallevel = 2
o.cursorlineopt = "both"

o.foldlevel = 99
o.foldmethod = "indent"
o.foldtext = ""
opt.fillchars = vim.tbl_extend("force", opt.fillchars:get(), {
  foldopen = "",
  foldclose = "",
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
})

o.formatoptions = "jcroqlnt"
o.grepformat = "%f:%l:%c:%m"
o.grepprg = "rg --vimgrep"
o.inccommand = "nosplit"
o.jumpoptions = "view"
o.linebreak = true
o.list = true
o.pumblend = 10
o.pumheight = 10
o.sessionoptions = "buffers,curdir,tabpages,winsize,help,globals,skiprtp,folds"
o.shiftround = true
opt.shortmess:append { W = true, I = true, c = true, C = true }
o.smoothscroll = true
o.spelllang = "en"
o.timeoutlen = 300
o.undolevels = 10000
o.updatetime = 200
o.virtualedit = "block"
o.wildmode = "longest:full,full"
o.winminwidth = 5
o.wrap = false
o.whichwrap = "b,s"

------------------------------- diagnostics -------------------------------

-- no inline virtual text, no signs, underline only
vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = false,
  signs = false,
  underline = true,
  update_in_insert = false,
})

-- Map 'jj' to Escape in Insert mode
vim.keymap.set("i", "jj", "<Esc>", { noremap = true, silent = true })
