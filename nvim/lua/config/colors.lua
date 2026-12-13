-- Cores geradas pelo Matugen (seguem o papel de parede).
-- Arquivo lido:  ~/.local/state/nvim/matugen-colors.json  (gerado pelo template do Matugen)
-- Alternativa:   ~/.local/state/quickshell/user/generated/colors.json
-- Se nenhum existir, usa a paleta padrão abaixo.
local M = {}

-- true  = fundo transparente (usa o fundo/transparência do seu terminal)
-- false = fundo sólido com a cor do Matugen
M.transparent = true

-- true  = cores de sintaxe derivadas do matiz do Matugen, sempre bem distintas entre si
-- false = usa primary/secondary/tertiary do Matugen diretamente (pode ficar monocromático)
M.vivid_syntax = true

local default = {
  background = "#141315", surface = "#141315", surface_dim = "#141315",
  surface_container_lowest = "#0f0e10", surface_container_low = "#1c1b1d",
  surface_container = "#201f21", surface_container_high = "#2a2a2c", surface_container_highest = "#353437",
  on_surface = "#e5e1e3", on_surface_variant = "#c9c5ca", outline = "#938f94", outline_variant = "#484649",
  primary = "#c9c3dc", on_primary = "#312f3c", primary_container = "#474553", on_primary_container = "#e5e0f2",
  primary_fixed_dim = "#c9c3dc",
  secondary = "#c9c5d0", on_secondary = "#312f38", secondary_container = "#47464f", on_secondary_container = "#e5e1ec",
  secondary_fixed_dim = "#c9c5d0",
  tertiary = "#ebb8cb", on_tertiary = "#472536", tertiary_container = "#603c4d", on_tertiary_container = "#ffd8e6",
  tertiary_fixed_dim = "#ebb8cb",
  error = "#ffb4ab", on_error = "#690005", error_container = "#93000a", on_error_container = "#ffdad6",
  inverse_surface = "#e5e1e3", inverse_on_surface = "#313032",
}

local paths = {
  vim.fn.stdpath("state") .. "/matugen-colors.json",
  vim.fn.expand("~/.local/state/quickshell/user/generated/colors.json"),
}

local function read_palette()
  local pal = vim.deepcopy(default)
  for _, path in ipairs(paths) do
    local f = io.open(path, "r")
    if f then
      local ok, data = pcall(vim.json.decode, f:read("*a"))
      f:close()
      if ok and type(data) == "table" and data.primary then
        for k, v in pairs(data) do if type(v) == "string" and v:match("^#%x%x%x%x%x%x$") then pal[k] = v end end
        return pal, path
      end
    end
  end
  return pal, nil
end

local function lum(hex)
  local r, g, b = hex:match("#(%x%x)(%x%x)(%x%x)")
  return (0.2126 * tonumber(r, 16) + 0.7152 * tonumber(g, 16) + 0.0722 * tonumber(b, 16)) / 255
end

-- mistura duas cores: t=0 -> a, t=1 -> b
local function mix(a, b, t)
  local function ch(h, i) return tonumber(h:sub(i, i + 1), 16) end
  local out = "#"
  for _, i in ipairs({ 2, 4, 6 }) do out = out .. string.format("%02x", math.floor(ch(a, i) * (1 - t) + ch(b, i) * t + 0.5)) end
  return out
end


-- ---------- conversão HSL (para derivar cores de sintaxe) ----------
local function hex2hsl(hex)
  local r, g, b = hex:match("#(%x%x)(%x%x)(%x%x)")
  r, g, b = tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255
  local mx, mn = math.max(r, g, b), math.min(r, g, b)
  local l, h, s = (mx + mn) / 2, 0, 0
  if mx ~= mn then
    local d = mx - mn
    s = l > 0.5 and d / (2 - mx - mn) or d / (mx + mn)
    if mx == r then h = (g - b) / d + (g < b and 6 or 0)
    elseif mx == g then h = (b - r) / d + 2
    else h = (r - g) / d + 4 end
    h = h * 60
  end
  return h, s, l
end

