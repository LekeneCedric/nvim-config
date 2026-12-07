require("nvchad.configs.lspconfig").defaults()

local servers = {
  -- Frontend & Mobile
  "ts_ls",          -- React, React Native, Next.js, TypeScript/JavaScript
  "angularls",      -- Angular
  "tailwindcss",    -- Tailwind CSS
  "html",
  "cssls",
  "eslint",         -- ESLint diagnostics and code actions

  -- Backend & Systems
  "gopls",          -- Go
  "clangd",         -- C / C++
  "intelephense",   -- PHP & Laravel
  "buf_ls",         -- Protocol Buffers LSP (buf)
}

-- Enable standard language servers
vim.lsp.enable(servers)

-- Emmet setup for rapid JSX/HTML tag expansion
vim.lsp.config("emmet_ls", {
  filetypes = { "html", "typescriptreact", "javascriptreact", "css", "sass", "scss", "blade" },
})
vim.lsp.enable("emmet_ls")
