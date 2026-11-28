local opt = vim.opt

-- Neovim already defaults to UTF-8. Kept so the setting is visible
-- next to the rest of the editor options from the old init.vim.
opt.encoding = "utf-8"
opt.termguicolors = true

-- New splits open below and to the right.
opt.splitbelow = true
opt.splitright = true

opt.clipboard = "unnamedplus"
opt.mouse = "a"
opt.number = true
opt.wrap = false

-- Tabs are four spaces.
opt.expandtab = true
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4

-- Undo used to live in /tmp, which is wiped on reboot. The state
-- directory survives, and is private to this user.
local undo_dir = vim.fn.stdpath("state") .. "/undo"
if vim.fn.isdirectory(undo_dir) == 0 then
  vim.fn.mkdir(undo_dir, "p", tonumber("0700", 8))
end
opt.undodir = undo_dir
opt.undofile = true

-- Draw the vertical split as a plain bar, as before.
opt.fillchars:append({ vert = "|" })

-- Complete like a shell: expand the shared prefix and list the matches.
opt.wildmode = "list:longest"

-- Keep the cursor off the very top and bottom of the window.
opt.scrolloff = 3

-- The line highlight itself is cleared after the colorscheme loads.
-- Only the current line number stays bold. See autocmds.lua.
opt.cursorline = true

-- A gutter that does not shift when signs appear. gitsigns and LSP
-- both use it, the way signify used to.
opt.signcolumn = "yes"

-- The statusline plugin draws the mode, so the default --INSERT-- is hidden.
opt.laststatus = 2
opt.showmode = false

-- Built-in completion should not insert a match until it is confirmed.
-- nvim-cmp sets the same option for its own menu.
opt.completeopt:append("noinsert")