local function hsl2hex(h, s, l)
  h = (h % 360) / 360
  local function f(p, q, t)
    if t < 0 then t = t + 1 elseif t > 1 then t = t - 1 end
    if t < 1 / 6 then return p + (q - p) * 6 * t end
    if t < 1 / 2 then return q end
    if t < 2 / 3 then return p + (q - p) * (2 / 3 - t) * 6 end
    return p
  end
  local q = l < 0.5 and l * (1 + s) or l + s - l * s
  local p = 2 * l - q
  return string.format("#%02x%02x%02x", math.floor(f(p, q, h + 1 / 3) * 255 + 0.5),
    math.floor(f(p, q, h) * 255 + 0.5), math.floor(f(p, q, h - 1 / 3) * 255 + 0.5))
end

-- Cores de sintaxe. Com vivid_syntax=true, giram o matiz da cor primária do Matugen
-- (assim o código tem várias cores mesmo se o papel de parede for quase cinza).
local function syntax_colors(c)
  if not M.vivid_syntax then
    return { keyword = c.tertiary, func = c.primary, string = c.secondary, number = c.tertiary,
      type = c.primary_fixed_dim, prop = c.secondary, param = c.secondary_fixed_dim, special = c.secondary_fixed_dim }
  end
  local h, s, l = hex2hsl(c.primary)
  s = math.max(s, 0.5)
  if vim.o.background == "light" then l = math.min(l, 0.4) else l = math.max(l, 0.74) end
  local function rot(d) return hsl2hex(h + d, s, l) end
  return { keyword = rot(-60), func = rot(0), string = rot(120), number = rot(180), type = rot(60),
    prop = rot(210), param = rot(150), special = rot(90) }
end

M.palette = vim.deepcopy(default)
M.mix = mix
local listeners = {}
-- Plugins que precisam de recolorir algo registram uma função aqui.
function M.on_apply(fn) table.insert(listeners, fn); fn(M.palette) end

