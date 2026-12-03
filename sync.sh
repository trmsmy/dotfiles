#!/usr/bin/env bash
# Pull the latest dotfiles and re-apply them (bootstrap.sh is idempotent).
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

printf "\n\033[1;34m==> %s\033[0m\n" "Pull latest dotfiles"
# Fast-forward only: never creates a merge commit; stops if local commits have diverged
if ! git -C "$DOTFILES" pull --ff-only; then
  echo "git pull failed (local changes or diverged history). Fix it in $DOTFILES, then re-run sync.sh."
  exit 1
fi

exec "$DOTFILES/bootstrap.sh"
