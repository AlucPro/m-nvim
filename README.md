# m-nvim

以阅读和编辑 Markdown 为主的个人 Neovim 配置。已在 macOS、Neovim 0.12.2 上验证，使用内置的 `markdown` 和 `markdown_inline` 解析器。基础编辑和帮助无需外部插件。

## 快速开始

1. 将仓库放到 Neovim 配置目录（通常为 `~/.config/nvim`），保留 `nvim-pack-lock.json`。已有配置请先备份。
2. 安装 Git 后联网执行 `nvim --headless -i NONE '+PackInstall' '+qa'`。首次启动时可能先显示缺失提示。
3. 用 `nvim --headless -i NONE '+qa'` 复查启动输出。运行 `nvim .` 打开左侧目录树，或用 `nvim README.md` 直接编辑文件。

在普通模式按 **空格**，稍停即可在顶部看到下一键的提示。`+` 表示分组。例如在 Markdown 中依次按 `空格 m v` 查看显示选项。退格返回上一级，在首层按退格退出。`Esc` 可从任意层退出。熟悉后可以直接连按。

在编辑区或目录树按 **空格再按问号**，或执行 `:MHelp`，可打开[使用说明](./docs/usage.md)。按 `/` 搜索，按 `q` 或 `Esc` 返回原窗口。说明浮窗不依赖插件。

| 常用操作 | 普通模式按键 |
| --- | --- |
| 保存、关闭窗口 | `空格 w`、`空格 q` |
| 展开或收起目录树 | `空格 e` |
| 搜索项目文件、搜索文件内容 | `空格 ff`、`空格 fg` |
| 搜索并跳转到 Markdown 标题 | `空格 mg` 或 `Ctrl-G` |
| 切换 Markdown 任务 | `空格 mx` |
| 切换当前文档的排版和源码 | `空格 mm` |
| 切换折行与居中、切换按词折行 | `空格 mvw`、`空格 mvl` |
| 窗口、缓冲区、插件管理分组 | `空格 s`、`空格 b`、`空格 p` |

在 Markdown 普通模式按 `Ctrl-G` 打开提纲，直接输入标题关键词，用 `↑ / ↓` 预览章节，按 `Enter` 跳转或 `Esc` 返回原位置。提纲使用 Neovim 内置解析器，无需额外插件。

Markdown 使用深色阅读界面，隐藏行号，长段落按窗口宽度折行。光标所在行露出源码。图片保留为链接，不自动下载。宽表可以先收起左树，或切换源码后用 `:setlocal nowrap` 横向查看。

## 项目搜索

在编辑区或左侧目录树按 `空格 ff`，输入文件名或相对路径。按 `空格 fg` 搜索已保存的文件内容，默认按字面匹配，`Alt-R` 切换正则。用 `↑ / ↓` 选择并预览，`Enter` 打开或跳到命中处，`Esc` 取消。

搜索范围是当前标签页的工作目录，默认跳过隐藏文件和 Git 忽略项。用 `nvim 项目目录` 启动可直接在该目录搜索。查找当前文件中尚未保存的修改用 `/`。

内容搜索需要 [ripgrep](https://github.com/BurntSushi/ripgrep)（`rg`）。文件搜索优先使用 [fd](https://github.com/sharkdp/fd)，也可用 `rg`。macOS 用户可运行 `brew install ripgrep` 满足两项需求。

## 插件管理

使用内置 `vim.pack` 管理 [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua)、[render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)、[snacks.nvim](https://github.com/folke/snacks.nvim) 和 [which-key.nvim](https://github.com/folke/which-key.nvim)。安装和更新需要 Git 及网络连接。

按 `空格 pi`、`空格 pu`、`空格 pr` 可分别填入下表三条命令。按回车执行，按 `Esc` 取消。

| 命令 | 用途 |
| --- | --- |
| `:PackInstall` | 按清单安装缺少的插件，有锁定版本时优先使用该版本 |
| `:PackUpdate` | 获取更新并预览版本差异 |
| `:PackRestore` | 按当前 `nvim-pack-lock.json` 同步插件版本 |

更新和恢复的预览中，用 `:write` 确认或 `:quit` 取消。安装或切换版本后重启 Neovim。回滚时先恢复已验证的锁文件，重启后执行 `:PackRestore`。

日常启动不自动下载。缺少 which-key 时仍可直接连按快捷键。缺少目录插件时用 netrw 浏览文件，缺少渲染插件时保留原文编辑和任务切换，`空格 mm` 不绑定。联网后再执行 `:PackInstall`。如仍未渲染，用 `:checkhealth vim.treesitter` 检查解析器。

## 调整与替换

通用设置见 [basic.lua](./lua/config/basic.lua)，目录行为见 [explorer.lua](./lua/config/explorer.lua)，项目搜索见 [search.lua](./lua/config/search.lua)。[leader.lua](./lua/config/leader.lua) 管理按键提示、分组与配色，功能快捷键在各自模块定义。[Markdown 目录](./lua/config/markdown/) 内的 `init.lua` 管理按键与事件，`ui.lua` 管理窗口与配色，`render.lua` 管理渲染。

只想停用渲染时，注释 Markdown 入口中的 `require("config.markdown.render").attach(event.buf)` 并重启。更换插件时，修改 [插件清单](./lua/config/plugins.lua) 和对应功能模块，安装并验证新插件。确认旧插件不再使用后，用 `vim.pack.del()` 从管理目录和锁文件中移除旧项。提交配置时一并提交生成的锁文件。
