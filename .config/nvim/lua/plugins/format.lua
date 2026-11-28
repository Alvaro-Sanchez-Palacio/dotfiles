return {
  {
    "stevearc/conform.nvim",
    config = function()
      require("conform").setup({
        -- Space+f uses these. Python is not here: saving a Python file
        -- only strips trailing whitespace. Apex has no formatter here.
        formatters_by_ft = {
          javascript = { "prettier" },
          typescript = { "prettier" },
          javascriptreact = { "prettier" },
          typescriptreact = { "prettier" },
          html = { "prettier" },
          css = { "prettier" },
          json = { "prettier" },
          jsonc = { "prettier" },
        },
      })

      local registry = require("mason-registry")
      local function ensure_prettier()
        local ok, pkg = pcall(registry.get_package, "prettier")
        if ok and not pkg:is_installed() and not pkg:is_installing() then
          pkg:install()
        end
      end
      registry.refresh(ensure_prettier)
    end,
  },
}
