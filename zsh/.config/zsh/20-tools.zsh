# Completions
autoload -Uz compinit && compinit -C
# Case-insensitive Tab completion: "doc<Tab>" matches Documents
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Tool hooks (each guarded so a missing tool never breaks the shell)
command -v mise     >/dev/null && eval "$(mise activate zsh)"
command -v direnv   >/dev/null && eval "$(direnv hook zsh)"
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
command -v fzf      >/dev/null && source <(fzf --zsh)
command -v atuin    >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"
command -v starship >/dev/null && eval "$(starship init zsh)"
