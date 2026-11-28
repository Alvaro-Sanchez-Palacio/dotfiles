-- Spanish keyboard: the key to the right of l is ñ, so the home row is
-- j k l ñ instead of h j k l. Directions are left, down, up, right.
-- These are non-recursive so they do not call themselves.

local map = vim.keymap.set

local function motion(lhs, rhs, description)
  map({ "n", "v", "o" }, lhs, rhs, { desc = description })
end

motion("j", "<Left>", "Left")
motion("k", "<Down>", "Down")
motion("l", "<Up>", "Up")
motion("ñ", "<Right>", "Right")

-- Focus another window. Arrow targets are used on purpose: <C-w>j is
-- "down" in Vim and would ignore the Spanish j mapping above.
local focus = {
  { key = "j", direction = "<Left>", label = "left" },
  { key = "k", direction = "<Down>", label = "down" },
  { key = "l", direction = "<Up>", label = "up" },
  { key = "ñ", direction = "<Right>", label = "right" },
}
for _, item in ipairs(focus) do
  local target = "<C-w>" .. item.direction
  local description = "Focus window " .. item.label
  map("n", "<leader>" .. item.key, target, { desc = description })
  map("n", "<C-w>" .. item.key, target, { desc = description })
end

for _, item in ipairs(focus) do
  map("n", "<leader>" .. item.direction, "<C-w>" .. item.direction, { desc = "Focus window " .. item.label })
end

-- Move the current window to the far edge. H/J/K/L here are Vim's
-- window-arrangement commands, not the Spanish motions.
local arrange = {
  { key = "J", command = "H", label = "far left" },
  { key = "K", command = "J", label = "far bottom" },
  { key = "L", command = "K", label = "far top" },
  { key = "Ñ", command = "L", label = "far right" },
}
for _, item in ipairs(arrange) do
  map("n", "<leader>" .. item.key, "<C-w>" .. item.command, { desc = "Move window " .. item.label })
end

-- Paragraphs. ł and ĸ are the same motions as Alt+l and Alt+k.
map({ "n", "v" }, "<M-l>", "{", { desc = "Previous paragraph" })
map({ "n", "v" }, "<M-k>", "}", { desc = "Next paragraph" })
map("n", "ł", "{", { desc = "Previous paragraph" })
map("n", "ĸ", "}", { desc = "Next paragraph" })

-- Line start and end. Alt+j is left, Alt+ñ is right.
map({ "n", "v" }, "<M-j>", "0", { desc = "Start of line" })
map({ "n", "v" }, "<M-ñ>", "$", { desc = "End of line" })

-- `tt` opens the command line and waits for a path. It does not press Enter.
map({ "n", "v", "o" }, "tt", ":tabnew ", { desc = "New tab" })
map({ "n", "v", "o" }, "<M-Right>", "<Cmd>tabnext<CR>", { desc = "Next tab" })
map("i", "<M-Right>", "<Esc><Cmd>tabnext<CR>", { desc = "Next tab" })
map({ "n", "v", "o" }, "<M-Left>", "<Cmd>tabprevious<CR>", { desc = "Previous tab" })
map("i", "<M-Left>", "<Esc><Cmd>tabprevious<CR>", { desc = "Previous tab" })

-- º is the key above the number row on a Spanish keyboard.
map({ "n", "v", "o" }, "º", "<Esc>", { desc = "Escape" })
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })

-- Keep the selection after indenting it.
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

map("n", "<Space><Space>", "<Cmd>nohlsearch<CR>", { silent = true, desc = "Clear search highlight" })

map("n", "<M-º>", "<Cmd>NvimTreeToggle<CR>", { silent = true, desc = "Toggle file tree" })

-- Comma maps used to call fzf. The names are unchanged; Telescope does the work.
local function telescope(picker, options)
  return function()
    require("telescope.builtin")[picker](options)
  end
end

local function telescope_cword(picker)
  return function()
    require("telescope.builtin")[picker]({
      default_text = vim.fn.expand("<cword>"),
    })
  end
end

map("n", ",e", telescope("find_files"), { desc = "Find files" })
map("n", ",f", telescope("current_buffer_fuzzy_find"), { desc = "Lines in this file" })
map("n", ",wf", telescope_cword("current_buffer_fuzzy_find"), { desc = "Lines in this file, word under cursor" })
map("n", ",F", telescope("live_grep"), { desc = "Lines in the project" })
map("n", ",wF", telescope_cword("live_grep"), { desc = "Lines in the project, word under cursor" })
map("n", ",g", telescope("lsp_document_symbols"), { desc = "Symbols in this file" })
map("n", ",wg", telescope_cword("lsp_document_symbols"), { desc = "Symbols in this file, word under cursor" })
map("n", ",G", telescope("lsp_workspace_symbols"), { desc = "Symbols in the project" })
map("n", ",wG", telescope_cword("lsp_workspace_symbols"), { desc = "Symbols in the project, word under cursor" })
map("n", ",c", telescope("commands"), { desc = "Commands" })

-- Language-server jumps. These used to be Jedi, and only worked in Python.
-- ,a is implementations: LSP has no "go to assignment" request.
map("n", ",d", function()
  vim.lsp.buf.definition()
end, { desc = "Go to definition" })
map("n", ",o", function()
  vim.lsp.buf.references()
end, { desc = "Find references" })
map("n", ",a", function()
  vim.lsp.buf.implementation()
end, { desc = "Go to implementation" })
map("n", ",D", function()
  vim.cmd("tab split")
  vim.lsp.buf.definition()
end, { desc = "Go to definition in a new tab" })

-- [ ] { } are AltGr keys on a Spanish keyboard, so diagnostic jumps
-- live on Space instead of the usual ]d and [d.
map("n", "K", vim.lsp.buf.hover, { desc = "Documentation" })
map("n", "<leader>e", function()
  vim.diagnostic.open_float({ scope = "line" })
end, { desc = "Show diagnostic" })
map("n", "<leader>n", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
map("n", "<leader>N", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map("n", "<leader>q", function()
  vim.diagnostic.setloclist({ open = true })
end, { desc = "Diagnostic list" })

-- Prettier for JS, TS, HTML, CSS, and JSON. Python still only strips
-- trailing whitespace on save, and Apex is left alone.
map({ "n", "v" }, "<leader>f", function()
  require("conform").format({ async = true, lsp_format = "never" })
end, { desc = "Format buffer" })

-- Git hunks. gitsigns' own [c and ]c need the bracket keys.
map("n", "<leader>gn", "<Cmd>Gitsigns next_hunk<CR>", { desc = "Next git change" })
map("n", "<leader>gN", "<Cmd>Gitsigns prev_hunk<CR>", { desc = "Previous git change" })
map("n", "<leader>gp", "<Cmd>Gitsigns preview_hunk<CR>", { desc = "Preview git change" })
map("n", "<leader>gb", "<Cmd>Gitsigns blame_line<CR>", { desc = "Git blame this line" })

map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature help" })

local cheatsheet = require("config.cheatsheet")
map("n", "<F1>", cheatsheet.toggle, { desc = "Shortcuts" })
map("n", "<leader>?", cheatsheet.toggle, { desc = "Shortcuts" })
