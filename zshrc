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

# completion system (required by carapace, fzf tab-completion, etc.)
autoload -Uz compinit && compinit

# fzf
source <(fzf --zsh)

# fzf — theme + previews (Star Wars colors)
export FZF_DEFAULT_OPTS="--color=fg:#FFE81F,bg:#0B0B12,hl:#2D9CFF,fg+:#FFFFFF,bg+:#2A2A33,hl+:#5BB8FF,info:#8A7B3F,prompt:#3DFF6E,pointer:#FF2B2B,marker:#3DFF6E,spinner:#2D9CFF,header:#2D9CFF"
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"
_fzf_preview="if [ -d {} ]; then eza --tree --color=always --icons {} | head -200; else bat -n --color=always --line-range :500 {}; fi"
export FZF_CTRL_T_OPTS="--preview '$_fzf_preview'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always --icons {} | head -200'"
export BAT_THEME="DarkNeon"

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

# --- Josean-style typing feel -------------------------------------------
# syntax highlighting MUST be sourced before autosuggestions
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# autosuggestions (ghost text) — keep this the last thing sourced
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#5C5C50'
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

_dahl_profile_path() {
    printf '%s\n' "/Users/dahlfreeman/Dahl's Obsidian Vault/Main Vault/AI Notes/Projects/dahl-context-profile.md"
}

_dahl_profile_text() {
    local profile_path
    profile_path="$(_dahl_profile_path)"
    obread "dahl-context-profile" 2>/dev/null || cat "$profile_path" 2>/dev/null || true
}

claude() {
    local profile_text profile_prompt
    profile_text="$(_dahl_profile_text)"
    profile_prompt="$(cat <<EOF
Treat the following Obsidian note as the default human context for this session. This is the live shared profile for Dahl and may be updated by Hermes, Codex, or Claude over time.

If the current task is part of an ongoing project, also load project context with:
- obproject "<project>"
- obcontext "<project>" 3

When work should be remembered, save back to Obsidian with:
- OBSIDIAN_TOOL=claude obsave "<project>" "<title>"
- OBSIDIAN_TOOL=claude obappend "<project>" "<section>"

Do not rewrite dahl-context-profile.md unless explicitly asked.

Live profile note:

$profile_text
EOF
)"
    command /Users/dahlfreeman/.local/bin/claude --append-system-prompt "$profile_prompt" "$@"
}

# yolo: claude with every permission prompt skipped (still routes through the
# function above, so it keeps your profile context). No approval gates — only run
# in trusted dirs and don't paste untrusted text into a yolo session.
alias yolo='claude --dangerously-skip-permissions'

codex() {
    local profile_text startup_prompt first_positional arg expect_value combined_prompt collect_prompt
    local -a passthrough_args prompt_parts
    local -a subcommands
    subcommands=(
      exec review login logout mcp plugin mcp-server app-server remote-control app
      completion update doctor sandbox debug apply resume fork cloud exec-server
      features help
    )

    profile_text="$(_dahl_profile_text)"
    startup_prompt="$(cat <<EOF
Treat the following Obsidian note as the default human context for this session. This is the live shared profile for Dahl and may be updated by Hermes, Codex, or Claude over time.

If the current task is part of an ongoing project, also load project context with:
- obproject "<project>"
- obcontext "<project>" 3

When work should be remembered, save back to Obsidian with:
- OBSIDIAN_TOOL=codex obsave "<project>" "<title>"
- OBSIDIAN_TOOL=codex obappend "<project>" "<section>"

Do not rewrite dahl-context-profile.md unless explicitly asked.

Live profile note:

$profile_text
EOF
)"

    passthrough_args=()
    prompt_parts=()
    expect_value=0
    first_positional=""
    collect_prompt=0

    for arg in "$@"; do
        if [ "$collect_prompt" -eq 1 ]; then
            prompt_parts+=("$arg")
            continue
        fi
        if [ "$expect_value" -eq 1 ]; then
            passthrough_args+=("$arg")
            expect_value=0
            continue
        fi

        case "$arg" in
            --)
                passthrough_args+=("$arg")
                expect_value=0
                continue
                ;;
            -c|--config|--enable|--disable|--remote|--remote-auth-token-env|-i|--image|-m|--model|--local-provider|-p|--profile|--profile-v2|-s|--sandbox|-a|--ask-for-approval|-C|--cd|--add-dir)
                passthrough_args+=("$arg")
                expect_value=1
                continue
                ;;
            -*)
                passthrough_args+=("$arg")
                continue
                ;;
        esac

        first_positional="$arg"
        prompt_parts+=("$arg")
        collect_prompt=1
    done

    if [ -n "$first_positional" ]; then
        if [[ " ${subcommands[*]} " == *" ${first_positional} "* ]]; then
            command /opt/homebrew/bin/codex "$@"
            return
        fi
        combined_prompt="$startup_prompt

Initial user prompt:

$prompt_parts"
        command /opt/homebrew/bin/codex "${passthrough_args[@]}" "$combined_prompt"
        return
    fi

    command /opt/homebrew/bin/codex "${passthrough_args[@]}" "$startup_prompt"
}
