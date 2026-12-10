#!/usr/bin/env bash
t-s() {
  session=$(tmux list-sessions -F '#S' |fzf-tmux -p 40%,10 --reverse --prompt='Session: ') 
  if [ -n "$session" ]; then
    tmux switch-client -t "$session"
  fi
}
t-s
