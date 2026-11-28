# Reconfigure WSL and Neovim

This branch is the Neovim setup used on WSL. The config itself is `.config/nvim` in this repo. The previous vim-plug `init.vim` stays on the `home` branch.

`~/.local/bin` must come before `/usr/bin` on `PATH`. Ubuntu's `~/.profile` already does that for login shells.

## Tools installed under the home directory

Leave the apt package `neovim` in place. It is Neovim 0.9.5 at `/usr/bin/nvim`, and it cannot run this config. The editor to use is Neovim 0.12.6 at `~/.local/bin/nvim`.

| Tool | Version | Role |
| --- | --- | --- |
| Neovim | 0.12.6 | Editor |
| Node.js | 22.23.5 | JavaScript, TypeScript, HTML, CSS, and JSON language servers |
| tree-sitter | 0.27.2 | Syntax parsers |
| ripgrep | 15.2.0 | Project search (`,F`) |
| unzip | 6.0 | Unpacks the Apex language server |

Java 21, `sf`, and `sfdx` were already on this machine. Apex needs Java.

### Neovim

```bash
curl -fL -o /tmp/nvim-linux-x86_64.tar.gz \
  https://github.com/neovim/neovim/releases/download/v0.12.6/nvim-linux-x86_64.tar.gz
rm -rf ~/.local/nvim-linux-x86_64
tar -C ~/.local -xzf /tmp/nvim-linux-x86_64.tar.gz
ln -sfn ~/.local/nvim-linux-x86_64/bin/nvim ~/.local/bin/nvim
```

### Node.js

```bash
curl -fL -o /tmp/node.tar.xz \
  https://nodejs.org/dist/v22.23.5/node-v22.23.5-linux-x64.tar.xz
rm -rf ~/.local/node
mkdir -p ~/.local/node
tar -C ~/.local/node --strip-components=1 -xJf /tmp/node.tar.xz
ln -sfn ~/.local/node/bin/node ~/.local/bin/node
ln -sfn ~/.local/node/bin/npm ~/.local/bin/npm
ln -sfn ~/.local/node/bin/npx ~/.local/bin/npx
```

### tree-sitter and ripgrep

```bash
curl -fL -o /tmp/tree-sitter.gz \
  https://github.com/tree-sitter/tree-sitter/releases/download/v0.27.2/tree-sitter-linux-x64.gz
gunzip -c /tmp/tree-sitter.gz > ~/.local/bin/tree-sitter
chmod +x ~/.local/bin/tree-sitter

curl -fL -o /tmp/rg.tar.gz \
  https://github.com/BurntSushi/ripgrep/releases/download/15.2.0/ripgrep-15.2.0-x86_64-unknown-linux-musl.tar.gz
tar -C /tmp -xzf /tmp/rg.tar.gz
cp /tmp/ripgrep-15.2.0-x86_64-unknown-linux-musl/rg ~/.local/bin/rg
```

### unzip

Mason needs `unzip` to install the Apex language server. This WSL image did not have it, so the binary was taken from the Ubuntu package without installing the package system-wide:

```bash
mkdir -p /tmp/unzip-deb /tmp/unzip-root
cd /tmp/unzip-deb
apt-get download unzip
dpkg-deb -x ./*.deb /tmp/unzip-root
cp /tmp/unzip-root/usr/bin/unzip ~/.local/bin/unzip
```

Check the result:

```bash
command -v nvim node rg tree-sitter unzip
nvim --version | head -n 1
```

`nvim` must print `NVIM v0.12.6`, and `command -v nvim` must print `/home/uran/.local/bin/nvim`.

## Editor

In `~/.profile`, or wherever `EDITOR` is set:

```bash
export EDITOR=nvim
```

Do not set it to `/usr/bin/nvim`.

## Neovim config

From a clone of this repo:

```bash
mkdir -p ~/.config
rm -rf ~/.config/nvim
cp -a .config/nvim ~/.config/nvim
nvim
```

