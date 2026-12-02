# Loader: keep this file short. Real config lives in ~/.config/zsh/*.zsh
eval "$(/opt/homebrew/bin/brew shellenv)"

for f in ~/.config/zsh/*.zsh(N); do source "$f"; done

# Machine-specific, untracked
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
