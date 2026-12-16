local api = vim.api
local M = {}

-- Render just the heading text, using the same conceal rules as the document.
local function plain_text(text)
  if not text:find("[_*~`%[&]") then
    return text
  end
  local parser = vim.treesitter.get_string_parser(text, "markdown_inline")
  local query = parser and vim.treesitter.query.get("markdown_inline", "highlights")
  if not query then
    return text
  end
  local parts, offset = {}, 0
  for _, node, meta in query:iter_captures(parser:parse()[1]:root(), text) do
    local _, first, _, last = node:range()
    if first >= offset and (meta.conceal or node:type() == "link_title") then
      parts[#parts + 1] = text:sub(offset + 1, first) .. (meta.conceal or "")
      offset = last
    end
  end
  return table.concat(parts) .. text:sub(offset + 1)
end

function M.collect(buf)
  local parser = vim.treesitter.get_parser(buf, "markdown")
  if not parser then
    return nil
  end
  local root = parser:parse()[1]:root()
  local query = vim.treesitter.query.parse("markdown", "[(atx_heading) (setext_heading)] @heading")
  local items = {}
  for _, node in query:iter_captures(root, buf) do
    -- Ignore headings inside block quotes and list items.
    local parent = node:parent()
    while parent and parent:type() == "section" do
      parent = parent:parent()
    end
    if parent and parent:type() == "document" then
      local atx = node:type() == "atx_heading"
      local marker = node:named_child(atx and 0 or node:named_child_count() - 1)
      local level = tonumber(marker:type():match("_h(%d)"))
      local content = node:field("heading_content")[1]
      local text = content and vim.treesitter.get_node_text(content, buf) or ""
      if atx then
        text = (" " .. text):gsub("%s+#+%s*$", "")
      end
      text = vim.trim(text:gsub("[\r\n\t]+", " "))
      local ok, title = pcall(plain_text, text)
      title = vim.trim(ok and title or text)
      items[#items + 1] = { row = node:start() + 1, level = level, title = title ~= "" and title or "(无标题)" }
    end
  end
  return items
end

local ns = api.nvim_create_namespace("markdown_outline")
local header = 4

local function scratch()
  local buf = api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].undolevels = -1
  return buf
end

local function float(buf, win, config, enter)
  if win then
    api.nvim_win_set_config(win, config)
    return win
  end
  config.style = "minimal"
  config.border = "none"
  config.focusable = enter
  win = api.nvim_open_win(buf, enter, config)
  local opt = vim.wo[win]
  opt.wrap = false
  opt.winfixbuf = true
  opt.winhighlight = "Normal:NoteOutline,NormalNC:NoteOutline,NormalFloat:NoteOutline,EndOfBuffer:NoteOutline"
  return win
end

local function layout(s)
  local width, height = api.nvim_win_get_width(s.win), api.nvim_win_get_height(s.win)
  if width < 18 or height < header + 1 then
    return false
  end
  s.width = math.min(s.preferred, width - 2)
  local top = height >= 20 and 4 or 0
  local left = math.floor((width - s.width) / 2)
  s.rows = math.min(math.max(#s.items, 1), height - top * 2 - header)
  s.panel = float(s.list, s.panel, {
    relative = "win", win = s.win, row = top, col = left,
    width = s.width, height = header + s.rows, zindex = 60,
  }, false)
  s.prompt = float(s.input, s.prompt, {
    relative = "win", win = s.win, row = top + 2, col = left + 4,
    width = s.width - 6, height = 1, zindex = 61,
  }, true)
  return true
end

local function truncate(text, width)
  if vim.fn.strdisplaywidth(text) <= width then
    return text
  end
  local prefix = vim.fn.strcharpart(text, 0, width - 1, true)
  while vim.fn.strdisplaywidth(prefix) >= width do
    prefix = vim.fn.strcharpart(prefix, 0, vim.fn.strchars(prefix, true) - 1, true)
  end
  return prefix .. "…"
end

-- Draw only visible rows. Keep the input separate so typing cannot edit a result.
local function draw(s)
  local width = s.width
  local title = width >= 22 and "Go to Section" or "提纲"
  local gap = width - vim.fn.strdisplaywidth(title) - 7
  local lines = { "  " .. title .. (" "):rep(gap) .. "esc", "", "  ›", "  " .. ("─"):rep(width - 4) }
  local items = s.matches
  s.first = math.max(1, math.min(s.first, s.index, #items - s.rows + 1), s.index - s.rows + 1)
  if #items == 0 then
    lines[header + 1] = #s.items == 0 and "  (无标题)" or "  (无匹配)"
  end
  for i = s.first, math.min(#items, s.first + s.rows - 1) do
    local item = items[i]
    local prefix = (s.index == i and "  ›" or "   ") .. (" "):rep(item.level)
    lines[#lines + 1] = prefix .. truncate(item.title, width - 5 - item.level)
  end
  local buf = s.list
  vim.bo[buf].modifiable = true
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local function mark(line, group, col, stop)
    api.nvim_buf_set_extmark(buf, ns, line - 1, col or 0, {
      end_col = stop or #lines[line], hl_group = group,
    })
  end
  mark(1, "NoteH1", 2, 2 + #title)
  mark(1, "NoteOutlineHint", #lines[1] - 3)
  mark(3, "NoteH1")
  mark(4, "NoteOutlineHint")
  for line = header + 1, #lines do
    local i = s.first + line - header - 1
    local item = items[i]
    mark(line, item and ("NoteH" .. item.level) or "NoteOutlineHint")
    if item and s.index == i then
      api.nvim_buf_set_extmark(buf, ns, line - 1, 0, { line_hl_group = "NoteOutlineSelection" })
    end
  end
  api.nvim_buf_clear_namespace(s.input, ns, 0, -1)
  if s.query == "" then
    api.nvim_buf_set_extmark(s.input, ns, 0, 0, {
      virt_text = { { truncate(" Type to filter sections…", width - 6), "NoteOutlineHint" } },
      virt_text_pos = "overlay",
    })
  end
end

local function valid(s)
  return api.nvim_win_is_valid(s.win) and api.nvim_win_get_buf(s.win) == s.buf
    and api.nvim_buf_get_changedtick(s.buf) == s.tick
end

local function cancel_timer(s)
  if s.timer then
    if not s.timer:is_closing() then
      s.timer:close()
    end
    s.timer = nil
  end
end

local function show(s, item, confirm)
  api.nvim_win_call(s.win, function()
    if not item then
      vim.fn.winrestview(s.view)
      return
    end
    vim.fn.winrestview({ lnum = item.row, topline = item.row, col = 0, leftcol = 0, skipcol = 0 })
    if confirm then
      vim.cmd("normal! $")
    end
  end)
end

local function close(s, item)
  if s.closed then
    return
  end
  s.closed = true
  cancel_timer(s)
  api.nvim_del_augroup_by_id(s.group)
  local focused = api.nvim_get_current_win() == s.prompt
  if vim.fn.mode() == "i" then
    vim.cmd.stopinsert()
  end
  for _, win in ipairs({ s.prompt, s.panel }) do
    if api.nvim_win_is_valid(win) then
      api.nvim_win_close(win, true)
    end
  end
  if valid(s) then
    if focused then
      api.nvim_set_current_win(s.win)
    end
    show(s, item, true)
  end
end

local function preview(s)
  cancel_timer(s)
  local item = s.matches[s.index]
  if not item then
    return
  end
  local timer
  timer = vim.defer_fn(function()
    if s.closed or s.timer ~= timer then
      return
    end
    s.timer = nil
    if valid(s) and api.nvim_get_current_win() == s.prompt then
      show(s, item, false)
    else
      close(s)
    end
  end, 150)
  s.timer = timer
end

-- Read even on Enter: a mapping can run before TextChangedI after a fast paste.
local function filter(s)
  local lines = api.nvim_buf_get_lines(s.input, 0, -1, false)
  local query = table.concat(lines, " ")
  if #lines > 1 then
    api.nvim_buf_set_lines(s.input, 0, -1, false, { query })
    api.nvim_win_set_cursor(s.prompt, { 1, #query })
  end
  if s.query == query then
    return
  end
  s.query = query
  s.matches = query == "" and s.items or vim.fn.matchfuzzy(s.items, query, { key = "title" })
  s.index, s.first = 1, 1
  draw(s)
  preview(s)
end

local function mappings(s)
  local function bind(key, action, desc)
    vim.keymap.set("i", key, action, { buffer = s.input, desc = desc })
  end
  -- Leave Insert in the prompt first. Otherwise Neovim backs up one character
  -- in the source window after we have already restored its cursor.
  local function finish(item)
    cancel_timer(s)
    s.target = item
    vim.cmd.stopinsert()
  end
  local function move(delta)
    filter(s)
    local index = math.max(1, math.min(#s.matches, s.index + delta))
    if index ~= s.index then
      s.index = index
      draw(s)
      preview(s)
    end
  end
  for _, key in ipairs({ "<Up>", "<ScrollWheelUp>", "<Down>", "<ScrollWheelDown>" }) do
    local delta = key:find("Up") and -1 or 1
    bind(key, function() move(delta) end, "Select section")
  end
  bind("<PageUp>", function() move(-s.rows) end, "Previous page")
  bind("<PageDown>", function() move(s.rows) end, "Next page")
  for _, key in ipairs({ "<Esc>", "<C-c>" }) do
    bind(key, finish, "Cancel section jump")
  end
  bind("<CR>", function()
    filter(s)
    if s.matches[s.index] then
      finish(s.matches[s.index])
    end
  end, "Jump to section")
  bind("<LeftMouse>", function()
    local mouse = vim.fn.getmousepos()
    -- Non-focusable floats can report the underlying window as the mouse target.
    local pos = api.nvim_win_get_position(s.panel)
    local row, col = mouse.screenrow - pos[1], mouse.screencol - pos[2]
    if row >= 1 and row <= header + s.rows and col >= 1 and col <= s.width then
      if row == 1 and col >= s.width - 4 then
        finish()
      elseif row > header and s.matches[s.first + row - header - 1] then
        finish(s.matches[s.first + row - header - 1])
      end
    else
      finish()
    end
  end, "Choose section or dismiss outline")
end

function M.open()
  local buf = api.nvim_get_current_buf()
  local items = M.collect(buf)
  if not items then
    vim.notify("无法加载 Markdown 解析器", vim.log.levels.WARN)
    return
  end
  local s = {
    win = api.nvim_get_current_win(), buf = buf, tick = api.nvim_buf_get_changedtick(buf),
    view = vim.fn.winsaveview(), items = items, matches = items, index = 1, query = "",
    preferred = 32, list = scratch(), input = scratch(),
  }
  for i, item in ipairs(items) do
    s.preferred = math.max(s.preferred, vim.fn.strdisplaywidth(item.title) + item.level + 5)
    if item.row <= s.view.lnum then
      s.index = i
    end
  end
  if not layout(s) then
    api.nvim_buf_delete(s.list, { force = true })
    api.nvim_buf_delete(s.input, { force = true })
    vim.notify("请先放大窗口再打开提纲")
    return
  end
  s.first = s.index - math.floor(s.rows / 2)
  draw(s)
  mappings(s)
  s.group = api.nvim_create_augroup("markdown_outline_" .. s.input, {})
  local function listen(events, callback, buffer)
    api.nvim_create_autocmd(events, { group = s.group, buffer = buffer, callback = callback })
  end
  local function dismiss()
    cancel_timer(s)
    vim.schedule(function() close(s) end)
  end
  listen("TextChangedI", function() filter(s) end, s.input)
  api.nvim_create_autocmd("InsertLeave", {
    group = s.group, buffer = s.input, nested = true,
    callback = function() close(s, s.target) end,
  })
  listen({ "WinLeave", "BufWipeout" }, dismiss, s.input)
  listen({ "TextChanged", "BufWinLeave", "BufWipeout" }, dismiss, s.buf)
  listen("WinClosed", function(event)
    local win = tonumber(event.match)
    if win == s.win or win == s.panel or win == s.prompt then
      dismiss()
    end
  end)
  listen({ "VimResized", "WinResized" }, function()
    -- Wait for layout.lua to remove or rebuild the two margins.
    vim.schedule(function()
      if s.closed then
        return
      end
      if valid(s) and api.nvim_win_is_valid(s.panel) and api.nvim_win_is_valid(s.prompt) and layout(s) then
        draw(s)
      else
        dismiss()
      end
    end)
  end)
  vim.cmd.startinsert()
end

return M
