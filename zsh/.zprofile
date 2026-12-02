# Login shell: put Homebrew on PATH before anything else
eval "$(/opt/homebrew/bin/brew shellenv)"
# Claude Code's native installer and uv tools install here
export PATH="$HOME/.local/bin:$PATH"
