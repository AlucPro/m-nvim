local api = vim.api
local path = vim.fn.stdpath("config") .. "/docs/usage.md"
local ns = api.nvim_create_namespace("m-nvim-help")

local function layout()
  local cols, rows = vim.o.columns, vim.o.lines - vim.o.cmdheight
  local width = math.max(1, math.min(74, cols - 6))
  local height = math.max(1, math.min(32, rows - 4))
  return {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((cols - width - 2) / 2),
    row = math.floor((rows - height - 2) / 2),
    style = "minimal",
    border = "rounded",
    title = " m-nvim · 使用说明 ",
    title_pos = "center",
    footer = width >= 40 and " / 搜索   j/k 移动   q/Esc 关闭 " or " q 关闭 ",
    footer_pos = "center",
  }
end

-- Render the guide's headings and shortcut lists without a Markdown plugin.
local function populate(buf, lines)
  local text, marks = {}, {}
  for _, line in ipairs(lines) do
    local heading = line:match("^## (.+)")
    local key, label = line:match("^%- `([^`]+)` (.+)")
    if heading then
      text[#text + 1] = ""
      marks[#text] = { hl_group = "Title", end_col = 2 + #heading }
      text[#text + 1] = "  " .. heading
    elseif key then
      marks[#text] = { hl_group = "Special", end_col = 2 + #key }
      local padding = string.rep(" ", math.max(2, 20 - vim.fn.strdisplaywidth(key)))
      text[#text + 1] = "  " .. key .. padding .. label
    elseif line ~= "" and not line:match("^# ") then
      text[#text + 1] = line
    end
  end
  api.nvim_buf_set_lines(buf, 0, -1, false, text)
  for row, mark in pairs(marks) do
    api.nvim_buf_set_extmark(buf, ns, row, 2, mark)
  end
end

local function open()
  local win = vim.t.m_help_win
  if win and api.nvim_win_is_valid(win) then
    api.nvim_set_current_win(win)
    return
  end

  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    vim.notify("无法读取使用说明 " .. path, vim.log.levels.ERROR)
    return
  end

  local buf = api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "m-nvim-help"
  populate(buf, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].readonly = true
  win = api.nvim_open_win(buf, true, layout())
  vim.t.m_help_win = win
  vim.wo[win].wrap = true
  vim.wo[win].winfixbuf = true

  -- Keep n/N in the editor on the user's previous search.
  local search = vim.fn.getreg("/")
  api.nvim_create_autocmd({ "BufEnter", "BufLeave" }, {
    buffer = buf,
    callback = function(event)
      if event.event == "BufEnter" then
        search = vim.fn.getreg("/")
      else
        vim.fn.setreg("/", search)
      end
    end,
  })

  for _, key in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", key, "<Cmd>close<CR>", { buffer = buf, desc = "Close m-nvim help" })
  end
end

api.nvim_create_autocmd("VimResized", {
  group = api.nvim_create_augroup("m_nvim_help", { clear = true }),
  callback = function()
    local win = vim.t.m_help_win
    if win and api.nvim_win_is_valid(win) then
      api.nvim_win_set_config(win, layout())
    end
  end,
})

api.nvim_create_user_command("MHelp", open, { desc = "Show m-nvim shortcuts" })
vim.keymap.set("n", "<leader>?", open, { desc = "使用说明" })
