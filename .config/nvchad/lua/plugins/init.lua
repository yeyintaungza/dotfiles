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
      ensure_installed = { "lua_ls", "html", "cssls", "jsonls", "dartls", "gopls" },
      automatic_enable = false,
    },
  },

  -- parsers matching the LazyVim extras (dart, go, json)
  -- NvChad v2.5 expects the master branch of nvim-treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    config = function(_, opts)
      opts = opts or {}
      opts.ensure_installed = {
        "vim",
        "vimdoc",
        "luadoc",
        "printf",
        "lua",
        "bash",
        "json",
        "jsonc",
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
      opts.incremental_selection = {
        enable = true,
        keymaps = {
          init_selection = "<C-space>",
          node_incremental = "<C-space>",
          scope_incremental = false,
          node_decremental = "<bs>",
        },
      }
      require("nvim-treesitter.configs").setup(opts)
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

  -- icons picker (<leader>si) + undotree (<leader>su)
  {
    "nvim-telescope/telescope-symbols.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
  },
  {
    "mbbill/undotree",
    cmd = { "UndotreeToggle", "UndotreeShow", "UndotreeHide", "UndotreeFocus" },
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

  -- tree-sitter based move/select text objects
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "master",
    event = "VeryLazy",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter.configs").setup {
        textobjects = {
          move = {
            enable = true,
            set_jumps = true,
            goto_next_start = {
              ["]f"] = "@function.outer",
              ["]c"] = "@class.outer",
              ["]a"] = "@parameter.inner",
            },
            goto_next_end = {
              ["]F"] = "@function.outer",
              ["]C"] = "@class.outer",
              ["]A"] = "@parameter.inner",
            },
            goto_previous_start = {
              ["[f"] = "@function.outer",
              ["[c"] = "@class.outer",
              ["[a"] = "@parameter.inner",
            },
            goto_previous_end = {
              ["[F"] = "@function.outer",
              ["[C"] = "@class.outer",
              ["[A"] = "@parameter.inner",
            },
          },
        },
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
