require "nvchad.autocmds"

local autocmd = vim.api.nvim_create_autocmd

-- Reload buffers edited outside of neovim (used with vim.opt.autoread)
autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  pattern = "*",
  command = "checktime",
})
