local cmd = vim.api.nvim_create_user_command

------------------AUTOCMDS------------------

-- vim.api.nvim_create_autocmd("BufWinEnter", {
--   group = vim.api.nvim_create_augroup("last-cursor-place", {}),
--   pattern = "*",
--   command = 'silent! normal! g`"zz',
--   desc = "Return cursor to where it was last time closing the file",
-- })
vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("last-cursor-place", {}),
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      vim.api.nvim_win_set_cursor(0, mark)
      -- defer centering slightly so it's applied after render
      vim.schedule(function()
        vim.cmd "silent! normal! zz"
      end)
    end
  end,
  desc = "Return cursor to where it was last time closing the file",
})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  pattern = "*",
  callback = function()
    vim.hl.hl_op { higroup = "Visual", timeout = 200 }
  end,
  desc = "Highlight yanked text",
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "help",
  command = "wincmd L",
  desc = "Open HELP in vertical split",
})

vim.api.nvim_create_autocmd("VimResized", {
  command = "wincmd =",
  desc = "Auto-resize splits on terminal window resizing",
})

------------------USERCMDS------------------
local utils = require "utils"
cmd("Indent", utils.set_indent, { nargs = 1, desc = "Set Indent Width" })

local diagnostics = require "diagnostics"
cmd("DiagnosticsRefresh", diagnostics.refresh, { desc = "Refresh Diagnostics" })
