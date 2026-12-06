# Neovim setup

I'd like to make a neovim setup. I'm going to write a spec in this note: SPECS.md
When you are ready, say OK

## 1. Core

### 1.1 Layout

`~/.config/nvim` is the config root folder.

| Path | Purpose |
| --- | --- |
| `init.lua` | Enables `vim.loader` for faster startup, then requires the files below directly, in order |
| `lua/khanhcao/` | My config lives here |
| `lua/khanhcao/utils/` | Shared helpers |
| `lua/khanhcao/utils/init.lua` | Returns a table of helper modules, empty for now. Later steps add modules like `utils/editor.lua`, exposed as `editor`. |
| `lua/khanhcao/config/` | Plain Neovim settings, one file per name below |
| `lua/khanhcao/plugins/init.lua` | Installs every plugin in one `vim.pack.add` call, then requires each group file |
| `lua/khanhcao/plugins/<group>.lua` | Each plugin group gets its own file next to it (e.g. `ui.lua`), which configures its plugins with `require("<plugin>").setup({ ... })` |
| `lua/khanhcao/plugins/keymaps.lua` | Every keymap that uses a plugin, required last so all plugins are set up first. Group files hold no keymaps. |

`init.lua` load order:

1. `khanhcao.utils`, assigned to the global `Khanhcao`
2. `khanhcao.config.options`, `.keymaps`, `.autocmds`, `.commands`, `.workarounds`
3. `khanhcao.plugins`

Lua files are indented with tabs, formatted by stylua with its defaults.

### 1.2 Leader and basics

| Setting | Value | Why |
| --- | --- | --- |
| Leader and local leader | Space | |
| `mouse` | off | Keyboard-only |
| `clipboard` | `unnamedplus` | Yank and paste go through the system clipboard |
| `tabstop`, `shiftwidth`, `softtabstop` | 2 | Indent is 2 spaces. Fits yaml indentation. |
| `expandtab`, `smartindent` | on | |
| `iskeyword` | adds `-` | `foo-bar` is one word. Fits CSS classes and kebab-case names. |

### 1.3 Look of the buffer

| Setting | Value | Why |
| --- | --- | --- |
| `number` + `relativenumber` | on | Hybrid line numbers, so the cursor line shows its real number |
| `cursorline` | on | |
| `wrap` | off | |
| `scrolloff`, `sidescrolloff` | 10, 8 | |
| `signcolumn` | always on | Text doesn't jump when git or diagnostic marks appear |
| `cmdheight` | 0 | Maximizes vertical space |
| `laststatus` | 3 | One global statusline. Maximizes vertical space. |
| `winborder` | rounded | Rounded borders on every float |
| `pumheight`, `pumblend` | 10, 10 | Popup menu: at most 10 rows, slightly see-through |
| `showmatch`, `matchtime` | on, 2 | Matching brackets flash briefly |
| `title` | on | The terminal tab shows the file name |
| `fillchars` | `diff:╱` | Diagonal fill in empty diff areas |

### 1.4 Search, files, undo

| Setting | Value | Why |
| --- | --- | --- |
| `ignorecase` + `smartcase` | on | Case-insensitive until a capital letter is typed |
| `path` | adds `**` | `:find` searches subfolders |
| `wildmode` | `longest:full,full` | `:` completion |
| `wildignore` | `*/node_modules/*`, `*.o`, `*.obj`, `*.pyc`, `*.class`, `*.jar` | `:` completion skips these |
| `swapfile`, `writebackup` | off | Swap files only get in the way |
| `undofile` | on, in `~/.cache/nvim/undodir` | Persistent undo: undo survives closing the file |
| `updatetime` | 300 | Faster CursorHold events |
| `timeoutlen`, `ttimeoutlen` | 500, 0 | Key sequences resolve without lag |

### 1.5 Splits and folds

| Setting | Value | Why |
| --- | --- | --- |
| `splitbelow`, `splitright` | on | New splits open below and to the right |
| Folds | from Treesitter | Folds can still be closed by syntax |
| `foldlevel` | 99 | Everything starts unfolded |

### 1.6 Messages

Neovim 0.12's experimental ui2 handles messages. It's turned on at the end of `config/options.lua`.

