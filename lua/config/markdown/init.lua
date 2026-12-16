local api = vim.api

-- Neovim's built-in Markdown ftplugin starts Tree-sitter before our FileType hook.
for _, lang in ipairs({ "markdown", "markdown_inline" }) do
  if not vim.treesitter.language.add(lang) then
    vim.g.filetype_md = "text"
    vim.notify("缺少 " .. lang .. " 解析器，已切换到纯文本。请检查 :checkhealth vim.treesitter", vim.log.levels.WARN)
    return
  end
end

local ui = require("config.markdown.ui")
local group = api.nvim_create_augroup("markdown_editing", { clear = true })

-- Keep the two-space indentation from basic.lua.
vim.g.markdown_recommended_style = 0

local function toggle_task()
  local line = api.nvim_get_current_line()
  local pos, state = line:match("^%s*[-*+]%s+%[()([ xX])%]")
  if not pos then
    return
  end
  local row = api.nvim_win_get_cursor(0)[1] - 1
  -- Leave examples inside fenced code blocks untouched.
  local parser = vim.treesitter.get_parser(0, "markdown")
  if parser then
    parser:parse({ row, row + 1 })
    local node = vim.treesitter.get_node({ pos = { row, pos - 1 }, ignore_injections = true })
    while node do
      if node:type() == "fenced_code_block" then
        return
      end
      node = node:parent()
    end
  end
  api.nvim_buf_set_text(0, row, pos - 1, row, pos, { state == " " and "x" or " " })
end

api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  callback = function(event)
    for _, key in ipairs({ "j", "k" }) do
      vim.keymap.set("n", key, function()
        return vim.v.count == 0 and "g" .. key or key
      end, { buffer = event.buf, expr = true, desc = "Move by screen line unless counted" })
    end
    local function map(key, action, desc)
      vim.keymap.set("n", key, action, { buffer = event.buf, desc = desc })
    end
    map("<leader>mx", toggle_task, "勾选任务")
    map("<leader>mvw", "<Cmd>setlocal wrap!<CR>", "折行与居中")
    map("<leader>mvl", "<Cmd>setlocal linebreak!<CR>", "按词折行")
    if vim.bo[event.buf].buftype == "" then
      local function outline()
        require("config.markdown.outline").open()
      end
      map("<C-g>", outline, "章节提纲")
      map("<leader>mg", outline, "章节提纲")
    end
    ui.apply()
    require("config.markdown.render").attach(event.buf)
  end,
})

-- A loaded buffer can be displayed in a new window without another FileType event.
api.nvim_create_autocmd("BufWinEnter", {
  group = group,
  callback = function(event)
    if vim.bo[event.buf].filetype == "markdown" then
      ui.apply()
    end
  end,
})
