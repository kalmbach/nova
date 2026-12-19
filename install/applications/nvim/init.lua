-- set leader key to space (Spacebar)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local keymap = vim.keymap

-- Window movement
keymap.set("n", "<C-j>", "<C-w>j")
keymap.set("n", "<C-k>", "<C-w>k")
keymap.set("n", "<C-h>", "<C-w>h")
keymap.set("n", "<C-l>", "<C-w>l")

-- Window splitting
keymap.set("n", "<C-v>", ":vs<CR>")
keymap.set("n", "<C-s>", ":split<CR>")

-- clear search hightlights
keymap.set("n", "<leader>nh", ":nohl<CR>", { desc = "Clear search hightlights" })

-- Show next search result in the center of screen
keymap.set("n", "n", "nzz", { desc = "Show next search result" })
keymap.set("n", "N", "Nzz", { desc = "Show previous search result" })

-- Buffer movement
keymap.set("n", "<tab>", function()
  if vim.wo.winfixbuf then return end
  vim.cmd "bn"
end, { desc = "Go to next buffer" })
keymap.set("n", "<S-tab>", function()
  if vim.wo.winfixbuf then return end
  vim.cmd "bp"
end, { desc = "Go to previous buffer" })

-- Neotree toggle
keymap.set('n', '<leader>e', '<cmd>Neotree toggle<cr>', { desc = 'Toggle Neo-tree File Explorer' })

-- SYNTAX --
-- Add support for coffeescript syntax highlight
vim.filetype.add({
  extension = {
    coffee = 'coffeescript'
  }
})

-- OPTIONS --

-- Reload files changed outside vim
vim.o.autoread = true

-- Automatically :write before running commands
vim.o.autowrite = true

-- Make line numbers default
vim.wo.number = true
vim.wo.relativenumber = true

-- Sync clipboard between OS and Neovim.
-- Remove this option if you want your OS clipboard to remain independent.
-- See `:help 'clipboard'`
vim.o.clipboard = 'unnamedplus'

-- Enable break indent
vim.o.breakindent = true

-- Number of spaces that a <Tab> counts for
vim.o.tabstop = 2
vim.o.softtabstop = 0  -- replicate tabstop
vim.o.shiftwidth = 0   -- replicate tabstop
vim.o.expandtab = true -- only insert spaces

-- Dont Save undo history
vim.o.undofile = false

-- Case-insensitive searching UNLESS \C or capital in search
vim.o.ignorecase = true
vim.o.smartcase = true

-- Show matches when searching
vim.o.incsearch = true

-- Set highlight on search
vim.o.hlsearch = true

-- Keep signcolumn on by default
vim.wo.signcolumn = 'yes'

-- Decrease update time
vim.o.updatetime = 250
vim.o.timeoutlen = 300

-- Set completeopt to have a better completion experience
vim.o.completeopt = 'menuone,noselect'

-- NOTE: You should make sure your terminal support this
vim.o.termguicolors = true

-- Open new horizontal split at bottom
-- Open new vertical split at right
vim.o.splitbelow = true
vim.o.splitright = true

-- Highlight on yank
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.on_yank()
  end,
  group = highlight_group,
  pattern = '*',
})

-- Install lazy.nvim plugin manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

