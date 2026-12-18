local M = {}

local specs = {
  { name = "nvim-tree.lua", src = "https://github.com/nvim-tree/nvim-tree.lua" },
  { name = "nvim-treesitter", src = "https://github.com/nvim-treesitter/nvim-treesitter" },
  { name = "render-markdown.nvim", src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
  { name = "snacks.nvim", src = "https://github.com/folke/snacks.nvim" },
  { name = "which-key.nvim", src = "https://github.com/folke/which-key.nvim" },
}
local names = vim.tbl_map(function(spec)
  return spec.name
end, specs)
local root = vim.fn.stdpath("data") .. "/site/pack/core/opt/"

local function installed(name)
  return vim.fn.isdirectory(root .. name) == 1
end

-- The first vim.pack call can install missing entries from the lockfile.
-- Only explicit management commands should reach it.
vim.api.nvim_create_user_command("PackInstall", function()
  vim.pack.add(specs, { confirm = false, load = false })
  require("config.highlight").install()
end, { desc = "Install configured plugins" })

vim.api.nvim_create_user_command("PackUpdate", function()
  vim.pack.update(names)
end, { desc = "Review plugin updates" })

vim.api.nvim_create_user_command("PackRestore", function()
  vim.pack.update(names, { target = "lockfile" })
end, { desc = "Review changes to match the plugin lockfile" })

-- Leave the command line open so Enter confirms and Esc cancels.
vim.keymap.set("n", "<leader>pi", ":<C-u>PackInstall", { desc = "安装缺失插件" })
vim.keymap.set("n", "<leader>pu", ":<C-u>PackUpdate", { desc = "预览更新" })
vim.keymap.set("n", "<leader>pr", ":<C-u>PackRestore", { desc = "按锁文件恢复" })

local missing = vim.tbl_filter(function(name)
  return not installed(name)
end, names)
if #missing > 0 then
  local message = "缺少插件 " .. table.concat(missing, ", ") .. "，请运行 :PackInstall 后重启 Neovim"
  vim.notify(message, vim.log.levels.WARN)
end

-- Feature modules decide when to load their plugins and how to fall back.
function M.load(name)
  if not installed(name) then
    return false
  end
  -- During init, Neovim will source plugin scripts after reading init.lua.
  vim.cmd.packadd({ name, bang = vim.v.vim_did_init == 0 })
  return true
end

return M
