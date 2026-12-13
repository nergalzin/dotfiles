# Neovim — config para iniciantes

Setas funcionam, atalhos de editor comum (Ctrl+S, Ctrl+Z…), suporte a várias linguagens e cores que seguem o papel de parede via Matugen.

## Instalar

1. Programas (Arch/CachyOS):
   ```bash
   sudo pacman -S neovim tree-sitter-cli git base-devel nodejs npm unzip curl ripgrep fd wl-clipboard
   ```
   Fonte com ícones: uma *Nerd Font* no terminal (ex.: JetBrainsMono Nerd Font).
2. Copie esta pasta para `~/.config/nvim` (ou use o `scripts/install.sh` do repositório dotfiles).
3. Abra `nvim`. Na primeira vez ele baixa plugins e servidores de linguagem sozinho (1–3 min, precisa de internet). Espere as mensagens pararem.

## Usar

| Tecla | O que faz |
|---|---|
| ← ↑ → ↓ | mover o cursor (em qualquer modo) |
| Shift + setas | selecionar |
| Ctrl+S / Ctrl+Q | salvar / sair |
| Ctrl+Z / Ctrl+Y | desfazer / refazer |
| Ctrl+C / X / V | copiar / recortar / colar |
| Ctrl+B | árvore de arquivos |
| Ctrl+P | procurar arquivo |
| Ctrl+/ | comentar linha |
| F1 | **ajuda com todos os atalhos** |
| F2 / F3 / F4 | renomear / corrigir / formatar (código) |
| Esc | sai do modo de digitação (`i` volta) |

Arquivos abrem já prontos para digitar. Para o comportamento clássico do Vim, ponha `vim.g.easy_mode = false` no topo de `init.lua`.

## Linguagens

Já vêm: Lua, Python, JavaScript/TypeScript, HTML, CSS, JSON, YAML, Bash, C/C++, Rust, Markdown (erros, sugestões e cores).
Mais linguagens: `:Mason` (ou `<espaço>m`), procure o servidor e aperte `i`. Para ligar automático, adicione o nome na lista `servers` em `lua/plugins/lsp.lua`.

## Cores (Matugen)

O template `~/.config/matugen/templates/nvim/colors.json` gera `~/.local/state/nvim/matugen-colors.json` a cada troca de papel de parede. O nvim aberto recolore na hora. Comando manual: `:MatugenReload`.
Em `lua/config/colors.lua`: `transparent` (fundo do terminal) e `vivid_syntax` (cores de código bem distintas mesmo com papel de parede cinza).
Sem o Matugen, usa uma paleta padrão.

## Desinstalar

```bash
rm -rf ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
sudo pacman -Rns neovim tree-sitter-cli        # opcional
```
Remova também o bloco `[templates.nvim]` de `~/.config/matugen/config.toml`.
