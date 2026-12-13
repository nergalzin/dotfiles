-- Linguagens: realce de sintaxe (treesitter), servidores LSP (erros, sugestões) e autocompletar.
-- Para adicionar uma linguagem: coloque o nome em `ensure_installed` abaixo
-- (nomes em :Mason), ou abra :Mason e aperte `i` sobre o servidor desejado.
local servers = {
  "lua_ls", "pyright", "ts_ls", "html", "cssls", "jsonls", "yamlls",
  "bashls", "clangd", "rust_analyzer", "marksman",
}

local parsers = {
  "lua", "vim", "vimdoc", "query", "python", "javascript", "typescript", "tsx", "html", "css", "json",
  "yaml", "toml", "bash", "fish", "c", "cpp", "rust", "go", "java", "c_sharp", "php", "ruby", "sql",
  "markdown", "markdown_inline", "regex", "diff", "dockerfile", "gitcommit", "gitignore", "ini",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup()
      -- compilar parsers precisa do `tree-sitter` (pacote tree-sitter-cli) e de um compilador C
      if vim.fn.executable("tree-sitter") == 1 and vim.fn.executable("cc") == 1 then ts.install(parsers) end
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(a) pcall(vim.treesitter.start, a.buf) end,
      })
    end,
  },

  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate" },
    opts = { ui = { border = "rounded" } },
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      require("mason").setup({ ui = { border = "rounded" } })
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false }, telemetry = { enable = false } } },
      })
      require("mason-lspconfig").setup({ ensure_installed = servers, automatic_enable = true })
    end,
  },

  {
    "saghen/blink.cmp",
    version = "1.*",
    event = "InsertEnter",
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      -- ↑/↓ escolhem a sugestão QUANDO a lista está aberta; senão movem o cursor normalmente.
      keymap = {
        preset = "none",
        ["<Up>"] = { "select_prev", "fallback" },
        ["<Down>"] = { "select_next", "fallback" },
        ["<CR>"] = { "accept", "fallback" },          -- Enter só aceita se você escolheu algo
        ["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "snippet_backward", "fallback" },
        ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
        ["<Esc>"] = { "hide", "fallback" },
      },
      completion = {
        list = { selection = { preselect = false, auto_insert = false } },
        menu = { border = "rounded" },
        documentation = { auto_show = true, auto_show_delay_ms = 300, window = { border = "rounded" } },
      },
      signature = { enabled = true, window = { border = "rounded" } },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },
}