-- Load plugins
require("lazy").setup({
  -- lua functions that many plugins use
  "nvim-lua/plenary.nvim",
  "nvim-tree/nvim-web-devicons",
  "tpope/vim-fugitive",

  -- Autopairs {} () []
  { "windwp/nvim-autopairs",  opts = {} },

  -- Add/Delete/Change surrounding pairs
  { "kylechui/nvim-surround", version = "*", config = true },

  -- Useful plugin to show you pending keybinds
  { "folke/which-key.nvim",   opts = {} },

  {
    "szw/vim-maximizer",
    keys = {
      { "<leader>sm", "<cmd>MaximizerToggle<CR>" }
    }
  },

  -- kitty & split window navigation
  {
    "knubie/vim-kitty-navigator",
    config = function()
      vim.keymap.set('t', '<C-h>', '<Cmd>KittyNavigateLeft<CR>')
      vim.keymap.set('t', '<C-j>', '<Cmd>KittyNavigateDown<CR>')
      vim.keymap.set('t', '<C-k>', '<Cmd>KittyNavigateUp<CR>')
      vim.keymap.set('t', '<C-l>', '<Cmd>KittyNavigateRight<CR>')
    end
  },

  -- catppuccin colorscheme
  {
    "catppuccin/nvim",
    priority = 1000,
    name = "catppuccin",
    config = function()
      local catppuccin = require("catppuccin")

      catppuccin.setup({
        flavour = "mocha",
        integrations = {
          cmp = true,
          nvimtree = true
        }
      })

      -- load the colorscheme
      vim.o.termguicolors = true
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  -- completion
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-buffer",       -- source for text in buffer
      "hrsh7th/cmp-path",         -- source for file system paths
      "hrsh7th/cmp-nvim-lsp",     -- lsp completions
      "L3MON4D3/LuaSnip",         -- snippet engine
      "saadparwaiz1/cmp_luasnip", -- for autocompletion
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      luasnip.setup({
        keys = function()
          return {}
        end,
      })

      cmp.setup({
        completion = {
          completeopt = "menu,menuone,preview,noselect",
        },
        snippet = { -- configure how nvim-cmp interacts with snippet engine
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-k>"] = cmp.mapping.select_prev_item(), -- previous suggestion
          ["<C-j>"] = cmp.mapping.select_next_item(), -- next suggestion
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(), -- show completion suggestions
          ["<C-e>"] = cmp.mapping.abort(),        -- close completion window
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            else
              fallback()
            end
          end, { 'i', 's' }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            else
              fallback()
            end
          end, { 'i', 's' }),
        }),
        -- sources for autocompletion
        sources = cmp.config.sources({
          { name = "lazydev", group_index = 0 },
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" }, -- text within current buffer
          { name = "path" },   -- file system paths
        }),
      })
    end
  },

  -- lualine
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local lualine = require("lualine")

      lualine.setup({
        options = {
          icons_enabled = false,
          component_separators = '|',
          section_separators = '',
          theme = "horizon",
        },
        sections = {
          lualine_b = { 'branch', 'diff' },
          lualine_x = { 'location' },
          lualine_y = { 'lsp_status' },
          lualine_z = {
            {
              'diagnostics',
              sources = { 'nvim_diagnostic', 'nvim_lsp' },
              sections = { 'error', 'warn', 'info', 'hint' },
              diagnostics_color = {
                error = 'DiagnosticError',
                warn  = 'DiagnosticWarn',
                info  = 'DiagnosticInfo',
                hint  = 'DiagnosticHint',
              },
              symbols = { error = 'E', warn = 'W', info = 'I', hint = 'H' },
              colored = true,
              update_in_insert = false,
              always_visible = false,
            }
          }
        }
      })
    end
  },

  -- neovim api completion
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {},
  },

  -- neovim file explorer tree
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons", -- optional, but recommended
    },
    lazy = false,                    -- neo-tree will lazily load itself
  },

  -- agent on the side terminal
  {
    "kalmbach/aos.nvim",
    config = function()
      require("aos").setup({
        command = 'claude',
        window = {
          width = 0.3,
        },
      })
    end
  },

  -- persistent floating terminal
  {
    "kalmbach/floatty.nvim",
    config = function()
      require('floatty').setup({
        window = {
          width = 0.75,
          height = 0.75,
        },
      })
    end
  },

  -- markdown preview
  {
    'planetariosh/glowit.nvim',
    config = function()
      require('glowit').setup()
    end,
  },

  -- telescope
  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      local telescope = require("telescope")
      local state = require("telescope.state")
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")

      local slow_scroll = function(prompt_bufnr, direction)
        local previewer = action_state.get_current_picker(prompt_bufnr).previewer
        local status = state.get_status(prompt_bufnr)

        -- Check if we actually have a previewer and a preview window
        if type(previewer) ~= "table" or previewer.scroll_fn == nil or status.preview_win == nil then
          return
        end

        previewer:scroll_fn(1 * direction)
      end

      telescope.setup({
        defaults = {
          results_title = false,
          sorting_strategy = "ascending",
          layout_strategy = "vertical",
          layout_config = {
            horizontal = {
              preview_width = 0.7,
            },
            vertical = {
              preview_height = 0.7,
            },
            preview_cutoff = 1,
            prompt_position = 'bottom',
            width = 0.8,
            height = 0.8,
          },
          border = true,
          mappings = {
            i = {
              ["<C-k>"] = actions.move_selection_previous,              -- move to the prev result
              ["<C-j>"] = actions.move_selection_next,                  -- move to the next result
              ["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
              ["<C-M-j>"] = function(bufnr) slow_scroll(bufnr, 1) end,  -- scroll down just one line in previews
              ["<C-M-k>"] = function(bufnr) slow_scroll(bufnr, -1) end, -- scroll up just one line in previews
            },
          }
        },
        pickers = {
          git_status = {
            layout_strategy = "horizontal",
          },
        },
      })

      telescope.load_extension("fzf")

      local builtin = require('telescope.builtin')
      keymap.set('n', '<leader>?', builtin.oldfiles, { desc = '[?] Find recently opened files' })
      keymap.set('n', '<leader><space>', builtin.buffers, { desc = '[ ] Find existing buffers' })
      keymap.set('n', '<leader>/', builtin.current_buffer_fuzzy_find, { desc = '[/] Fuzzily search in current buffer' })

      keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
      keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
      keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })

      keymap.set('n', '<leader>gs', builtin.git_status, { desc = "Show git modified files" })
      keymap.set('n', '<leader>gd', ":Gvdiff<CR>", { desc = "Show git diff in splitted panel" })

      keymap.set('n', '<leader>ld', builtin.lsp_definitions, { desc = "LSP Definitions" })
      keymap.set('n', '<leader>lr', builtin.lsp_references, { desc = "LSP References" })
      keymap.set('n', '<leader>li', builtin.lsp_implementations, { desc = "LSP Implementations" })
      keymap.set('n', '<leader>lk', vim.lsp.buf.hover, { desc = "LSP Documentation" })
      keymap.set('n', '<leader>lf', vim.lsp.buf.format, { desc = "LSP Format" })
      keymap.set('n', '<leader>la', vim.lsp.buf.code_action, { desc = "LSP Code Action" })
    end
  },
}, {
  install = {
    colorscheme = { "catppuccin" }
  },
  checker = {
    enabled = true,
    notify = false,
  },
  change_detection = {
    notify = false,
  },
  rocks = {
    enabled = false,
  },
})

-- LSP servers
vim.lsp.config('*', {
  capabilities = require('cmp_nvim_lsp').default_capabilities(),
  root_markers = { '.git' },
})

vim.lsp.config['lua_ls'] = {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" }
      },
      runtime = {
        version = 'LuaJIT'
      }
    }
  },
  root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
}

vim.lsp.config['gopls'] = {
  cmd = { "gopls" },
  filetypes = { "go" },
  root_markers = { 'go.work', 'go.mod', '.git' },
}

vim.lsp.enable('gopls')
vim.lsp.enable('lua_ls')

-- set transparent background after loading the colorscheme
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "none" })
