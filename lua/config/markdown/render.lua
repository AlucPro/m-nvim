local M = {}
local wrap = require("config.markdown.wrap")
local tables = require("config.markdown.tables")

-- The built-in heading border draws both edges. Add only the lower rule,
-- keeping the source blank line and letting each split clip it to its width.
local function heading_marks(ctx)
  local query = vim.treesitter.query.parse("markdown", [[
    (atx_heading (atx_h1_marker) @title)
    (atx_heading
      [(atx_h2_marker) (atx_h3_marker) (atx_h4_marker) (atx_h5_marker) (atx_h6_marker)]
      (inline) @section)
  ]])
  local marks = {}
  for id, node in query:iter_captures(ctx.root, ctx.buf) do
    local row, col, _, stop = node:range()
    if query.captures[id] == "title" then
      marks[#marks + 1] = {
        start_row = row,
        start_col = col,
        conceal = false,
        opts = { virt_lines = { { { string.rep("─", vim.o.columns), "NoteRule" } } } },
      }
    else
      marks[#marks + 1] = {
        start_row = row,
        start_col = col,
        conceal = true,
        opts = { end_col = stop, hl_group = "NoteUnderline" },
      }
    end
  end
  return marks
end

local function markdown_marks(ctx)
  -- Decorate the built-in result once, keeping layout and cleanup in the plugin.
  local marks = require("render-markdown.handler.markdown").parse(ctx)
  tables.style(ctx, marks)
  return vim.list_extend(marks, heading_marks(ctx))
end

-- The plugin reads this configuration when :packadd sources its entry point.
vim.g.render_markdown_config = {
  on = { render = wrap.update, clear = wrap.update },
  custom_handlers = { markdown = { parse = markdown_marks } },
  render_modes = { "n", "i", "c" },
  anti_conceal = { enabled = true, above = 0, below = 0 },
  heading = {
    sign = false,
    icons = function(ctx)
      return string.rep(" ", ctx.level)
    end,
    position = "inline",
    backgrounds = { "NoteH1", "NoteH2", "NoteH3", "NoteH4", "NoteH5", "NoteH6" },
  },
  code = { sign = false, language_icon = false, language_border = " ", left_pad = 1 },
  bullet = { icons = { "•", "◦" } },
  pipe_table = { border_virtual = true, grid = true },
  checkbox = {
    unchecked = { icon = "[ ]" },
    checked = { icon = "[✓]" },
    custom = { todo = { rendered = "[-]" } },
  },
  quote = { icon = "▎" },
  link = { enabled = false },
  latex = { enabled = false },
}

local available = require("config.plugins").load("render-markdown.nvim")

function M.attach(buf)
  if available then
    vim.keymap.set("n", "<leader>mm", "<Cmd>RenderMarkdown buf_toggle<CR>", {
      buffer = buf,
      desc = "Toggle Markdown rendering for this document",
    })
  end
end

return M
