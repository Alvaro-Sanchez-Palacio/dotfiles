-- Space is the leader. It has to be set before plugins and keymaps load,
-- which replaces the old `map <Space> <leader>`.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.filetypes")
require("config.autocmds")

-- lazy.nvim bootstrap. The plugin manager itself lives in the data
-- directory, not in this config, so the legacy config can stay separate.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  -- The vim-plug config loaded everything at startup. Match that so the
  -- first keypress is not waiting on a plugin to load.
  defaults = { lazy = false },
  change_detection = { notify = false },
})

require("config.keymaps")
