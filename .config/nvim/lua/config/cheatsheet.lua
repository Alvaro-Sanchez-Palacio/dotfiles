-- Curated shortcuts. which-key lists every mapping when a prefix is
-- pressed; this window is the short version, written for the Spanish
-- home row. [ ] { } are omitted on purpose: they are AltGr keys.

local M = {}

local LINES = {
  "Motions   (j k l ñ are left, down, up, right)",
  "  j  k  l  ñ       left, down, up, right",
  "  Alt+j            start of line",
  "  Alt+ñ            end of line",
  "  Alt+l    ł       previous paragraph",
  "  Alt+k    ĸ       next paragraph",
  "  º                escape",
  "",
  "Windows",
  "  Space+j k l ñ    focus the window left, down, up, right",
  "  Ctrl+W, then those keys    same focus",
  "  Space+arrows     same focus",
  "  Space+J K L Ñ    move this window far left, bottom, top, right",
  "",
  "Tabs",
  "  tt               new tab, then type a path",
  "  Alt+Left         previous tab",
  "  Alt+Right        next tab",
  "",
  "Search and jump    (comma, then the letter)",
  "  ,e               files",
  "  ,f   ,F          lines in this file, lines in the project",
  "  ,g   ,G          symbols in this file, symbols in the project",
  "  ,wf ,wF ,wg ,wG  the same four, starting from the word under the cursor",
  "  ,c               commands",
  "  ,d   ,D          definition, definition in a new tab",
  "  ,o               references",
  "  ,a               implementations",
  "  Space Space      clear the search highlight",
  "",
  "Code",
  "  K                documentation for the symbol under the cursor",
  "  Ctrl+K           signature help, while typing",
  "  Space+e          diagnostic message under the cursor",
  "  Space+n  Space+N next diagnostic, previous diagnostic",
  "  Space+q          list every diagnostic",
  "  Space+f          format JS, TS, HTML, CSS, JSON",
  "  Space+cc         comment",
  "  Space+cu         uncomment",
  "  gcc              comment one line",
  "  ys  cs  ds       add, change, or delete surrounding quotes or brackets",
  "  <  >             indent the selection, and keep it selected",
  "",
  "Files and git",
  "  Alt+º            file tree. j parent or collapse, k down, l up, ñ expand or open",
  "  Space+gn         next git change",
  "  Space+gN         previous git change",
  "  Space+gp         preview that change",
  "  Space+gb         blame the current line",
  "  :Git             Fugitive",
  "",
  "Insert",
  "  Ctrl+Space       open completions",
  "  Ctrl+J  Ctrl+L   next completion, previous completion",
  "  Enter            accept the selected completion",
  "",
  "This window",
  "  F1  or  Space+?  open or close",
  "  q  º  Esc        close",
  "",
  "In a Telescope list: k down, l up, ñ open, j close.",
}

function M.toggle()
  -- F1 from inside the sheet closes it.
  if vim.bo.filetype == "cheatsheet" then
    vim.cmd.close()
    return
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, LINES)
  vim.bo[buf].filetype = "cheatsheet"
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].buflisted = false

  local width = 78
  local height = math.min(#LINES, vim.o.lines - 4)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    style = "minimal",
    border = "rounded",
    title = " Shortcuts ",
    title_pos = "center",
  })
  vim.wo[win].wrap = false

  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  local opts = { buffer = buf, nowait = true, silent = true }
  vim.keymap.set("n", "q", close, opts)
  vim.keymap.set("n", "<Esc>", close, opts)
  vim.keymap.set("n", "º", close, opts)
  vim.keymap.set("n", "<F1>", close, opts)
end

return M
