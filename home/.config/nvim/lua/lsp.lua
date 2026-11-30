---------------
-- Functions --
---------------
local toggle_lsp = function(name)
  if not vim.lsp.config[name] then
    vim.notify("LSP " .. name .. " not found", vim.log.levels.ERROR)
    return
  end

  local bufnr = vim.api.nvim_get_current_buf()

  for _, client in ipairs(vim.lsp.get_clients { bufnr = bufnr }) do
    if client.name == name then
      client:stop()
      vim.notify("LSP " .. name .. " disabled")
      return
    end
  end

  vim.lsp.enable(name)
  vim.notify("LSP " .. name .. " enabled")
end

-------------------
-- Main settings --
-------------------
local M = {}
local lsp_b = vim.lsp.buf
M.actions = {
  def = lsp_b.definition,
  decl = lsp_b.declaration,
  impl = lsp_b.implementation,
  ref = lsp_b.references,
  type_def = lsp_b.type_definition,
  doc_symb = lsp_b.document_symbol,
  wsp_symb = lsp_b.workspace_symbol,
  in_calls = lsp_b.incoming_calls,
  out_calls = lsp_b.outgoing_calls,
  formatexpr = vim.lsp.formatexpr,
}

local function setup_mappings()
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("UserLspConfig", {}),
    callback = function(args)
      local map = vim.keymap.set
      local opts = function(desc)
        return { buffer = args.buf, desc = desc }
      end

      map("n", "grD", M.actions.decl, opts "vim.lsp.buf.declaration()")
      map("n", "grd", M.actions.def, opts "vim.lsp.buf.definition()")

      map("n", "gri", M.actions.impl, opts "vim.lsp.buf.implementation()")
      map("n", "grr", M.actions.ref, opts "vim.lsp.buf.references()")
      map("n", "grt", M.actions.type_def, opts "vim.lsp.buf.type_definition()")

      map("n", "gO", M.actions.doc_symb, opts "vim.lsp.buf.document_symbol()")
      map("n", "go", M.actions.wsp_symb, opts "vim.lsp.buf.workspace_symbol()")

      map("n", "grc", M.actions.in_calls, opts "vim.lsp.buf.incoming_calls()")
      map("n", "grC", M.actions.out_calls, opts "vim.lsp.buf.outgoing_calls()")

      map("n", "grg", function()
        toggle_lsp "harper_ls"
      end, opts "Toggle Grammar Checks")

      local lsp = vim.lsp
      map("n", "\\h", function()
        lsp.inlay_hint.enable(not lsp.inlay_hint.is_enabled(), { 0 })
      end, opts "Toggle Inlay Hints")

      if lsp.inlay_hint then
        lsp.inlay_hint.enable(true, { 0 })
      end
    end,
  })
end

local function setup_builtin_cmp()
  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if client ~= nil and client:supports_method "textDocument/completion" then
        vim.lsp.completion.enable(true, client.id, args.buf, {
          autotrigger = false,
        })
      end
    end,
    desc = "Built-in completion",
  })
  vim.api.nvim_create_autocmd("InsertCharPre", {
    callback = function()
      if vim.fn.pumvisible() == 1 or vim.fn.state "m" == "m" then
        return
      end

      require("utils").show_cmp()
    end,
    desc = "Built-in autocompletion",
  })
  vim.api.nvim_create_autocmd("CmdlineChanged", {
    callback = function()
      vim.fn.wildtrigger()
    end,
  })
end

local function setup_python()
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp_attach_disable_ruff_hover", { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if client == nil then
        return
      end
      if client.name == "ruff" then
        -- Disable hover in favor of Pyright/Basedpyright
        client.server_capabilities.hoverProvider = false
      end
    end,
    desc = "LSP: Disable hover capability from Ruff",
  })
end

local custom_capabilities = {
  textDocument = {
    completion = {
      completionItem = {
        snippetSupport = false, -- autofill func placeholders
        labelDetailSupport = false, -- disable params in cmp window
      },
    },
  },
  -- workspace = {
  --   didChangeWatchedFiles = {
  --     dynamicRegistration = false,
  --   },
  -- },
}

-- local capabilities = vim.lsp.protocol.make_client_capabilities()
-- local capabilities = require("mini.completion").get_lsp_capabilities()
-- vim.tbl_deep_extend("force", capabilities, custom_capabilities)

local capabilities = require("blink.cmp").get_lsp_capabilities(custom_capabilities) or custom_capabilities

local global_cfg = {
  -- INFO: check default: lua print(vim.inspect(vim.lsp.protocol.make_client_capabilities()))
  capabilities = capabilities,
}

