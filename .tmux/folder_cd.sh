#!/usr/bin/env bash
# Ctrl-a f: pick a folder from ~/.tmux/folders (same list as Ctrl-a g) and cd into it in
# the current pane. No new window or session. Only runs when the pane is at a shell, so it
# never types into nvim, ssh or another program.
#
# Usage: folder_cd.sh <pane-id> [folder]   (tmux.conf passes the pane id;
#        with a folder given, the picker is skipped)

pane="${1:?pane id required}"

running=$(tmux display-message -p -t "$pane" '#{pane_current_command}')
case "$running" in
    bash|zsh|fish|sh|dash|ksh) ;;
    *)
        tmux display-message "Ctrl-a f: this pane is running $running, not a shell. Nothing changed."
        exit 0
        ;;
esac

if [[ $# -ge 2 ]]; then
    selected="$2"
else
    selected=$(bash ~/.tmux/list_folders.sh | fzf-tmux -p 40%,10 --reverse --prompt='Go to folder: ')
fi
[[ -z "$selected" ]] && exit 0

# clear anything half-typed (Ctrl-y in bash brings it back), then cd
tmux send-keys -t "$pane" C-e C-u
tmux send-keys -t "$pane" -l "cd -- $(printf '%q' "$selected")"
tmux send-keys -t "$pane" Enter
