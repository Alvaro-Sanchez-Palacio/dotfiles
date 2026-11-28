# Fresh WSL

This branch is the Neovim setup. The config is `.config/nvim`. `setup-wsl.sh` installs it into your home directory. Apt's Neovim stays at `/usr/bin/nvim` and is not used.

The script does not change Windows Terminal, and it does not install Java or the Salesforce CLI. Those steps are below.

## Use the script

Open Ubuntu and run:

```bash
sudo apt-get update
sudo apt-get install -y git ca-certificates
git clone --branch wsl-neovim --single-branch https://github.com/Alvaro-Sanchez-Palacio/dotfiles.git
cd dotfiles
chmod +x setup-wsl.sh
./setup-wsl.sh
```

The script asks for your sudo password once, for packages. It then:

- installs `curl`, `xz-utils`, `build-essential`, and `unzip` if they are missing
- installs Neovim 0.12.6, Node.js 22.23.5, tree-sitter 0.27.2, and ripgrep 15.2.0 under `~/.local`
- sets `EDITOR=nvim` in `~/.profile`, and makes sure `~/.local/bin` is on `PATH` for login shells
- copies `.config/nvim` to `~/.config/nvim`
- restores the plugins from `lazy-lock.json`, then waits until the language servers and syntax parsers are installed

Running it again is fine. Tools already at those versions are skipped. The copy overwrites the Neovim files from this repo and leaves anything else in `~/.config/nvim`, such as sessions.

Close the terminal and open a new one, then check:

```bash
command -v nvim
nvim --version | head -n 1
echo "$EDITOR"
```

`command -v nvim` should print a path ending in `/.local/bin/nvim`, the version line should be `NVIM v0.12.6`, and `EDITOR` should be `nvim`.

### Still done by hand

#### Windows Terminal colors

The Ubuntu tab should use **Tokyo Night Storm**, so the shell background matches Neovim (`#24283b`). PowerShell can stay on One Half Dark.

In Windows Terminal, open Settings, then the JSON file (or press Ctrl+, and choose the JSON). On this PC the file is:

`C:\Users\alvaro\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json`

From WSL that is `/mnt/c/Users/<Windows user>/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json`. A new PC uses the same Packages folder under that Windows user, not necessarily `alvaro`.

Find the Ubuntu profile. On this PC its guid is `{51855cb2-8cce-5362-8f54-464b92b32386}`. On another install, match the profile by name and set:

```json
"colorScheme": "Tokyo Night Storm"
```

Add this object to `"schemes"` if it is not already there:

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

#### Apex

Skip this if you do not edit Apex. The language server needs Java, and Salesforce projects need the Salesforce CLI. This machine already has Java 21, `sf`, and `sfdx`. On a new WSL:

```bash
sudo apt-get install -y openjdk-21-jre-headless
java -version
```

Install the CLI from the Salesforce instructions: https://developer.salesforce.com/docs/atlas.en-us.sfdx_setup.meta/sfdx_setup/sfdx_setup_install_cli.htm

Then open Neovim once so Mason can finish the Apex server if it is not installed yet (`:Mason`).

#### Previous Neovim

A new WSL does not have the old vim-plug config. It is the `init.vim` on the `home` branch. On this machine it is still available as:

```bash
NVIM_APPNAME=nvim-legacy nvim
```

Inside that config, `:PlugUpdate` is the update command.

## Do every step yourself

Same result as the script. The Windows Terminal, Java, and Salesforce CLI steps above are unchanged.

### Packages

```bash
sudo apt-get update
sudo apt-get install -y git curl ca-certificates tar gzip xz-utils build-essential unzip
mkdir -p ~/.local/bin
```

`build-essential` is the C compiler Treesitter uses to build parsers. `unzip` is what Mason uses to unpack the Apex server.

Open a new terminal after the installs below, or run `export PATH="$HOME/.local/bin:$PATH"` in the current one. `~/.local/bin` has to come before `/usr/bin`.

### Neovim 0.12.6

```bash
curl -fL -o /tmp/nvim-linux-x86_64.tar.gz \
  https://github.com/neovim/neovim/releases/download/v0.12.6/nvim-linux-x86_64.tar.gz
rm -rf ~/.local/nvim-linux-x86_64
tar -C ~/.local -xzf /tmp/nvim-linux-x86_64.tar.gz
ln -sfn ~/.local/nvim-linux-x86_64/bin/nvim ~/.local/bin/nvim
```

### Node.js 22.23.5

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

### tree-sitter 0.27.2 and ripgrep 15.2.0

```bash
curl -fL -o /tmp/tree-sitter.gz \
  https://github.com/tree-sitter/tree-sitter/releases/download/v0.27.2/tree-sitter-linux-x64.gz
gunzip -c /tmp/tree-sitter.gz > ~/.local/bin/tree-sitter
chmod +x ~/.local/bin/tree-sitter

curl -fL -o /tmp/rg.tar.gz \
  https://github.com/BurntSushi/ripgrep/releases/download/15.2.0/ripgrep-15.2.0-x86_64-unknown-linux-musl.tar.gz
tar -C /tmp -xzf /tmp/rg.tar.gz
cp /tmp/ripgrep-15.2.0-x86_64-unknown-linux-musl/rg ~/.local/bin/rg
chmod +x ~/.local/bin/rg
```

Check:

```bash
command -v nvim node rg tree-sitter unzip
nvim --version | head -n 1
```

### Editor and config

In `~/.profile`:

```bash
export EDITOR=nvim
```

Do not set it to `/usr/bin/nvim`. Ubuntu's `~/.profile` already puts `~/.local/bin` first when that directory exists.

From a clone of this branch:

```bash
mkdir -p ~/.config/nvim
cp -a .config/nvim/. ~/.config/nvim/
nvim --headless "+Lazy! restore" +qa
nvim
```

`Lazy restore` installs the plugin versions in `lazy-lock.json`. The first normal launch finishes any language server that is still downloading. Quit and open Neovim again if a server is missing.

## Using Neovim

There is no update shortcut.

| What | Command |
| --- | --- |
| Plugins | `:Lazy` then `U`, or `:Lazy update` |
| Language servers and Prettier | `:Mason` then `U` |
| Syntax parsers | `:TSUpdate` |

Neovim starts on Tokyo Night Storm. Comments are not italic.

```vim
:colorscheme tokyonight-storm
:colorscheme monokai-nightasty
```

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

Python files only lose trailing whitespace on save. Apex is not formatted.

`:set scrollbind` ties windows together. `:windo diffthis` starts a diff, and `:diffoff` ends it.

Space+`f` formats a JSON buffer with Prettier. This still works too:

```vim
:%!python -m json.tool
```

## Older notes

The Manjaro steps (pacman, i3, urxvt, vim-plug) are on the `home` branch. They do not apply here.

### Shell aliases

```bash
alias l='ls --color=auto'
alias ll='ls -l --color=auto'
alias la='ls -la --color=auto'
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
