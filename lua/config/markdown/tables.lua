local M = {}

-- Keep the plugin's measured columns, including alignment, inline code and
-- wrapped cells. Its header and body separators share the same border glyphs.
local function style_line(line, striped)
  for _, chunk in ipairs(line) do
    local text, hl = unpack(chunk)
    if hl == "RenderMarkdownTableHead" and vim.startswith(text, "├") then
      chunk[1] = vim.fn.tr(text, "├─┼┤", "┝━┿┥")
    elseif hl == "RenderMarkdownTableRow" and vim.startswith(text, "├") then
      chunk[1] = vim.fn.tr(text, "├─┼┤", "│ ││")
      return "below"
    elseif hl == "RenderMarkdownTableHead" and vim.startswith(text, "┌") then
      return "above"
    elseif hl == "RenderMarkdownTableRow" and vim.startswith(text, "└") then
      return "below"
    elseif striped then
      -- Apply the stripe behind the existing highlights so code keeps its own background.
      chunk[2] = vim.list_extend({ "NoteTableStripe" }, type(hl) == "table" and hl or { hl })
    end
  end
end

function M.style(ctx, marks)
  -- Only decorate rows for which the plugin produced a table layout.
  local rendered = {}
  for _, mark in ipairs(marks) do
    if mark.conceal == "table_border" or mark.replace then
      rendered[mark.start_row] = true
    end
  end
  if not next(rendered) then
    return
  end

  local query = vim.treesitter.query.parse("markdown", "(pipe_table_row) @row")
  local striped = {}
  for _, node in query:iter_captures(ctx.root, ctx.buf) do
    local row, col, _, stop = node:range()
    -- Header and delimiter precede the first data row. Restart at each table.
    if rendered[row] and (row - node:parent():start()) % 2 == 1 then
      striped[row] = true
      marks[#marks + 1] = {
        start_row = row,
        start_col = col,
        conceal = true,
        opts = { end_col = stop, hl_group = "NoteTableStripe", priority = 50 },
      }
    end
  end

  local edges = {}
  for _, mark in ipairs(marks) do
    local stripe = striped[mark.start_row]
    if mark.opts.virt_text then
      style_line(mark.opts.virt_text, stripe)
    end
    for _, line in ipairs(mark.replace or mark.opts.virt_lines or {}) do
      local edge = style_line(line, stripe)
      if mark.replace and edge then
        -- The plugin hides the source row and its virtual lines while wrapping.
        -- These edges become visible only when the cursor reveals that row.
        edges[#edges + 1] = {
          start_row = mark.start_row,
          start_col = 0,
          conceal = false,
          opts = { virt_lines = { line }, virt_lines_above = edge == "above" },
        }
      end
    end
  end
  vim.list_extend(marks, edges)
end

return M
