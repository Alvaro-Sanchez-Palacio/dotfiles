return {
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")

      local function select_when_visible(select)
        return cmp.mapping(function(fallback)
          if cmp.visible() then
            select()
          else
            fallback()
          end
        end, { "i" })
      end

      cmp.setup({
        -- noinsert: a match is not inserted until it is confirmed.
        -- nvim-cmp already ranks an exact case match above a
        -- case-insensitive one, which is the old smart-case behavior.
        completion = {
          completeopt = "menu,menuone,noinsert",
        },
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          -- j is left in normal mode. In the popup, Ctrl+j moves down
          -- the list and Ctrl+l moves up, because l is up.
          ["<C-j>"] = select_when_visible(cmp.select_next_item),
          ["<C-l>"] = select_when_visible(cmp.select_prev_item),
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
          ["<C-Space>"] = cmp.mapping.complete(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "path" },
        }, {
          { name = "buffer" },
        }),
      })
    end,
  },
}
