local api = vim.api
local M = {}
local ns = api.nvim_create_namespace("m-nvim-scrollbar")

local modes = {
  n = "NORMAL", i = "INSERT", R = "REPLACE", c = "COMMAND",
  v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK",
  s = "SELECT", S = "S-LINE", ["\19"] = "S-BLOCK",
}

-- Only inspect the ancestors of the cursor. A # inside a fence is not a section.
local function sections(row)
  local path = {}
  if not vim.treesitter.highlighter.active[api.nvim_get_current_buf()] then
    return path
  end
  local node = vim.treesitter.get_node({ pos = { row - 1, 0 }, ignore_injections = true })
  while node do
    if node:type() == "section" then
      local head = node:named_child(0)
      if head and (head:type() == "atx_heading" or head:type() == "setext_heading") then
        local title = vim.fn.getline(head:start() + 1):gsub("^%s*#+%s+", ""):gsub("%s+#+%s*$", "")
        path[#path + 1] = vim.fn.strtrans(vim.trim(title))
      end
    end
    node = node:parent()
  end
  return path
end

-- Estimate the viewport from source lines in long documents to bound redraw cost.
local function viewport(count, height)
  local top, bottom = vim.fn.line("w0"), vim.fn.line("w$")
  local total, before, visible = count, top - 1, bottom - top + 1
  if count <= 2000 then
    total = api.nvim_win_text_height(0, {}).all
    before = top == 1 and 0 or api.nvim_win_text_height(0, { end_row = top - 2 }).all
    visible = height
  end
  total = math.max(1, total)
  local last = math.min(1, (before + visible) / total)
  -- Off-screen folds and tables can change height as we scroll.
  if bottom == count and top > 1 then
    last = 1
  end
  return math.max(0, last - visible / total), last
end

-- Paint in the existing, non-focusable right margin. Never cover a text cell.
local function scrollbar(win, height, first, last)
  local buf = api.nvim_win_get_buf(win)
  local width = api.nvim_win_get_width(win)
  local start = math.floor(first * height)
  local stop = math.ceil(last * height)
  local hidden = (first == 0 and last == 1) or height < 2
  local key = hidden and "hidden" or table.concat({ width, height, start, stop }, ":")
  if vim.b[buf].note_scroll == key then
    return
  end
  -- Statusline evaluation runs under textlock.
  vim.schedule(function()
    if not api.nvim_buf_is_valid(buf) or vim.b[buf].note_scroll == key then
      return
    end
    vim.b[buf].note_scroll = key
    api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    if hidden then
      return
    end
    local pad = string.rep(" ", width - 1)
    local lines = {}
    for i = 0, height - 1 do
      local glyph = i >= start and i < stop and { "█", "NoteThumb" } or { "│", "NoteTrack" }
      lines[#lines + 1] = { { pad, "NoteText" }, glyph }
    end
    api.nvim_buf_set_extmark(buf, ns, 0, 0, {
      virt_text = table.remove(lines, 1), virt_text_pos = "overlay", virt_lines = lines,
    })
  end)
end

local function escape(text)
  return (text:gsub("%%", "%%%%"))
end

function M.line()
  local win = api.nvim_get_current_win()
  local active = win == tonumber(vim.g.actual_curwin)
  local width, height = api.nvim_win_get_width(win), api.nvim_win_get_height(win)
  -- Startup can evaluate the statusline before Neovim has positioned the cursor.
  local row, count = math.max(1, vim.fn.line(".")), api.nvim_buf_line_count(0)
  local first, last = viewport(count, height)
  local rail = vim.w.note_rail
  if rail and api.nvim_win_is_valid(rail) then
    scrollbar(rail, height, first, last)
  end

  local mode = vim.fn.mode()
  local name = modes[mode] or mode:upper()
  local label = active and (" " .. (width < 48 and name:sub(1, 1) or name) .. " ") or ""
  local file = vim.fn.expand("%:t")
  file = file == "" and "[未命名]" or vim.fn.strtrans(file)
  local flags = (vim.bo.modified and " [+]" or "") .. (vim.bo.readonly and " [RO]" or "")
  local progress = math.floor(last * 100) .. "%"
  local pos = row .. ":" .. math.max(1, vim.fn.charcol("."))
  local right = (width >= 32 and pos .. "  " or "") .. (width >= 60 and count .. " 行  " or "") .. progress
  local room = width - vim.fn.strdisplaywidth(label .. file .. flags .. right) - 4
  -- Without a spare margin keep the indicator inside the statusline.
  local bar = ""
  if not rail and last - first < 1 and room >= 8 then
    local cells = math.min(width >= 96 and 10 or 6, room - 2)
    local start, stop = math.floor(first * cells), math.ceil(last * cells)
    bar = ("─"):rep(start) .. "%#NoteKey#" .. ("━"):rep(stop - start)
      .. "%#NoteStatus#" .. ("─"):rep(cells - stop) .. "  "
    room = room - cells - 2
  end
  local hints = ""
  local function hint(key, action)
    local size = vim.fn.strdisplaywidth(key .. action) + 3
    if size <= room then
      hints = hints .. "  %#NoteKey#" .. key .. "%#NoteStatus# " .. action
      room = room - size
    end
  end
  local show_keys = active and mode == "n" and width >= 48
  if show_keys then
    hint("空格 ?", "帮助")
  end
  local path = ""
  for _, title in ipairs(sections(row)) do
    local item = " › " .. title
    local size = vim.fn.strdisplaywidth(item)
    if size > room then
      break
    end
    path = item .. path
    room = room - size
  end
  if show_keys and hints ~= "" then
    if vim.fn.maparg("<leader>mm", "n") ~= "" then
      hint("空格 mm", vim.wo.conceallevel > 0 and "源码" or "排版")
    end
    hint("/", "搜索")
    if not vim.bo.readonly and file ~= "[未命名]" then
      hint("空格 w", "保存")
    end
  end
  return "%#NoteMode#" .. label .. "%#NoteFile# %<" .. escape(file .. flags)
    .. "%#NoteStatus#" .. escape(path) .. "%=" .. hints .. "%= " .. bar .. escape(right) .. " "
end

return M
