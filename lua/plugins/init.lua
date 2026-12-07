return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    event = "VeryLazy",
    opts = {
      ensure_installed = {
        -- Lua
        "lua-language-server",

        -- Go & C
        "gopls",
        "gofumpt",
        "goimports-reviser",
        "clangd",

        -- Frontend (React, React Native, Next.js, Angular)
        "typescript-language-server",
        "angular-language-server",
        "tailwindcss-language-server",
        "html-lsp",
        "css-lsp",
        "emmet-ls",
        "eslint-lsp",

        -- Formatters
        "prettierd",
      },
      auto_update = true,
      run_on_start = true,
    },
  },
  {
    "stevearc/conform.nvim",
    opts = require("configs.conform"),
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require("configs.lspconfig")
    end,
  },

  {
    "williamboman/mason.nvim",
    opts = function()
      local opts = require("nvchad.configs.mason")
      opts.ensure_installed = {
        "lua-language-server",
        "gopls",
        "gofumpt",
        "goimports-reviser",
        "clangd",
        "typescript-language-server",
        "angular-language-server",
        "tailwindcss-language-server",
        "html-lsp",
        "css-lsp",
        "emmet-ls",
        "eslint-lsp",
        "prettierd",
        "intelephense",
        "pint",
        "buf",
      }
      return opts
    end,
  },


  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim",
        "lua",
        "vimdoc",
        "html",
        "css",
        "json",
        "javascript",
        "typescript",
        "tsx",
        "go",
        "c",
        "cpp",
        "php",
        "php_only",
        "blade",
        "proto",
      },
    },
  },

  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },

  {
    "mikavilpas/yazi.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = {
      { "nvim-lua/plenary.nvim", lazy = true },
    },
    keys = {
      {
        "<leader>-",
        mode = { "n", "v" },
        "<cmd>Yazi<cr>",
        desc = "Open yazi at current file",
      },
      {
        "<leader>cw",
        "<cmd>Yazi cwd<cr>",
        desc = "Open yazi at cwd",
      },
      {
        "<c-up>",
        "<cmd>Yazi toggle<cr>",
        desc = "Resume last yazi session",
      },
    },
    opts = {
      open_for_directories = false,
      keymaps = {
        show_help = "<f1>",
      },
    },
    init = function()
      vim.g.loaded_netrwPlugin = 1
    end,
  },

  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
  },

  {
    "wakatime/vim-wakatime",
    version = "*",
    lazy = false,
    cond = function()
      return vim.uv.fs_stat(vim.fn.expand("~/.wakatime.cfg")) ~= nil
    end,
  },

  {
    "tpope/vim-dadbod",
    lazy = false,
  },

  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = {
      { "tpope/vim-dadbod", lazy = true },
      { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
    },
    cmd = {
      "DBUI",
      "DBUIToggle",
      "DBUIAddConnection",
      "DBUIFindBuffer",
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
    end,
  },
  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = "Trouble",
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown" },
    opts = {},
  },
}
