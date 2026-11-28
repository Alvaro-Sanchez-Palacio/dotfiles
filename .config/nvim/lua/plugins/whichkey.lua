return {
  {
    -- Pops up the mappings for whatever prefix you just pressed.
    -- The curated list is F1. See config/cheatsheet.lua.
    "folke/which-key.nvim",
    config = function()
      local which_key = require("which-key")
      which_key.setup({
        preset = "modern",
      })
      which_key.add({
        { ",", group = "Search and jump" },
        { ",w", group = "Word under the cursor" },
        { "<leader>c", group = "Comment" },
        { "<leader>g", group = "Git" },
      })
    end,
  },
}
