# m-nvim

**A Markdown workspace for Neovim.** Find a sentence across a project, jump to it, and edit the source right inside the formatted page.

[Quick start](#quick-start) · [Key guide](#key-guide) · [Changelog](CHANGELOG.md) · [简体中文](README.zh-CN.md)

![Search the field notes for “red flashlight”, open the matching checklist and tick one task in Neovim](docs/assets/overview.gif)

## Quick start

Try m-nvim alongside your existing Neovim setup. The commands below use a separate app directory. Your usual `nvim` command stays unchanged.

Tested on **macOS with Neovim 0.12.2**. You’ll need Git, a network connection for installation, and [ripgrep](https://github.com/BurntSushi/ripgrep) (`rg`) for project search. On macOS, `brew install ripgrep` provides it. The shortcut menus and built-in help are primarily in Chinese. The [English key guide](#key-guide) covers the demo.

### Install

Use a fresh `m-nvim` directory. If you already have one, see [Updates and removal](#updates-and-removal).

```sh
config="${XDG_CONFIG_HOME:-$HOME/.config}/m-nvim"
git clone https://github.com/AlucPro/m-nvim.git "$config" &&
  NVIM_APPNAME=m-nvim nvim --headless -i NONE '+PackInstall' '+qa'
```

The first run may list missing plugins before installing them. Normal startup never downloads plugins.

### Code highlighting

Python, JavaScript, TypeScript, SQL and Go use Tree-sitter in source files and labeled Markdown fences. Short labels such as `py`, `js`, `ts` and `golang` work too.

To build the parsers, [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter#requirements) needs `tree-sitter-cli` 0.26.1 or later, a C compiler, `curl` and `tar`. On macOS with Command Line Tools, run `brew install tree-sitter-cli`, then run `:PackInstall` in m-nvim and restart. Without the parsers, source files keep Neovim’s built-in syntax highlighting. After changing the plugin version, restart and run `:TSUpdate` to sync installed parsers.

### Try the field notes

Run this in the same shell to open a temporary copy of the [sample project](examples/field-notes/README.md).

```sh
demo=$(mktemp -d) &&
  cp -R "$config/examples/field-notes/." "$demo/" &&
  (cd "$demo" && NVIM_APPNAME=m-nvim nvim README.md)
```

1. In Normal mode press `Space`, `f`, then `g`. Type `red flashlight` and press Enter.
2. Press `Space mx` to check the task. Move down with `j` to see the formatted line again.
3. Press `Space w` to save and `Space q` to quit. Run the command below to see exactly what changed.

```sh
diff -u "$config/examples/field-notes/guides/observing.md" "$demo/guides/observing.md"
```

Expect one checkbox to change from `[ ]` to `[x]`. To use your own notes, run `NVIM_APPNAME=m-nvim nvim .` in a project or `NVIM_APPNAME=m-nvim nvim notes.md` for a single file.

## Keep your place in a long document

Press **Ctrl-G** and type part of a heading. Use ↑ and ↓ to preview each section in the document. Enter jumps to it. Esc restores the cursor and scroll position you started with. The outline includes unsaved headings.

![Filter the outline for “sketch”, preview two sections and press Escape to return to the original paragraph](docs/assets/outline.gif)

The text centers at 100 columns when the editing area reaches 104 columns. Move onto a line to edit its Markdown source. Move away to see the table, link or task rendered again. Images stay as links.

## Key guide

Press **Space** and pause to see the next keys. A `+` opens a group. Backspace goes up one level and Esc closes the menu. Press the keys in sequence.

| Action | Keys |
| --- | --- |
| Browse files in the sidebar | `Space e` |
| Find a file by name or path | `Space ff` |
| Search saved text across the project | `Space fg` |
| Preview a section | `Ctrl-G` or `Space mg` |
| Toggle a task or switch between formatted text and source | `Space mx` / `Space mm` |
| Toggle wrapping and centering or change word wrapping | `Space mvw` / `Space mvl` |
| Split vertically or horizontally | `Space sv` / `Space ss` |
| Move left, down, up or right | `Space sh` / `Space sj` / `Space sk` / `Space sl` |
| Next buffer, previous buffer or file info | `Space bn` / `Space bp` / `Space bi` |
| Save or close the window | `Space w` / `Space q` |
| Open the [Chinese guide](docs/usage.md) | `Space ?` or `:MHelp` |

**Search** uses the tab’s working directory and skips hidden and Git-ignored paths by default. Use `/` for unsaved text in the current buffer. Project search starts in literal mode. Alt-R toggles regular expressions. Use Ctrl-U/D to scroll the preview and Ctrl-B/F to scroll the list. Enter opens the result and Esc returns to the original window.

## Updates and removal

- **Update m-nvim** with `git -C "$config" pull --ff-only` from the installation shell. Save local changes first. Restart m-nvim, run `:PackInstall` for any new plugins, then `:PackRestore` to match the lockfile.
- **Review plugin updates** with `:PackUpdate`. In the update or restore preview, use `:write` to apply or `:quit` to cancel. Restart after changes. To roll back, check out the earlier configuration and its lockfile, then run `:PackRestore`.
- **Remove the trial** by running the command below to list the four app directories. Inspect and back up your changes, quit m-nvim, then remove only the listed `m-nvim` folders and the temporary demo copy if no longer needed.

```sh
NVIM_APPNAME=m-nvim nvim --clean --headless -i NONE \
  '+lua for _,k in ipairs({"config","data","state","cache"}) do print(vim.fn.stdpath(k)) end' '+qa'
```

**Troubleshooting.** If a plugin is missing, run `:PackInstall` and restart. Basic editing and help work offline. The sidebar falls back to netrw. File search can use [fd](https://github.com/sharkdp/fd) or rg. If Markdown opens as plain text, check `:checkhealth vim.treesitter` for the bundled `markdown` and `markdown_inline` parsers.

## Under the hood

The [outline](lua/config/markdown/outline.lua) uses Neovim’s Tree-sitter parsers. The [reading layout](lua/config/markdown/), [search](lua/config/search.lua) and [key guide](lua/config/leader.lua) live in separate Lua modules. The reading experience takes inspiration from [Edamame](https://github.com/mijowi/edamame).

Built with [nvim-tree](https://github.com/nvim-tree/nvim-tree.lua), [render-markdown](https://github.com/MeanderingProgrammer/render-markdown.nvim), [Snacks Picker](https://github.com/folke/snacks.nvim) and [which-key](https://github.com/folke/which-key.nvim), managed by `vim.pack`.

To check a local installation, run the command at the top of [tests/smoke.lua](tests/smoke.lua) from the repository root.

If m-nvim helps you work through your notes, a star helps others find it. [Report an issue](https://github.com/AlucPro/m-nvim/issues) · [MIT license](LICENSE)
