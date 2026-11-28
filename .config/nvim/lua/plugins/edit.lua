return {
  {
    -- ys, cs, and ds are the same motions as vim-surround.
    "kylechui/nvim-surround",
    config = function()
      require("nvim-surround").setup({})
    end,
  },
  {
    "numToStr/Comment.nvim",
    config = function()
      require("Comment").setup({
        -- Space after the comment marker, as NERDSpaceDelims did.
        padding = true,
        sticky = true,
        -- The built-in gc mapping can stay. The leader maps below are
        -- the NERDCommenter ones: <leader>cc and <leader>cu.
        mappings = {
          basic = false,
          extra = false,
        },
      })

      local api = require("Comment.api")
      local map = vim.keymap.set
      map("n", "<leader>cc", api.toggle.linewise.current, { desc = "Comment line" })
      map("n", "<leader>cu", api.uncomment.linewise.current, { desc = "Uncomment line" })

      local escape = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
      local function visual(action)
        return function()
          vim.api.nvim_feedkeys(escape, "nx", false)
          action(vim.fn.visualmode())
        end
      end
      map("x", "<leader>cc", visual(api.toggle.linewise), { desc = "Comment selection" })
      map("x", "<leader>cu", visual(api.uncomment.linewise), { desc = "Uncomment selection" })
    end,
  },
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup()
    end,
  },
  -- :Git and the rest of the fugitive commands.
  { "tpope/vim-fugitive" },
}
