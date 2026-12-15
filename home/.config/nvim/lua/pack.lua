local map = vim.keymap.set
local cmd = vim.api.nvim_create_user_command

cmd("Pack", function()
  vim.pack.update(nil, { offline = true })
end, { desc = "vim.pack.update" })

cmd("PackUpdate", function()
  vim.pack.update()
end, { desc = "vim.pack.update" })

-- Undotree
vim.cmd.packadd "nvim.undotree"
map({ "n" }, "<leader>u", ":Undotree<CR>", { silent = true, desc = "Undotree" })

-- Difftool
vim.cmd.packadd "nvim.difftool"
vim.opt.diffopt:append "linematch:60"
map("n", "<leader>DA", ":diffthis<CR>", { silent = true, desc = "Diff Add" })
map("n", "<leader>DR", ":diffoff<CR>", { silent = true, desc = "Diff Remove" })
map("n", "<leader>DO", ":diffoff!<CR>", { silent = true, desc = "Diff Off" })
map("n", "<leader>DU", ":diffupdate<CR>", { silent = true, desc = "Diff Update" })
map({ "n", "v" }, "<leader>DP", ":diffput<CR>", { silent = true, desc = "Diff Put" })
map({ "n", "v" }, "<leader>DG", ":diffget<CR>", { silent = true, desc = "Diff Get" })

-- Netrw
-- vim.cmd.packadd "netrw"
-- vim.g.netrw_liststyle = 3 -- tree view
-- vim.g.netrw_banner = 0 -- hide the top banner
-- vim.g.netrw_winsize = 25 -- fix the left split width
-- vim.g.netrw_browse_split = 0 -- open files in the previous window
-- vim.g.netrw_altfile = 1 -- keep the alternate file correct
-- vim.g.netrw_keepdir = 0 -- keep the current directory and the browsing directory synced
-- vim.g.netrw_localcopydircmd = "cp -r" -- enable recursive copy of directories
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = "netrw",
--   callback = function()
--     vim.keymap.set("n", "%", function()
--       local fname = vim.fn.input "Enter filename: "
--       if fname == "" then
--         return
--       end
--
--       local dir = vim.b.netrw_curdir or vim.fn.getcwd()
--       local path = dir .. "/" .. fname
--
--       if vim.fn.filereadable(path) == 1 or vim.fn.isdirectory(path) == 1 then
--         vim.notify("Already exists: " .. fname, vim.log.levels.WARN)
--         return
--       end
--
--       if fname:match "/$" then
--         vim.fn.mkdir(path, "p")
--         vim.cmd "edit"
--       else
--         local f = io.open(path, "w")
--         if not f then
--           vim.notify("Failed to create: " .. fname, vim.log.levels.ERROR)
--           return
--         end
--         f:close()
--
--         local escaped = vim.fn.fnameescape(path)
--         if vim.fn.winnr "#" == 0 then
--           vim.cmd("edit " .. escaped)
--         else
--           vim.cmd "wincmd p"
--           vim.cmd("edit " .. escaped)
--         end
--       end
--     end, { buffer = true, silent = true, noremap = true, desc = "Create file in previous window" })
--   end,
--   desc = "netrw's built-in `%` opens new files in the netrw window instead of respecting `netrw_browse_split`",
-- })
-- map("n", "<leader>e", ":Lexplore<CR>", { silent = true, desc = "File Tree" }) -- enable if not using external explorer
-- map("n", "<leader>E", ":Explore<CR>", { silent = true, desc = "Explorer" })

-- dir.lua
vim.api.nvim_create_autocmd("FileType", {
  pattern = "directory",
  callback = function()
    vim.opt_local.bufhidden = "delete"
  end,
  desc = "Delete directory buffer on exit",
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "directory",
  callback = function()
    map("n", "h", "<Plug>(nvim-dir-up)", { buffer = true, silent = true, desc = "dir.lua cd .." })
    map("n", "l", "<Plug>(nvim-dir-open)", { buffer = true, silent = true, desc = "dir.lua split" })
    map("n", "<C-w>s", "<Plug>(nvim-dir-split)", { buffer = true, silent = true, desc = "dir.lua open split" })
    map("n", "<C-w>v", "<Plug>(nvim-dir-split)", { buffer = true, silent = true, desc = "dir.lua open vsplit" })
  end,
  desc = "Set per mappings for directory filetype",
})
