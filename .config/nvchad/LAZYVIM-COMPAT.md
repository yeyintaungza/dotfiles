# NvChad ↔ LazyVim compatibility

This config (`nv` → `NVIM_APPNAME=nvchad nvim`) mirrors the LazyVim config in
`~/.config/nvim` (`nvim`). LazyVim core keymaps, the Snacks picker/UI layers
and the custom maps from `~/.config/nvim/lua/config/settings.lua` are ported.

Pickers use **Snacks.picker** (the same picker as LazyVim). Telescope is
disabled via an override spec (`enabled = false`); the dead
`telescope-symbols.nvim` and `undotree` specs, their plugin directories and
lock entries were removed. NvChad's theme switcher (`<leader>th`) is its own UI
(`nvchad.themes`), not Telescope, and is kept.

## Performance

- `vim.loader.enable()` — compiled-Lua cache, warm startup ≈28 ms (LazyVim ≈63 ms)
- Optional plugins lazy-load on `VeryLazy`: flash, trouble, todo-comments,
  persistence, grug-far, mason-tool-installer, mason-lspconfig, mini.ai,
  ts-comments
- `flutter-tools` loads on the `dart` filetype, `conform` on `BufWritePre`
- `nvim-lspconfig` stays eager on purpose: `vim.lsp.enable()` has to run before
  the first `FileType` or the initial buffer never gets an LSP client
- `snacks.nvim` is configured at startup for picker, notifier, profiler,
  scroll, words and zen
- `nvim-treesitter` and `nvim-treesitter-textobjects` track the **main** branch
  (needed on Neovim 0.13 — the archived `master` branch breaks on the new
  list-based query captures); parsers are built with the mason `tree-sitter-cli`

## Same behaviour (ported)

- all pickers via Snacks: `<leader><space>`, `<leader>ff/fF/fg/fw/fr/fR/fb/fB/fc/fh/fk/fo/fz/fa/fp`
  (including projects), `<leader>sf` search group, `<leader>,`, `<leader>:`,
  `<leader>?`, `<leader>n` notification history, `<leader>uC` colorschemes,
  git/grep/LSP/diagnostics/todo/registers/marks/undo/help/icons sources; the
  nvdash dashboard buttons (`ff/fo/fw/fp/th/ch`) use the same Snacks pickers
  and NvChad theme/cheatsheet commands
- git pickers: `gi/gI/gp/gP` GitHub issues/PRs, `gb/gf/gL/gl/gS/gs/gt`,
  `<leader>gB` browse open, `<leader>gY` copy URL
- buffers: `bb`/`b`` switch, `bj` picker, `bd`/`bD` delete buffer,
  `<leader>bp` toggle pin, `<leader>bP` delete non-pinned (keeps current and
  pinned), `<leader>bo` delete other, `<leader>br`/`<leader>bl` delete buffers
  right/left in tabline order, `<leader>bi` delete invisible buffers,
  `[b`/`]b`/`<S-h>`/`<S-l>` cycle, `[B`/`]B` move buffer in tabline
- reference navigation: `]]`/`[[` next/prev reference and `<M-n>`/`<M-p>`
  cycle through references (`Snacks.words`, LSP `documentHighlight`; `[[`/`]]`
  fall back to built-in section motions outside LSP buffers)
- UI toggles: `<leader>us/uw/uf/uF/uL/ul/ud/uc/uA/ub/uh/ui/uI/uG`, plus Snacks
  toggles `uT` treesitter, `uD` dim, `ua` animations, `uS` smooth scroll,
  `ug` indent guides (toggles NvChad's indent-blankline), and `uZ`/`wm` zoom
- Zen mode `<leader>uz` matches LazyVim's zen settings: `dim`, `git_signs` and
  `mini_diff_signs` toggles off, statusline/tabline kept visible, opaque
  backdrop with `blend = 99`; zoom `<leader>uZ` / `<leader>wm` matches too
- profiler: `<leader>dps` scratch buffer, `<leader>dpp` toggle profiler,
  `<leader>dph` toggle profiler highlights
- notifications: `<leader>un` dismiss all notifications, `<leader>n` history
- `<C-w><Space>` window hydra mode through which-key
- Flash (`s`, `S`, `R`, `r`, `<c-s>`) and treesitter incremental selection
  `<C-Space>` in normal/operator/visual modes, like LazyVim
- Trouble (`<leader>x…`), todo-comments (`]t`, `[t`, `<leader>st/sT/xt/xT`)
- LSP: `gd`, `gD`, `gI`, `gy`, `gr`, `K`, `gK`, `ca`, `cc`, `cC`, `cA`, `cR`,
  `cr`, `cs`, `cS`, `cl` (LSP info picker), `cm` (Mason), `co` organize imports,
  `cd`, `]d`/`[d`, `]e`/`[e`, `]w`/`[w`
- hover/signature floats use rounded borders, like the LazyVim noice
  `lsp_doc_border` setting
- gitsigns: `<leader>gh*`, `]h`, `[h`, `]H`, `[H`, `ih`, `<leader>uG`,
  custom `<leader>gd`/`<leader>gD` diff toggles and `q` close diff
- toggles `<leader>u…`, windows `<leader>-/|/wd`, tabs `<leader><tab>…`
- mini.ai text objects (`ii`, `aa`, `if`, `af`, `ic`, `ac`, `iu`, `au`, …)
- treesitter text-object moves (`]f`, `[f`, `]c`, `[c`, `]a`, `[a`, …)
- autoformat on save + `<leader>uf` / `<leader>uF` toggles (conform + stylua/gofumpt/goimports/prettier)
- file explorer toggled with `<leader>e`, `<leader>fe`, `<leader>fE` (nvim-tree
  on the right, same placement as LazyVim's Snacks explorer)
- floating terminal (`<leader>ft`, `<leader>fT`, `<C-/>`) is a 90% x 90% borderless float, same size as the LazyVim snacks terminal
- `<leader>fy` copy relative path, `jj` escape insert, `<C-d/u/f/b>` scroll with
  `zz`, `q` closes diff/quits

## Remaining differences (no matching plugin in NvChad)

| Keys | LazyVim feature |
| --- | --- |
| `<leader>sn*` | noice.nvim messages/cmdline UI (NvChad has its own cmdline/messages UI) |
| `<S-CR>` | noice cmdline redirect |
| `<leader>L` | LazyVim changelog/news UI (LazyVim-specific) |

Other non-keymap differences: NvChad uses nvim-tree for `<leader>e` instead of
the Snacks picker explorer, its own NvChad dashboard instead of the Snacks
dashboard, and its own statusline/tabufline instead of lualine/bufferline.
