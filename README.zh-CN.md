# m-nvim

**在 Neovim 里读 Markdown，读到哪里，就改到哪里。** 只记得一句话也没关系，搜遍整个项目，跳到命中位置，直接改这一行。

[快速开始](#快速开始) · [按键速查](#按键速查) · [变更日志](CHANGELOG.md) · [English](README.md)

![在观星手册中搜索 red flashlight，跳到另一篇文档，勾选任务并查看排版效果](docs/assets/overview.gif)

## 快速开始

可以保留现有 Neovim 配置。以下命令使用独立的应用目录，平时执行 `nvim` 仍用原配置。

已在 **macOS 和 Neovim 0.12.2** 上验证。安装需要 Git 和网络。项目内容搜索需要 [ripgrep](https://github.com/BurntSushi/ripgrep)（`rg`），macOS 可运行 `brew install ripgrep`。快捷键菜单和内置帮助以中文为主。

### 安装

请使用新的 `m-nvim` 目录。已有同名配置时，先看[更新与移除](#更新与移除)。

```sh
config="${XDG_CONFIG_HOME:-$HOME/.config}/m-nvim"
git clone https://github.com/AlucPro/m-nvim.git "$config" &&
  NVIM_APPNAME=m-nvim nvim --headless -i NONE '+PackInstall' '+qa'
```

首次运行可能先提示插件缺失，随后开始安装。日常启动不会自动下载插件。

### 代码高亮

Python、JavaScript、TypeScript、SQL 和 Go 源码与标明语言的 Markdown 代码块共用 Tree-sitter 高亮。代码块也支持 `py`、`js`、`ts` 和 `golang` 等写法。

[nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter#requirements) 编译解析器需要 `tree-sitter-cli` 0.26.1 或以上版本、C 编译器、`curl` 和 `tar`。已安装命令行开发工具的 macOS 用户可运行 `brew install tree-sitter-cli`，再在 m-nvim 中执行 `:PackInstall` 并重启。缺少解析器时，源码保留 Neovim 自带的语法高亮。更换插件版本后，重启并运行 `:TSUpdate` 同步已安装的解析器。

### 试用观星手册

在同一个终端里执行以下命令，打开[示例项目](examples/field-notes/README.md)的临时副本。

```sh
demo=$(mktemp -d) &&
  cp -R "$config/examples/field-notes/." "$demo/" &&
  (cd "$demo" && NVIM_APPNAME=m-nvim nvim README.md)
```

1. 在普通模式依次按 `空格`、`f`、`g`，输入 `red flashlight`，按回车。
2. 按 `空格 mx` 勾选任务，再按 `j` 移开光标，这一行就会恢复排版。
3. 按 `空格 w` 保存，按 `空格 q` 退出。执行下方命令，检查文件实际改动。

```sh
diff -u "$config/examples/field-notes/guides/observing.md" "$demo/guides/observing.md"
```

应该只有一个复选框从 `[ ]` 变成 `[x]`。试用自己的笔记时，在项目目录运行 `NVIM_APPNAME=m-nvim nvim .`，或用 `NVIM_APPNAME=m-nvim nvim notes.md` 打开单个文件。

## 翻看长文，保留阅读位置

按 **Ctrl-G**，输入标题的一部分。用 ↑ 和 ↓ 在原文中预览不同章节，回车跳转。按 Esc 可恢复原来的光标和滚动位置。刚写完还没保存的标题也能搜到。

![在提纲中输入 sketch，预览两个章节，再按 Esc 回到原来的段落](docs/assets/outline.gif)

编辑区达到 104 列时，正文以 100 列宽度居中。光标移到某一行就能编辑 Markdown 源码，移开后表格、链接和任务恢复排版。图片保留为链接。

## 按键速查

按 **空格** 稍停，顶部会提示下一键。带 `+` 的选项可以展开。退格返回上一级，Esc 退出菜单。下表中的按键依次输入。

| 操作 | 按键 |
| --- | --- |
| 展开或收起目录树 | `空格 e` |
| 按文件名或相对路径查找 | `空格 ff` |
| 跨文件搜索已保存的内容 | `空格 fg` |
| 打开章节提纲 | `Ctrl-G` 或 `空格 mg` |
| 勾选任务、切换排版与源码 | `空格 mx` / `空格 mm` |
| 切换折行与居中、切换按词折行 | `空格 mvw` / `空格 mvl` |
| 左右分屏、上下分屏 | `空格 sv` / `空格 ss` |
| 移到左、下、上、右侧窗口 | `空格 sh` / `空格 sj` / `空格 sk` / `空格 sl` |
| 下一个、上一个缓冲区、文件信息 | `空格 bn` / `空格 bp` / `空格 bi` |
| 保存、关闭窗口 | `空格 w` / `空格 q` |
| 打开[使用说明](docs/usage.md) | `空格 ?` 或 `:MHelp` |

**项目搜索** 以当前标签页的工作目录为范围，默认跳过隐藏文件和 Git 忽略项。查找当前文件里未保存的内容用 `/`。项目内容搜索默认按字面匹配，用 Alt-R 切换正则。Ctrl-U/D 滚动预览，Ctrl-B/F 滚动结果列表，回车打开，Esc 返回原窗口。

## 更新与移除

- **更新 m-nvim** 时，先保存本地改动，在安装时的终端执行 `git -C "$config" pull --ff-only`。重启 m-nvim，用 `:PackInstall` 补齐新插件，再用 `:PackRestore` 同步锁定版本。
- **更新插件** 时，用 `:PackUpdate` 预览差异。更新或恢复的预览中，`:write` 确认，`:quit` 取消。更改生效后重启。回退时先切回旧版配置和对应锁文件，再执行 `:PackRestore`。
- **移除试用环境** 时，运行下方命令列出四个应用目录。核对路径、备份自己的改动并退出 m-nvim，再按需移除列出的 `m-nvim` 目录和临时示例副本。

```sh
NVIM_APPNAME=m-nvim nvim --clean --headless -i NONE \
  '+lua for _,k in ipairs({"config","data","state","cache"}) do print(vim.fn.stdpath(k)) end' '+qa'
```

**排查问题**　缺插件时用 `:PackInstall` 安装并重启。基础编辑和说明支持离线使用，缺目录树插件时回退到 netrw。文件搜索可以用 [fd](https://github.com/sharkdp/fd) 或 rg。Markdown 以纯文本打开时，用 `:checkhealth vim.treesitter` 检查内置的 `markdown` 和 `markdown_inline` 解析器。

## 实现与致谢

[章节提纲](lua/config/markdown/outline.lua)使用 Neovim 内置 Tree-sitter 解析器。[阅读排版](lua/config/markdown/)、[项目搜索](lua/config/search.lua)和[按键提示](lua/config/leader.lua)由独立 Lua 模块管理。阅读界面受 [Edamame](https://github.com/mijowi/edamame) 启发。

通过 `vim.pack` 管理 [nvim-tree](https://github.com/nvim-tree/nvim-tree.lua)、[render-markdown](https://github.com/MeanderingProgrammer/render-markdown.nvim)、[Snacks Picker](https://github.com/folke/snacks.nvim) 和 [which-key](https://github.com/folke/which-key.nvim)。

在仓库根目录执行 [tests/smoke.lua](tests/smoke.lua) 文件顶部的命令，可以快速检查本地安装。

如果 m-nvim 让你更容易翻阅和维护笔记，欢迎点个 Star 帮更多人发现它。[反馈问题](https://github.com/AlucPro/m-nvim/issues) · [MIT 许可证](LICENSE)
