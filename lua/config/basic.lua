local opt = vim.opt

-- Display and indentation
opt.number = true
opt.wrap = false
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2

-- Search and editing
opt.ignorecase = true
opt.smartcase = true
opt.undofile = true
opt.clipboard = "unnamedplus"

-- Normal-mode shortcuts
local map = vim.keymap.set
map("n", "<leader>w", "<Cmd>write<CR>", { desc = "保存" })
map("n", "<leader>q", "<Cmd>quit<CR>", { desc = "关闭窗口" })
map("n", "<leader>sv", "<Cmd>vsplit<CR>", { desc = "左右分屏" })
map("n", "<leader>ss", "<Cmd>split<CR>", { desc = "上下分屏" })
map("n", "<leader>sh", "<C-w>h", { desc = "移到左窗" })
map("n", "<leader>sj", "<C-w>j", { desc = "移到下窗" })
map("n", "<leader>sk", "<C-w>k", { desc = "移到上窗" })
map("n", "<leader>sl", "<C-w>l", { desc = "移到右窗" })
map("n", "<leader>bn", "<Cmd>bnext<CR>", { desc = "下一个" })
map("n", "<leader>bp", "<Cmd>bprevious<CR>", { desc = "上一个" })
map("n", "<leader>bi", "<Cmd>file<CR>", { desc = "文件信息" })
map("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Reload external changes only when the buffer has no unsaved edits.
opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  group = vim.api.nvim_create_augroup("basic_file_sync", { clear = true }),
  desc = "Check the current file for external changes",
  callback = function(event)
    local buf = vim.bo[event.buf]
    if buf.buftype == "" and not buf.modified then
      vim.cmd.checktime(event.buf)
    end
  end,
})
