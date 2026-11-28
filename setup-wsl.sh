#!/usr/bin/env bash
# Install the WSL Neovim toolchain from this repo into the current user's home.
# Safe to run again: a tool already at the pinned version is left in place,
# and files already in ~/.config/nvim that this repo does not ship (sessions)
# are left there. Apt's Neovim at /usr/bin/nvim is not replaced.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

NVIM_VERSION="0.12.6"
NODE_VERSION="22.23.5"
TREESITTER_VERSION="0.27.2"
RIPGREP_VERSION="15.2.0"

say() {
  printf '\n==> %s\n' "$1"
}

# Login shells read ~/.profile, which prepends ~/.local/bin when that
# directory exists. Create it before any install so the next shell finds
# these tools ahead of /usr/bin.
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

install_apt_packages() {
  local pkg missing=()
  for pkg in git curl ca-certificates tar gzip xz-utils build-essential; do
    dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done
  # Mason only needs some unzip binary. A copy already on PATH is enough.
  if ! command -v unzip >/dev/null 2>&1; then
    dpkg -s unzip >/dev/null 2>&1 || missing+=("unzip")
  fi
  if ((${#missing[@]} == 0)); then
    say "System packages already present"
    return
  fi
  say "Installing system packages: ${missing[*]}"
  sudo apt-get update
  sudo apt-get install -y "${missing[@]}"
}

download() {
  curl -fL --retry 3 --retry-delay 2 -o "$2" "$1"
}

install_neovim() {
  local current=""
  if [[ -x "$HOME/.local/bin/nvim" ]]; then
    current="$("$HOME/.local/bin/nvim" --version)"
  fi
  if [[ "$current" == "NVIM v${NVIM_VERSION}"* ]]; then
    say "Neovim ${NVIM_VERSION} already installed"
    return
  fi
  say "Installing Neovim ${NVIM_VERSION}"
  local tarball="$HOME/.local/nvim-linux-x86_64.tar.gz"
  download \
    "https://github.com/neovim/neovim/releases/download/v${NVIM_VERSION}/nvim-linux-x86_64.tar.gz" \
    "$tarball"
  rm -rf "$HOME/.local/nvim-linux-x86_64"
  tar -C "$HOME/.local" -xzf "$tarball"
  rm -f "$tarball"
  ln -sfn "$HOME/.local/nvim-linux-x86_64/bin/nvim" "$HOME/.local/bin/nvim"
}

install_node() {
  if [[ -x "$HOME/.local/bin/node" ]] && [[ "$("$HOME/.local/bin/node" --version)" == "v${NODE_VERSION}" ]]; then
    say "Node.js ${NODE_VERSION} already installed"
    return
  fi
  say "Installing Node.js ${NODE_VERSION}"
  local tarball="$HOME/.local/node.tar.xz"
  download \
    "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" \
    "$tarball"
  rm -rf "$HOME/.local/node"
  mkdir -p "$HOME/.local/node"
  tar -C "$HOME/.local/node" --strip-components=1 -xJf "$tarball"
  rm -f "$tarball"
  ln -sfn "$HOME/.local/node/bin/node" "$HOME/.local/bin/node"
  ln -sfn "$HOME/.local/node/bin/npm" "$HOME/.local/bin/npm"
  ln -sfn "$HOME/.local/node/bin/npx" "$HOME/.local/bin/npx"
}

install_treesitter_cli() {
  local current=""
  if [[ -x "$HOME/.local/bin/tree-sitter" ]]; then
    current="$("$HOME/.local/bin/tree-sitter" --version)"
  fi
  if [[ "$current" == *"${TREESITTER_VERSION}"* ]]; then
    say "tree-sitter ${TREESITTER_VERSION} already installed"
    return
  fi
  say "Installing tree-sitter ${TREESITTER_VERSION}"
  local archive="$HOME/.local/tree-sitter.gz"
  download \
    "https://github.com/tree-sitter/tree-sitter/releases/download/v${TREESITTER_VERSION}/tree-sitter-linux-x64.gz" \
    "$archive"
  gunzip -c "$archive" > "$HOME/.local/bin/tree-sitter"
  rm -f "$archive"
  chmod +x "$HOME/.local/bin/tree-sitter"
}

install_ripgrep() {
  local current=""
  if [[ -x "$HOME/.local/bin/rg" ]]; then
    current="$("$HOME/.local/bin/rg" --version)"
  fi
  if [[ "$current" == *"ripgrep ${RIPGREP_VERSION}"* ]]; then
    say "ripgrep ${RIPGREP_VERSION} already installed"
    return
  fi
  say "Installing ripgrep ${RIPGREP_VERSION}"
  local archive="$HOME/.local/ripgrep.tar.gz"
  download \
    "https://github.com/BurntSushi/ripgrep/releases/download/${RIPGREP_VERSION}/ripgrep-${RIPGREP_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
    "$archive"
  tar -C "$HOME/.local" -xzf "$archive"
  cp "$HOME/.local/ripgrep-${RIPGREP_VERSION}-x86_64-unknown-linux-musl/rg" "$HOME/.local/bin/rg"
  rm -rf "$archive" "$HOME/.local/ripgrep-${RIPGREP_VERSION}-x86_64-unknown-linux-musl"
  chmod +x "$HOME/.local/bin/rg"
}

# Ubuntu's default ~/.profile already prepends ~/.local/bin. Add that block
# only when it is missing, and point EDITOR at the Neovim on PATH.
configure_profile() {
  local profile="$HOME/.profile"
  touch "$profile"
  if grep -q '^export EDITOR=' "$profile"; then
    sed -i 's|^export EDITOR=.*|export EDITOR=nvim|' "$profile"
  else
    printf '\n# Added by dotfiles setup-wsl.sh\nexport EDITOR=nvim\n' >> "$profile"
  fi
  if ! grep -q '\.local/bin' "$profile"; then
    cat >> "$profile" << 'EOF'

# Added by dotfiles setup-wsl.sh. Login shells then find ~/.local/bin/nvim
# before the older Neovim from apt.
if [ -d "$HOME/.local/bin" ] ; then
    PATH="$HOME/.local/bin:$PATH"
fi
EOF
  fi
}

install_neovim_config() {
  local dest="$HOME/.config/nvim"
  say "Copying Neovim config to ${dest}"
  mkdir -p "$dest"
  # Copy the repo files over. Do not delete the directory: sessions and
  # anything else the repo does not ship stay put.
  cp -a "$ROOT/.config/nvim/." "$dest/"
}

# restore follows lazy-lock.json. sync would move plugins to whatever
# is newest, which is not this setup.
# The first Neovim exits once plugins are restored. Mason keeps downloading
# language servers after that, so a second Neovim waits for them.
install_plugins() {
  say "Restoring Neovim plugins"
  nvim --headless "+Lazy! restore" +qa
  say "Waiting for language servers and syntax parsers"
  local wait_lua
  wait_lua="$(mktemp)"
  cat > "$wait_lua" << 'EOF'
local mason_packages = {
  "basedpyright",
  "ruff",
  "typescript-language-server",
  "lua-language-server",
  "html-lsp",
  "css-lsp",
  "json-lsp",
  "apex-language-server",
  "prettier",
}
local parsers = {
  "python", "javascript", "typescript", "tsx", "lua", "html", "css",
  "json", "xml", "apex", "vim", "vimdoc", "markdown", "query",
}

local function mason_ready()
  local ok, registry = pcall(require, "mason-registry")
  if not ok then
    return false
  end
  for _, name in ipairs(mason_packages) do
    local found, pkg = pcall(registry.get_package, name)
    if not found or not pkg:is_installed() then
      return false
    end
  end
  return true
end

local function parsers_ready()
  local dir = vim.fn.stdpath("data") .. "/site/parser/"
  for _, name in ipairs(parsers) do
    if vim.fn.filereadable(dir .. name .. ".so") == 0 then
      return false
    end
  end
  return true
end

local started = vim.uv.hrtime()
local limit = 15 * 60 * 1000000000
local timer = vim.uv.new_timer()
timer:start(1000, 2000, vim.schedule_wrap(function()
  if mason_ready() and parsers_ready() then
    timer:stop()
    io.stdout:write("Language servers and parsers are installed.\n")
    vim.cmd("qa")
    return
  end
  if vim.uv.hrtime() - started > limit then
    timer:stop()
    io.stderr:write("Timed out. Open nvim, then run :Lazy, :Mason, and :TSUpdate.\n")
    vim.cmd("cquit 1")
  end
end))
EOF
  nvim --headless -c "luafile $wait_lua"
  rm -f "$wait_lua"
}

install_apt_packages
install_neovim
install_node
install_treesitter_cli
install_ripgrep
configure_profile
install_neovim_config
install_plugins

say "Done"
printf 'nvim: %s\n' "$(command -v nvim)"
"$HOME/.local/bin/nvim" --version | head -n 1
printf 'Open a new terminal so PATH and EDITOR come from ~/.profile.\n'
printf 'Windows Terminal colors and Apex (Java, Salesforce CLI) are still manual. See notes.md.\n'
