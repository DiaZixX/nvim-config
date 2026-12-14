# nvim-config

Neovim configuration built from scratch with light inspiration from kickstart.nvim: handpicked plugins, custom keymaps, and workflow optimizations tailored to my needs.

> **Leader and local leader:** `<Space>` · **Requires:** Neovim 0.12+ (tested on 0.13.0) · **Last updated:** December 2026

## Contents

- [Installation](#installation)
- [Layout](#layout)
- [Languages](#languages)
- [Keymaps](#keymaps)
- [Plugins](#plugins)
- [Keymap conventions and known overlaps](#keymap-conventions-and-known-overlaps)

## Installation

### Requirements

| Needed | For |
|--------|-----|
| Neovim 0.12+ | the whole config |
| `git`, `curl`, `tar`, `unzip`, `make`, a C compiler | plugins, parsers, Mason tools |
| [`tree-sitter` CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md) | installing parsers (nvim-treesitter `main`) |
| `ripgrep` | Telescope live grep |
| A Nerd Font | icons |

| Optional | For |
|----------|-----|
| `lazygit` | `<leader>gg` |
| `rustup component add rust-analyzer rust-src clippy rustfmt` | Rust |
| `python3` | Python, debugging, remote LSP |
| A JDK | Java (`jdtls`) |
| `latexmk`, `zathura` | LaTeX |
| `docker` | dev containers |
| `ssh`, `sshfs` | remote development |

### Setup

```bash
# back up any existing config first
git clone https://github.com/DiaZixX/nvim-config ~/.config/nvim
nvim
```

lazy.nvim bootstraps itself and Mason installs the language tools on first use. Then run `:checkhealth nvim-config` to see what is missing.

## Layout

```
init.lua                  entry point and lazy.nvim bootstrap
lua/core/                 options, keymaps, autocommands, word substitution
lua/plugins/              one file per topic (init.lua gathers them)
lua/configs/, lua/util/   lazy.nvim icons, statusline components
lua/nvim-config/health.lua   :checkhealth nvim-config
scripts/                  remote LSP path-translating proxy
docs/remote-vm.md         remote VM guide (French)
```

## Languages

| Language | LSP | Format on save | Extras |
|----------|-----|----------------|--------|
| C / C++ | `clangd` | `clang-format` | `codelldb` debugging |
| Rust | `rust-analyzer` (rustaceanvim) | `rustfmt` | crates.nvim in `Cargo.toml` |
| Python | `pylsp` (pycodestyle only, 120 columns) | `isort`, `black` | `debugpy`, picks `$VIRTUAL_ENV` or `.venv` |
| Java | `jdtls` (nvim-jdtls) | LSP | |
| Lua | `lua_ls` + lazydev | `stylua` | |
| LaTeX | `texlab` (builds on save) | `latexindent` | VimTeX |
| COBOL | `cobol_ls` | LSP | |

---

## Keymaps

Press `<Space>` (or `s`) and wait: which-key lists what comes next. `<leader>sk` searches every keymap.

### General

| Keymap | Mode | Action |
|--------|------|--------|
| `<Esc>` | n | Clear search highlight |
| `<Esc><Esc>` | t | Leave terminal mode |
| `<C-h/j/k/l>` | n | Move between windows |
| `<S-h>` / `<S-l>` | n | Previous / next buffer |
| `<leader>f` | n, x | Format |
| `<leader>tf` | n | Toggle format on save |
| `[d` / `]d` | n | Previous / next diagnostic (with float) |
| `<leader>e` | n | Show diagnostic |
| `<leader>q` | n | Diagnostics to location list |
| arrow keys | n | Disabled, to practise `hjkl` |

### LSP

| Keymap | Mode | Action |
|--------|------|--------|
| `gd` / `gD` | n | Definition / declaration |
| `grr` / `gri` / `grt` | n | References / implementations / type definition |
| `<leader>rn` or `grn` | n | Rename |
| `<leader>ca` | n, x | Code action (`gra` is the native one) |
| `K` | n | Hover |
| `<leader>ds` / `<leader>ws` | n | Document / workspace symbols |
| `<leader>th` | n | Toggle inlay hints (current buffer) |

### Completion (insert mode)

| Keymap | Action |
|--------|--------|
| `<C-n>` / `<C-p>` | Next / previous item |
| `<C-y>` | Accept |
| `<C-Space>` | Trigger completion |
| `<C-b>` / `<C-f>` | Scroll documentation |
| `<C-l>` / `<C-h>` | Next / previous snippet field |

### Search (Telescope) `<leader>s`

| Keymap | Action | Keymap | Action |
|--------|--------|--------|--------|
| `<leader>sf` | Files | `<leader>sF` | Files, incl. hidden and ignored |
| `<leader>sg` | Grep | `<leader>sG` | Grep, incl. hidden and ignored |
| `<leader>sw` | Current word | `<leader>s/` | Grep in open files |
| `<leader>sh` | Help | `<leader>sk` | Keymaps |
| `<leader>sd` | Diagnostics | `<leader>st` | TODO comments |
| `<leader>sr` | Resume last search | `<leader>s.` | Recent files |
| `<leader>ss` | Pick a picker | `<leader>sn` | Neovim config files |
| `<leader><leader>` | Open buffers | `<leader>/` | Fuzzy find in buffer |

### Buffers `<leader>b`

| Keymap | Action |
|--------|--------|
| `<leader>bn` / `<leader>bb` | Next / previous |
| `<leader>b1` … `<leader>b9` | Go to buffer N |
| `<leader>bp` | Pick |
| `<leader>bf` | Pin / unpin |
| `<leader>b>` / `<leader>b<` | Move right / left |
| `<leader>bd` | Delete (keeps the window layout) |
| `<leader>bc` | Pick one to close |
| `<leader>bo` | Close others |

### File explorer (Neo-tree)

| Keymap | Action |
|--------|--------|
| `\` | Toggle the panel |
| `<leader>o` | Focus the panel |
| `<leader>gs` | Git status (floating) |
| inside: `<CR>`, `t` | Open, open in a new tab |
| inside: `hs`, `vs` | Open in a horizontal / vertical split |
| inside: `?` | All Neo-tree keys |

`nvim <directory>` opens Neo-tree directly.

### Git

| Keymap | Mode | Action |
|--------|------|--------|
| `<leader>gg` | n | LazyGit |
| `]h` / `[h` | n | Next / previous hunk |
| `<leader>hs` / `<leader>hr` | n, x | Stage (toggle) / reset hunk |
| `<leader>hp` | n | Preview hunk |
| `<leader>tb` | n | Toggle line blame |
| `<leader>gdo` / `<leader>gdc` | n | Open / close Diffview |
| `<leader>gdh` | n | Repository history |
| `<leader>gdf` | n, x | File / selection history |
| `<leader>gdm` / `<leader>gdM` | n | Diff against `main` / previous commit |
| `<leader>gdr` | n | Refresh Diffview |

Only while Diffview is open:

| Keymap | Action |
|--------|--------|
| `<Tab>` / `<S-Tab>` | Next / previous file |
| `<leader>gde` / `<leader>gdb` | Focus / toggle the file panel |
| `[x` / `]x` | Previous / next conflict |
| `<leader>gco`, `gct`, `gcb`, `gca` | Take ours / theirs / base / all |
| `<leader>gcO`, `gcT`, `gcB`, `gcA` | Same, for the whole file |
| `dx` | Delete the conflict region |
| `<leader>td` | Toggle diff highlighting |
| `g?` | Help |

### Debug (DAP)

| Keymap | Action |
|--------|--------|
| `<F5>` | Start / continue |
| `<F1>` / `<F2>` / `<F3>` | Step into / over / out |
| `<F7>` | Toggle the UI |
| `<leader>db` / `<leader>dB` | Breakpoint / conditional breakpoint |
| `<leader>de` | Evaluate expression (n, x) |
| `<leader>dr` | Open the REPL |
| `<leader>dl` | Run last |
| `<leader>dt` | Terminate |

### Comments, documentation, replace

| Keymap | Mode | Action |
|--------|------|--------|
| `<leader>cc` or `gcc` | n | Toggle line comment (`<leader>cc` also in x) |
| `<leader>cb` | n, x | Toggle block comment |
| `gc{motion}` / `gb{motion}` | n, x | Line / block comment operator |
| `<leader>cO`, `<leader>co`, `<leader>cA` | n | Add a comment above / below / at end of line |
| `<leader>nf`, `nc`, `nt`, `nF` | n | Document function / class / type / file |
| `<leader>ng` | n | Document, based on context |
| `<leader>rw` | n | Replace the word under the cursor on the line |
| `<leader>ra` | n | Replace any text on the line (prompts for both) |
| `<leader>rw` / `<leader>ra` | x | Same, on the selected lines |

### Rust (in Rust buffers) `<leader>k`

| Keymap | Action | Keymap | Action |
|--------|--------|--------|--------|
| `<leader>kr` | Runnables | `<leader>kl` | Run last |
| `<leader>kt` | Testables | `<leader>kd` | Debuggables |
| `<leader>ke` | Explain error | `<leader>kD` | Full diagnostic |
| `<leader>km` | Expand macro | `<leader>kp` | Parent module |
| `<leader>kc` | Open `Cargo.toml` | `<leader>ko` | Open docs.rs |
| `<leader>kR` | Reload workspace | | |

`K`, `J` and `<leader>ca` use the rust-analyzer versions. `noDefaultFeatures = true` is set in `lua/plugins/rust.lua`: remove it if code behind default features looks inactive.

### LaTeX (in `.tex` buffers) `<leader>l`

| Keymap | Action |
|--------|--------|
| `<leader>ll` | Start / stop compilation |
| `<leader>lv` | View the PDF (forward search) |
| `<leader>le` | Errors |
| `<leader>lt` | Table of contents |
| `<leader>lc` | Clean auxiliary files |
| `]]` (insert) | Close the current environment |

See `:help vimtex-default-mappings` for the rest.

### CSV / TSV (in `.csv` and `.tsv` buffers) `<leader>v`

Columns are aligned on screen only: the file is not padded. The `.csv` delimiter (`,` `;` tab `|`) is detected.

| Keymap | Action |
|--------|--------|
| `<Tab>` / `<S-Tab>` | Next / previous cell |
| `<CR>` / `<S-CR>` | Cell below / above |
| `cif`, `dif`, `yaf`, `vif` | Cell text objects |
| `<leader>vs` / `<leader>vS` | Sort by column, ascending / descending |
| `<leader>va` / `<leader>vi` | Insert a column after / before |
| `<leader>vd` | Delete the column |
| `<leader>vh` / `<leader>vl` | Move the column left / right |
| `<leader>vv` | Toggle the column view |
| `<leader>v?` | Detected delimiter and header |

Sorting keeps the first record in place as the header. For a file without one, run `:CsvViewDisable` then `:CsvViewEnable header_lnum=false`.

`<S-Tab>` and `<S-CR>` need a terminal that sends them distinctly.

### Dev containers `<leader>D`

| Keymap | Action |
|--------|--------|
| `<leader>Ds` / `<leader>Da` | Start / attach |
| `<leader>Dx` / `<leader>DX` | Stop / stop all |
| `<leader>Dl` | Logs |
| `<leader>De` | Edit the nearest config |

### Remote development `<leader>R`

| Keymap | Action |
|--------|--------|
| `<leader>Rc` / `<leader>Rd` | Connect / disconnect |
| `<leader>Re` | Edit the SSH config |
| `<leader>Rf` / `<leader>Rg` | Find files / live grep on the VM |
| `<leader>Ri` / `<leader>Rl` | Connection info / proxy log |

Setup guide: [docs/remote-vm.md](docs/remote-vm.md).

### Command line and messages

| Keymap | Action |
|--------|--------|
| `<Tab>` / `<S-Tab>` | Next / previous suggestion |
| `<C-y>` / `<C-e>` | Accept without running / close the menu |
| `<S-Enter>` | Send the output to a window |
| `<leader>mh` / `<leader>ml` / `<leader>md` | Message history / last message / dismiss |

`[C` jumps to the sticky context header.

### Surround (mini.surround)

| Keymap | Action |
|--------|--------|
| `sa{motion}{char}` | Add (also in visual mode) |
| `sd{char}` | Delete |
| `sr{old}{new}` | Replace |
| `sf` / `sF` | Find right / left |
| `sh` | Highlight |
| suffix `n` / `l` | Act on the next / last one (`sdn`, `srl`) |

`)` `]` `}` surround without spaces, `(` `[` `{` with spaces. `q` means any quote, `t` an HTML tag, `f` a function call.

```
saiw)   surround word with ()
sr"'    replace " with '
sd"     delete surrounding ""
```

### Text objects (mini.ai)

Each has an `a` (around) and `i` (inside) form.

| Object | Selects |
|--------|---------|
| `f` | function (treesitter) |
| `c` | class (treesitter) |
| `o` | block, condition or loop (treesitter) |
| `u` | function call |
| `t` | HTML tag |
| `d` | number |
| `g` | entire buffer |
| ``( [ { < " ' ` `` | built-in brackets and quotes |

`ii` / `ai` and `[i` / `]i` come from mini.indentscope.

---

## Plugins

| Area | Plugins |
|------|---------|
| Plugin manager | lazy.nvim |
| LSP | nvim-lspconfig, mason.nvim, mason-lspconfig, mason-tool-installer, fidget.nvim, lazydev.nvim, nvim-jdtls, rustaceanvim, crates.nvim |
| Completion | nvim-cmp (LSP, path, signature help, snippets), LuaSnip, nvim-autopairs |
| Syntax | nvim-treesitter, -textobjects, -context, VimTeX |
| Search and files | telescope.nvim (fzf-native, ui-select), neo-tree.nvim |
| Debug | nvim-dap, nvim-dap-ui, mason-nvim-dap, nvim-nio |
| Git | gitsigns.nvim, lazygit.nvim, diffview.nvim |
| CSV | csvview.nvim |
| Editing | mini.nvim, Comment.nvim, neogen, conform.nvim, todo-comments.nvim |
| Interface | monokai-pro (tokyonight available), lualine.nvim, bufferline.nvim, noice.nvim, nvim-notify, which-key.nvim, nvim-web-devicons |
| Environments | nvim-dev-container, remote-sshfs.nvim, remote-lsp.nvim |
| Libraries | plenary.nvim, nui.nvim |

Versions are pinned in `lazy-lock.json`. `:Lazy restore` installs exactly those, `:Lazy update` moves them forward.

## Keymap conventions and known overlaps

- `<leader>` keys are grouped by topic, and each group is named in `lua/plugins/which-key.lua`.
- `<S-h>` / `<S-l>` replace the native "top / bottom of screen" motions.
- `s` alone is disabled by mini.surround: use `cl` instead.
- mini.ai's `an` / `in` ("next" text object) take over Neovim's native node selection in visual mode.
- In `.tex` buffers, VimTeX's `ac` (command) and `ad` (delimiter) replace the mini.ai class and number objects.
- `:checkhealth which-key` reports prefix overlaps (`sd` / `sdn`, `gc` / `gcc`, `a` / `an`). They are intentional.
