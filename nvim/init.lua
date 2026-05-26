-- This is my vimrc. There are many like it, but this one is mine.
-- Without me, my vimrc is useless. Without my vimrc, I am useless.

-- bootstrap lazy.nvim, LazyVim and your plugins

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})

require("config.lazy")
