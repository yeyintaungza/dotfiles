# NvChad ↔ LazyVim keymap compatibility

This config (`nv` → `NVIM_APPNAME=nvchad nvim`) mirrors the LazyVim config in
`~/.config/nvim` (started with `nvim`). LazyVim core keymaps + the custom maps
from `~/.config/nvim/lua/config/settings.lua` are ported.

Coverage: 251/272 LazyVim mappings (92.3%). Everything below is missing only
because NvChad does not use the same plugin stack.

## Performance

- `vim.loader.enable()` — compiled-Lua cache, startup ≈31 ms (LazyVim ≈70 ms)
- Optional plugins lazy-load on `VeryLazy`: flash, trouble, todo-comments,
  persistence, grug-far, mason-tool-installer, mason-lspconfig, mini.ai,
  ts-comments
- `flutter-tools` loads on the `dart` filetype, `conform` on `BufWritePre`
- `nvim-lspconfig` stays eager on purpose: `vim.lsp.enable()` has to run before
  the first `FileType` or the initial buffer never gets an LSP client
- `nvim-treesitter` and `nvim-treesitter-textobjects` track the **main** branch
  (needed on Neovim 0.13 — the archived `master` branch breaks on the new
  list-based query captures); parsers are built with the mason `tree-sitter-cli`

## Same behaviour (ported)

- `<leader>gd` / `<leader>gD` / `q` — gitsigns diff toggles + close diff
- `<leader>fy` — copy relative path
- `jj` — escape insert
- `<C-d>`, `<C-u>`, `<C-f>`, `<C-b>` — scrolling with `zz`
- all `<leader>s…` search pickers (Telescope equivalents)
- all `<leader>f…` find pickers, `<leader>b…` buffer keys, `<leader>q…` sessions
- Flash (`s`, `S`, `R`), Trouble (`<leader>x…`), todo-comments (`]t`, `<leader>sT`)
- LSP: `gd`, `gD`, `K` (hover), `gK`, `<leader>ca/cr/cd/cf/cs/cS/cl`
- hover/signature floats use rounded borders, like the LazyVim noice
  `lsp_doc_border` setting
- gitsigns: `<leader>gh*`, `]h`, `[h`, `]H`, `[H`, `ih`, `<leader>uG`
- toggles `<leader>u…`, windows `<leader>-/|/wd`, tabs `<leader><tab>…`
- treesitter incremental selection `<C-space>`
- mini.ai text objects (`ii`, `aa`, `if`, `af`, `ic`, `ac`, `iu`, `au`, …)
- treesitter text-object moves (`]f`, `[f`, `]c`, `[c`, `]a`, `[a`, …)
- autoformat on save + `<leader>uf` / `<leader>uF` toggles (conform + stylua/gofumpt/goimports/prettier)
- LSP code actions/lens (`<leader>ca`, `<leader>cc`, `<leader>cC`, `<leader>cA`, `<leader>cR`)
- gitsigns extras (`<leader>ghB/d/D/S/R/u`, `]H`, `[H`, `ih`, `<leader>uG`)
- file explorer toggled with `<leader>e`, `<leader>fe`, `<leader>fE` (right side, like the LazyVim snacks explorer)
- floating terminal (`<leader>ft`, `<leader>fT`, `<C-/>`) is a 90% x 90% borderless float, same size as the LazyVim snacks terminal

## Not mapped (needs plugins NvChad does not use)

| Keys | LazyVim feature |
| --- | --- |
| `<leader>sn*` | noice.nvim message/cmdline UI |
| `<S-CR>` | noice cmdline redirect |
| `<leader>gi/gp/gI/gP` | snacks GitHub issues/PRs picker |
| `<leader>fp` | snacks projects picker |
| `<leader>bp` | buffer pinning (snacks bufferline) |
| `<leader>dps` | snacks profiler |
| `<leader>un` | snacks notification dismiss |
| `<C-W><Space>` | which-key window hydra |
| `<M-n>`, `<M-p>`, `[[`, `]]` | LazyVim LSP reference navigation helpers |
| `<C-space>` (operator mode only) | treesitter selection in `o` mode |
