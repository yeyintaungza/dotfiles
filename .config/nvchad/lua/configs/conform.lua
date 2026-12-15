local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "goimports", "gofumpt" },
    dart = { "dart_format" },
    json = { "prettier" },
    jsonc = { "prettier" },
    css = { "prettier" },
    html = { "prettier" },
    yaml = { "prettier" },
    markdown = { "prettier" },
  },

  -- format on save (LazyVim default), toggle with <leader>uf / <leader>uF
  format_on_save = function(bufnr)
    local buf_auto = vim.b[bufnr].autoformat
    local global_auto = vim.g.autoformat
    if buf_auto == false or (buf_auto == nil and global_auto == false) then
      return
    end
    return { timeout_ms = 3000, lsp_format = "fallback" }
  end,
}

return options
