local o = vim.opt

-- Aparência
o.number = true            -- números de linha
o.relativenumber = false   -- (true = números relativos, útil para quem usa comandos vim)
o.cursorline = true
o.termguicolors = true
o.signcolumn = "yes"
o.wrap = false
o.scrolloff = 6
o.sidescrolloff = 8
o.showmode = false         -- a barra de baixo já mostra o modo
o.laststatus = 3           -- uma barra de status global
o.fillchars = { eob = " " }
o.splitright = true
o.splitbelow = true

-- Edição
o.expandtab = true         -- Tab insere espaços
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = 4
o.smartindent = true
o.breakindent = true
o.mouse = "a"              -- mouse funciona
o.clipboard = "unnamedplus" -- copiar/colar usa a área de transferência do sistema
o.undofile = true          -- desfazer persiste mesmo depois de fechar
o.ignorecase = true
o.smartcase = true
o.updatetime = 250
o.timeoutlen = 400
o.completeopt = { "menu", "menuone", "noselect" }
o.confirm = true           -- pergunta antes de fechar arquivo não salvo

-- Setas: ← e → passam para a linha anterior/seguinte, em todos os modos.
o.whichwrap:append("<,>,[,],h,l")

-- Shift + setas selecionam texto, como em qualquer editor.
o.keymodel = { "startsel", "stopsel" }
o.selectmode = { "mouse", "key" }

-- Recarrega o arquivo se ele mudar fora do nvim.
o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, { command = "silent! checktime" })

-- Destaca rapidamente o que foi copiado.
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})

-- Volta para onde você estava ao reabrir um arquivo.
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(a)
    local m = vim.api.nvim_buf_get_mark(a.buf, '"')
    if m[1] > 0 and m[1] <= vim.api.nvim_buf_line_count(a.buf) then pcall(vim.api.nvim_win_set_cursor, 0, m) end
  end,
})

-- Modo fácil: abrir arquivo já pronto para digitar (uma vez por arquivo).
if vim.g.easy_mode then
  vim.api.nvim_create_autocmd("BufWinEnter", {
    callback = function(a)
      local b = a.buf
      if vim.b[b].easy_started or vim.bo[b].buftype ~= "" or not vim.bo[b].modifiable or vim.bo[b].filetype == "" and vim.api.nvim_buf_get_name(b) == "" then
        return
      end
      vim.b[b].easy_started = true
      vim.defer_fn(function()
        if vim.api.nvim_get_current_buf() == b and vim.fn.mode() == "n" then vim.cmd("startinsert") end
      end, 30)
    end,
  })
end

-- Painéis (árvore, ajuda...) não são para digitar: sai do modo de digitação.
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "NvimTree", "lazy", "mason", "help", "qf" },
  callback = function() vim.schedule(function() vim.cmd("stopinsert") end) end,
})
