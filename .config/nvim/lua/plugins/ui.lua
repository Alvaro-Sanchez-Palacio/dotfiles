return {
  {
    -- Kept so `:colorscheme monokai-nightasty` still works.
    -- Italics stay off, matching the old vim-monokai-tasty setting.
    "polirritmico/monokai-nightasty.nvim",
    config = function()
      require("monokai-nightasty").setup({
        italics = false,
      })
    end,
  },
  {
    -- Tokyo Night Storm is the theme that loads. Comments are not
    -- italic, because italics blur when a meeting stream compresses them.
    "folke/tokyonight.nvim",
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        style = "storm",
        styles = {
          comments = { italic = false },
          keywords = { italic = false },
        },
      })
      vim.cmd.colorscheme("tokyonight-storm")
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = {
          theme = "auto",
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = {
            {
              function()
                return "PASTE"
              end,
              cond = function()
                return vim.o.paste
              end,
            },
          },
          -- filename with path = 2 is the absolute path. The component
          -- also draws the modified and readonly markers.
          lualine_c = {
            { "filename", path = 2 },
          },
          lualine_x = {},
          lualine_y = {},
          lualine_z = {},
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = {
            { "filename", path = 2 },
          },
          lualine_x = {},
          lualine_y = {},
          lualine_z = {},
        },
      })
    end,
  },
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    init = function()
      -- nvim-tree replaces netrw. Disable netrw before it loads.
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
    end,
    config = function()
      local api = require("nvim-tree.api")

      local function on_attach(bufnr)
        local function opts(description)
          return { desc = "nvim-tree: " .. description, buffer = bufnr, noremap = true, silent = true, nowait = true }
        end

        -- A directory, or a symlink that points at one. File symlinks have no children.
        local function is_directory(node)
          return node ~= nil and (node.type == "directory" or node.nodes ~= nil)
        end

        -- Left. An open folder collapses. Anything else moves to the parent
        -- and leaves that parent open, so the files stay visible.
        local function left()
          local node = api.tree.get_node_under_cursor()
          if is_directory(node) and node.open then
            api.node.open.edit()
          else
            api.node.navigate.parent()
          end
        end

        -- Right. A closed folder expands. An open folder steps into its
        -- first child. A file opens in the other window.
        local function right()
          local node = api.tree.get_node_under_cursor()
          if is_directory(node) and node.open then
            local line = vim.api.nvim_win_get_cursor(0)[1]
            local last = vim.api.nvim_buf_line_count(0)
            if line < last then
              vim.api.nvim_win_set_cursor(0, { line + 1, 0 })
            end
          else
            api.node.open.edit()
          end
        end

        api.config.mappings.default_on_attach(bufnr)

        -- Buffer-local maps win over the global j/k/l/ñ motions.
        -- k and l are the next and previous visible line, not the next
        -- sibling: sibling jumps skip the files inside an open folder.
        vim.keymap.set("n", "j", left, opts("Left, parent or collapse"))
        vim.keymap.set("n", "k", "<Down>", opts("Down"))
        vim.keymap.set("n", "l", "<Up>", opts("Up"))
        vim.keymap.set("n", "ñ", right, opts("Right, expand or open"))
      end

      require("nvim-tree").setup({
        on_attach = on_attach,
        filters = {
          -- NERDTree showed dotfiles and gitignored files, and only
          -- hid compiled Python. git_ignored defaults to hiding them.
          dotfiles = false,
          git_ignored = false,
          custom = { "\\.pyc$", "\\.pyo$" },
        },
        renderer = {
          icons = {
            show = {
              folder_arrow = false,
            },
          },
        },
      })

      -- The old NERDTree autocmd refreshed the listing when the tree
      -- was focused. filesystem_watchers cover external changes; this
      -- covers the moment the cursor enters the tree.
      vim.api.nvim_create_autocmd("BufEnter", {
        callback = function()
          if vim.bo.filetype == "NvimTree" then
            api.tree.reload()
          end
        end,
      })
    end,
  },
  {
    -- Startify still owns the dashboard because its session files live
    -- in ~/.config/nvim/sessions and a Lua dashboard cannot read them.
    "mhinz/vim-startify",
    init = function()
      local session_dir = vim.fn.expand("~/.config/nvim/sessions")
      if vim.fn.isdirectory(session_dir) == 0 then
        vim.fn.mkdir(session_dir, "p")
      end
      vim.g.startify_session_dir = session_dir
      vim.g.startify_session_persistence = 1
      vim.g.startify_lists = {
        { type = "sessions", header = { "   Sessions" } },
        { type = "bookmarks", header = { "   Bookmarks" } },
        { type = "files", header = { "   MRU" } },
        { type = "dir", header = { "   MRU " .. vim.fn.getcwd() } },
        { type = "commands", header = { "   Commands" } },
      }
      vim.g.fidlet_psa = {
        "  ____  ____    _     ",
        " |  _ \\/ ___|  / \\    ",
        " | |_) \\___ \\ / _ \\   ",
        " |  __/ ___) / ___ \\  ",
        " |_|   |____/_/   \\_\\ ",
      }
    end,
    config = function()
      vim.g.startify_custom_header = vim.fn["startify#pad"](vim.g.fidlet_psa)
    end,
  },
}
