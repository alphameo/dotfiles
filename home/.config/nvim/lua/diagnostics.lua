local M = {}
M.icons = {
  Error = " ",
  Warn = " ",
  Hint = "󰌵 ",
  Info = " ",
}

local signs = {
  text = {},
  numhl = {},
  texthl = {},
}

for type, icon in pairs(M.icons) do
  local hl = "DiagnosticSign" .. type
  local severity = vim.diagnostic.severity[string.upper(type)]

  signs.text[severity] = icon
  signs.numhl[severity] = hl
  signs.texthl[severity] = hl
end

local virt_text = {
  current_line = nil,
  source = true,
  spacing = 0,
  hl_mode = "replace",
  virt_text_pos = "eol",
}

local virt_lines = {
  current_line = true,
}

vim.diagnostic.config {
  underline = true,
  virtual_text = virt_text,
  virtual_lines = false,
  float = {
    source = "if_many",
    border = "rounded",
  },
  signs = signs,
  update_in_insert = false,
  severity_sort = true,
  jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
}

M.toggle_virtual = function()
  if vim.diagnostic.config().virtual_lines then
    virt_text.current_line = nil
    vim.diagnostic.config {
      virtual_text = virt_text,
      virtual_lines = false,
    }
    vim.notify("Diagnostics: Virtual Text", vim.log.levels.WARN)
  else
    virt_text.current_line = false
    vim.diagnostic.config {
      virtual_text = virt_text,
      virtual_lines = virt_lines,
    }
    vim.notify("Diagnostics: Virtual Lines", vim.log.levels.INFO)
  end
end

M.refresh = function()
  for _, client in ipairs(vim.lsp.get_clients()) do
    if client:supports_method "workspace/diagnostic" then
      vim.lsp.buf.workspace_diagnostics { client_id = client.id }
    else
      vim.diagnostic.reset(nil, 0)
      vim.cmd "checktime"
    end
  end
  vim.notify("Diagnostics refreshed", vim.log.levels.INFO)
end

return M
