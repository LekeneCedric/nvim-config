require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
map('t', '<Esc>', [[<C-\><C-n>]], { desc = "Exit terminal mode" })
-- 'n' for Normal mode
-- '<leader>fm' (Space + f + m) is the NvChad standard for 'Format'
map('n', '<leader>fm', function()
  vim.lsp.buf.format { async = true }
end, { desc = "LSP Code Format" })

map('n', '<leader>d', function()
  vim.diagnostic.open_float { async = true }
end, { desc = "Display error inside a popup" })

map("n", "<leader>tt", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Toggle Trouble Diagnostics" })
-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- Markdown Preview (Browser)
map("n", "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", { desc = "Toggle Markdown Browser Preview" })

-- Markdown Render (In-buffer)
map("n", "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", { desc = "Toggle In-Buffer Markdown Render" })
