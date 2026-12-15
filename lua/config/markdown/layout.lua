local api = vim.api
local group = api.nvim_create_augroup("markdown_layout", { clear = true })
local max_width = 100

-- Keep native soft wrapping, cursor movement and table rendering in the real
-- window. Each margin includes the one-cell separator next to the text.
local function margin(owner, side, width)
  local buf = api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false
  vim.b[buf].note_source = api.nvim_win_get_buf(owner)
  local win = api.nvim_open_win(buf, false, {
    win = owner,
    split = side,
    width = width - 1,
    focusable = false,
    style = "minimal",
    noautocmd = true,
  })
  vim.w[win].note_owner = owner
  if side == "right" then
    vim.w[owner].note_rail = win
  end
  local opt = vim.wo[win]
  opt.winfixwidth = true
  opt.winfixbuf = true
  opt.statusline = " "
  opt.fillchars = "eob: ,vert: "
  opt.winhighlight = vim.wo[owner].winhighlight
end

local function clear()
  local margins = {}
  local has_editor = false
  for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
    if vim.w[win].note_owner then
      margins[#margins + 1] = win
    elseif api.nvim_win_get_config(win).relative == "" then
      has_editor = true
    end
  end
  -- :close bypasses QuitPre. Keep a real window if only margins remain.
  if not has_editor and #margins > 0 then
    local source = vim.b[api.nvim_win_get_buf(margins[1])].note_source
    local buf = api.nvim_buf_is_valid(source) and source or api.nvim_create_buf(true, false)
    api.nvim_open_win(buf, true, { split = "left" })
  end
  for _, win in ipairs(margins) do
    local owner = vim.w[win].note_owner
    if api.nvim_win_is_valid(owner) then
      vim.w[owner].note_rail = nil
    end
    api.nvim_win_close(win, true)
  end
  vim.t.note_layout = nil
end

local function layout()
  local result = {}
  for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
    if api.nvim_win_get_config(win).relative == "" then
      local buf = api.nvim_win_get_buf(win)
      result[#result + 1] = {
        win = win,
        buf = buf,
        width = api.nvim_win_get_width(win),
        markdown = vim.bo[buf].buftype == "" and vim.bo[buf].filetype == "markdown",
        wrap = vim.wo[win].wrap,
      }
    end
  end
  return result
end

local function refresh()
  if vim.deep_equal(layout(), vim.t.note_layout) then
    return
  end
  clear()
  for _, item in ipairs(layout()) do
    if item.markdown then
      local extra = item.width - max_width
      -- Each side needs at least one column plus its separator.
      if item.wrap and extra >= 4 then
        vim.wo[item.win][0].fillchars = "eob: ,vert: ,fold: "
        margin(item.win, "left", math.floor(extra / 2))
        margin(item.win, "right", math.ceil(extra / 2))
      else
        vim.wo[item.win][0].fillchars = "eob: ,fold: "
      end
    end
  end
  vim.t.note_layout = layout()
end

-- Coalesce notifications from a single resize, tree toggle or buffer change.
local pending = false
local function schedule()
  if pending then
    return
  end
  pending = true
  vim.schedule(function()
    pending = false
    refresh()
  end)
end

api.nvim_create_autocmd({ "BufWinEnter", "FileType", "TabEnter", "WinClosed", "WinNew", "WinResized", "VimResized" }, {
  group = group,
  callback = schedule,
})
api.nvim_create_autocmd("OptionSet", { group = group, pattern = "wrap", callback = schedule })
api.nvim_create_autocmd("QuitPre", { group = group, callback = clear })

-- Directional Ctrl-W commands can still enter non-focusable splits in 0.12.
api.nvim_create_autocmd("WinEnter", {
  group = group,
  callback = function()
    local owner = vim.w.note_owner
    if not owner or not api.nvim_win_is_valid(owner) then
      return
    end
    local previous = vim.fn.win_getid(vim.fn.winnr("#"))
    if previous == owner then
      local left = api.nvim_win_get_position(0)[2] < api.nvim_win_get_position(owner)[2]
      local index = vim.fn.winnr() + (left and -1 or 1)
      if index > 0 and index <= vim.fn.winnr("$") then
        owner = vim.fn.win_getid(index)
      end
    end
    api.nvim_set_current_win(owner)
  end,
})
