-- General
vim.loader.enable()

vim.o.updatetime = 300
vim.o.timeoutlen = 500
vim.o.ttimeoutlen = 0

vim.o.mouse = "a"

vim.schedule(function()
  vim.o.clipboard = "unnamedplus" -- Use system clipboard
end)

-- Tools
vim.o.virtualedit = "block" -- Allow going past the end of line in visual block mode
vim.o.selection = "inclusive"
vim.o.inccommand = "split" -- Preview :substitute options
vim.o.showmatch = true
vim.o.matchtime = 2

-- System
vim.o.errorbells = false
vim.o.title = true

-- File Editing
vim.o.backup = false
vim.o.writebackup = false
vim.o.swapfile = false
vim.o.undofile = true
vim.o.undodir = os.getenv "HOME" .. "/.vim/undodir"
vim.o.confirm = true
vim.o.autoread = true
vim.o.autowrite = false
vim.o.autochdir = false
vim.opt.fileencodings = {
  "ucs-bom",
  "utf-8",
  "default",
  "latin1",
  "cp1251",
}

-- Indentation
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.expandtab = true
vim.o.smartindent = true
vim.o.autoindent = true
vim.o.breakindent = true

-- Completion
vim.o.autocomplete = false
vim.o.completeopt = "menuone,popup,noinsert,fuzzy"
vim.o.complete = "o,w,b,u"
vim.o.wildmenu = false
vim.o.wildmode = "noselect,full"
vim.o.wildoptions = "pum,fuzzy"

-- Searching
vim.o.ignorecase = true
vim.o.infercase = true
vim.o.smartcase = true
vim.o.hlsearch = true
vim.o.incsearch = true

-- UI
vim.g.have_nerd_font = true
vim.o.termguicolors = true

vim.o.cursorline = true

vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"

vim.o.scrolloff = 5
vim.o.sidescrolloff = 4

vim.o.splitkeep = "screen" -- Reduce scroll during window split
vim.o.splitbelow = true
vim.o.splitright = true

vim.o.cmdheight = 0
vim.o.showmode = true
vim.o.ruler = true
vim.o.laststatus = 3

-- Text Appearance
vim.o.conceallevel = 0

vim.o.wrap = false
vim.o.linebreak = true
vim.opt.showbreak = "↳"

vim.opt.list = false -- Show non-printing characters (glyphs)
local space = "·"
vim.opt.listchars = {
  space = space,
  multispace = space,
  lead = space,
  trail = space,
  nbsp = "°",
  eol = "↵",
  leadtab = "——→",
  tab = "——⇥",
  extends = "…",
  precedes = "…",
}

vim.opt.fillchars = {
  eob = "$", -- Character on emty lines at the end of buffer
  diff = "/",
}

-- Folding
vim.o.foldenable = false
vim.o.foldmethod = "expr"
vim.o.foldlevel = 99 -- Start with all opened folds

-- Spelling
vim.o.spelllang = "ru_ru,en_us"
vim.o.spell = false

-- Popup menu
vim.o.pumborder = "none" -- "bold" | "double" | "none" | "rounded" | "shadow" | "single" | "solid"
vim.o.pumheight = 10
vim.o.pumwidth = 15
vim.o.pummaxwidth = 0
vim.o.pumblend = 0
vim.o.winblend = 0
vim.o.winborder = "none"

-- Finders
vim.opt.grepprg = "rg --vimgrep --smart-case --hidden"
vim.opt.grepformat = "%f:%l:%c:%m"

local ignore_patterns = {
  "node_modules",
  "%.git",
  "%.cache",
  "dist",
  "build",
  "%.tmp",
  "%.log",
}
function _G.native_find(text, _)
  local files = vim.fn.glob("**/*", true, true)
  local result = {}
  for _, f in ipairs(files) do
    if vim.fn.isdirectory(f) == 0 then
      local skip = false
      for _, pat in ipairs(ignore_patterns) do
        if f:match(pat) then
          skip = true
          break
        end
      end
      if not skip then
        result[#result + 1] = f
      end
    end
  end
  return vim.fn.matchfuzzy(result, text)
end
vim.opt.findfunc = "v:lua.native_find"

-- Netrw
vim.g.netrw_liststyle = 3 -- tree view
vim.g.netrw_banner = 0 -- hide the top banner
vim.g.netrw_winsize = 25 -- fix the left split width
vim.g.netrw_browse_split = 0 -- open files in the previous window
vim.g.netrw_altfile = 1 -- keep the alternate file correct
vim.g.netrw_keepdir = 0 -- keep the current directory and the browsing directory synced
vim.g.netrw_localcopydircmd = "cp -r" -- enable recursive copy of directories

-- UI2
require("vim._core.ui2").enable {
  enable = true,
  msg = {
    targets = {
      [""] = "msg",
      empty = "cmd",
      bufwrite = "msg",
      confirm = "cmd",
      emsg = "pager",
      echo = "msg",
      echomsg = "msg",
      echoerr = "pager",
      completion = "cmd",
      list_cmd = "pager",
      lua_error = "pager",
      lua_print = "msg",
      progress = "pager",
      rpc_error = "pager",
      quickfix = "msg",
      search_cmd = "cmd",
      search_count = "cmd",
      shell_cmd = "pager",
      shell_err = "pager",
      shell_out = "pager",
      shell_ret = "msg",
      undo = "msg",
      verbose = "pager",
      wildlist = "cmd",
      wmsg = "msg",
      typed_cmd = "cmd",
    },
    dialog = { height = 0.5 }, -- Maximum height.
    msg = { height = 0.5 }, -- Maximum height
    pager = { height = 0.5 },
  },
}
