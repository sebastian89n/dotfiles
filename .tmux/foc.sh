#!/bin/bash

# Get a list of existing windows
WINDOW=$(tmux list-windows -F '#W' | fzf --reverse --prompt='Window: ')

# If nothing selected, ask for name
if [ -z "$WINDOW" ]; then
  WINDOW=$(printf "" | fzf --print-query --reverse --prompt='New window name: ' | head -n1)
fi

# If still empty, abort
[ -z "$WINDOW" ] && exit

# Check if window exists
if ! tmux list-windows -F '#W' | grep -qx "$WINDOW"; then
  tmux new-window -n "$WINDOW"

  # Optional: Run custom command per window name
  case "$WINDOW" in
    server)
      tmux send-keys -t "$WINDOW" "npm start" C-m
      ;;
    logs)
      tmux send-keys -t "$WINDOW" "tail -f /var/log/syslog" C-m
      ;;
    edit)
      tmux send-keys -t "$WINDOW" "nvim" C-m
      ;;
  esac
fi

# Switch to the window
tmux select-window -t "$WINDOW"
