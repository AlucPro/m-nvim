local M = {}

-- The plugin reads this configuration when :packadd sources its entry point.
vim.g.render_markdown_config = {
  render_modes = { "n", "i", "c" },
  anti_conceal = { enabled = true, above = 0, below = 0 },
  heading = {
    sign = false,
    icons = { "" },
    position = "inline",
    backgrounds = { "NoteTitle", "NoteSection", "NoteSubheading" },
  },
  code = { sign = false, language_icon = false, language_border = " ", left_pad = 1 },
  bullet = { icons = { "•", "◦" } },
  checkbox = {
    unchecked = { icon = "[ ]" },
    checked = { icon = "[✓]" },
    custom = { todo = { rendered = "[-]" } },
  },
  quote = { icon = "▎" },
  link = { enabled = false },
  latex = { enabled = false },
}

local available = require("config.plugins").load("render-markdown.nvim")

function M.attach(buf)
  if available then
    vim.keymap.set("n", "<leader>mm", "<Cmd>RenderMarkdown buf_toggle<CR>", {
      buffer = buf,
      desc = "Toggle Markdown rendering for this document",
    })
  end
end

return M
