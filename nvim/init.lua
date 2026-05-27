-- This is my vimrc. There are many like it, but this one is mine.
-- Without me, my vimrc is useless. Without my vimrc, I am useless.

-- Automatically start an RPC server matching the current tmux pane ID
if vim.env.TMUX_PANE then
  -- Strip the '%' character from the tmux pane ID for a clean file path
  local pipe_path = string.format("/tmp/nvim-%s.pipe", vim.env.TMUX_PANE:gsub("%%", ""))
  vim.fn.serverstart(pipe_path)
end

-- bootstrap lazy.nvim, LazyVim and your plugins

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})

require("config.lazy")
