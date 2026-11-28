local parsers = {
  "python",
  "javascript",
  "typescript",
  "tsx",
  "lua",
  "html",
  "css",
  "json",
  "xml",
  "apex",
  "vim",
  "vimdoc",
  "markdown",
  "query",
}

return {
  {
    "mason-org/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      -- Shared by every server. cmp-nvim-lsp advertises snippet support
      -- so completion can expand language-server snippets.
      vim.lsp.config("*", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = {
              checkThirdParty = false,
              library = { vim.env.VIMRUNTIME },
            },
            telemetry = { enable = false },
          },
        },
      })

      -- The Apex server is the jar Mason unpacks from the Salesforce
      -- VS Code extension. Completion telemetry stays off.
      vim.lsp.config("apex_ls", {
        apex_jar_path = vim.fn.stdpath("data") .. "/mason/share/apex-language-server/apex-jorje-lsp.jar",
        apex_enable_semantic_errors = true,
        apex_enable_completion_statistics = false,
      })

      -- .page and .component are filetype visualforce. See filetypes.lua.
      vim.lsp.config("html", {
        filetypes = { "html", "visualforce" },
      })

      -- Signs and underlines only. Neomake's virtual text was turned off.
      vim.diagnostic.config({
        virtual_text = false,
        signs = true,
        underline = true,
        update_in_insert = false,
      })

      require("mason-lspconfig").setup({
        ensure_installed = {
          "basedpyright",
          "ruff",
          "ts_ls",
          "lua_ls",
          "html",
          "cssls",
          "jsonls",
        },
      })

      -- apex_ls is not in mason-lspconfig's name map, so the package is
      -- installed from the Mason registry and enabled directly.
      vim.lsp.enable("apex_ls")
      local registry = require("mason-registry")
      registry.refresh(function()
        local ok, pkg = pcall(registry.get_package, "apex-language-server")
        if not ok then
          vim.schedule(function()
            vim.notify("Mason has no apex-language-server package", vim.log.levels.WARN)
          end)
          return
        end
        if not pkg:is_installed() then
          pkg:install()
        end
      end)
    end,
  },
  {
    -- The main branch is the current treesitter plugin. It needs the
    -- tree-sitter CLI and a C compiler, both installed outside Neovim.
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install(parsers)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = parsers,
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
      -- visualforce is not a parser name. It uses the html parser,
      -- registered in config/filetypes.lua.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "visualforce",
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },
}