The first launch clones lazy.nvim and installs the plugins in `lazy-lock.json`. Quit and open Neovim again if a language server is still installing.

### Update

There is no update shortcut.

| What | Command |
| --- | --- |
| Plugins | `:Lazy` then `U`, or `:Lazy update` |
| Language servers and Prettier | `:Mason` then `U` |
| Syntax parsers | `:TSUpdate` |

### Theme

Neovim starts on Tokyo Night Storm. Comments are not italic.

```vim
:colorscheme tokyonight-storm
:colorscheme monokai-nightasty
```

### Keys worth remembering

`j` `k` `l` `ñ` are left, down, up, and right. F1 opens the full list. Space is the leader.

| Keys | Action |
| --- | --- |
| F1 | Shortcut list |
| Space then `e` | Diagnostic on this line |
| Space then `n` / `N` | Next / previous diagnostic |
| Space then `f` | Format JS, TS, HTML, CSS, JSON |
| `,e` | Find files |
| `,d` | Go to definition |
| Alt+`º` | File tree. Inside it: `j` parent or collapse, `k` down, `l` up, `ñ` expand or open |

Python files still only lose trailing whitespace on save. Apex is not formatted.

`:set scrollbind` still ties windows together. `:windo diffthis` starts a diff, and `:diffoff` ends it.

## Windows Terminal

The Ubuntu profile uses the scheme **Tokyo Night Storm**, so the shell background matches Neovim (`#24283b`). PowerShell stays on One Half Dark.

Settings file:

`C:\Users\alvaro\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json`

On the Ubuntu profile whose guid is `{51855cb2-8cce-5362-8f54-464b92b32386}`:

```json
"colorScheme": "Tokyo Night Storm"
```

And in `"schemes"`, next to Monokai NighTasty:

```json
{
    "name": "Tokyo Night Storm",
    "background": "#24283b",
    "foreground": "#c0caf5",
    "cursorColor": "#c0caf5",
    "selectionBackground": "#2e3c64",
    "black": "#1d202f",
    "red": "#f7768e",
    "green": "#9ece6a",
    "yellow": "#e0af68",
    "blue": "#7aa2f7",
    "purple": "#bb9af7",
    "cyan": "#7dcfff",
    "white": "#a9b1d6",
    "brightBlack": "#414868",
    "brightRed": "#f7768e",
    "brightGreen": "#9ece6a",
    "brightYellow": "#e0af68",
    "brightBlue": "#7aa2f7",
    "brightPurple": "#9d7cd8",
    "brightCyan": "#7dcfff",
    "brightWhite": "#c0caf5"
}
```

Open a new Ubuntu tab after saving. An existing tab keeps its old colors.

## Previous Neovim

On this machine the vim-plug config can still be opened:

```bash
NVIM_APPNAME=nvim-legacy nvim
```

That copy lives in `~/.config/nvim-legacy`. Its plugin list is the `init.vim` on the `home` branch. A new machine does not have that fallback until those files are copied there. Inside it, `:PlugUpdate` is the update command.

## Older notes

The Manjaro steps (pacman, i3, urxvt, vim-plug, `EDITOR=/usr/bin/nvim`) are on the `home` branch. They do not apply to this WSL setup. The notes below are the ones that still do.

### Shell aliases

```bash
alias l='ls --color=auto'
alias ll='ls -l --color=auto'
alias la='ls -la --color=auto'
```

### JSON, one buffer at a time

Space+`f` formats a JSON buffer with Prettier. This still works too:

```vim
:%!python -m json.tool
```

### Heroku

```bash
heroku spaces:info -s psatest
heroku apps -A
heroku git:clone -a <myapp>
heroku audit-trail -e my-enterprise-account-name
heroku pipelines:create -a my-app-staging
heroku help <command>
```

### SSH and GitHub

Generate a key and add it to GitHub:

- https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent
- https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account

```bash
ssh-keyscan github.com >> ~/.ssh/known_hosts
```

### Figlet

```bash
sudo apt-get install figlet
figlet <test>
```
