# dotfiles

Rebuilds my MacBook Pro (M5 Pro) from scratch: apps, macOS settings, shell, git, editors, runtimes and Claude Code config.

## New machine

On a fresh Mac, `git` doesn't exist until the Command Line Tools are installed, so run the first line alone and wait for its installer to finish (about 5 to 10 minutes).

```bash
xcode-select --install   # wait for the installer dialog to finish
git clone https://github.com/<you>/dotfiles ~/dotfiles   # HTTPS first; switch to SSH after step 1 below
~/dotfiles/bootstrap.sh
```

Then follow the manual steps it prints (SSH key in Keychain, `gh auth login -s admin:public_key,admin:ssh_signing_key`, `~/.gitconfig.local`, `aws configure sso`).
Re-run `bootstrap.sh` any time; it is idempotent.

## Keep in sync

```bash
~/dotfiles/sync.sh   # git pull --ff-only, then re-run bootstrap.sh
```

Run it after merging changes on GitHub, or on another Mac to pick them up.

## Layout

| Path | What | Lands in |
| --- | --- | --- |
| `Brewfile` | CLI tools and apps | `brew bundle` |
| `macos/defaults.sh` | System settings, Rectangle shortcut, Touch ID for sudo | run directly |
| `zsh/` | `.zshrc` loader + `~/.config/zsh/*.zsh` (aliases, `wt`, `newws`, `secret`) | `~` via stow |
| `git/` | `.gitconfig`, global ignore, gitleaks pre-commit hook | `~` via stow |
| `ssh/` | `~/.ssh/config` (no keys) | `~` via stow |
| `ghostty/`, `starship/`, `mise/`, `nvim/` | Tool configs | `~/.config` via stow |
| `claude/` | `~/.claude/CLAUDE.md`, `settings.json`, slash commands | `~/.claude` via stow |
| `vscode/` | Settings, keybindings, extension list | symlinked by bootstrap |
| `templates/workspace/` | `.envrc` + `AGENTS.md` used by `newws` | copied per workspace |

## Daily commands

- `newws <name>`: new workspace under `~/code` with its own AWS profile, kubeconfig and agent context.
- `wt <branch>`: new git worktree for a parallel agent task; `wtrm` removes it.
- `secret-set <name>` / `secret <name>`: store and read tokens in the macOS Keychain.
- `brew bundle cleanup --file ~/dotfiles/Brewfile`: remove apps no longer listed.

## Rules

- No secrets in this repo. Gitleaks runs in a pre-commit hook and on every push.
- Machine-specific settings go in untracked `*.local` files (`~/.zshrc.local`, `~/.gitconfig.local`, `~/.ssh/config.local`).
- Anything changed by hand gets committed the same day.
