# dotfiles

My terminal setup for macOS and Linux: a terminal app, a tool for splitting
it into panes, and a code editor that understands Python, TypeScript/JavaScript,
Rust and Java.

| Folder | Tool | What it is |
|---|---|---|
| `ghostty/` | [Ghostty](https://ghostty.org) | The terminal app (the window you type in) |
| `tmux/` | [tmux](https://github.com/tmux/tmux) | Splits one terminal into panes and keeps sessions alive |
| `tmuxinator/` | [tmuxinator](https://github.com/tmuxinator/tmuxinator) | Opens a ready-made tmux layout with one command |
| `nvim/` | [Neovim](https://neovim.io) | The code editor |

You don't have to use all of them. Each folder works on its own.

---

## 1. Install the prerequisites

The config files don't install any programs. Install these first.

### macOS

```bash
xcode-select --install
```

```bash
brew install neovim tmux lazygit ripgrep node tmuxinator
```

```bash
brew install --cask ghostty font-hack-nerd-font
```

Only if you work on that language:

```bash
brew install openjdk@21
```

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

### Linux (Debian/Ubuntu)

```bash
sudo apt install build-essential git curl unzip tar tmux ripgrep python3-venv xclip
```

**Neovim must be version 0.12 or newer.** Most distros' `apt` version is far
older, so download it from the
[Neovim releases page](https://github.com/neovim/neovim/releases) instead
(the `nvim-linux-x86_64.tar.gz` file), unpack it, and put its `bin/` folder on
your `PATH`. Check with `nvim --version`.

Also install:
- **Node.js (LTS)** — from your distro, [nodejs.org](https://nodejs.org) or `nvm`. Needed for the Python and TypeScript language tools.
- **Ghostty** — see [ghostty.org/download](https://ghostty.org/download) for your distro's package.
- **lazygit** — from your distro or its GitHub releases.
- **Hack Nerd Font** — from [nerdfonts.com](https://www.nerdfonts.com). Without it, icons show as boxes.
- **Java 21+** (`openjdk-21-jdk`) and **Rust** ([rustup.rs](https://rustup.rs)), only if you work on those languages.

### Why each one is needed

| Program | Needed for |
|---|---|
| Neovim 0.12+ | The editor. Older versions won't load this config. |
| C compiler (`xcode-select` / `build-essential`) | Building syntax-highlighting parsers |
| Node.js + npm | Installing the Python, TypeScript and ESLint language tools |
| python3 + venv | Installing `ruff` (Python linter/formatter) |
| ripgrep | Searching text across your project |
| lazygit | The git screen inside the editor |
| JDK 21+ | Java support only |
| Rust via rustup | Rust support only |

---

## 2. Install the dotfiles

```bash
git clone https://github.com/F4isalSH/dotfiles.git ~/dotfiles
```

```bash
~/dotfiles/install.sh
```

This links each folder into `~/.config` (for example `~/.config/nvim` →
`~/dotfiles/nvim`). If you already had a config there, it is kept as
`~/.config/<name>.bak.<date-time>`, so nothing is lost. Run it again any time;
it's safe.

---

## 3. First launch of Neovim

```bash
nvim
```

The first launch takes a minute or two. In the background it:
1. Downloads the editor plugins.
2. Installs the language tools (via [Mason](https://github.com/mason-org/mason.nvim)). Type `:Mason` to watch progress.
3. Builds the syntax-highlighting parsers.

Colors may look plain until step 3 finishes; that's normal.

`nvim/nvim-pack-lock.json` records the exact plugin versions, so every machine
gets the same ones. If it changes (after updating or adding plugins), commit it.

---

## 4. Neovim for complete beginners

Neovim is a *modal* editor: keys do different things depending on the mode.

| Mode | How to get there | What keys do |
|---|---|---|
| **Normal** (default) | `Esc` or type `hh` quickly | Move around and run commands. Typing does **not** insert text. |
| **Insert** | `i` | Type text like in any editor |
| **Visual** | `v` | Select text |
| **Command** | `:` | Type a command such as `:w` and press Enter |

**The five things you need on day one:**

| To... | Press |
|---|---|
| Start typing | `i` |
| Stop typing | `Esc` (or `hh`) |
| Save | `Space` `s` `s` |
| Quit without saving | `Space` `q` `q` |
| Undo / redo | `u` / `Ctrl-r` |

Move with the arrow keys or `j` `k` `l` `'` (left, down, up, right).

> **Note:** this config shifts Vim's usual `h` `j` `k` `l` one key to the
> right, so your hand stays on the home row. `h` takes over what `'` normally
> does (jump to a mark). Tutorials and `:Tutor` use the standard keys, so
> translate as you go: their `h`→`j`, `j`→`k`, `k`→`l`, `l`→`'`.

For a 10-minute interactive tutorial, run `:Tutor`.

### Shortcuts in this config

`Space` is the "leader" key. `Space f f` means press Space, then `f`, then `f`
(one after another, not together).

**Files and search**

| Keys | Does |
|---|---|
| `Space f f` | Find a file by name |
| `Space f a` | Find a file, including hidden and git-ignored ones |
| `Space f g` | Search for text in all files |
| `Space f b` | Switch between open files |
| `Space e e` | Show/hide the file tree sidebar |
| `s` | Jump: press `s`, type a couple of letters you see on screen, then the label that appears |

**Windows (split views)**

| Keys | Does |
|---|---|
| `Space w c h` | Split side by side |
| `Space w c v` | Split top and bottom |
| `Space w j` / `k` / `l` / `'` | Move to the split left / down / up / right |
| `Space w q` | Close the current split |

**Terminal and git**

| Keys | Does |
|---|---|
| `Space g t` | Show/hide a floating terminal. Inside it, type `hh` to leave typing mode, then `Space g t` to hide it. |
| `Space t t` | Open a terminal in the current window |
| `Space g g` | Open lazygit (a visual git screen; press `?` there for help, `q` to close) |

**Code (works in any language with a language server)**

These are Neovim's built-in defaults.

| Keys | Does |
|---|---|
| `K` | Show documentation for the word under the cursor |
| `grn` | Rename a variable everywhere |
| `gra` | Show quick fixes / code actions |
| `grr` | List everywhere this is used |
| `gri` | Go to the implementation |
| `grt` | Go to the type definition |
| `gO` | List the symbols (functions, classes) in this file |
| `Ctrl-o` | Jump back to where you were |

**Autocomplete (while typing)**

Suggestions pop up by themselves as you type: from the language server, plus
words already in your open files.

| Keys | Does |
|---|---|
| `Tab` / `Shift-Tab` | Next / previous suggestion |
| `Enter` | Accept the highlighted suggestion (if nothing is highlighted, it's a normal Enter) |
| `Ctrl-e` | Close the menu |
| `Ctrl-s` | Show the function's parameters |

When no menu is open, `Tab` and `Enter` work as usual.

Files are **formatted automatically when you save**.

---

## 5. Language support

| Language | Errors & hints | Lint | Format on save | Needs on the machine |
|---|---|---|---|---|
| Python | pyright | ruff | ruff | Node, python3-venv |
| TypeScript / JavaScript | typescript-language-server | ESLint (project's own) | ESLint + Prettier (project's own config) | Node; project with `node_modules` |
| Rust | rust-analyzer | clippy | rustfmt | Rust via rustup |
| Java | jdtls | jdtls | jdtls | JDK 21+ |
| Lua | lua-language-server | — | stylua | — |

Syntax highlighting also covers JSON, YAML, TOML, HTML, CSS, Bash and Markdown.

**No Node installed?** The Python (pyright) and TypeScript/ESLint tools are
skipped without errors. Install Node and restart Neovim, and they install
automatically. Python still gets ruff without Node.

**Python virtual environments:** start Neovim *after* activating the project's
venv (`source .venv/bin/activate`), so imports from installed packages are found.

**TypeScript/JavaScript formatting** only runs in projects that have their own
Prettier/ESLint config and have run `npm install`. Other files are left alone.

---

## 6. tmux and tmuxinator

tmux's key prefix is the default `Ctrl-b`: press `Ctrl-b`, let go, then the
command key.

| Keys | Does |
|---|---|
| `Ctrl-b %` | Split side by side |
| `Ctrl-b "` | Split top and bottom |
| `Ctrl-b` + arrow | Move between panes (or click with the mouse) |
| `Ctrl-b d` | Detach: leave tmux running in the background |
| `tmux attach` | Come back to it |

Open the ready-made layout (one big pane and two small ones in your home
folder):

```bash
tmuxinator start dev
```

After changing `tmux.conf`, restart tmux completely:

```bash
tmux kill-server
```

---

## 7. Keeping things up to date

| What | How |
|---|---|
| Editor plugins | In Neovim, run `:lua vim.pack.update()`. Review the list, then `:w` to apply or `:q` to cancel. Commit `nvim-pack-lock.json` afterwards. |
| Language tools | In Neovim, run `:Mason`, then press `U` |
| Remove a plugin | Delete it from `nvim/lua/plugins.lua`, then run `:lua vim.pack.del({ "<name>" })` |

---

## 8. Troubleshooting

| Problem | Try |
|---|---|
| Something looks broken | In Neovim, run `:checkhealth` |
| No errors or completion in a code file | `:checkhealth vim.lsp` to see if the language server started; `:Mason` to check it installed |
| A Mason install failed | Usually Node, python3-venv or a JDK is missing. See step 1. |
| No syntax colors | Wait for the first-launch setup to finish (`:Mason`), then restart; check a C compiler is installed |
| Icons show as boxes or `?` | Install Hack Nerd Font, then restart Ghostty |
| Ghostty settings didn't apply | Reload with `Cmd+Shift+,` (macOS) / `Ctrl+Shift+,` (Linux), or restart Ghostty |
| `unknown terminal type` / `missing or unsuitable terminal: xterm-ghostty` after `ssh` to another machine | That machine doesn't know Ghostty yet. Quick fix: `TERM=xterm-256color ssh <host>` |
| Colors look washed out inside tmux | `tmux kill-server`, then start tmux again |
| Copy/paste doesn't reach the system clipboard on Linux | Install `xclip` (X11) or `wl-clipboard` (Wayland) |
| Stuck and can't type | Press `Esc` a couple of times, then `:q!` and Enter to quit |

---

## Known limitations

- Tested on macOS (Apple Silicon) with Neovim 0.12.6. Linux follows the same setup but hasn't been run yet.
- Java needs a JDK 21+. Without one, Java files open fine but show a language-server error.
- `hh` also leaves typing mode in terminal windows, including lazygit.
