require "nvchad.mappings"

-- NvChad maps <leader>b to :enew. LazyVim does not, and having it makes every
-- <leader>b* mapping ambiguous: if you pause after <leader>b it fires :enew
-- instead of opening which-key / the picker.
pcall(vim.keymap.del, "n", "<leader>b")

-- LazyVim-compatible mappings.
-- Ported from LazyVim core (lua/lazyvim/config/keymaps.lua) and from the
-- user's LazyVim config (~/.config/nvim/lua/config/settings.lua), so muscle
-- memory carries over between `nvim` (LazyVim) and `nv` (NvChad).

local map = vim.keymap.set

local function root()
  return vim.fs.root(0, { ".git", "go.mod", "pubspec.yaml", "package.json", "pyproject.toml" })
    or vim.fn.getcwd()
end

local function pick(name, opts)
  return function()
    local o = type(opts) == "function" and opts() or opts
    require("snacks").picker[name](o and vim.deepcopy(o) or nil)
  end
end

local function toggle(id)
  return function()
    require("snacks").toggle[id]():toggle()
  end
end

local function pick_todo(opts)
  return function()
    local snacks = require "snacks"
    snacks.picker.config.setup()
    require "todo-comments"
    -- todo-comments defers setup during startup; wait for it before opening
    if not require("todo-comments.config").loaded then
      vim.wait(100, function()
        return require("todo-comments.config").loaded
      end)
    end
    if not snacks.picker.sources.todo_comments then
      snacks.picker.sources.todo_comments = require("todo-comments.snacks").source
    end
    snacks.picker.todo_comments(opts and vim.deepcopy(opts) or nil)
  end
end

------------------------------- general -------------------------------

-- better up/down
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- move to window using <ctrl> hjkl
map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window", remap = true })
map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window", remap = true })
map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window", remap = true })
map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window", remap = true })

-- resize window using <ctrl> arrow keys
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

-- move lines
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })

-- clear search and stop snippet on escape
map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd "noh"
  return "<esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })

-- clear search, diff update and redraw
map("n", "<leader>ur", "<cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>", { desc = "Redraw / Clear hlsearch / Diff Update" })

