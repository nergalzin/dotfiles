-- ============================================================
--  Neovim para iniciantes  —  tudo em português, setas funcionam.
--  Arquivos:
--    lua/config/options.lua   -> opções gerais (edite aqui os números/tabs)
--    lua/config/keymaps.lua   -> atalhos de teclado
--    lua/config/colors.lua    -> cores (seguem o Matugen/papel de parede)
--    lua/config/cheatsheet.lua-> a janela de ajuda (tecla F1)
--    lua/plugins/*.lua        -> plugins (instalados sozinhos pelo lazy.nvim)
-- ============================================================

-- Modo fácil: abre arquivos já em modo de digitação, Ctrl+S salva, etc.
-- Se quiser o Vim "raiz" (começar em modo normal), troque para false.
vim.g.easy_mode = true

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")

-- Instala o gerenciador de plugins na primeira vez (precisa de internet + git).
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
  install = { colorscheme = { "matugen" } },
  checker = { enabled = false },
  change_detection = { notify = false },
  ui = { border = "rounded" },
})

-- Cores do Matugen (depois dos plugins para sobrescrever os temas deles).
require("config.colors").setup()
