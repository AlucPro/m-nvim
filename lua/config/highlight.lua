local M = {}
local languages = { "python", "javascript", "typescript", "sql", "go" }
local group = vim.api.nvim_create_augroup("code_highlight", { clear = true })

require("config.plugins").load("nvim-treesitter")

-- Markdown's built-in injection query resolves fence labels as filetypes.
vim.treesitter.language.register("python", "py")
vim.treesitter.language.register("javascript", "js")
vim.treesitter.language.register("typescript", "ts")
vim.treesitter.language.register("go", "golang")

-- The default scheme gives types, numbers and variables the same foreground.
-- Scope the extra contrast to these languages, including injected code.
local function colors()
  if vim.g.colors_name and vim.g.colors_name ~= "default" then
    return
  end
  local dark = vim.o.background == "dark"
  local function paint(captures, fg, ctermfg, bold)
    for _, lang in ipairs(languages) do
      for _, capture in ipairs(captures) do
        vim.api.nvim_set_hl(0, "@" .. capture .. "." .. lang, {
          fg = fg, ctermfg = ctermfg, bold = bold, default = true,
        })
      end
    end
  end
  paint({
    "keyword", "keyword.function", "keyword.return", "keyword.type", "keyword.import",
    "keyword.conditional", "keyword.repeat", "keyword.coroutine", "keyword.exception",
    "keyword.modifier", "keyword.operator",
  }, dark and "#ef997f" or "#972f17", "Red", true)
  paint({ "type", "type.builtin", "type.definition" }, dark and "#edc176" or "#795100", "Yellow")
  paint({ "number", "number.float", "boolean" }, dark and "#d6b5fa" or "#6a3699", "Magenta")
end

colors()
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = colors })

-- Keep Vim syntax active if either the parser or its queries are missing.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = languages,
  callback = function(event)
    local lang = event.match
    local ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
    if ok and query then
      vim.treesitter.start(event.buf, lang)
    end
  end,
})

function M.install()
  if vim.fn.executable("tree-sitter") == 0 then
    vim.notify("缺少 tree-sitter-cli，保留基础语法高亮。安装后再运行 :PackInstall", vim.log.levels.WARN)
    return
  end
  -- Headless installs exit immediately after :PackInstall.
  local ok = require("nvim-treesitter").install(languages, { summary = true }):wait(300000)
  if not ok then
    vim.notify("部分高亮解析器安装失败，请检查 :messages 后重试 :PackInstall", vim.log.levels.WARN)
  end
end

return M
