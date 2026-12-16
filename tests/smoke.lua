-- From the repository root, with plugins installed in the m-nvim profile:
-- NVIM_APPNAME=m-nvim nvim --headless -n -i NONE -u ./init.lua '+luafile tests/smoke.lua'
local api = vim.api
assert(#api.nvim_list_uis() == 0, "Run this check in a fresh headless session")

local function check()
  assert(vim.v.errmsg == "", vim.v.errmsg)
  for _, key in ipairs({ " e", " ?", " ff", " fg", " ss", " bn", " pi" }) do
    assert(vim.fn.maparg(key, "n", false, true).desc, "Missing mapping: " .. key)
  end
  assert(vim.fn.maparg(" mg", "n") == "")
  local path = "examples/field-notes/guides/observing.md"
  local original = vim.fn.readfile(path)
  vim.cmd.edit(path)
  assert(vim.bo.filetype == "markdown" and vim.wo.wrap)
  for _, key in ipairs({ "<C-g>", " mg", " mx", " mm", " mvl", " mvw" }) do
    assert(vim.fn.maparg(key, "n", false, true).buffer == 1, "Missing Markdown mapping: " .. key)
  end

  local outline = require("config.markdown.outline")
  local headings = outline.collect(0)
  assert(headings[1].title == "A night under the stars")
  assert(headings[#headings].title == "Pack down")
  assert(not vim.bo.modified)

  local row = vim.fn.search("Pack the red flashlight", "w")
  assert(row > 0, "Missing demo task")
  local toggle = vim.fn.maparg(" mx", "n", false, true).callback
  toggle()
  local expected = vim.deepcopy(original)
  expected[row] = "- [x] Pack the red flashlight"
  assert(vim.deep_equal(expected, api.nvim_buf_get_lines(0, 0, -1, false)))

  api.nvim_buf_set_lines(0, 0, -1, false, {
    "标题", "====", "", "> ## Quote", "", "~~~md", "# Example", "- [ ] Example", "~~~",
  })
  api.nvim_win_set_cursor(0, { 8, 0 })
  toggle()
  assert(api.nvim_get_current_line() == "- [ ] Example")
  headings = outline.collect(0)
  assert(#headings == 1 and headings[1].title == "标题")
  assert(vim.deep_equal(original, vim.fn.readfile(path)))
  assert(vim.v.errmsg == "", vim.v.errmsg)
end

local ok, err = xpcall(check, debug.traceback)
if not ok then
  api.nvim_err_writeln(err)
  vim.cmd("cquit 1")
end
print("m-nvim smoke checks passed")
vim.cmd("qa!")
