require "nvchad.options"
vim.opt.clipboard = "unnamedplus"

if vim.fn.executable("xsel") == 1 then
  vim.g.clipboard = {
    name = "xsel",
    copy = {
      ["+"] = { "xsel", "--nodetach", "-i", "-b" },
      ["*"] = { "xsel", "--nodetach", "-i", "-p" },
    },
    paste = {
      ["+"] = { "xsel", "-o", "-b" },
      ["*"] = { "xsel", "-o", "-p" },
    },
    cache_enabled = 1,
  }
elseif vim.env.SSH_TTY and vim.env.SSH_TTY ~= "" then
  vim.g.clipboard = "osc52"
end
-- add yours here!

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!
