-- Actions stay in their own modules so they work without the popup.
if not require("config.plugins").load("which-key.nvim") then
  return
end

local wk = require("which-key")
-- Keep Backspace at the first level from opening all Normal-mode mappings.
vim.keymap.set("n", "<leader><BS>", "<Nop>", { desc = "取消" })

wk.setup({
  preset = "modern",
  delay = 120,
  triggers = { { "<leader>", mode = "n" } },
  disable = { ft = { "m-nvim-help" } },
  plugins = { marks = false, registers = false, spelling = false, presets = false },
  win = {
    row = 0,
    col = 0.5,
    no_overlap = false,
    width = { min = 36, max = 68 },
    height = { min = 4, max = 10 },
    padding = { 0, 1 },
    border = "rounded",
    title = true,
  },
  layout = { width = { min = 16 }, spacing = 2 },
  icons = {
    mappings = false,
    group = "+",
    separator = "›",
    breadcrumb = "›",
    keys = { Space = "空格", BS = "退格" },
  },
  show_help = false,
})

wk.add({
  { "<leader>b", group = "缓冲区" },
  { "<leader>f", group = "搜索" },
  { "<leader>p", group = "插件" },
  { "<leader>s", group = "窗口" },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(event)
    wk.add({
      { "<leader>m", group = "Markdown", buffer = event.buf },
      { "<leader>mv", group = "显示", buffer = event.buf },
    })
  end,
})

local function colors()
  local bg = "#3a3733"
  local groups = {
    WhichKeyNormal = "#f0e7d7",
    WhichKeyDesc = "#f0e7d7",
    WhichKey = "#7acf29",
    WhichKeyTitle = "#7acf29",
    WhichKeyGroup = "#d4a773",
    WhichKeySeparator = "#aca69a",
    WhichKeyBorder = "#554f43",
  }
  for name, fg in pairs(groups) do
    vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, bold = name == "WhichKey" })
  end
end

colors()
vim.api.nvim_create_autocmd("ColorScheme", { callback = colors })