function M.apply()
  local c = read_palette()
  M.palette = c
  vim.o.background = lum(c.surface) > 0.5 and "light" or "dark"
  vim.cmd("hi clear")
  if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
  vim.g.colors_name = "matugen"
  local bg = M.transparent and "NONE" or c.background
  local float_bg = M.transparent and "NONE" or c.surface_container
  -- semânticas fixas (verde/amarelo mantêm o significado)
  local ok, warn = "#9bd39b", "#e3c46b"
  if vim.o.background == "light" then ok, warn = "#2e7d32", "#8a6d00" end
  c.ok, c.warn = ok, warn
  local syn = syntax_colors(c)
  M.syn = syn

  local hl = {
    -- base
    Normal = { fg = c.on_surface, bg = bg },
    NormalNC = { fg = c.on_surface, bg = bg },
    NormalFloat = { fg = c.on_surface, bg = float_bg },
    FloatBorder = { fg = c.outline, bg = float_bg },
    FloatTitle = { fg = c.primary, bg = float_bg, bold = true },
    Title = { fg = c.primary, bold = true },
    Cursor = { fg = c.on_primary, bg = c.primary },
    CursorLine = { bg = c.surface_container },
    CursorLineNr = { fg = c.primary, bold = true },
    LineNr = { fg = c.outline_variant },
    SignColumn = { bg = "NONE" },
    ColorColumn = { bg = c.surface_container },
    VertSplit = { fg = c.outline_variant }, WinSeparator = { fg = c.outline_variant },
    EndOfBuffer = { fg = bg == "NONE" and c.background or bg },
    NonText = { fg = c.outline_variant }, Whitespace = { fg = c.outline_variant },
    SpecialKey = { fg = c.outline_variant },
    Folded = { fg = c.on_surface_variant, bg = c.surface_container },
    MatchParen = { fg = c.primary, bg = c.primary_container, bold = true },
    Visual = { bg = c.secondary_container, fg = c.on_secondary_container },
    VisualNOS = { link = "Visual" }, Select = { link = "Visual" },
    Search = { fg = c.on_primary, bg = c.primary }, CurSearch = { fg = c.on_tertiary, bg = c.tertiary },
    IncSearch = { fg = c.on_tertiary, bg = c.tertiary },
    Substitute = { fg = c.on_tertiary, bg = c.tertiary },
    Pmenu = { fg = c.on_surface, bg = c.surface_container },
    PmenuSel = { fg = c.on_primary_container, bg = c.primary_container, bold = true },
    PmenuSbar = { bg = c.surface_container_high }, PmenuThumb = { bg = c.outline },
    WildMenu = { link = "PmenuSel" },
    StatusLine = { fg = c.on_surface, bg = c.surface_container_high },
    StatusLineNC = { fg = c.outline, bg = c.surface_container },
    TabLine = { fg = c.outline, bg = c.surface_container },
    TabLineSel = { fg = c.on_surface, bg = c.background }, TabLineFill = { bg = c.surface_container_low },
    WinBar = { fg = c.on_surface_variant, bg = "NONE" }, WinBarNC = { fg = c.outline, bg = "NONE" },
    ErrorMsg = { fg = c.error }, WarningMsg = { fg = c.warn }, MoreMsg = { fg = c.ok },
    ModeMsg = { fg = c.primary }, Question = { fg = c.primary },
    Directory = { fg = c.primary },
    SpellBad = { sp = c.error, undercurl = true }, SpellCap = { sp = c.warn, undercurl = true },
    SpellLocal = { sp = c.primary, undercurl = true }, SpellRare = { sp = c.tertiary, undercurl = true },
    QuickFixLine = { bg = c.primary_container },
    DiffAdd = { bg = mix(c.background, c.ok, 0.2) }, DiffDelete = { bg = mix(c.background, c.error, 0.2) },
    DiffChange = { bg = mix(c.background, c.primary, 0.18) }, DiffText = { bg = mix(c.background, c.primary, 0.35) },
    Added = { fg = c.ok }, Removed = { fg = c.error }, Changed = { fg = c.warn },

    -- sintaxe
    Comment = { fg = c.outline, italic = true },
    Constant = { fg = syn.number }, String = { fg = syn.string }, Character = { link = "String" },
    Number = { fg = syn.number }, Boolean = { fg = syn.number, bold = true }, Float = { link = "Number" },
    Identifier = { fg = c.on_surface }, Function = { fg = syn.func },
    Statement = { fg = syn.keyword }, Conditional = { fg = syn.keyword }, Repeat = { fg = syn.keyword },
    Label = { fg = syn.keyword }, Operator = { fg = c.on_surface_variant }, Keyword = { fg = syn.keyword },
    Exception = { fg = c.error },
    PreProc = { fg = syn.special }, Include = { fg = syn.keyword }, Define = { fg = syn.keyword },
    Macro = { fg = syn.special }, PreCondit = { fg = syn.special },
    Type = { fg = syn.type }, StorageClass = { fg = syn.keyword }, Structure = { fg = syn.type },
    Typedef = { fg = syn.type },
    Special = { fg = syn.special }, SpecialChar = { fg = syn.special }, Tag = { fg = syn.keyword },
    Delimiter = { fg = c.on_surface_variant }, SpecialComment = { fg = c.outline, bold = true },
    Debug = { fg = c.error }, Underlined = { underline = true }, Error = { fg = c.error },
    Todo = { fg = c.on_tertiary, bg = c.tertiary, bold = true },
    -- treesitter
    ["@variable"] = { fg = c.on_surface }, ["@variable.builtin"] = { fg = c.error },
    ["@variable.parameter"] = { fg = syn.param, italic = true },
    ["@variable.member"] = { fg = syn.prop }, ["@property"] = { fg = syn.prop },
    ["@module"] = { fg = syn.type }, ["@constructor"] = { fg = syn.type },
    ["@function.builtin"] = { fg = syn.func, italic = true },
    ["@function.call"] = { fg = syn.func }, ["@function.method"] = { fg = syn.func },
    ["@keyword.function"] = { fg = syn.keyword }, ["@keyword.return"] = { fg = syn.keyword, italic = true },
    ["@tag"] = { fg = syn.keyword }, ["@tag.attribute"] = { fg = syn.prop }, ["@tag.delimiter"] = { fg = c.outline },
    ["@punctuation.delimiter"] = { fg = c.on_surface_variant }, ["@punctuation.bracket"] = { fg = c.on_surface_variant },
    ["@string.escape"] = { fg = syn.special }, ["@string.regexp"] = { fg = syn.special },
    ["@attribute"] = { fg = syn.special },
    ["@markup.heading"] = { fg = syn.func, bold = true }, ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true }, ["@markup.link.url"] = { fg = syn.prop, underline = true },
    ["@markup.raw"] = { fg = syn.string }, ["@markup.list"] = { fg = syn.keyword },

    -- diagnósticos / LSP
    DiagnosticError = { fg = c.error }, DiagnosticWarn = { fg = c.warn },
    DiagnosticInfo = { fg = c.primary }, DiagnosticHint = { fg = c.secondary }, DiagnosticOk = { fg = c.ok },
    DiagnosticVirtualTextError = { fg = c.error, bg = mix(c.background, c.error, 0.1) },
    DiagnosticVirtualTextWarn = { fg = c.warn, bg = mix(c.background, c.warn, 0.1) },
    DiagnosticVirtualTextInfo = { fg = c.primary, bg = mix(c.background, c.primary, 0.1) },
    DiagnosticVirtualTextHint = { fg = c.secondary, bg = mix(c.background, c.secondary, 0.1) },
    DiagnosticUnderlineError = { sp = c.error, undercurl = true }, DiagnosticUnderlineWarn = { sp = c.warn, undercurl = true },
    DiagnosticUnderlineInfo = { sp = c.primary, undercurl = true }, DiagnosticUnderlineHint = { sp = c.secondary, undercurl = true },
    LspReferenceText = { bg = c.surface_container_high }, LspReferenceRead = { bg = c.surface_container_high },
    LspReferenceWrite = { bg = c.surface_container_high, underline = true },

    -- gitsigns
    GitSignsAdd = { fg = c.ok }, GitSignsChange = { fg = c.warn }, GitSignsDelete = { fg = c.error },

    -- telescope
    TelescopeNormal = { fg = c.on_surface, bg = float_bg }, TelescopeBorder = { fg = c.outline, bg = float_bg },
    TelescopePromptNormal = { fg = c.on_surface, bg = c.surface_container },
    TelescopePromptBorder = { fg = c.primary, bg = "NONE" },
    TelescopePromptTitle = { fg = c.on_primary, bg = c.primary, bold = true },
    TelescopeResultsTitle = { fg = c.on_surface_variant }, TelescopePreviewTitle = { fg = c.on_tertiary, bg = c.tertiary, bold = true },
    TelescopeSelection = { fg = c.on_primary_container, bg = c.primary_container },
    TelescopeSelectionCaret = { fg = c.primary, bg = c.primary_container },
    TelescopeMatching = { fg = c.tertiary, bold = true },

    -- nvim-tree
    NvimTreeNormal = { fg = c.on_surface, bg = M.transparent and "NONE" or c.surface_container_low },
    NvimTreeNormalNC = { link = "NvimTreeNormal" },
    NvimTreeEndOfBuffer = { fg = M.transparent and c.background or c.surface_container_low },
    NvimTreeWinSeparator = { fg = c.outline_variant },
    NvimTreeRootFolder = { fg = c.primary, bold = true }, NvimTreeFolderName = { fg = c.primary },
    NvimTreeOpenedFolderName = { fg = c.primary, bold = true }, NvimTreeEmptyFolderName = { fg = c.outline },
    NvimTreeFolderIcon = { fg = c.primary }, NvimTreeIndentMarker = { fg = c.outline_variant },
    NvimTreeSpecialFile = { fg = c.tertiary, underline = true }, NvimTreeCursorLine = { bg = c.primary_container },
    NvimTreeGitDirty = { fg = c.warn }, NvimTreeGitNew = { fg = c.ok }, NvimTreeGitDeleted = { fg = c.error },

    -- blink.cmp (autocompletar)
    BlinkCmpMenu = { fg = c.on_surface, bg = c.surface_container }, BlinkCmpMenuBorder = { fg = c.outline, bg = c.surface_container },
    BlinkCmpMenuSelection = { fg = c.on_primary_container, bg = c.primary_container, bold = true },
    BlinkCmpLabel = { fg = c.on_surface }, BlinkCmpLabelMatch = { fg = syn.func, bold = true },
    BlinkCmpLabelDetail = { fg = c.outline }, BlinkCmpLabelDescription = { fg = c.outline },
    BlinkCmpLabelDeprecated = { fg = c.outline, strikethrough = true },
    BlinkCmpKind = { fg = syn.keyword }, BlinkCmpSource = { fg = c.outline },
    BlinkCmpScrollBarThumb = { bg = c.outline }, BlinkCmpScrollBarGutter = { bg = c.surface_container_high },
    BlinkCmpDoc = { fg = c.on_surface, bg = c.surface_container_low }, BlinkCmpDocBorder = { fg = c.outline, bg = c.surface_container_low },
    BlinkCmpDocSeparator = { fg = c.outline_variant, bg = c.surface_container_low },
    BlinkCmpSignatureHelp = { fg = c.on_surface, bg = c.surface_container_low },
    BlinkCmpSignatureHelpBorder = { fg = c.outline, bg = c.surface_container_low },
    BlinkCmpSignatureHelpActiveParameter = { fg = c.on_tertiary, bg = c.tertiary },
    BlinkCmpGhostText = { fg = c.outline_variant },

    -- which-key
    WhichKey = { fg = c.primary }, WhichKeyGroup = { fg = c.tertiary }, WhichKeyDesc = { fg = c.on_surface },
    WhichKeySeparator = { fg = c.outline }, WhichKeyNormal = { bg = float_bg },

    -- indent-blankline
    IblIndent = { fg = c.outline_variant }, IblScope = { fg = c.primary },

    -- alpha (tela inicial)
    AlphaHeader = { fg = c.primary, bold = true }, AlphaButtons = { fg = c.on_surface },
    AlphaShortcut = { fg = c.tertiary, bold = true }, AlphaFooter = { fg = c.outline, italic = true },

    -- mason / lazy
    MasonHeader = { fg = c.on_primary, bg = c.primary, bold = true }, MasonHighlight = { fg = c.primary },
    MasonHighlightBlock = { fg = c.on_primary, bg = c.primary },
    MasonHighlightBlockBold = { fg = c.on_primary, bg = c.primary, bold = true },
    MasonMuted = { fg = c.outline }, MasonMutedBlock = { fg = c.on_surface_variant, bg = c.surface_container_high },
    LazyH1 = { fg = c.on_primary, bg = c.primary, bold = true }, LazyButton = { bg = c.surface_container_high },
    LazyButtonActive = { fg = c.on_primary_container, bg = c.primary_container, bold = true },
    LazySpecial = { fg = c.tertiary },
  }
  for name, opts in pairs(hl) do vim.api.nvim_set_hl(0, name, opts) end
  -- cores do terminal embutido
  local t = { c.surface_container_high, c.error, c.ok, c.warn, c.primary, c.tertiary, c.secondary, c.on_surface_variant }
  for i = 1, 8 do vim.g["terminal_color_" .. (i - 1)] = t[i]; vim.g["terminal_color_" .. (i + 7)] = t[i] end
  for _, fn in ipairs(listeners) do pcall(fn, c) end
end

function M.setup()
  M.apply()
  -- Se um colorscheme/plugin resetar as cores, reaplica as nossas.
  vim.api.nvim_create_autocmd("ColorScheme", {
    callback = function() if vim.g.colors_name ~= "matugen" then vim.schedule(M.apply) end end,
  })
  -- Atualiza ao vivo quando o Matugen gerar cores novas (troca de papel de parede).
  local watchers, timer = {}, vim.uv.new_timer()
  local function reload() timer:stop(); timer:start(120, 0, vim.schedule_wrap(M.apply)) end
  for _, path in ipairs(paths) do
    local dir = vim.fs.dirname(path)
    if vim.uv.fs_stat(dir) then
      local w = vim.uv.new_fs_event()
      if w then
        w:start(dir, {}, function(_, fname) if fname and fname == vim.fs.basename(path) then reload() end end)
        table.insert(watchers, w)
      end
    end
  end
  vim.api.nvim_create_user_command("MatugenReload", M.apply, { desc = "Recarrega as cores do Matugen" })
end

return M
