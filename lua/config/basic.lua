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
map("n", "<leader>w", "<Cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<Cmd>quit<CR>", { desc = "Close window" })
map("n", "<leader>sv", "<Cmd>vsplit<CR>", { desc = "Split vertically" })
map("n", "<leader>ss", "<Cmd>split<CR>", { desc = "Split horizontally" })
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
