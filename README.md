# m-nvim

以阅读和编辑 Markdown 为主的个人 Neovim 配置。已在 macOS、Neovim 0.12.2 上验证，使用内置的 `markdown` 和 `markdown_inline` 解析器。基础编辑和帮助无需外部插件。

## 快速开始

1. 将仓库放到 Neovim 配置目录（通常为 `~/.config/nvim`），保留 `nvim-pack-lock.json`。已有配置请先备份。
2. 安装 Git 后联网执行 `nvim --headless -i NONE '+PackInstall' '+qa'`。首次启动时可能先显示缺失提示。
3. 用 `nvim --headless -i NONE '+qa'` 复查启动输出。运行 `nvim .` 打开左侧目录树，或用 `nvim README.md` 直接编辑文件。

在普通模式下按 **空格再按问号**，或执行 `:MHelp`，可在编辑区或目录树中打开[使用说明](./docs/usage.md)。按 `/` 搜索，按 `q` 或 `Esc` 返回原窗口。浮窗每次打开时读取这份文档，不依赖插件。

| 常用操作 | 普通模式按键 |
| --- | --- |
| 保存、关闭窗口 | `空格 w`、`空格 q` |
| 展开或收起目录树 | `空格 e` |
| 切换 Markdown 任务 | `空格 mx` |
| 切换当前文档的排版和源码 | `空格 mm` |

Markdown 使用深色阅读界面，隐藏行号，长段落按窗口宽度折行。光标所在行露出源码。图片保留为链接，不自动下载。宽表可以先收起左树，或切换源码后用 `:setlocal nowrap` 横向查看。

## 插件管理

使用内置 `vim.pack` 管理 [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) 和 [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)。安装和更新需要 Git 及网络连接。

| 命令 | 用途 |
| --- | --- |
| `:PackInstall` | 按清单安装缺少的插件，有锁定版本时优先使用该版本 |
| `:PackUpdate` | 获取更新并预览版本差异 |
| `:PackRestore` | 按当前 `nvim-pack-lock.json` 同步插件版本 |

更新和恢复的预览中，用 `:write` 确认或 `:quit` 取消。安装或切换版本后重启 Neovim。回滚时先恢复已验证的锁文件，重启后执行 `:PackRestore`。

日常启动不自动下载。缺少目录插件时用 netrw 浏览文件，缺少渲染插件时保留原文编辑和任务切换，`空格 mm` 不绑定。联网后再执行 `:PackInstall`。如仍未渲染，用 `:checkhealth vim.treesitter` 检查解析器。

## 调整与替换

通用设置见 [basic.lua](./lua/config/basic.lua)，目录行为见 [explorer.lua](./lua/config/explorer.lua)。[Markdown 目录](./lua/config/markdown/) 内的 `init.lua` 管理按键与事件，`ui.lua` 管理窗口与配色，`render.lua` 管理渲染。

只想停用渲染时，注释 Markdown 入口中的 `require("config.markdown.render").attach(event.buf)` 并重启。更换插件时，修改 [插件清单](./lua/config/plugins.lua) 和对应功能模块，安装并验证新插件。确认旧插件不再使用后，用 `vim.pack.del()` 从管理目录和锁文件中移除旧项。提交配置时一并提交生成的锁文件。
