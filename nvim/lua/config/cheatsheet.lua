-- Janela de ajuda (F1). Fecha com Esc, q ou F1.
local M = {}

local lines = {
  "  ATALHOS  (F1 ou Esc para fechar)",
  "",
  "  ESCREVER",
  "    ← ↑ → ↓            mover o cursor        Home / End   início / fim da linha",
  "    Ctrl + ← / →       pular de palavra      Shift + setas  selecionar",
  "    Ctrl + S           salvar                Ctrl + Q     sair",
  "    Ctrl + Z / Y       desfazer / refazer    Ctrl + A     selecionar tudo",
  "    Ctrl + C / X / V   copiar / recortar / colar",
  "    Ctrl + /           comentar linha        Alt + ↑ / ↓  mover linha",
  "    Ctrl + F           buscar no arquivo     Enter        próxima ocorrência",
  "",
  "  ARQUIVOS",
  "    Ctrl + B           árvore de arquivos    (→ abre, ← fecha, Enter abre arquivo)",
  "    Ctrl + P           procurar arquivo      Ctrl + Shift + F  buscar em tudo",
  "    Alt + ← / →        trocar de aba         Alt + W      fechar aba",
  "",
  "  CÓDIGO  (quando a linguagem tem suporte)",
  "    F2 renomear   F3 correções   F4 formatar   F8 próximo erro",
  "    gd ir à definição   K documentação   Ctrl + Espaço  sugestões",
  "    ↑ ↓ + Enter escolhem sugestão",
  "",
  "  MODOS  (Esc sai do modo de digitação)",
  "    i  voltar a digitar    :w  salvar    :q  sair    :q!  sair sem salvar",
  "    <espaço> em modo normal mostra um menu com todos os atalhos extras",
  "    <espaço>m  instalar suporte a mais linguagens (Mason)",
  "    :Tutor     tutorial oficial do Vim (em inglês)",
}

local win, buf

function M.toggle()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
    win = nil
    return
  end
  buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  local width = 0
  for _, l in ipairs(lines) do width = math.max(width, vim.fn.strdisplaywidth(l)) end
  width = math.min(width + 3, vim.o.columns - 4)
  local height = math.min(#lines + 1, vim.o.lines - 4)
  win = vim.api.nvim_open_win(buf, true, {
    relative = "editor", style = "minimal", border = "rounded",
    width = width, height = height,
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    title = " Ajuda ", title_pos = "center",
  })
  local ns = vim.api.nvim_create_namespace("cheatsheet")
  for i, l in ipairs(lines) do
    if l:match("%S") and not l:match("%l") or i == 1 then
      vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, { end_col = #l, hl_group = "Title" })
    end
  end
  for _, k in ipairs({ "<Esc>", "q", "<F1>" }) do
    vim.keymap.set({ "n", "i" }, k, function() M.toggle() end, { buffer = buf, nowait = true })
  end
  vim.cmd("stopinsert")
end

return M