local java_init_cfg = {
  root_dir = vim.fs.root(0, { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }),
  settings = {
    java = {
      -- TODO: path to the main java version (JDK 17 or higher)
      home = "/usr/lib/jvm/java-26-openjdk",

      configuration = {
        updateBuildConfiguration = "interactive",
        runtimes = {
          {
            name = "JavaSE-8",
            path = "/usr/lib/jvm/java-8-openjdk",
          },
          {
            name = "JavaSE-21",
            path = "/usr/lib/jvm/java-21-openjdk",
          },
          {
            name = "JavaSE-26",
            path = "/usr/lib/jvm/java-26-openjdk",
          },
        },
      },
      format = {
        enabled = true,
        settings = {
          -- url = "https://github.com/google/styleguide/blob/gh-pages/intellij-java-google-style.xml",
          -- path = "$HOME/.config/java/intellij-java-google-style.xml",
          -- url = "https://github.com/google/styleguide/blob/gh-pages/eclipse-java-google-style.xml",
          -- path = "$HOME/.config/java/eclipse-java-google-style.xml",
          path = "$JAVA_STYLE_DEFAULT_CONFIG",
          profile = "GoogleStyle",
        },
      },
      eclipse = { downloadSources = true },
      maven = { downloadSources = true },
      signatureHelp = { enabled = true },
      contentProvider = { preferred = "fernflower" },
      saveActions = { organizeImports = true },
      completion = {
        favoriteStaticMembers = {
          "org.hamcrest.MatcherAssert.assertThat",
          "org.hamcrest.Matchers.*",
          "org.hamcrest.CoreMatchers.*",
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
          "org.mockito.Mockito.*",
        },
        filteredTypes = {
          "com.sun.*",
          "io.micrometer.shaded.*",
          "java.awt.*",
          "jdk.*",
          "sun.*",
        },
        importOrder = {
          "java",
          "javax",
          "com",
          "org",
        },
      },
      sources = {
        organizeImports = {
          starThreshold = 9999,
          staticStarThreshold = 9999,
        },
      },
      codeGeneration = {
        toString = { template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}" },
        hashCodeEquals = { useJava7Objects = true },
        useBlocks = true,
      },
      implementationsCodeLens = { enabled = true },
      referencesCodeLens = { enabled = true },
      inlayHints = {
        parameterNames = { enabled = "all" },
      },
      references = { includeDecompiledSources = true },
    },
  },
  -- capabilities = vim.lsp.protocol.make_client_capabilities(),
  capabilities = global_cfg.capabilities,
  flags = { allow_incremental_sync = true },
}

local setup_java = function()
  vim.lsp.config("jdtls", java_init_cfg)
end

M.start_or_attach_java = function()
  local jdtls = require "jdtls"
  local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
  local workspace_dir = vim.env.HOME .. "/jdtls-workspace/" .. project_name

  local bundles = {
    vim.fn.glob(
      vim.env.HOME .. "/.local/share/nvim/mason/share/java-debug-adapter/com.microsoft.java.debug.plugin.jar"
    ),
  }

  vim.list_extend(
    bundles,
    vim.split(vim.fn.glob(vim.env.HOME .. "/.local/share/nvim/mason/share/java-test/*.jar", true), "\n")
  )

  local config = {
    cmd = {
      "java",
      "-Declipse.application=org.eclipse.jdt.ls.core.id1",
      "-Dosgi.bundles.defaultStartLevel=4",
      "-Declipse.product=org.eclipse.jdt.ls.core.product",
      "-Dlog.protocol=true",
      "-Dlog.level=ALL",
      "-Xmx1g",
      -- "-Xmx4g",
      "--add-modules=ALL-SYSTEM",
      "--add-opens",
      "java.base/java.util=ALL-UNNAMED",
      "--add-opens",
      "java.base/java.lang=ALL-UNNAMED",
      "-javaagent:" .. vim.env.HOME .. "/.local/share/nvim/mason/share/jdtls/lombok.jar",

      "-jar",
      vim.env.HOME .. "/.local/share/nvim/mason/share/jdtls/plugins/org.eclipse.equinox.launcher.jar",
      -- TODO: jdtls subdirectory for the OS (config_linux, config_mac, config_win, etc)
      "-configuration",
      vim.env.HOME .. "/.local/share/nvim/mason/packages/jdtls/config_linux",
      "-data",
      workspace_dir,
    },
    settings = {
      java = {
        extendedClientCapabilities = jdtls.extendedClientCapabilities,
      },
    },
    init_options = { bundles = bundles },
    on_attach = function()
      jdtls.setup_dap { hotcodereplace = "auto" }
      require("jdtls.dap").setup_dap_main_class_configs()
    end,
  }
  local extended_cfg = vim.tbl_deep_extend("force", java_init_cfg, config)

  jdtls.start_or_attach(extended_cfg)
end

------------
-- Setups --
------------
local lsp_list_enable = {
  "bashls",
  "fish-lsp",
  "clangd",
  "neocmake",
  "cssls",
  "css_variables",
  "cssmodules_ls",
  "dockerls",
  "docker_compose_language_service",
  "emmet_language_server",
  "golangci_lint_ls",
  "gopls",
  "helm_ls",
  "html",
  "hyprls",
  "jsonls",
  "kotlin_lsp",
  "lua_ls",
  "marksman",
  "ruff",
  -- "pyright",
  "basedpyright",
  "rust_analyzer",
  -- "sqlls",
  "taplo",
  "tailwindcss",
  "texlab",
  "ts_ls",
  "tinymist",
  -- "vtsls",
  -- "denols",
  "lemminx",
  "yamlls",
}

local lsp_list_cfg = {
  "roslyn",
  unpack(lsp_list_enable),
}

local function setup_cmds()
  vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", {})

  local cmp = { "harper_ls", unpack(lsp_list_cfg) }
  vim.api.nvim_create_user_command("LspToggle", function(opts)
    local name = opts.args
    toggle_lsp(name)
  end, {
    nargs = 1,
    complete = function()
      return cmp
    end,
    desc = "Toggle an LSP server",
  })
end

M.setup = function()
  -- vim.lsp.config("*", global_cfg)
  for _, lsp in ipairs(lsp_list_cfg) do
    vim.lsp.config(lsp, global_cfg)
  end

  vim.lsp.enable(lsp_list_enable)

  setup_java()
  setup_python()
  setup_mappings()
  -- setup_builtin_cmp()
  setup_cmds()
end

return M
