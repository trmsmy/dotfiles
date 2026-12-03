#!/usr/bin/env bash
# Idempotent setup for a new Mac. Safe to re-run.
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd -P)"
STOW_PACKAGES=(zsh git ssh ghostty starship mise nvim claude)

step() { printf "\n\033[1;34m==> %s\033[0m\n" "$1"; }

step "Xcode Command Line Tools"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "Finish the Command Line Tools install, then re-run this script."; exit 0
fi

step "Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

step "Brewfile"
brew bundle --file "$DOTFILES/Brewfile" || echo "WARNING: some Brewfile items failed (see above). Continuing; re-run bootstrap after fixing."

step "Neovim starter config"
if [ ! -f "$DOTFILES/nvim/.config/nvim/init.lua" ]; then
  tmp=$(mktemp -d)
  git clone --depth 1 https://github.com/nvim-lua/kickstart.nvim "$tmp/k"
  rm -rf "$tmp/k/.git"
  cp -R "$tmp/k/." "$DOTFILES/nvim/.config/nvim/"
  echo "kickstart.nvim copied into the repo; commit it."
fi

step "Symlink configs with stow"
mkdir -p "$HOME/.ssh" "$HOME/.config" "$HOME/.claude" "$HOME/code"
chmod 700 "$HOME/.ssh"
for pkg in "${STOW_PACKAGES[@]}"; do
  # Move aside any real file that would block a symlink.
  # Skip targets that already live inside this repo: stow links whole folders
  # (e.g. ~/.config/zsh -> dotfiles/zsh/.config/zsh), so a path under such a
  # link is the repo file itself and must never be renamed.
  (cd "$DOTFILES/$pkg" && find . -type f ! -name '*.backup.*' ! -name '.stow-local-ignore' | sed 's|^\./||') | while read -r f; do
    target="$HOME/$f"
    [ -e "$target" ] && [ ! -L "$target" ] || continue
    target_dir="$(cd "$(dirname "$target")" && pwd -P)"
    case "$target_dir/" in "$DOTFILES"/*) continue ;; esac
    mv "$target" "$target.backup.$(date +%Y%m%d%H%M%S)"
    echo "backed up $target"
  done
  stow --dir "$DOTFILES" --target "$HOME" --restow "$pkg"
done

step "VS Code settings"
VSC="$HOME/Library/Application Support/Code/User"
mkdir -p "$VSC"
ln -sfn "$DOTFILES/vscode/settings.json" "$VSC/settings.json"
ln -sfn "$DOTFILES/vscode/keybindings.json" "$VSC/keybindings.json"
if command -v code >/dev/null 2>&1; then
  installed=$(code --list-extensions 2>/dev/null | tr '[:upper:]' '[:lower:]')
  grep -v '^\s*#' "$DOTFILES/vscode/extensions.txt" | grep -v '^\s*$' | while read -r ext; do
    lc=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
    if ! grep -qx "$lc" <<<"$installed"; then
      echo "installing $ext"
      # VS Code's CLI prints harmless Node deprecation warnings; hide them
      code --install-extension "$ext" 2>&1 | grep -v -e DeprecationWarning -e trace-deprecation -e '^Installing extensions' -e 'was successfully installed' || true
    fi
  done
fi

step "macOS defaults"
bash "$DOTFILES/macos/defaults.sh"

step "Runtimes (mise)"
mise install --yes
corepack enable 2>/dev/null || true

step "Claude Code"
# The Claude desktop app does not provide the `claude` command; this installs Claude Code (the CLI)
if [ ! -x "$HOME/.local/bin/claude" ] && ! command -v claude >/dev/null 2>&1; then
  curl -fsSL https://claude.ai/install.sh | bash
fi
"$HOME/.local/bin/claude" --version 2>/dev/null || echo "WARNING: Claude Code not found in ~/.local/bin"

cat <<'MSG'

Done. Open a NEW terminal window first so brew, mise and the new shell config load.
Manual steps left (once per machine):
  1. ssh-keygen -t ed25519 -C "m5-pro" -f ~/.ssh/id_ed25519_github
     ssh-add --apple-use-keychain ~/.ssh/id_ed25519_github
  2. gh auth login -s admin:public_key,admin:ssh_signing_key
     gh ssh-key add ~/.ssh/id_ed25519_github.pub --title m5-pro
     gh ssh-key add ~/.ssh/id_ed25519_github.pub --title m5-pro-signing --type signing
  3. Put your name, GitHub noreply email and key in ~/.gitconfig.local (see git/gitconfig.local.example)
  4. aws configure sso   (one profile per workspace)
  5. Restart the terminal.
MSG
