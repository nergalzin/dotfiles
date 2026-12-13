-- Aparência: ícones, barra de status, abas, tela inicial, guias de indentação.
return {
  { "nvim-tree/nvim-web-devicons", lazy = true },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    config = function()
      require("config.colors").on_apply(function(c)
        local function mode(bg) return {
          a = { fg = c.on_primary, bg = bg, gui = "bold" },
          b = { fg = c.on_surface, bg = c.surface_container_high },
          c = { fg = c.on_surface_variant, bg = c.surface_container },
        } end
        local theme = {
          normal = mode(c.primary), insert = mode(c.secondary), visual = mode(c.tertiary),
          replace = mode(c.error), command = mode(c.primary_fixed_dim),
          inactive = { a = { fg = c.outline, bg = c.surface_container }, b = { fg = c.outline, bg = c.surface_container }, c = { fg = c.outline, bg = c.surface_container } },
        }
        theme.insert.a.fg = c.on_secondary
        theme.visual.a.fg = c.on_tertiary
        theme.replace.a.fg = c.on_error
        require("lualine").setup({
          options = { theme = theme, globalstatus = true, section_separators = "", component_separators = "│",
            disabled_filetypes = { statusline = { "alpha" } } },
          sections = {
            lualine_a = { "mode" },
            lualine_b = { "branch", "diff" },
            lualine_c = { { "filename", path = 1 } },
            lualine_x = { "diagnostics", "filetype" },
            lualine_y = { "progress" },
            lualine_z = { "location" },
          },
        })
      end)
    end,
  },

  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      require("config.colors").on_apply(function(c)
        local function h(fg, bg, extra) return vim.tbl_extend("force", { fg = fg, bg = bg }, extra or {}) end
        local idle, sel = c.surface_container_low, c.background
        local hl = {}
        for _, g in ipairs({ "fill", "background", "tab", "close_button", "buffer_visible", "close_button_visible",
          "numbers", "numbers_visible", "diagnostic", "diagnostic_visible", "hint", "hint_visible", "info", "info_visible",
          "warning", "warning_visible", "error", "error_visible", "modified", "modified_visible", "duplicate",
          "duplicate_visible", "separator", "separator_visible", "indicator_visible", "pick", "pick_visible" }) do
          hl[g] = h(c.outline, idle)
        end
        hl.fill = h(c.outline, idle)
        hl.separator = h(idle, idle); hl.separator_visible = h(idle, idle); hl.separator_selected = h(idle, sel)
        for _, g in ipairs({ "buffer_selected", "close_button_selected", "numbers_selected", "diagnostic_selected",
          "hint_selected", "info_selected", "warning_selected", "error_selected", "duplicate_selected", "pick_selected" }) do
          hl[g] = h(c.on_surface, sel, { bold = true, italic = false })
        end
        hl.modified = h(c.warn, idle); hl.modified_visible = h(c.warn, idle); hl.modified_selected = h(c.warn, sel)
        hl.indicator_selected = h(c.primary, sel)
        require("bufferline").setup({
          options = {
            separator_style = "thin", diagnostics = "nvim_lsp", always_show_bufferline = false,
            offsets = { { filetype = "NvimTree", text = " Arquivos", highlight = "Directory", separator = true } },
            close_command = "bdelete! %d",
          },
          highlights = hl,
        })
      end)
    end,
  },

  {
    "goolord/alpha-nvim",
    event = "VimEnter",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      local dash = require("alpha.themes.dashboard")
      dash.section.header.val = {
        "  _   _                 _           ",
        " | \\ | | ___  _____   _(_)_ __ ___  ",
        " |  \\| |/ _ \\/ _ \\ \\ / / | '_ ` _ \\ ",
        " | |\\  |  __/ (_) \\ V /| | | | | | |",
        " |_| \\_|\\___|\\___/ \\_/ |_|_| |_| |_|",
      }
      dash.section.header.opts.hl = "AlphaHeader"
      local function b(key, label, cmd)
        local btn = dash.button(key, label, cmd)
        btn.opts.hl = "AlphaButtons"; btn.opts.hl_shortcut = "AlphaShortcut"
        return btn
      end
      dash.section.buttons.val = {
        b("n", "  Novo arquivo", "<cmd>enew | startinsert<CR>"),
        b("p", "  Procurar arquivo      Ctrl+P", "<cmd>Telescope find_files<CR>"),
        b("r", "  Arquivos recentes", "<cmd>Telescope oldfiles<CR>"),
        b("b", "  Árvore de arquivos    Ctrl+B", "<cmd>NvimTreeToggle<CR>"),
        b("h", "  Ajuda e atalhos       F1", function() require("config.cheatsheet").toggle() end),
        b("m", "  Instalar linguagens", "<cmd>Mason<CR>"),
        b("q", "  Sair                  Ctrl+Q", "<cmd>quit<CR>"),
      }
      dash.section.footer.val = "Setas movem o cursor · Enter escolhe · F1 mostra todos os atalhos"
      dash.section.footer.opts.hl = "AlphaFooter"
      dash.opts.opts.noautocmd = true
      require("alpha").setup(dash.opts)
    end,
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = "BufReadPost",
    opts = { indent = { char = "│" }, scope = { show_start = false, show_end = false } },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      delay = 400,
      spec = {
        { "<leader>f", group = "Procurar" },
      },
    },
  },
}
