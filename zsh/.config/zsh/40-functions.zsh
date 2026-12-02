# wt <branch>: create (or reuse) a git worktree next to the repo and cd into it.
# One worktree per agent task keeps parallel agents from trampling each other.
wt() {
  [[ -z "$1" ]] && { echo "usage: wt <branch>"; return 1; }
  local top repo dir
  top=$(git rev-parse --show-toplevel) || return 1
  repo=$(basename "$top")
  dir="$(dirname "$top")/${repo}-${1//\//-}"
  if [[ ! -d "$dir" ]]; then
    git worktree add -b "$1" "$dir" 2>/dev/null || git worktree add "$dir" "$1" || return 1
  fi
  cd "$dir" || return 1
  [[ -f mise.toml ]] && mise trust -q
  [[ -f .envrc ]] && direnv allow
}

# wtrm: remove the current worktree after its branch is merged
wtrm() {
  local dir=$(git rev-parse --show-toplevel)
  local main=$(git worktree list | head -1 | awk '{print $1}')
  [[ "$dir" == "$main" ]] && { echo "not in a linked worktree"; return 1; }
  cd "$main" && git worktree remove "$dir"
}

# newws <name>: create a workspace under ~/code with its own .envrc and AGENTS.md
newws() {
  [[ -z "$1" ]] && { echo "usage: newws <name>"; return 1; }
  local ws="$HOME/code/$1"
  mkdir -p "$ws"
  [[ -f "$ws/.envrc" ]]    || sed "s/__NAME__/$1/g" ~/dotfiles/templates/workspace/envrc > "$ws/.envrc"
  [[ -f "$ws/AGENTS.md" ]] || sed "s/__NAME__/$1/g" ~/dotfiles/templates/workspace/AGENTS.md > "$ws/AGENTS.md"
  [[ -e "$ws/CLAUDE.md" ]] || ln -s AGENTS.md "$ws/CLAUDE.md"
  cd "$ws" && direnv allow
  echo "Workspace ready: $ws (edit .envrc for AWS profile and tokens)"
}

# secret <name>: read a token from the macOS Keychain (for use in .envrc)
secret() { security find-generic-password -a "$USER" -s "$1" -w; }
# secret-set <name>: store a token in the Keychain (prompts, stays out of history)
secret-set() { security add-generic-password -U -a "$USER" -s "$1" -w; }
