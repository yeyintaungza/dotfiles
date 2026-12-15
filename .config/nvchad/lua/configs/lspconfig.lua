require("nvchad.configs.lspconfig").defaults()

-- Go settings from the LazyVim `lang.go` extra
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      gofumpt = true,
      codelenses = {
        gc_details = false,
        generate = true,
        regenerate_cgo = true,
        run_govulncheck = true,
        test = true,
        tidy = true,
        upgrade_dependency = true,
        vendor = true,
      },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
      analyses = {
        nilness = true,
        unusedparams = true,
        unusedwrite = true,
        useany = true,
      },
      usePlaceholders = true,
      completeUnimported = true,
      staticcheck = true,
      directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
    },
  },
})

-- JSON schemas from SchemaStore, like the LazyVim `lang.json` extra
vim.lsp.config("jsonls", {
  before_init = function(_, new_config)
    new_config.settings = new_config.settings or {}
    new_config.settings.json = new_config.settings.json or {}
    new_config.settings.json.schemas = new_config.settings.json.schemas or {}
    vim.list_extend(new_config.settings.json.schemas, require("schemastore").json.schemas())
  end,
  settings = {
    json = {
      format = { enable = true },
      validate = { enable = true },
    },
  },
})

-- LSP servers matching the LazyVim extras (dart, go, json) + lua/html/css
local servers = { "lua_ls", "html", "cssls", "jsonls", "dartls", "gopls" }
vim.lsp.enable(servers)

-- The LazyVim config gets rounded hover/signature windows from noice
-- (`lsp_doc_border`), which NvChad doesn't ship. Apply the same border here.
local function rounded(fn)
  return function(opts)
    return fn(vim.tbl_extend("force", { border = "rounded" }, opts or {}))
  end
end

vim.lsp.buf.hover = rounded(vim.lsp.buf.hover)
vim.lsp.buf.signature_help = rounded(vim.lsp.buf.signature_help)

-- read :h vim.lsp.config for changing options of lsp servers
