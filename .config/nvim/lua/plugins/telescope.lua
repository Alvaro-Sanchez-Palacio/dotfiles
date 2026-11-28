return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      local actions = require("telescope.actions")
      require("telescope").setup({
        defaults = {
          -- The results window sets its own j/k, which would be the
          -- Vim directions. Use the Spanish ones instead: k down, l up,
          -- ñ opens, j leaves the picker.
          mappings = {
            n = {
              ["k"] = actions.move_selection_next,
              ["l"] = actions.move_selection_previous,
              ["ñ"] = actions.select_default,
              ["j"] = actions.close,
            },
          },
        },
      })
    end,
  },
}
