-- Run after :PackInstall with the five parsers installed:
-- nvim --headless -n -i NONE -u ./init.lua '+luafile tests/highlight.lua'
local api = vim.api
assert(#api.nvim_list_uis() == 0, "Run this check in a fresh headless session")

local samples = {
  { "py", "python", "def greet(name): return f'Hi {lookup(name)}'", "lookup", "function.call" },
  { "js", "javascript", "async function greet() { return await loadUser() }", "loadUser", "function.call" },
  { "ts", "typescript", "interface User { name: string }", "User", "type" },
  { "sql", "sql", "SELECT COUNT(*) FROM users WHERE id > 42", "COUNT", "function.call" },
  { "go", "go", 'func greet() string { return fmt.Sprintf("Hi") }', "Sprintf", "function.method.call" },
}

local function open(ext, lines, filetype)
  local path = vim.fn.tempname() .. "." .. ext
  vim.fn.writefile(lines, path)
  vim.cmd.edit(vim.fn.fnameescape(path))
  assert(vim.bo.filetype == filetype, "Unexpected filetype for ." .. ext)
  assert(vim.b.ts_highlight, "No Tree-sitter highlighting for " .. filetype)
  vim.treesitter.get_parser(0):parse(true)
end

local function check_capture(row, sample)
  local _, lang, line, token, expected = unpack(sample)
  local col = assert(line:find(token, 1, true)) - 1
  for _, match in ipairs(vim.treesitter.get_captures_at_pos(0, row, col)) do
    if match.lang == lang and match.capture == expected then
      return
    end
  end
  error(("Missing @%s.%s on %s in %s"):format(expected, lang, token, vim.bo.filetype))
end

local function check()
  local markdown, blocks = {}, {}
  for _, sample in ipairs(samples) do
    local ext, lang, line = unpack(sample)
    open(ext, { line }, lang)
    check_capture(0, sample)
    local alias = lang == "go" and "golang" or ext
    for _, label in ipairs(vim.list.unique({ lang, alias })) do
      blocks[#markdown + 1] = sample
      vim.list_extend(markdown, { "```" .. label, line, "```", "" })
    end
  end
  open("md", markdown, "markdown")
  for row, sample in pairs(blocks) do
    check_capture(row, sample)
  end
  assert(vim.v.errmsg == "", vim.v.errmsg)
end

local ok, err = xpcall(check, debug.traceback)
if not ok then
  api.nvim_err_writeln(err)
  vim.cmd("cquit 1")
end
print("Source and Markdown highlight checks passed")
vim.cmd("qa!")
