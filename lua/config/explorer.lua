local toggle = "<leader>e"
local opts = { desc = "Toggle file explorer" }

if not require("config.plugins").load("nvim-tree.lua") then
  vim.keymap.set("n", toggle, "<Cmd>Lexplore<CR>", opts)
  return
end

require("nvim-tree").setup({
  disable_netrw = true,
  hijack_netrw = false,
  hijack_directories = { enable = false },
  view = { side = "left", width = 26 },
  renderer = {
    icons = {
      show = { file = false, folder = false, git = false, bookmarks = false },
      glyphs = { folder = { arrow_closed = ">", arrow_open = "v" } },
    },
  },
  filters = { dotfiles = false, git_ignored = false },
  git = { enable = false },
  filesystem_watchers = { enable = true },
  update_focused_file = { enable = true, update_root = { enable = true } },
  actions = {
    change_dir = { enable = false },
    open_file = { window_picker = { enable = false } },
  },
})

local tree = require("nvim-tree.api").tree
vim.keymap.set("n", toggle, function()
  local path = vim.api.nvim_buf_get_name(0) == "" and vim.fn.getcwd() or nil
  tree.toggle({ path = path, find_file = true, update_root = true })
end, opts)

-- Keep an editing window beside the tree when opening a directory.
vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("explorer", { clear = true }),
  desc = "Open directories in the sidebar",
  nested = true,
  callback = function(event)
    local path = vim.api.nvim_buf_get_name(event.buf)
    local buf = vim.bo[event.buf]
    if buf.buftype ~= "" or buf.modified or vim.fn.isdirectory(path) == 0 then
      return
    end

    buf.bufhidden = "wipe"
    vim.cmd.enew()
    vim.cmd.tcd(vim.fn.fnameescape(path))
    if tree.is_visible() then
      tree.change_root(path)
    end
    tree.open({ path = path })
  end,
})
