local group = vim.api.nvim_create_augroup("folio_config", { clear = true })

-- The colorscheme paints a full-line cursor highlight. Clear that and
-- keep only a bold line number, matching the old init.vim.
vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = function()
    vim.cmd("hi clear CursorLine")
    vim.cmd("hi CursorLineNr cterm=bold gui=bold")
  end,
})

-- Jump to the last cursor position when reopening a file.
-- The '" mark is unset on a brand new file, and commit buffers
-- (git commit, etc.) should open at the top.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function()
    local line = vim.api.nvim_buf_get_mark(0, '"')[1]
    local last_line = vim.api.nvim_buf_line_count(0)
    local filetype = vim.bo.filetype
    local is_commit = filetype:find("commit", 1, true) ~= nil
    if line > 1 and line <= last_line and not is_commit then
      vim.cmd('normal! g`"')
    end
  end,
})

-- Strip trailing whitespace from Python files on save, and put the
-- cursor back so the substitute does not leave it on the last match.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  pattern = "*.py",
  callback = function()
    local view = vim.fn.winsaveview()
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})
