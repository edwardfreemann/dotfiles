export PATH="$HOME/.local/bin:$PATH"
export NVM_DIR="$HOME/.nvm"
    [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
    [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"

# Vi mode
bindkey -v
export KEYTIMEOUT=1

# Colorized ls replacement
alias ls="eza --color=always --icons"
alias ll="eza -la --color=always --icons"
alias tree="eza --tree --color=always --icons"

# cx: cd + ll in one move
cx() { cd "$@" && ll; }

# fzf
source <(fzf --zsh)

# zoxide (smart cd as `z`)
eval "$(zoxide init zsh)"

# atuin (shell history, fuzzy Ctrl-R / Up-arrow)
eval "$(atuin init zsh)"

# carapace (rich tab completions)
export CARAPACE_BRIDGES='zsh,fish,bash'
zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
source <(carapace _carapace zsh)

# Starship prompt
eval "$(starship init zsh)"
