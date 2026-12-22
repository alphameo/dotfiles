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
local ns = vim.api.nvim_create_namespace "my.dir.classify"
local glyph = {
  fifo = "|",
  socket = "=",
  char = "%",
  block = "#",
}
vim.api.nvim_set_decoration_provider(ns, {
  on_win = function(_, _, buf)
    return vim.bo[buf].filetype == "directory"
  end,
  on_range = function(_, _, buf, row)
    local dir = vim.api.nvim_buf_get_name(buf)
    local name = vim.api.nvim_buf_get_lines(buf, row, row + 1, true)[1]
    local path = vim.fs.joinpath(dir, (name:gsub("/$", "")))
    local stat = vim.uv.fs_lstat(path) or {}
    local exe = stat.type == "file" and bit.band(stat.mode, tonumber("111", 8)) ~= 0
    local char = glyph[stat.type] or (exe and "*")
    if char then
      vim.api.nvim_buf_set_extmark(buf, ns, row, #name, {
        virt_text = { { char, "Dimmed" } },
        virt_text_pos = "overlay",
        ephemeral = true,
      })
    end
    if stat.type == "link" then
      local target = vim.uv.fs_readlink(path) or "?"
      vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
        virt_text = { { "-> " .. target, "Dimmed" } },
        virt_text_pos = "eol",
        ephemeral = true,
      })
    end
    return row + 1
  end,
})

function _G.directory()
  if vim.v.virtnum ~= 0 then
    return "  "
  end

  local name = vim.api.nvim_buf_get_lines(0, vim.v.lnum - 1, vim.v.lnum, true)[1]

  local icon, icon_color
  if name:sub(-1) == "/" then
    icon = ""
    icon_color = "Directory"
  else
    -- use your favorite icon provider.
    local extension = vim.fs.ext(name)
    local devicons = require "nvim-web-devicons"
    icon, icon_color = devicons.get_icon(name, extension)
    if not icon then
      icon, icon_color = devicons.get_icon_by_filetype(vim.bo[0].filetype, { default = true })
    end
  end

  return table.concat {
    string.format("%%#%s#", icon_color),
    icon,
    " ",
  }
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "directory",
  callback = function()
    vim.opt_local.statuscolumn = "%{%v:lua.directory()%}"
    vim.opt_local.foldcolumn = "0"
    vim.opt_local.signcolumn = "yes:1"
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
  end,
  desc = "Display icons in statuscolumn for directory filetype",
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

-- Auto nohlsearch
vim.cmd.packadd "nohlsearch"
-- NOTE: check `vim.o.updatetime`
