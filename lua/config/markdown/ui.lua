local M = {}

local function colors()
  local bg, text, muted = "#2e2c29", "#f0e7d7", "#aca69a"
  local accent, marker = "#7acf29", "#db8265"
  local code, surface, link = "#cca54a", "#3b362c", "#6ba8d4"
  local groups = {
    NoteText = { fg = text, bg = bg },
    NoteNonText = { fg = bg, bg = bg },
    NoteStatus = { fg = muted, bg = "#48423a" },
    NoteMode = { fg = bg, bg = accent, bold = true },
    NoteFile = { fg = text, bg = "#48423a", bold = true },
    NoteKey = { fg = accent, bg = "#48423a", bold = true },
    NoteOutline = { fg = text, bg = "#3a3733" },
    NoteOutlineHint = { fg = muted, bg = "#3a3733" },
    NoteOutlineSelection = { bg = "#514b40" },
    NoteTrack = { fg = "#554f43", bg = bg },
    NoteThumb = { fg = muted, bg = bg },
    NoteRule = { fg = accent, bg = bg },
    NoteUnderline = { underline = true },
    RenderMarkdownBullet = { fg = marker },
    RenderMarkdownCode = { bg = surface },
    RenderMarkdownCodeInline = { fg = code, bg = surface },
    ["@markup.link.label.markdown_inline"] = { fg = link, underline = true },
    ["@markup.list.markdown"] = { fg = marker },
    ["@markup.heading.markdown"] = { fg = marker, bold = true },
    RenderMarkdownQuote = { fg = muted },
    RenderMarkdownChecked = { fg = accent },
    RenderMarkdownUnchecked = { fg = muted },
    RenderMarkdownTableHead = { fg = "#554f43" },
    RenderMarkdownTableRow = { fg = "#554f43" },
    NoteTableStripe = { bg = "#3a3733" },
  }
  local headings = { accent, "#d4a773", "#64a921", "#ad885e", "#4e841a", "#876a49" }
  for level, fg in ipairs(headings) do
    groups["NoteH" .. level] = { fg = fg, bold = true }
  end
  for name, attrs in pairs(groups) do
    vim.api.nvim_set_hl(0, name, attrs)
  end
end

colors()
vim.api.nvim_create_autocmd("ColorScheme", { callback = colors })
require("config.markdown.layout")

local function has_chinese_text()
  -- 'breakat' is global and only recognises ASCII. Prefer character wrapping
  -- for Chinese prose, keeping word wrapping in English documents.
  local lines = vim.api.nvim_buf_get_lines(0, 0, 100, false)
  return vim.fn.match(lines, [[[一-鿿]\{4}]]) >= 0
end

function M.apply()
  -- :setlocal keeps Neovim's per-window defaults intact for other buffers.
  local win = vim.wo[0][0]
  win.wrap = true
  win.linebreak = not has_chinese_text()
  win.breakindent = true
  win.breakindentopt = "list:-1"
  win.number = false
  win.relativenumber = false
  win.signcolumn = "no"
  win.list = false
  win.fillchars = "eob: ,fold: "
  win.statusline = "%{%v:lua.require'config.markdown.status'.line()%}"
  win.winhighlight = "Normal:NoteText,NormalNC:NoteText,EndOfBuffer:NoteText,StatusLine:NoteStatus,StatusLineNC:NoteStatus"
    .. ",Folded:NoteText,NonText:NoteNonText"
end

return M
