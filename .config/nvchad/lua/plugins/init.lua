return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    -- must be on the rtp before the first FileType, otherwise vim.lsp.enable
    -- misses the initial buffer and no server attaches
    lazy = false,
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- extra formatters / LSP servers (mason is bundled with NvChad)
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = { "stylua", "gofumpt", "goimports", "prettier" },
      run_on_start = true,
    },
  },

  -- language servers matching the LazyVim extras
  {
    "mason-org/mason-lspconfig.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = { "lua_ls", "html", "cssls", "jsonls", "gopls" },
      automatic_enable = false,
    },
  },

  -- parsers matching the LazyVim extras (dart, go, json)
  -- nvim-treesitter main is required on Neovim 0.13 (master is archived and
  -- its query directives break on the new list-based capture format)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function(_, opts)
      local TS = require "nvim-treesitter"
      opts = opts or {}
      opts.ensure_installed = {
        "vim",
        "vimdoc",
        "luadoc",
        "printf",
        "lua",
        "bash",
        "json",
        "yaml",
        "toml",
        "html",
        "css",
        "markdown",
        "markdown_inline",
        "go",
        "gomod",
        "gosum",
        "dart",
      }

      TS.setup(opts)

      -- install anything that is missing (main branch has no ensure_installed)
      local installed = {}
      for _, lang in ipairs(TS.get_installed "parsers") do
        installed[lang] = true
      end
      local missing = vim.tbl_filter(function(lang)
        return not installed[lang]
      end, opts.ensure_installed)
      if #missing > 0 then
        TS.install(missing, { summary = true })
      end
    end,
  },

  -- file explorer on the right, like the LazyVim snacks explorer
  {
    "nvim-tree/nvim-tree.lua",
    opts = function(_, opts)
      opts = opts or {}
      opts.view = opts.view or {}
      opts.view.side = "right"
      return opts
    end,
  },

  -- lazygit (<leader>gg)
  {
    "kdheepak/lazygit.nvim",
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
      "LazyGitFilterCurrentFile",
    },
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- flutter/dart tooling (same as the LazyVim config)
  {
    "nvim-flutter/flutter-tools.nvim",
    ft = { "dart" },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "stevearc/dressing.nvim", -- optional for vim.ui.select
    },
    config = true,
  },

  -- fuzzy picker and ui extras matching LazyVim's snacks.nvim setup
  {
    "folke/snacks.nvim",
    lazy = false,
    opts = {
      picker = {
        enabled = true,
        sources = {
          explorer = {
            layout = { layout = { position = "right" } },
          },
        },
      },
      notifier = { enabled = true },
      profiler = { enabled = true },
      scroll = { enabled = true },
      words = { enabled = true },
      zen = {
        -- same zen settings as the LazyVim config (~/.config/nvim/lua/plugins/customs.lua)
        toggles = {
          dim = false,
          git_signs = false,
          mini_diff_signs = false,
        },
        show = {
          statusline = true,
          tabline = true,
        },
        win = {
          backdrop = {
            transparent = false,
            blend = 99,
          },
        },
      },
    },
  },

  -- pickers are provided by snacks.nvim; NvChad's theme picker is its own UI
  {
    "nvim-telescope/telescope.nvim",
    enabled = false,
  },

  -- LazyVim core plugins, so the keybindings behave the same
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
  },

  {
    "folke/trouble.nvim",
    event = "VeryLazy",
    opts = {},
  },

  {
    "folke/todo-comments.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
  },

  {
    "folke/persistence.nvim",
    event = "VeryLazy",
    opts = {},
  },

  {
    "MagicDuck/grug-far.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
  },

  -- LazyVim core plugins that are still missing
  {
    "nvim-mini/mini.ai",
    event = "VeryLazy",
    opts = function()
      local ai = require "mini.ai"
      return {
        n_lines = 500,
        custom_textobjects = {
          o = ai.gen_spec.treesitter { -- code block
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          },
          f = ai.gen_spec.treesitter { a = "@function.outer", i = "@function.inner" },
          c = ai.gen_spec.treesitter { a = "@class.outer", i = "@class.inner" },
          t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" },
          d = { "%f[%d]%d+" },
          e = {
            { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
            "^().*()$",
          },
          u = ai.gen_spec.function_call(),
          U = ai.gen_spec.function_call { name_pattern = "[%w_]" },
        },
      }
    end,
    config = function(_, opts)
      require("mini.ai").setup(opts)
    end,
  },

  -- tree-sitter based move text objects (main branch API)
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup {
        move = { set_jumps = true },
      }
    end,
  },

  -- auto close/rename HTML & JSX tags
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  -- linting (<leader>xx shows results through diagnostics)
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost", "InsertLeave" },
    config = function()
      local lint = require "lint"
      lint.linters_by_ft = { fish = { "fish" } }
      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },

  -- better commentstring for treesitter languages
  {
    "folke/ts-comments.nvim",
    event = "VeryLazy",
    opts = {},
  },

  -- JSON schemas
  {
    "b0o/SchemaStore.nvim",
    lazy = true,
    version = false,
  },
}
