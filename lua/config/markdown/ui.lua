local M = {}

local function colors()
  local bg, text, muted = "#171c1a", "#dce3dc", "#98a89d"
  local accent, surface = "#a6d69b", "#232d28"
  local groups = {
    NoteText = { fg = text, bg = bg },
    NoteStatus = { fg = muted, bg = surface },
    NoteTitle = { fg = accent, bold = true },
    NoteSection = { fg = text, bold = true },
    NoteSubheading = { fg = muted, bold = true },
    RenderMarkdownCode = { bg = surface },
    RenderMarkdownCodeInline = { fg = text, bg = surface },
    ["@markup.link.label.markdown_inline"] = { fg = accent, underline = true },
    RenderMarkdownQuote = { fg = muted },
    RenderMarkdownChecked = { fg = accent },
    RenderMarkdownUnchecked = { fg = muted },
    RenderMarkdownTableHead = { fg = accent, bold = true },
    RenderMarkdownTableRow = { fg = muted },
  }
  for name, attrs in pairs(groups) do
    vim.api.nvim_set_hl(0, name, attrs)
  end
end

colors()
vim.api.nvim_create_autocmd("ColorScheme", { callback = colors })

function M.apply()
  -- :setlocal keeps Neovim's per-window defaults intact for other buffers.
  local win = vim.wo[0][0]
  win.wrap = true
  win.linebreak = true
  win.breakindent = true
  win.number = false
  win.relativenumber = false
  win.signcolumn = "no"
  win.list = false
  win.fillchars = "eob: "
  win.statusline = " %<%t %m%=%p%% "
  win.winhighlight = "Normal:NoteText,NormalNC:NoteText,EndOfBuffer:NoteText,StatusLine:NoteStatus,StatusLineNC:NoteStatus"
end

return M
