local map = vim.keymap.set
local easy = vim.g.easy_mode

-- ---------- Atalhos "de editor normal" (modo fácil) ----------
if easy then
  -- Salvar / sair
  map({ "n", "i" }, "<C-s>", "<cmd>write<CR>", { desc = "Salvar" })
  map({ "v", "s" }, "<C-s>", "<Esc><cmd>write<CR>", { desc = "Salvar" })
  map({ "n", "i", "v", "s" }, "<C-q>", "<cmd>confirm quit<CR>", { desc = "Sair" })
  -- Desfazer / refazer
  map({ "n", "i" }, "<C-z>", "<cmd>undo<CR>", { desc = "Desfazer" })
  map({ "n", "i" }, "<C-y>", "<cmd>redo<CR>", { desc = "Refazer" })
  -- Selecionar tudo
  map({ "n", "i", "v" }, "<C-a>", "<Esc>ggVG", { desc = "Selecionar tudo" })
  -- Copiar / recortar / colar
  map({ "x", "s" }, "<C-c>", '"+y<Esc>', { desc = "Copiar" })
  map({ "x", "s" }, "<C-x>", '"+d', { desc = "Recortar" })
  map("i", "<C-v>", "<C-r>+", { desc = "Colar" })
  -- Comentar linha (Ctrl+/)
  map("n", "<C-/>", "gcc", { remap = true, desc = "Comentar linha" })
  map("i", "<C-/>", "<Esc>gcca", { remap = true, desc = "Comentar linha" })
  map({ "x", "s" }, "<C-/>", "gc", { remap = true, desc = "Comentar seleção" })
  map("n", "<C-_>", "gcc", { remap = true })
  map("i", "<C-_>", "<Esc>gcca", { remap = true })
  map({ "x", "s" }, "<C-_>", "gc", { remap = true })
  -- Mover linha para cima/baixo (Alt + ↑/↓)
  map("n", "<A-Up>", "<cmd>m .-2<CR>==", { desc = "Mover linha para cima" })
  map("n", "<A-Down>", "<cmd>m .+1<CR>==", { desc = "Mover linha para baixo" })
  map("i", "<A-Up>", "<Esc><cmd>m .-2<CR>==gi", { desc = "Mover linha para cima" })
  map("i", "<A-Down>", "<Esc><cmd>m .+1<CR>==gi", { desc = "Mover linha para baixo" })
  map("x", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Mover seleção para cima" })
  map("x", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Mover seleção para baixo" })
  -- Ctrl + setas: pular palavra (já é padrão), Home/End funcionam.
  -- Alt + ←/→: trocar de aba
  map({ "n", "i" }, "<A-Right>", "<cmd>bnext<CR>", { desc = "Próximo arquivo" })
  map({ "n", "i" }, "<A-Left>", "<cmd>bprevious<CR>", { desc = "Arquivo anterior" })
  map({ "n", "i" }, "<A-w>", "<cmd>bdelete<CR>", { desc = "Fechar arquivo" })
end

-- ---------- Funcionam em qualquer modo ----------
map({ "n", "i" }, "<F1>", function() require("config.cheatsheet").toggle() end, { desc = "Ajuda / atalhos" })
map({ "n", "i", "v" }, "<C-b>", "<cmd>NvimTreeToggle<CR>", { desc = "Mostrar/ocultar arquivos" })
map({ "n", "i", "v" }, "<C-p>", "<cmd>Telescope find_files<CR>", { desc = "Procurar arquivo" })
map({ "n", "i", "v" }, "<C-S-f>", "<cmd>Telescope live_grep<CR>", { desc = "Buscar em todos os arquivos" })
map({ "n", "i" }, "<C-f>", "<Esc>/", { desc = "Buscar no arquivo" })

-- Esc também limpa o destaque de busca
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Limpar busca" })

-- ---------- Atalhos com <espaço> (modo normal) ----------
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Salvar" })
map("n", "<leader>q", "<cmd>confirm quit<CR>", { desc = "Sair" })
map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Arquivos (árvore)" })
map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Procurar arquivo" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Buscar texto no projeto" })
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Arquivos abertos" })
map("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>", { desc = "Arquivos recentes" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Ajuda do Neovim" })
map("n", "<leader>m", "<cmd>Mason<CR>", { desc = "Instalar linguagens (Mason)" })
map("n", "<leader>l", "<cmd>Lazy<CR>", { desc = "Plugins (Lazy)" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Ver erro desta linha" })
map("n", "<leader>?", function() require("config.cheatsheet").toggle() end, { desc = "Ajuda / atalhos" })

-- Janelas divididas: Ctrl + Alt + setas
map("n", "<C-A-Left>", "<C-w>h", { desc = "Janela à esquerda" })
map("n", "<C-A-Right>", "<C-w>l", { desc = "Janela à direita" })
map("n", "<C-A-Up>", "<C-w>k", { desc = "Janela acima" })
map("n", "<C-A-Down>", "<C-w>j", { desc = "Janela abaixo" })

-- Atalhos de código (ligados quando um servidor de linguagem anexa ao arquivo)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(a)
    local function m(keys, fn, desc, modes)
      map(modes or "n", keys, fn, { buffer = a.buf, desc = desc })
    end
    m("gd", vim.lsp.buf.definition, "Ir para definição")
    m("gr", vim.lsp.buf.references, "Ver usos")
    m("K", vim.lsp.buf.hover, "Documentação")
    m("<F2>", vim.lsp.buf.rename, "Renomear", { "n", "i" })
    m("<F3>", vim.lsp.buf.code_action, "Ações de código / correções", { "n", "i" })
    m("<F4>", function() vim.lsp.buf.format({ async = true }) end, "Formatar arquivo", { "n", "i" })
    m("<F8>", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Próximo erro", { "n", "i" })
    m("<S-F8>", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Erro anterior", { "n", "i" })
  end,
})
vim.diagnostic.config({
  virtual_text = { prefix = "●" },
  severity_sort = true,
  float = { border = "rounded" },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.INFO] = "",
      [vim.diagnostic.severity.HINT] = "",
    },
  },
})