| Message | Where it goes |
| --- | --- |
| Short messages | Corner popup up to 30% of the screen tall, gone after 5 seconds |
| Long output (errors, `:ls`, `:verbose`, shell commands, progress) | A scrollable pager up to half the screen |
| Search count, search pattern, completion, `:` completion list, confirm prompts | Stay in the command line |
| Output of a command I type, whatever its kind | The command line too. It expands over the bottom of the screen until the next key. Enter moves it into the pager. |

tiny-cmdline.nvim shows the `:` command line as a floating box, centered left to right, 20% from the top. It's set up in `plugins/ui.lua`.

With cmdheight 0, the command line needs somewhere to appear, and near the top is where the eyes already are.

### 1.7 Autocmds

- Yanked text flashes briefly.
- Only the active window shows the cursorline.

### 1.8 Core keymaps

| Keys | Action | Notes |
| --- | --- | --- |
| `x` | Deletes without copying | |
| `<leader>d`, `<leader>c`, `<leader>p` | Delete, change, and paste without touching the yank register | The yanked text stays safe while editing around it. |
| `dw` | Deletes the word backwards without copying | |
| `+` / `-` | Increment and decrement numbers | |
| `<C-a>` | Selects all | |
| `te` | Opens a new tab | |
| `Tab` / `Shift-Tab` | Cycle tabs | |
| `ss` / `sv` | Split | Short, home-row window control. |
| `sh` `sj` `sk` `sl` | Move between windows | Short, home-row window control. |
| `<C-m>` | Jumps forward in the jump list | `<C-i>` is the same key as Tab in the terminal, and Tab is taken by tab switching. |
| `<leader>o` / `<leader>O` | Open a line below or above without continuing a comment (`o<Esc>^Da`) | |

### 1.9 Close hidden buffers

| Keys | Action |
| --- | --- |
| `<leader>bd` | Closes every hidden buffer, except unsaved ones |

## 2. Look & feel

### 2.1 Colorscheme

Ayu mirage theme, vivid style, transparent background.
The terminal's blur shows through, and the palette matches the Ghostty theme.

### 2.2 Icons

mini.icons, also mocking nvim-web-devicons.
One icon source for every plugin.

### 2.3 Tabline

A custom tabline in `utils/tabline.lua`, with no plugin.

- Shown only when there are 2 or more tabs.
- Each tab shows the active window's file name with its icon, padded with 3 spaces, between slanted separators.
- Both edges slant outward going down, so each tab is a trapezoid, wider at the bottom.
- Names longer than 20 characters are cut to 17 plus `…`.
- Unsaved tabs show `[+]` before the icon.
- Terminals show `[Terminal]` and empty buffers `[No Name]`, with no icon.

Colors from the solarized-osaka palette:

| Part | Text | Background |
| --- | --- | --- |
| Active tab | bold base4 | yellow |
| Inactive tab | base0 | base02 |
| Icon | the tab's text color | the tab's color |
| Separators | the tab's color | transparent |
| Empty area after the last tab | | transparent |

### 2.4 Statusline

lualine, one global bar, theme `auto`.

| Section | Content |
| --- | --- |
| a | Mode |
| b | Git branch |
| c | Project root name (only when it differs from cwd), filetype icon, pretty path |
| x | Macro recording register, diagnostics, git diff counts |
| y | Progress |
| z | `line:column` |

- The project root is found by searching upward for `.git`, `lua`, `package.json`, `Makefile`, `Cargo.toml`, `go.mod`, or `pyproject.toml`.
- Refreshes on cursor move and macro start/stop.
- The recording indicator replaces the hidden command line.

2.5 Window labels
incline.nvim shows a filename tag with an icon in the top-right corner of each window, plus [+] when unsaved.
With a single global statusline, each split still needs to say which file it holds.
The tag hides when the cursor reaches its line.

2.6 Snacks
snacks.nvim provides the notifier, indent guides, statuscolumn, and word highlighting.
Later steps turn on more of it, like the picker and the lazygit integration.

