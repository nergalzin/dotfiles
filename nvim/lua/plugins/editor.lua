-- Ferramentas de edição: árvore de arquivos, busca, git, parênteses automáticos.
return {
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFile" },
    dependencies = "nvim-tree/nvim-web-devicons",
    init = function()
      -- `nvim pasta/` abre a árvore
      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function(a)
          if vim.fn.isdirectory(a.file) == 1 then
            vim.cmd.cd(a.file)
            require("nvim-tree.api").tree.open()
          end
        end,
      })
    end,
    opts = {
      hijack_cursor = true,
      view = { width = 32 },
      renderer = { group_empty = true, indent_markers = { enable = true } },
      filters = { dotfiles = false, custom = { "^.git$", "node_modules" } },
      git = { ignore = false },
      on_attach = function(bufnr)
        local api = require("nvim-tree.api")
        api.config.mappings.default_on_attach(bufnr)
        local function m(k, fn, d) vim.keymap.set("n", k, fn, { buffer = bufnr, desc = d, nowait = true }) end
        -- setas: → abre pasta/arquivo, ← fecha pasta ou sobe
        m("<Right>", api.node.open.edit, "Abrir")
        m("<Left>", api.node.navigate.parent_close, "Fechar pasta")
        m("<Esc>", api.tree.close, "Fechar árvore")
      end,
    },
  },

  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons" },
    opts = {
      defaults = {
        prompt_prefix = "  ",
        selection_caret = " ",
        sorting_strategy = "ascending",
        layout_config = { prompt_position = "top" },
        file_ignore_patterns = { "^.git/", "node_modules/" },
      },
      pickers = { find_files = { hidden = true } },
    },
  },

  { "lewis6991/gitsigns.nvim", event = "BufReadPre", opts = {
    signs = { add = { text = "▎" }, change = { text = "▎" }, delete = { text = "▁" }, topdelete = { text = "▔" }, changedelete = { text = "▎" } },
  } },

  { "windwp/nvim-autopairs", event = "InsertEnter", opts = { check_ts = true } },
}
