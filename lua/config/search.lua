if not require("config.plugins").load("snacks.nvim") then
  return
end

local snacks = require("snacks")

-- Show only the line number. Keep the zero-based byte offset for jumping.
local function format_match(item, picker)
  local row, col = unpack(item.pos)
  local display = vim.tbl_extend("force", item, { pos = { row, 0 } })
  -- Leave room for the match in narrow lists, without splitting UTF-8 text.
  local prefix = item.line:sub(1, col)
  local length = vim.fn.strchars(prefix)
  if item.positions and length > 12 then
    local start = "…" .. vim.fn.strcharpart(prefix, length - 6)
    display.line = start .. item.line:sub(col + 1)
    display.positions = vim.tbl_map(function(pos)
      return pos - col + #start
    end, item.positions)
  end
  return snacks.picker.format.file(display, picker)
end

snacks.setup({
  picker = {
    enabled = true,
    ui_select = false,
    -- Clear the input window's ruler after returning to the document.
    on_close = function()
      vim.schedule(function()
        vim.cmd("redraw!")
      end)
    end,
    prompt = "> ",
    icons = { files = { enabled = false }, ui = { live = "" } },
    toggles = { regex = { icon = "正则", value = true } },
    formatters = { file = { min_width = 14, truncate = "left" } },
    previewers = { file = { max_line_length = 4096 } },
    sources = {
      files = { title = "搜索文件" },
      grep = {
        title = "搜索内容",
        regex = false,
        args = { "--max-columns=4096" },
        format = format_match,
      },
    },
    win = {
      input = {
        keys = {
          ["<Esc>"] = { "cancel", mode = { "i", "n" } },
          ["<c-u>"] = { "preview_scroll_up", mode = { "i", "n" } },
          ["<c-d>"] = { "preview_scroll_down", mode = { "i", "n" } },
          ["<c-b>"] = { "list_scroll_up", mode = { "i", "n" } },
          ["<c-f>"] = { "list_scroll_down", mode = { "i", "n" } },
        },
      },
    },
  },
})

local function colors()
  local bg, accent, muted = "#3a3733", "#7acf29", "#aca69a"
  local groups = {
    SnacksPicker = { fg = "#f0e7d7", bg = bg },
    SnacksPickerBorder = { fg = muted, bg = bg },
    SnacksPickerTitle = { fg = accent, bg = bg },
    SnacksPickerPrompt = { fg = accent },
    SnacksPickerMatch = { fg = accent, bold = true },
    SnacksPickerSearch = { fg = bg, bg = accent },
    SnacksPickerDir = { fg = muted },
    SnacksPickerRow = { fg = "#d4a773" },
    SnacksPickerListCursorLine = { bg = "#554f43" },
    SnacksPickerPreviewCursorLine = { bg = "#554f43" },
  }
  for name, attrs in pairs(groups) do
    vim.api.nvim_set_hl(0, name, attrs)
  end
end

colors()
vim.api.nvim_create_autocmd("ColorScheme", { callback = colors })

-- Resolve the tab directory on each invocation, including from nvim-tree.
vim.keymap.set("n", "<leader>ff", function()
  if vim.fn.executable("fd") == 0 and vim.fn.executable("fdfind") == 0 and vim.fn.executable("rg") == 0 then
    vim.notify("搜索文件需要 fd 或 ripgrep (rg)，请安装其中一个", vim.log.levels.WARN)
    return
  end
  snacks.picker.files({ cwd = vim.fn.getcwd(-1, 0) })
end, { desc = "搜索文件" })

vim.keymap.set("n", "<leader>fg", function()
  if vim.fn.executable("rg") == 0 then
    vim.notify("搜索内容需要 ripgrep (rg)，请先安装 ripgrep", vim.log.levels.WARN)
    return
  end
  snacks.picker.grep({ cwd = vim.fn.getcwd(-1, 0) })
end, { desc = "搜索内容" })