Words: the word under the cursor is highlighted everywhere. ]] / [[ jump between occurrences.
It needs a language server, so it works after step 5.1.
Smooth scroll is off.
Scrolling should feel instant.


3. Navigating
3.1 Picker
The snacks.nvim picker.

| Keys | Action | Notes |
| --- | --- | --- |
| `;f` | Finds files, including hidden ones | Dotfiles like `.github/` and `.env.example` are part of real projects. |
| `;r` | Live-greps, including hidden files | |
| `;;` | Reopens the last picker | |
| `\\` | Lists open buffers | Jumps to a window that already shows the buffer. |
| `;e` | Lists diagnostics | |
| `;n` | Shows notification history | |
| `;h` | Lists git hunks | |



3.2 File explorer
oil.nvim replaces netrw and shows hidden files.

The directory is a buffer, so renaming, moving, and deleting files is plain text editing followed by :w.
Columns: icon, permissions, size, modified time.
Renaming a file asks the LSP to update imports and saves those edits automatically.
In the tabline (2.3), an oil tab shows its directory (~/foo) with no icon.
Paths longer than 20 characters are cut from the left to … plus the last 17.

| Keys | Action | Notes |
| --- | --- | --- |
| `sf` | Opens oil as a centered float with a live preview | At most 200 columns wide, with rounded corners. |
| `h` | Goes to the parent directory | |
| `q` | Closes oil | |


4. Syntax
4.1 Treesitter

nvim-treesitter, main branch.

Ensures 38 parsers:
astro, bash, c, cmake, cpp, css, diff, fish, gitignore, go, graphql, html, http, java, javascript, jsdoc, json, lua, luadoc, luap, markdown, markdown_inline, php, printf, python, query, regex, rust, scss, sql, svelte, toml, tsx, typescript, vim, vimdoc, xml, yaml
A FileType autocmd starts highlighting and Treesitter indent whenever a parser exists.
:TSUpdate runs on the PackChanged event.
Parsers stay in sync with the plugin version.

4.2 Small highlights
todo-comments.nvim highlights TODO, FIXME, and the like, with defaults.
nvim-highlight-colors paints hex, rgb, hsl, ANSI, and CSS variable colors as backgrounds. Tailwind is off.
Neovim's LSP document colors are turned off, so colors aren't painted twice.


5. Code smarts
5.1 Language servers
Mason + mason-tool-installer install on start, and never auto-update:

Servers: lua-language-server, vtsls, eslint-lsp, oxlint, tailwindcss-language-server, css-lsp, rust-analyzer, copilot-language-server
Formatters: prettier, prettierd, oxfmt, stylua, shfmt
nvim-lspconfig supplies defaults.

Servers are turned on with vim.lsp.enable: eslint, oxlint, lua_ls, cssls, vtsls, tailwindcss, rust_analyzer.
Every server gets file-rename support (didRename / willRename).

5.2 Diagnostics look
Underlined, not updated while typing, sorted by severity.
Inline text: ● message, with the source only when there are several.
Gutter icons come from the shared icon set.
For example, typing const x: number = 'a' in a TSX file:

The error is underlined, with ● Type 'string' is not assignable… inline and an icon in the gutter.
The line also has a "never read" hint, but the gutter shows the error icon, since they are sorted by severity.
oxlint flags the unused x too, so each message shows its source (ts, oxc).

5.3 Per-server settings
Per-server settings live in after/lsp/<name>.lua.
Neovim 0.12 merges these automatically, so there's no setup boilerplate.

vtsls:
Uses the workspace TypeScript and updates imports on file move.
Server-side fuzzy matching and function-call completion.
Inlay hints are short: no variable types, 30 characters max.
lua_ls: knows the Neovim runtime, shows param-type hints, silences a few noisy checks.
cssls: ignores empty rules.
oxlint: starts with oxlint --lsp.

5.4 Completion
blink.cmp, version ^1, enter preset: Enter accepts.

Every language server from 5.1 also gets blink.cmp's completion capabilities.
Auto-brackets after functions. Docs pop up after 200 ms.
Menu items are colorized by Treesitter, with kind icons from the shared icon set.
Ghost text is off.
Copilot already shows inline suggestions, and two ghost texts would clash.
In the command line, the menu opens by itself for : commands only, with nothing preselected.

5.5 Pairs
mini.pairs with defaults, in insert and command mode.

5.6 Formatting
conform.nvim formats on save with a 1000 ms timeout, falling back to the LSP.

| Filetypes | Formatter |
| --- | --- |
| `js`, `ts`, `jsx`, `tsx`, `json`, `css`, `scss`, `less`, `html`, `markdown`, `mdx`, `yaml` | oxfmt, then prettierd, then prettier (first available) |
| `lua` | stylua |
| `sh` | shfmt |

oxfmt runs only when the project has an oxfmt config, like .oxfmtrc.json or a Vite+ vite.config.ts.
Projects using prettier keep their own formatter.
:ToggleFormatter turns format-on-save off or back on for the current buffer, with a notification.
The command lives in config/commands.lua.


5.7 LSP keymaps

| Keys | Action | Notes |
| --- | --- | --- |
| `gd` | Goes to the definition | Through the picker, like `gD`, `gy`, and `gr`. |
| `gD` | Goes to the declaration | |
| `gy` | Goes to the type definition | |
| `gr` | Lists references | |
| `gI` | Goes to the source definition in TypeScript, the implementation in other languages | Skips the `.d.ts` to reach the real code. |
| `;c` | Lists incoming calls | |
| `K` | Shows hover docs | |
| `gK` / `<C-k>` (insert) | Show signature help | |
| `<C-j>` | Jumps to the next diagnostic with a float | |
| `<leader>ca` | Shows code actions | |
| `<leader>cr` | Renames the symbol | |
| `<leader>cR` | Renames the file with import updates | |
| `<leader>f` | Formats now | |
| `<leader>cl` | Shows LSP info | |



6. Git
Since I mostly review code written by my agent now, this is the part of the setup I use the most.

6.1 Signs and blame
gitsigns.nvim with defaults.

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>gb` | Blames the line | |
| `<leader>gB` | Blames the buffer | |
| `<leader>go` | Opens the file as of the commit that last touched the line, in a new tab | Shows the context of an old change without leaving the editor. |
| `<leader>gs` | Stages the buffer, or unstages it if nothing is left to stage | |
| `<leader>gh` | Stages or unstages the hunk | |



6.2 Diff overlay
mini.diff from my fork (craftzdog/mini.diff, branch feat/grouping).

The fork groups changes into whole hunks, the way git diff shows them.

| Keys | Action |
| --- | --- |
| `<leader>gd` | Toggles the overlay |
| `]c` / `[c` | Jump between hunks |


6.3 Diff view
codediff.nvim for side-by-side diffs and history.
I use it when my agent makes a lot of changes in the codebase.

Explorer: tree view, 50 columns wide, opens files as the cursor moves, shows +/- line stats.
Compact mode: only changes plus 8 context lines, with folds synced across panes.

| Keys | Action |
| --- | --- |
| `<leader>dv` | Toggles the diff view |
| `<leader>dh` | Shows the current file's history |
| `<leader>dH` | Shows the repo history |


6.4 Lazygit
;g opens lazygit in a float through snacks.nvim, with the theme synced and the active border in the WarningMsg color.

Pressing e on a file closes lazygit and opens the file in the window it was launched from, through $NVIM and nvim --server --remote.

;g remembers the current window.
e quits lazygit, focuses that window with --remote-send, then opens the file, so the cursor ends up in the file.
Not a new tab and not a nested Neovim. Outside Neovim, it just runs nvim <file>.
The edit command is written in POSIX sh syntax, since lazygit runs it with the login shell (zsh).
Lazygit's own config lives in ~/.config/lazygit/config.yml, outside the Neovim config. snacks.nvim loads it together with the synced theme. It holds:

Diffs render with delta --dark --paging=never --syntax-theme="Solarized (dark)".
Mouse events are off and auto-fetch is off.
C in the files panel commits with commitizen (git cz).

6.5 Links
gitlinker.nvim: :GitLink copies a GitHub URL for the current line, or the selected range.


8. Agentic coding
These are small helpers for passing context from Neovim to an agent.

8.1 Copy paths for agents

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>yf` | Copies the current file's path relative to cwd with `#L<line>` | e.g. `lua/khanhcao/config/options.lua#L12` |
| `<leader>yp` | Copies the absolute path the same way | |

Both show the copied text in a notification.
Pasting the path into an agent's prompt points it at the exact line.


8.2 Helper keymaps

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>cc` (visual) | Copies the selection as a Markdown code block with `filename="…"` and `line=…` attributes | The same format Inkdrop uses for code-block attributes. Short language names (`tsx`, `jsx`, `ts`, `js`). |
| `<leader>j` | Opens the project's package.json in a centered 80% float. `q` or `Esc` closes it. | |