-- saner n / N
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
map("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
map("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

-- add undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

-- save file (insert/visual use it for signature help, like LazyVim)
map({ "n", "x", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
map({ "i", "v" }, "<C-s>", vim.lsp.buf.signature_help, { desc = "Signature Help" })

-- keywordprg
map("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })

-- better indenting
map("x", "<", "<gv")
map("x", ">", ">gv")

-- commenting
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })

-- lazy
map("n", "<leader>l", "<cmd>Lazy<cr>", { desc = "Lazy" })

-- new file
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })

-- location list / quickfix list
map("n", "<leader>xl", function()
  local success, err = pcall(vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen)
  if not success and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Location List" })

map("n", "<leader>xq", function()
  local success, err = pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
  if not success and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Quickfix List" })

map("n", "[q", vim.cmd.cprev, { desc = "Previous Quickfix" })
map("n", "]q", vim.cmd.cnext, { desc = "Next Quickfix" })

------------------------------- user settings -------------------------------

-- close either diff with q (from the LazyVim config)
map("n", "q", function()
  if vim.wo.diff then
    vim.cmd "diffoff!"

    -- Gitsigns diff uses a separate tab
    if #vim.api.nvim_list_tabpages() > 1 then
      vim.cmd "tabclose"
    else
      vim.cmd "only"
    end
  else
    vim.cmd "q"
  end
end, { desc = "quit / close diff" })

-- gitsigns diff: toggle directory diff
map("n", "<leader>gd", function()
  if vim.wo.diff then
    vim.cmd "diffoff!"
    vim.cmd "tabclose"
  else
    vim.cmd "Gitsigns diff"
  end
end, { desc = "Git diff the dir " })

-- gitsigns diffthis: toggle current file diff
map("n", "<leader>gD", function()
  if vim.wo.diff then
    vim.cmd "diffoff!"
    vim.cmd "only"
  else
    vim.cmd "Gitsigns diffthis"
  end
end, { desc = "Git diff the current file " })

-- copy relative file path
map("n", "<leader>fy", function()
  local rel_path = vim.fn.expand "%:."
  vim.fn.setreg("+", rel_path)
  vim.notify("Copied relative path: " .. rel_path)
end, { desc = "Copy relative file path" })

-- better scrolling
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "<C-f>", "<C-f>zz")
map("n", "<C-b>", "<C-b>zz")

-- scrolling in insert/visual (LazyVim does this through noice when no popup is open)
map("i", "<C-f>", "<C-f>", { desc = "Scroll Forward" })
map("i", "<C-b>", "<C-b>", { desc = "Scroll Backward" })
map({ "v", "x" }, "<C-f>", "<C-f>", { desc = "Scroll Forward" })
map({ "v", "x" }, "<C-b>", "<C-b>", { desc = "Scroll Backward" })

------------------------------- find -------------------------------

map("n", "<leader><space>", pick("files", function() return { cwd = root() } end), { desc = "Find Files (Root Dir)" })
map("n", "<leader>ff", pick("files", function() return { cwd = root() } end), { desc = "Find Files (Root Dir)" })
map("n", "<leader>fF", pick("files", function() return { cwd = vim.fn.getcwd() } end), { desc = "Find Files (cwd)" })
map("n", "<leader>fg", pick("git_files", function() return { cwd = root() } end), { desc = "Find Files (git-files)" })
map("n", "<leader>fw", pick("grep", function() return { cwd = root() } end), { desc = "Live grep" })
map("n", "<leader>/", pick("grep", function() return { cwd = root() } end), { desc = "Grep (Root Dir)" })
map("n", "<leader>,", pick("buffers"), { desc = "Buffers" })
map("n", "<leader>:", pick("command_history"), { desc = "Command History" })
map("n", "<leader>?", pick("keymaps", { global = false }), { desc = "Buffer Keymaps (which-key)" })
map("n", "<leader>E", "<cmd>NvimTreeToggle<CR>", { desc = "Explorer (cwd)" })
map("n", "<leader>fb", pick("buffers"), { desc = "Buffers" })
map("n", "<leader>fB", pick("buffers", { hidden = true, nofile = true }), { desc = "Buffers (all)" })
map("n", "<leader>fr", pick("recent"), { desc = "Recent" })
map("n", "<leader>fR", pick("recent", { filter = { cwd = true } }), { desc = "Recent (cwd)" })
map("n", "<leader>fh", pick("help"), { desc = "Help Pages" })
map("n", "<leader>fk", pick("keymaps"), { desc = "Keymaps" })
map("n", "<leader>fc", pick("files", function() return { cwd = vim.fn.stdpath "config" } end), { desc = "Find Config File" })
map("n", "<leader>fo", pick("recent"), { desc = "Find Oldfiles" })
map("n", "<leader>fz", pick("lines"), { desc = "Find in Current Buffer" })
map("n", "<leader>fa", pick("files", { hidden = true, ignored = true, follow = true }), { desc = "Find All Files" })
map("n", "<leader>fp", pick("projects"), { desc = "Projects" })
map("n", "<leader>fe", "<cmd>NvimTreeToggle<CR>", { desc = "Explorer (root dir)" })
map("n", "<leader>fE", "<cmd>NvimTreeToggle<CR>", { desc = "Explorer (cwd)" })
map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Explorer (root dir)" })
map("n", "<leader>fT", function()
  require("nvchad.term").toggle { pos = "float", id = "floatTerm" }
end, { desc = "Terminal (cwd)" })

------------------------------- buffers -------------------------------

map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>bj", pick("buffers"), { desc = "Pick Buffer" })
map("n", "<leader>bd", function()
  require("snacks").bufdelete()
end, { desc = "Delete Buffer" })
map("n", "<leader>bD", "<cmd>bdelete<CR>", { desc = "Delete Buffer and Window" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })

map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "[B", function()
  require("nvchad.tabufline").move_buf(-1)
end, { desc = "Move buffer prev" })
map("n", "]B", function()
  require("nvchad.tabufline").move_buf(1)
end, { desc = "Move buffer next" })

local function delete_buffers(should_delete)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and should_delete(buf) then
      pcall(vim.api.nvim_buf_delete, buf, { force = false })
    end
  end
end

local function tab_buffers()
  local bufs = {}
  for _, buf in ipairs(vim.t.bufs or {}) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
      bufs[#bufs + 1] = buf
    end
  end
  if #bufs == 0 then
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[buf].buflisted then
        bufs[#bufs + 1] = buf
      end
    end
  end
  return bufs
end

local function buffers_in_direction(direction)
  local current = vim.api.nvim_get_current_buf()
  local bufs = tab_buffers()
  local index
  for i, buf in ipairs(bufs) do
    if buf == current then
      index = i
      break
    end
  end
  local targets = {}
  if index then
    for i, buf in ipairs(bufs) do
      if (direction == "left" and i < index) or (direction == "right" and i > index) then
        targets[buf] = true
      end
    end
  end
  return targets
end

map("n", "<leader>bp", function()
  local buf = vim.api.nvim_get_current_buf()
  local pinned = not vim.b[buf].nvchad_pinned
  vim.b[buf].nvchad_pinned = pinned or nil
  vim.notify(pinned and "Pinned buffer" or "Unpinned buffer")
end, { desc = "Toggle Pin" })

map("n", "<leader>bo", function()
  local current = vim.api.nvim_get_current_buf()
  delete_buffers(function(buf)
    return buf ~= current
  end)
end, { desc = "Delete Other Buffers" })

map("n", "<leader>bP", function()
  local current = vim.api.nvim_get_current_buf()
  delete_buffers(function(buf)
    return buf ~= current and not vim.b[buf].nvchad_pinned
  end)
end, { desc = "Delete Non-Pinned Buffers" })

map("n", "<leader>br", function()
  local targets = buffers_in_direction "right"
  delete_buffers(function(buf)
    return targets[buf]
  end)
end, { desc = "Delete Buffers to the Right" })

map("n", "<leader>bl", function()
  local targets = buffers_in_direction "left"
  delete_buffers(function(buf)
    return targets[buf]
  end)
end, { desc = "Delete Buffers to the Left" })

map("n", "<leader>bi", function()
  local visible = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    visible[vim.api.nvim_win_get_buf(win)] = true
  end
  delete_buffers(function(buf)
    return not visible[buf]
  end)
end, { desc = "Delete Invisible Buffers" })

-- scratch buffer
local scratch_buf
map("n", "<leader>.", function()
  if scratch_buf and vim.api.nvim_buf_is_valid(scratch_buf) then
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_get_buf(win) == scratch_buf then
        vim.cmd "hide"
        return
      end
    end
    vim.cmd("sbuffer " .. scratch_buf)
  else
    vim.cmd "enew"
    scratch_buf = vim.api.nvim_get_current_buf()
    vim.bo[scratch_buf].buftype = "nofile"
    vim.bo[scratch_buf].bufhidden = "hide"
    vim.bo[scratch_buf].swapfile = false
    vim.bo[scratch_buf].filetype = "markdown"
  end
end, { desc = "Toggle Scratch Buffer" })

map("n", "<leader>S", function()
  if scratch_buf and vim.api.nvim_buf_is_valid(scratch_buf) then
    vim.cmd("sbuffer " .. scratch_buf)
  else
    vim.cmd "enew"
    scratch_buf = vim.api.nvim_get_current_buf()
    vim.bo[scratch_buf].buftype = "nofile"
    vim.bo[scratch_buf].bufhidden = "hide"
    vim.bo[scratch_buf].swapfile = false
  end
end, { desc = "Select Scratch Buffer" })

------------------------------- LSP / diagnostics -------------------------------

map({ "n", "v", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })
map("n", "K", function()
  if #vim.lsp.get_clients { bufnr = 0 } > 0 then
    return vim.lsp.buf.hover()
  end
  vim.cmd "normal! K"
end, { desc = "Hover" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map({ "n", "x" }, "<leader>cf", function()
  require("conform").format { async = true, lsp_fallback = true }
end, { desc = "Format" })
map({ "n", "x" }, "<leader>cF", function()
  require("conform").format { async = true, lsp_fallback = true }
end, { desc = "Format Injected Langs" })

map("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols (Trouble)" })
map("n", "<leader>cS", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", { desc = "LSP references/definitions/... (Trouble)" })
map("n", "<leader>cl", pick("lsp_config"), { desc = "Lsp Info" })
map("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })
map("n", "<leader>co", function()
  vim.lsp.buf.code_action {
    context = { only = { "source.organizeImports" }, triggerKind = vim.lsp.protocol.CodeActionTriggerKind.Invoke },
    apply = true,
  }
end, { desc = "Organize Imports" })

map("n", "gr", pick("lsp_references"), { desc = "References" })
map("n", "gI", pick("lsp_implementations"), { desc = "Goto Implementation" })
map("n", "gy", pick("lsp_type_definitions"), { desc = "Goto Type Definition" })
map("n", "gai", pick("lsp_incoming_calls"), { desc = "Calls Incoming" })
map("n", "gao", pick("lsp_outgoing_calls"), { desc = "Calls Outgoing" })

local function words_jump(direction, cycle)
  return function()
    local snacks = require "snacks"
    if snacks.words.is_enabled() then
      snacks.words.jump(direction * vim.v.count1, cycle)
    elseif not cycle then
      vim.cmd("normal! " .. vim.v.count1 .. (direction > 0 and "]]" or "[["))
    end
  end
end
map("n", "]]", words_jump(1), { desc = "Next Reference" })
map("n", "[[", words_jump(-1), { desc = "Prev Reference" })
map("n", "<a-n>", words_jump(1, true), { desc = "Next Reference" })
map("n", "<a-p>", words_jump(-1, true), { desc = "Prev Reference" })
map("n", "gK", vim.lsp.buf.signature_help, { desc = "Signature Help" })
map("n", "<leader>ss", pick("lsp_symbols"), { desc = "LSP Symbols" })
map("n", "<leader>sS", pick("lsp_workspace_symbols"), { desc = "LSP Workspace Symbols" })

-- code lens + source action
map({ "n", "v", "x" }, "<leader>cc", function()
  if vim.lsp.codelens then
    vim.lsp.codelens.run()
  end
end, { desc = "Run Codelens" })
map("n", "<leader>cC", function()
  if vim.lsp.codelens then
    vim.lsp.codelens.refresh()
  end
end, { desc = "Refresh & Display Codelens" })
map({ "n", "v", "x" }, "<leader>cA", function()
  vim.lsp.buf.code_action {
    context = { only = { "source" }, triggerKind = vim.lsp.protocol.CodeActionTriggerKind.Invoke },
  }
end, { desc = "Source Action" })
map("n", "<leader>cR", function()
  local old = vim.api.nvim_buf_get_name(0)
  local new = vim.fn.input("Rename file: ", old, "file")
  if new ~= "" and new ~= old then
    vim.fn.rename(old, new)
    vim.cmd "bdelete"
    vim.cmd("edit " .. vim.fn.fnameescape(new))
  end
end, { desc = "Rename File" })

local diagnostic_goto = function(next, severity)
  return function()
    vim.diagnostic.jump {
      count = (next and 1 or -1) * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = true,
    }
  end
end
map("n", "]d", diagnostic_goto(true), { desc = "Next Diagnostic" })
map("n", "[d", diagnostic_goto(false), { desc = "Prev Diagnostic" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })

------------------------------- treesitter text objects -------------------------------

local ts_move = function(method, query)
  return function()
    require("nvim-treesitter-textobjects.move")[method](query, "textobjects")
  end
end

map({ "n", "x", "o" }, "]f", ts_move("goto_next_start", "@function.outer"), { desc = "Next Function Start" })
map({ "n", "x", "o" }, "]F", ts_move("goto_next_end", "@function.outer"), { desc = "Next Function End" })
map({ "n", "x", "o" }, "[f", ts_move("goto_previous_start", "@function.outer"), { desc = "Prev Function Start" })
map({ "n", "x", "o" }, "[F", ts_move("goto_previous_end", "@function.outer"), { desc = "Prev Function End" })
map({ "n", "x", "o" }, "]c", ts_move("goto_next_start", "@class.outer"), { desc = "Next Class Start" })
map({ "n", "x", "o" }, "]C", ts_move("goto_next_end", "@class.outer"), { desc = "Next Class End" })
map({ "n", "x", "o" }, "[c", ts_move("goto_previous_start", "@class.outer"), { desc = "Prev Class Start" })
map({ "n", "x", "o" }, "[C", ts_move("goto_previous_end", "@class.outer"), { desc = "Prev Class End" })
map({ "n", "x", "o" }, "]a", ts_move("goto_next_start", "@parameter.inner"), { desc = "Next Parameter Start" })
map({ "n", "x", "o" }, "]A", ts_move("goto_next_end", "@parameter.inner"), { desc = "Next Parameter End" })
map({ "n", "x", "o" }, "[a", ts_move("goto_previous_start", "@parameter.inner"), { desc = "Prev Parameter Start" })
map({ "n", "x", "o" }, "[A", ts_move("goto_previous_end", "@parameter.inner"), { desc = "Prev Parameter End" })

------------------------------- git -------------------------------

map("n", "<leader>gg", "<cmd>LazyGit<CR>", { desc = "Lazygit (Root Dir)" })
map("n", "<leader>gG", "<cmd>LazyGit<CR>", { desc = "Lazygit (cwd)" })
map("n", "<leader>gL", pick("git_log"), { desc = "Git Log (cwd)" })
map("n", "<leader>gl", pick("git_log", function() return { cwd = root() } end), { desc = "Git Log" })
map("n", "<leader>gf", pick("git_log_file"), { desc = "Git Current File History" })
map("n", "<leader>gb", pick("git_log_line"), { desc = "Git Blame Line" })
map("n", "<leader>gs", pick("git_status"), { desc = "Git Status" })
map("n", "<leader>gt", pick("git_status"), { desc = "Git Status" })
map("n", "<leader>gS", pick("git_stash"), { desc = "Git Stash" })
map("n", "<leader>gi", pick("gh_issue"), { desc = "GitHub Issues (open)" })
map("n", "<leader>gI", pick("gh_issue", { state = "all" }), { desc = "GitHub Issues (all)" })
map("n", "<leader>gp", pick("gh_pr"), { desc = "GitHub Pull Requests (open)" })
map("n", "<leader>gP", pick("gh_pr", { state = "all" }), { desc = "GitHub Pull Requests (all)" })
map({ "n", "x" }, "<leader>gB", function()
  require("snacks").gitbrowse()
end, { desc = "Git Browse (open)" })
map({ "n", "x" }, "<leader>gY", function()
  require("snacks").gitbrowse {
    open = function(url)
      vim.fn.setreg("+", url)
    end,
    notify = false,
  }
end, { desc = "Git Browse (copy)" })
map("n", "<leader>ghb", function()
  require("gitsigns").toggle_current_line_blame()
end, { desc = "Toggle Line Blame" })
map({ "n", "v", "x" }, "<leader>ghs", function()
  require("gitsigns").stage_hunk()
end, { desc = "Stage Hunk" })
map({ "n", "v", "x" }, "<leader>ghr", function()
  require("gitsigns").reset_hunk()
end, { desc = "Reset Hunk" })
map("n", "<leader>ghp", function()
  require("gitsigns").preview_hunk()
end, { desc = "Preview Hunk" })
map("n", "]h", function()
  require("gitsigns").next_hunk()
end, { desc = "Next Hunk" })
map("n", "[h", function()
  require("gitsigns").prev_hunk()
end, { desc = "Previous Hunk" })
map("n", "]H", function()
  require("gitsigns").nav_hunk "last"
end, { desc = "Last Hunk" })
map("n", "[H", function()
  require("gitsigns").nav_hunk "first"
end, { desc = "First Hunk" })
map({ "o", "x" }, "ih", function()
  require("gitsigns").select_hunk()
end, { desc = "GitSigns Select Hunk" })
map("n", "<leader>ghB", function()
  require("gitsigns").blame()
end, { desc = "Blame Buffer" })
map("n", "<leader>ghd", function()
  require("gitsigns").diffthis()
end, { desc = "Diff This" })
map("n", "<leader>ghD", function()
  require("gitsigns").diffthis "~"
end, { desc = "Diff This ~" })
map("n", "<leader>ghS", function()
  require("gitsigns").stage_buffer()
end, { desc = "Stage Buffer" })
map("n", "<leader>ghR", function()
  require("gitsigns").reset_buffer()
end, { desc = "Reset Buffer" })
map("n", "<leader>ghu", function()
  require("gitsigns").undo_stage_hunk()
end, { desc = "Undo Stage Hunk" })
map("n", "<leader>uG", function()
  vim.cmd "Gitsigns toggle_signs"
end, { desc = "Toggle Git Signs" })

------------------------------- search (LazyVim <leader>s group) -------------------------------

map("n", "<leader>s\"", pick("registers"), { desc = "Registers" })
map("n", "<leader>s/", pick("search_history"), { desc = "Search History" })
map("n", "<leader>sB", pick("grep_buffers"), { desc = "Grep Open Buffers" })
map("n", "<leader>sb", pick("lines"), { desc = "Buffer Lines" })
map("n", "<leader>sd", pick("diagnostics"), { desc = "Diagnostics" })
map("n", "<leader>sm", pick("marks"), { desc = "Marks" })
map("n", "<leader>ma", pick("marks"), { desc = "Marks" })
map("n", "<leader>st", pick_todo(), { desc = "Todo" })
map("n", "<leader>sC", pick("commands"), { desc = "Commands" })
map("n", "<leader>sD", pick("diagnostics_buffer"), { desc = "Buffer Diagnostics" })
map("n", "<leader>sG", pick("grep", function() return { cwd = vim.fn.getcwd() } end), { desc = "Grep (cwd)" })
map("n", "<leader>sH", pick("highlights"), { desc = "Highlights" })
map("n", "<leader>sM", pick("man"), { desc = "Man Pages" })
map("n", "<leader>sR", pick("resume"), { desc = "Resume" })
map("n", "<leader>sT", pick_todo { keywords = { "TODO", "FIX", "FIXME" } }, { desc = "Todo/Fix/Fixme" })
map(
  { "n", "x" },
  "<leader>sW",
  pick("grep_word", function() return { cwd = vim.fn.getcwd() } end),
  { desc = "Visual selection or word (cwd)" }
)
map("n", "<leader>sa", pick("autocmds"), { desc = "Autocmds" })
map("n", "<leader>sc", pick("command_history"), { desc = "Command History" })
map("n", "<leader>sg", pick("grep", function() return { cwd = root() } end), { desc = "Grep (Root Dir)" })
map("n", "<leader>sh", pick("help"), { desc = "Help Pages" })
map("n", "<leader>si", pick("icons"), { desc = "Icons" })
map("n", "<leader>sj", pick("jumps"), { desc = "Jumps" })
map("n", "<leader>sk", pick("keymaps"), { desc = "Keymaps" })
map("n", "<leader>sl", pick("loclist"), { desc = "Location List" })
map("n", "<leader>sp", pick("lazy"), { desc = "Search for Plugin Spec" })
map("n", "<leader>sq", pick("qflist"), { desc = "Quickfix List" })
map("n", "<leader>sr", function()
  require("grug-far").open { prefills = { search = vim.fn.expand "<cword>" } }
end, { desc = "Search and Replace" })
map("n", "<leader>su", pick("undo"), { desc = "Undotree" })
map(
  { "n", "x" },
  "<leader>sw",
  pick("grep_word", function() return { cwd = root() } end),
  { desc = "Visual selection or word (Root Dir)" }
)
map("n", "<leader>s.", pick("recent"), { desc = "Recent files" })

-- visual mode variants
map("v", "<leader>sr", function()
  require("grug-far").with_visual_selection()
end, { desc = "Search and Replace" })

------------------------------- quickfix/trouble -------------------------------

map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer Diagnostics (Trouble)" })
map("n", "<leader>xL", "<cmd>Trouble loclist toggle<cr>", { desc = "Location List (Trouble)" })
map("n", "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix List (Trouble)" })
map("n", "<leader>xt", "<cmd>TodoTrouble<cr>", { desc = "Todo (Trouble)" })
map("n", "<leader>xT", "<cmd>TodoTrouble<cr>", { desc = "Todo/Fix/Fixme (Trouble)" })

map("n", "]t", function()
  require("todo-comments").jump_next()
end, { desc = "Next Todo Comment" })
map("n", "[t", function()
  require("todo-comments").jump_prev()
end, { desc = "Previous Todo Comment" })

------------------------------- sessions -------------------------------

map("n", "<leader>qs", function()
  require("persistence").load()
end, { desc = "Restore Session" })
map("n", "<leader>qS", function()
  require("persistence").select()
end, { desc = "Select Session" })
map("n", "<leader>ql", function()
  require("persistence").load { last = true }
end, { desc = "Restore Last Session" })
map("n", "<leader>qd", function()
  require("persistence").stop()
end, { desc = "Don't Save Current Session" })

------------------------------- toggles -------------------------------

map("n", "<leader>us", function()
  vim.opt.spell = not vim.opt.spell:get()
end, { desc = "Toggle Spelling" })
map("n", "<leader>uw", function()
  vim.opt.wrap = not vim.opt.wrap:get()
end, { desc = "Toggle Wrap" })
map("n", "<leader>uf", function()
  vim.g.autoformat = not vim.g.autoformat
end, { desc = "Toggle Autoformat (Global)" })
map("n", "<leader>uF", function()
  local current = vim.b.autoformat
  if current == nil then
    current = vim.g.autoformat
  end
  vim.b.autoformat = not current
end, { desc = "Toggle Autoformat (Buffer)" })
map("n", "<leader>uL", function()
  vim.opt.relativenumber = not vim.opt.relativenumber:get()
end, { desc = "Toggle Relative Number" })
map("n", "<leader>ul", function()
  vim.opt.number = not vim.opt.number:get()
end, { desc = "Toggle Line Numbers" })
map("n", "<leader>ud", function()
  if vim.diagnostic.is_enabled() then
    vim.diagnostic.enable(false)
  else
    vim.diagnostic.enable(true)
  end
end, { desc = "Toggle Diagnostics" })
map("n", "<leader>uc", function()
  vim.opt.conceallevel = vim.o.conceallevel > 0 and 0 or 2
end, { desc = "Toggle Conceal Level" })
map("n", "<leader>uA", function()
  vim.opt.showtabline = vim.o.showtabline > 0 and 0 or 2
end, { desc = "Toggle Tabline" })
map("n", "<leader>ub", function()
  vim.opt.background = vim.o.background == "dark" and "light" or "dark"
end, { desc = "Toggle Dark Background" })
map("n", "<leader>uh", function()
  local enabled = vim.lsp.inlay_hint.is_enabled and vim.lsp.inlay_hint.is_enabled() or false
  vim.lsp.inlay_hint.enable(not enabled)
end, { desc = "Toggle Inlay Hints" })
map("n", "<leader>ui", vim.show_pos, { desc = "Inspect Pos" })
map("n", "<leader>uI", function()
  vim.treesitter.inspect_tree()
  vim.api.nvim_input "I"
end, { desc = "Inspect Tree" })
map("n", "<leader>uC", pick("colorschemes"), { desc = "Colorschemes" })
map("n", "<leader>uT", toggle "treesitter", { desc = "Toggle Treesitter Highlight" })
map("n", "<leader>uD", toggle "dim", { desc = "Toggle Dimming" })
map("n", "<leader>ua", toggle "animate", { desc = "Toggle Animations" })
map("n", "<leader>uS", toggle "scroll", { desc = "Toggle Smooth Scroll" })
map("n", "<leader>ug", function()
  local ok, ibl = pcall(require, "ibl")
  if not ok then
    require("snacks").toggle.indent():toggle()
    return
  end
  local enabled = not require("ibl.config").get_config(0).enabled
  ibl.update { enabled = enabled }
  vim.notify("Indent guides " .. (enabled and "enabled" or "disabled"))
end, { desc = "Toggle Indent Guides" })
map("n", "<leader>uZ", toggle "zoom", { desc = "Toggle Zoom Mode" })
map("n", "<leader>uz", toggle "zen", { desc = "Toggle Zen Mode" })
map("n", "<leader>wm", toggle "zoom", { desc = "Toggle Zoom Mode" })

-- profiler
map("n", "<leader>dps", function()
  require("snacks").profiler.scratch()
end, { desc = "Profiler Scratch Buffer" })
map("n", "<leader>dpp", toggle "profiler", { desc = "Toggle Profiler" })
map("n", "<leader>dph", toggle "profiler_highlights", { desc = "Toggle Profiler Highlights" })

-- notifications
map("n", "<leader>n", function()
  local snacks = require "snacks"
  if snacks.config.picker and snacks.config.picker.enabled then
    snacks.picker.notifications()
  else
    snacks.notifier.show_history()
  end
end, { desc = "Notification History" })
map("n", "<leader>un", function()
  require("snacks").notifier.hide()
end, { desc = "Dismiss All Notifications" })

------------------------------- terminal -------------------------------

map({ "n", "t" }, "<leader>ft", function()
  require("nvchad.term").toggle { pos = "float", id = "floatTerm" }
end, { desc = "Terminal (Root Dir)" })

map({ "n", "t" }, "<C-/>", function()
  require("nvchad.term").toggle { pos = "float", id = "floatTerm" }
end, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "<C-_>", function()
  require("nvchad.term").toggle { pos = "float", id = "floatTerm" }
end, { desc = "which_key_ignore" })

------------------------------- windows / tabs -------------------------------

map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window", remap = true })
map("n", "<C-w><Space>", function()
  local wk = require "which-key"
  local function show()
    wk.show { keys = "<c-w>", loop = true }
  end
  -- which-key loads lazily, so on first use its config is not ready until the
  -- next event-loop tick (same tick as the lazy plugin load)
  if require("which-key.config").loaded then
    show()
  else
    vim.schedule(show)
  end
end, { desc = "Window Hydra Mode (which-key)" })

map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Last Tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close Other Tabs" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "First Tab" })
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New Tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close Tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })

------------------------------- flash.nvim -------------------------------

map({ "n", "x", "o" }, "s", function()
  require("flash").jump()
end, { desc = "Flash" })
map({ "n", "x", "o" }, "S", function()
  require("flash").treesitter()
end, { desc = "Flash Treesitter" })
map("o", "r", function()
  require("flash").remote()
end, { desc = "Remote Flash" })
map({ "o", "x" }, "R", function()
  require("flash").treesitter_search()
end, { desc = "Treesitter Search" })
map("c", "<c-s>", function()
  require("flash").toggle()
end, { desc = "Toggle Flash Search" })

-- treesitter incremental selection, simulated with flash (like LazyVim)
map({ "n", "o", "x" }, "<C-Space>", function()
  require("flash").treesitter {
    actions = {
      ["<C-Space>"] = "next",
      ["<BS>"] = "prev",
    },
  }
end, { desc = "Treesitter Incremental Selection" })
