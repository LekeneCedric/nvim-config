local on_attach = require("nvchad.configs.lspconfig").on_attach
local on_init = require("nvchad.configs.lspconfig").on_init
local capabilities = require("nvchad.configs.lspconfig").capabilities

vim.lsp.config['gopls'] = {
  on_attach = on_attach,
  on_init = on_init,
  capabilities = capabilities,

  settings = {
    gopls = {
      completeUnimported = true,
      usePlaceholders = true,
      analyses = {
        unusedparams = true,
      },
    },
  },
}

vim.lsp.enable('gopls')
vim.lsp.config['clangd'] = {
  on_attach = on_attach,
  on_init = on_init,
  capabilities = capabilities,

  -- Passing command line optimization flags to the background binary
  cmd = {
    "clangd",
    "--background-index",       -- Tells clangd to index code in idle threads
    "--clang-tidy",             -- Enables deep static code analysis/warnings
    "--completion-style=detailed", -- Gives you full function signatures in completion menus
  },
}
vim.lsp.enable('clangd')
