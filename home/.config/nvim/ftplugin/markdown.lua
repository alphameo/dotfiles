vim.opt_local.wrap = true
-- opt.spell = true
-- opt.conceallevel = 2

local map = vim.keymap.set
map("n", "j", "gj", { buffer = true })
map("n", "k", "gk", { buffer = true })
