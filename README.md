# dotfiles

My tmux and Neovim setup:
- tmux uses `Ctrl-a` as the prefix (instead of the default `Ctrl-b`), fzf pickers for folders, sessions and SSH hosts, and the Dracula status bar.
- Neovim is [NvChad](https://nvchad.com) v2.5, installed from its starter config plus three small edits (see [step 5](#5-neovim-nvchad)).
- `Alt` + `j` `k` `l` `i` moves left, down, right and up across tmux panes and Neovim splits alike.

## What's here

| In this repo | Goes to | What it is |
|---|---|---|
| `.tmux.conf` | `~/.tmux.conf` | tmux config: plugins, keys, status bar |
| `.tmux/` | `~/.tmux/` | Picker scripts and the folder list. TPM installs plugins into `.tmux/plugins/`, which git ignores |

The Neovim config isn't stored here: you install the NvChad starter and make three edits ([step 5](#5-neovim-nvchad)).

Scripts in `.tmux/`:

| Script | Key | Does |
|---|---|---|
| `folder_cd.sh` | `Ctrl-a f` | Folder picker: `cd` into the folder in the current pane |
| `es.sh` | `Ctrl-a g` | Same folder list: opens the folder as its own session |
| `newfile.sh` | `Ctrl-a r` | SSH host picker: one session per host |
| `ts.sh` | `Ctrl-a s` | Session picker |
| `list_folders.sh` | — | Reads `folders` for `f` and `g` |
| `folders` | — | Your folder list (see [Customize](#customize)) |

## Install

### 1. Packages

You need:
- tmux 3.2 or newer, for the popup pickers.
- Neovim 0.11 or newer.
- fzf, including `fzf-tmux`.
- git, curl, unzip and tar, for plugin installs.
- ripgrep, for Neovim's text search.
- gcc and make, for building parsers.
- A clipboard tool, so Neovim can reach the system clipboard.

#### Ubuntu

```bash
sudo apt update
sudo apt install git curl unzip tar tmux fzf ripgrep gcc make xclip neovim
```

Ubuntu 26.04's `neovim` is 0.11. Older releases ship an older one (24.04 has 0.9), so on those skip `neovim` above and install the official build:

```bash
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="$PATH:/opt/nvim-linux-x86_64/bin"' >> ~/.bashrc
```

Ubuntu's own `neovim` package also needs a one-line fix in the Neovim config. [Step 5](#5-neovim-nvchad) includes it.

#### Fedora

```bash
sudo dnf install git curl unzip tar tmux fzf ripgrep gcc make procps-ng neovim xclip
```

On a Wayland desktop, install `wl-clipboard` instead of `xclip`.

#### Both

Check the versions:

```bash
tmux -V                 # 3.2 or newer
nvim --version | head -1   # 0.11 or newer
command -v fzf-tmux     # must print a path
```

If `fzf-tmux` is missing, install fzf from its repo, which includes it: `git clone --depth 1 https://github.com/junegunn/fzf ~/.fzf && ~/.fzf/install`.

**Font:** the terminal needs a [Nerd Font](https://www.nerdfonts.com/font-downloads), for example JetBrainsMono Nerd Font. Without one, NvChad's icons and the status bar's arrows show as boxes. On WSL, install the font in Windows, then pick it in Windows Terminal under Settings → your profile → Appearance → Font face.

**Optional:**
- `nodejs` and `npm` (same names on Ubuntu and Fedora). `:MasonInstallAll` needs them for the HTML and CSS language servers.
- The tree-sitter CLI, only if you want to add parsers with `:TSInstall` (see [Known issues](#known-issues)).

### 2. Link the tmux config

Clone the repo and make the scripts executable:

```bash
git clone <this repo's URL> ~/dotfiles
cd ~/dotfiles
chmod +x .tmux/*.sh
```

On WSL, clone inside Linux (`~/dotfiles`), not under `/mnt/c`. Windows folders are slow from Linux and don't keep the executable bit.

Move any existing tmux config out of the way, then link this repo in its place:

```bash
for f in ~/.tmux.conf ~/.tmux; do [ -e "$f" ] && mv "$f" "$f.bak"; done
ln -s ~/dotfiles/.tmux.conf ~/.tmux.conf
ln -s ~/dotfiles/.tmux ~/.tmux
```

### 3. tmux plugins

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins
tmux source-file ~/.tmux.conf
```

- The first two lines install TPM, then tmux-sensible, Dracula and vim-tmux-navigator.
- The last line loads the config into a tmux that is already running, for example one the `.bashrc` snippet in step 4 started before the config was linked. Until then that tmux still uses `Ctrl-b` and has no pickers.
- If no tmux is running, the last line prints `no server running`. That's fine: the next `tmux` you start reads the config itself.

### 4. Shell (`~/.bashrc`)

Add this to the end of `~/.bashrc`, then open a new tab:

```bash
alias nvm='nvim'

alias tl='tmux ls'
alias ta='tmux attach -t'
alias tn='tmux new -s'
alias tk='tmux kill-session -t'
alias td='tmux new -A -s dev'

# tmux: Windows Terminal tabs open straight into session "main".
# Skipped inside tmux, in IDE terminals and in non-interactive tools.
# Detaching or exiting tmux closes the tab; if tmux fails you keep a plain shell.
if [ -z "$TMUX" ] && [ -n "$WT_SESSION" ] && [ -t 0 ] && [ -t 1 ] && command -v tmux >/dev/null; then
  tmux new-session -A -s main && exit
fi
```

| Alias | Does |
|---|---|
| `nvm` | Runs `nvim`. If you install Node Version Manager, which is also called `nvm`, this alias hides it |
| `tl` | List sessions |
| `ta name` | Attach to a session |
| `tn name` | Start a new session |
| `tk name` | End a session |
| `td` | Attach to session `dev`, creating it first if needed |

The auto-start runs only in Windows Terminal, which sets `WT_SESSION`. Every tab attaches to the same `main` session; switch with `Ctrl-a s`. In other terminals, such as on a Fedora desktop, start tmux yourself, for example with `td`.

### 5. Neovim (NvChad)

Move any existing Neovim config out of the way, then install the NvChad starter. On the first start lazy.nvim installs every plugin:

```bash
[ -e ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak
git clone https://github.com/NvChad/starter ~/.config/nvim && nvim
```

When the installs finish, quit Neovim and make three edits. The first two let `Alt-j/k/l/i` move from Neovim into tmux panes; without them those keys stop working once you're inside Neovim. The third fixes an error with Ubuntu's `neovim` package.

1. **vim-tmux-navigator.** In `~/.config/nvim/lua/plugins/init.lua`, add this as the first entry inside `return {`:

   ```lua
   -- tmux-aware split navigation; the Alt + i/j/k/l keys live in lua/mappings.lua
   {
     "christoomey/vim-tmux-navigator",
     lazy = false,
     init = function()
       vim.g.tmux_navigator_no_mappings = 1
     end,
   },
   ```

2. **Alt keys.** Add this to the end of `~/.config/nvim/lua/mappings.lua`:

   ```lua
   -- Move between nvim splits and tmux panes with Alt + i/j/k/l (i up, j left, k down, l right),
   -- matching ~/.tmux.conf. Replaces NvChad's normal-mode Alt+i floating-terminal toggle.
   map("n", "<M-j>", "<cmd>TmuxNavigateLeft<cr>", { desc = "navigate left (split or tmux pane)" })
   map("n", "<M-k>", "<cmd>TmuxNavigateDown<cr>", { desc = "navigate down (split or tmux pane)" })
   map("n", "<M-i>", "<cmd>TmuxNavigateUp<cr>", { desc = "navigate up (split or tmux pane)" })
   map("n", "<M-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "navigate right (split or tmux pane)" })
   ```

3. **Ubuntu parser fix.** In `~/.config/nvim/lua/configs/lazy.lua`, inside `performance = { rtp = {`, add this line above `disabled_plugins`. It's harmless on Fedora. See [Known issues](#known-issues) for why it's needed.

   ```lua
   paths = { "/usr/lib/nvim" },
   ```

Then start `nvim` again, which installs vim-tmux-navigator, and run `:MasonInstallAll` to install the stylua formatter and the HTML and CSS language servers.

## Customize

- **Folders for `Ctrl-a f` and `g`:** edit `.tmux/folders`, one folder per line.
  - A line ending in `/*` (like `~/dev/repos/*`) adds every folder inside it.
  - Any other line adds just that folder.
  - Changes apply the next time you open a picker.
- **SSH user and hosts:** `newfile.sh` logs in as `sebastian@<host>`. Its host list: bld, prd and dev 1–99, serwer and archus.
- **Status bar:** the `@dracula-*` lines in `.tmux.conf`.
- **Neovim theme:** `~/.config/nvim/lua/chadrc.lua`, or `Space t h` to browse themes.

## Keys

### tmux

The prefix is `Ctrl-a` (tmux's default is `Ctrl-b`). `Ctrl-a f` means: press `Ctrl-a`, let go, then press `f`. Keys without `Ctrl-a` are pressed on their own.

#### Pickers

| Keys | Does |
|---|---|
| `Ctrl-a f` | Pick a folder from `.tmux/folders` and `cd` into it in the current pane. No new window or session. Only works when the pane is at a shell prompt, so it never types into nvim or ssh |
| `Ctrl-a g` | Same list, but open the folder as its own session. Dots in the name become underscores (`.tmux` → `_tmux`) |
| `Ctrl-a r` | Pick an SSH host and log in. Each host gets its own session |
| `Ctrl-a s` | Switch to an open session |

In a picker: type to filter, `↑` `↓` (or `Ctrl-k` `Ctrl-j`) to move, `Enter` to pick, `Esc` to cancel. If the session `g` or `r` would open already exists, they switch to it instead.

#### Move between panes

| Keys | Does |
|---|---|
| `Alt-j` `Alt-k` `Alt-l` `Alt-i` | Left, down, right, up. Also moves between Neovim splits, and works in copy mode |
| `Ctrl-\` | Back to the pane you were just in |
| `Ctrl-a` arrow | The pane in that direction |
| `Ctrl-a o` | Next pane |
| `Ctrl-a ;` | Last pane |
| `Ctrl-a q` | Number every pane, then press a number to jump |

#### Panes

| Keys | Does |
|---|---|
| `Ctrl-a \` | Split side by side, in this pane's folder |
| `Ctrl-a -` | Split top and bottom, in this pane's folder |
| `Ctrl-a Alt-j` / `k` / `l` / `i` | Resize by 5 cells left, down, right, up. Keep tapping `Alt-j/k/l/i` for half a second without the prefix |
| `Ctrl-a z` | Zoom the pane to the full window and back |
| `Ctrl-a x` | Close the pane (asks y/n) |
| `Ctrl-a !` | Move the pane into its own window |
| `Ctrl-a {` / `}` | Swap with the previous or next pane |
| `Ctrl-a Space` | Cycle through layouts |
| `Ctrl-a %` / `"` | The old split keys. They start in the session's folder |

#### Windows

| Keys | Does |
|---|---|
| `Ctrl-a c` | New window |
| `Ctrl-a ,` | Rename it |
| `Ctrl-a 1`–`9` | Jump to that window. Numbers start at 1 and close up when one closes |
| `Ctrl-a n` / `p` | Next, previous |
| `Ctrl-a Ctrl-n` / `Ctrl-p` | Same, without letting go of Ctrl |
| `Ctrl-a l` or `a` | Last window |
| `Ctrl-a w` | Tree of every session and window |
| `Ctrl-a X` | Close the window (asks y/n). `Ctrl-a &` also works |

#### Sessions

| Keys | Does |
|---|---|
| `Ctrl-a L` | Back to the last session |
| `Ctrl-a d` | Detach. Everything keeps running; `tmux a` brings it back. In a tab the `.bashrc` snippet opened, detaching closes the tab, and the next tab reattaches to `main` |
| `Ctrl-a S` | Rename the session. `Ctrl-a $` also works |
| `Ctrl-a (` / `)` | Previous, next session |
| `Ctrl-d` (exit the shell) | Ending a session, like logging out of SSH, moves you to your last session instead of closing tmux |

From the shell: `tmux a` to reattach, `tmux ls` (`tl`) to list sessions, `tmux new -s name` (`tn name`) to start one, and `tmux kill-session -t name` (`tk name`) to end one. The short forms are the [`.bashrc` aliases](#4-shell-bashrc).

#### Scroll and copy

| Keys | Does |
|---|---|
| Mouse wheel | Scroll back through output |
| Drag | Select and copy. Double-click copies a word, triple-click a line |
| `Shift` + drag | The terminal's own selection, bypassing tmux |
| `Ctrl-a v` or `[` | Copy mode. `Ctrl-a PgUp` enters it a page up |
| `v` then `y` | In copy mode: start a selection, then copy it |
| `/` `?` `n` `N` | In copy mode: search down, search up, next, previous |
| `q` | Leave copy mode |
| `Ctrl-a ]` | Paste |

#### Config and plugins

| Keys | Does |
|---|---|
| `Ctrl-a R` | Reload `~/.tmux.conf` |
| `Ctrl-a I` | Install plugins listed in the config |
| `Ctrl-a U` | Update plugins |
| `Ctrl-a Alt-u` | Remove plugins no longer listed |
| `Ctrl-a ?` | List every binding |
| `Ctrl-a :` | tmux command prompt |
| `Ctrl-a Ctrl-a` | Send a real `Ctrl-a` to the program in the pane: start of line in bash, increment a number in Neovim |
| `Ctrl-a Ctrl-l` | Send `Ctrl-l`. Plain `Ctrl-l` clears the screen too |

### Neovim

The leader key is `Space`. `Space ch` opens NvChad's cheatsheet with every key.

#### Your own keys (`~/.config/nvim/lua/mappings.lua`)

| Keys | Mode | Does |
|---|---|---|
| `Alt-j` `Alt-k` `Alt-l` `Alt-i` | normal | Move left, down, right, up between splits, and on into tmux panes |
| `;` | normal | Same as `:` |
| `jk` | insert | Back to normal mode |

#### NvChad keys worth knowing

| Keys | Does |
|---|---|
| `Space ff` | Find files |
| `Space fa` | Find all files, including hidden and ignored |
| `Space fw` | Search text in the project (live grep) |
| `Space fb` / `fo` | Open buffers / recent files |
| `Space fz` | Search in the current file |
| `Ctrl-n` | Toggle the file tree |
| `Space e` | Focus the file tree |
| `Tab` / `Shift-Tab` | Next / previous buffer |
| `Space b` | New buffer |
| `Space x` | Close buffer |
| `Ctrl-s` | Save |
| `Ctrl-c` | Copy the whole file |
| `Space /` | Toggle comment (normal or visual) |
| `Space fm` | Format the file |
| `Ctrl-h` `Ctrl-j` `Ctrl-k` `Ctrl-l` | Move between Neovim splits only (not tmux) |
| `Esc` | Clear search highlight |
| `Space n` / `rn` | Toggle line numbers / relative numbers |
| `Space gt` / `cm` | Git status / git commits |
| `Space th` | Pick a theme |
| `Space wK` | Show all keymaps (which-key) |

#### Terminals inside Neovim

| Keys | Does |
|---|---|
| `Space h` / `Space v` | New horizontal / vertical terminal |
| `Alt-h` / `Alt-v` | Toggle a horizontal / vertical terminal |
| `Alt-i` | Close the floating terminal (from inside it). In normal mode `Alt-i` moves up instead |
| `Ctrl-x` | Leave terminal mode |

#### Code (when a language server is running)

| Keys | Does |
|---|---|
| `gd` / `gD` | Go to definition / declaration |
| `K` | Hover docs |
| `Space D` | Go to type definition |
| `Space ra` | Rename the symbol |
| `Space ds` | List diagnostics |

## Known issues

- **Ubuntu's `neovim` package and `Parser could not be created ... language "lua"` (fixed by edit 3 in [step 5](#5-neovim-nvchad)).**
  - Ubuntu keeps Neovim's built-in parsers in `/usr/lib/nvim`. Because `/usr/lib64` also exists, lazy.nvim looks in `/usr/lib64/nvim` instead and drops the real folder from the runtime path.
  - Without a fix, opening a Lua file or `:help` fails with that error.
  - Edit 3 adds the folder back in `~/.config/nvim/lua/configs/lazy.lua` with `performance.rtp.paths = { "/usr/lib/nvim" }`, which is harmless on systems without it.
  - If another distro shows the same error, run `ls -d /usr/lib*/nvim` and add the folder it prints to that list.
- **Adding treesitter parsers (`:TSInstall java`).**
  - NvChad pulls the `main` branch of nvim-treesitter. That branch officially targets the newest Neovim release, and to build parsers it needs gcc and the [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/releases) 0.26.1 or newer.
  - Distro packages can be older (Ubuntu 26.04 has 0.25.9). If yours is, use the release binary.
- **tmux takes `Alt-j/k/l/i` from every program.** bash's `Alt-l` (lowercase a word) never arrives.
- **`Ctrl-a` is the tmux prefix, so programs need it twice.** In bash, `Ctrl-a Ctrl-a` jumps to the start of the line (`Home` works too). In Neovim, `Ctrl-a Ctrl-a` increments the number under the cursor.
