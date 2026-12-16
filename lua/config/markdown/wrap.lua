local api = vim.api
local M = {}

-- Neovim wraps by source width even when the Markdown highlighter hides
-- delimiters and link destinations. Count only proven, single-line conceals.
local function fits(buf, row, line, width)
  local col = line:find("[`%[]")
  if not col or line:find("[|\t]") or line:find("^%s*[>#]") then
    return false
  end
  local cells = api.nvim_strwidth(line)
  if cells <= width then
    return false
  end
  local node = vim.treesitter.get_node({ bufnr = buf, pos = { row, col - 1 }, ignore_injections = false })
  if not node or node:tree():root():type() ~= "inline" then
    return false
  end
  local query = vim.treesitter.query.get("markdown_inline", "highlights")
  if not query then
    return false
  end
  local last = 0
  for _, part, meta in query:iter_captures(node:tree():root(), buf, row, row + 1) do
    if meta.conceal == "" then
      local first_row, start, end_row, stop = part:range()
      if row ~= first_row or row ~= end_row or start < last then
        return false
      end
      cells = cells - api.nvim_strwidth(line:sub(start + 1, stop))
      last = stop
    end
  end
  return cells <= width
end

-- With an empty foldtext a one-line fold keeps the native syntax colours
-- and suppresses wrapping. Never fold the cursor line or source view.
local expr = [[get(get(w:, 'note_fit', {}), v:lnum, 0)]]

local function has_manual_folds(win, buf)
  return api.nvim_win_call(win, function()
    for lnum = 1, api.nvim_buf_line_count(buf) do
      if vim.fn.foldlevel(lnum) > 0 then
        return true
      end
    end
    return false
  end)
end

local function refresh(win, buf)
  local opt = vim.wo[win][0]
  local managed = opt.foldmethod == "expr" and opt.foldexpr == expr
  if not managed and (opt.foldmethod ~= "manual" or opt.foldexpr ~= "0" or opt.foldtext ~= "foldtext()") then
    return
  end
  local rows = {}
  local parser = vim.treesitter.highlighter.active[buf] and vim.treesitter.get_parser(buf)
  if parser and opt.wrap and opt.foldenable and opt.conceallevel == 3 then
    local info = vim.fn.getwininfo(win)[1]
    -- Earlier rows can shrink during this pass. Include the lines they may
    -- reveal, even when a table currently pushes them below the viewport.
    local last = math.max(info.botline, info.topline + info.height - 1)
    local bottom = math.min(last, api.nvim_buf_line_count(buf))
    -- The first asynchronous highlight pass may not yet include inline Markdown.
    parser:parse({ info.topline - 1, bottom })
    local width = info.width - info.textoff
    local cursor = api.nvim_win_get_cursor(win)[1]
    local lines = api.nvim_buf_get_lines(buf, info.topline - 1, bottom, false)
    for i, line in ipairs(lines) do
      local lnum = info.topline + i - 1
      if lnum ~= cursor and fits(buf, lnum - 1, line, width) then
        rows[tostring(lnum)] = ">1"
      end
    end
  end
  if managed and next(rows) and vim.deep_equal(rows, vim.w[win].note_fit) then
    return
  end
  if next(rows) then
    if not managed and has_manual_folds(win, buf) then
      return
    end
    vim.w[win].note_fit = rows
    opt.foldtext = ""
    opt.foldexpr = expr
    opt.foldmethod = "expr"
  elseif managed then
    vim.w[win].note_fit = nil
    opt.foldexpr = "0"
    -- An inactive window may defer recomputing foldexpr while typing in a
    -- float. Discard only the folds inherited from our expression.
    opt.foldmethod = "manual"
    api.nvim_win_call(win, function()
      vim.cmd("normal! zE")
    end)
    opt.foldtext = "foldtext()"
  end
end

local pending = {}
function M.update(ctx)
  local buf = ctx.buf
  if pending[buf] then
    return
  end
  pending[buf] = true
  vim.schedule(function()
    pending[buf] = nil
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
      if api.nvim_win_get_config(win).relative == "" then
        refresh(win, buf)
      end
    end
  end)
end

return M
