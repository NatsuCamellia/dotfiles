alias la='ls -A'
alias ll='ls -alF'
alias enve='$EDITOR $ZDOTDIR/.zshenv'
alias lenve='$EDITOR $ZDOTDIR/.zshenv.local'
alias confe='$EDITOR $XDG_CONFIG_HOME'
alias dote='$EDITOR ~/dotfiles'

if (( $+commands[tmuxinator] )); then
    alias tn='tmuxinator'
    compdef tn=tmuxinator
fi

sbx() {
    # avoid running agent in home directory
    case "$PWD" in "$HOME"|/) echo "refuse: $PWD" >&2; return 1 ;; esac
    local state="$HOME/.local/share/claude-sbx/$(printf %s "$PWD" | sha256sum | cut -c1-16)"
    mkdir -p "$state"
    docker run --rm -it \
        -v "$PWD":"/workspace" -w "/workspace" \
        -v "$state":"/home/agent/.claude" \
        -v "$HOME/.claude/skills":"/home/agent/.claude/skills":ro \
        -v "$HOME/.claude/plugins":"/home/agent/.claude/plugins":ro \
        -v "$HOME/.claude/settings.json":"/home/agent/.claude/settings.json":ro \
        -e CLAUDE_CONFIG_DIR="/home/agent/.claude" \
        -e CLAUDE_CODE_OAUTH_TOKEN="$(cat ~/.local/share/claude-sbx/token)" \
        agent-sbx claude "$@"
}
