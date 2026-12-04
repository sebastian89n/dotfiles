#!/usr/bin/env bash
switch_to() {
    if [[ -z $TMUX ]]; then
        tmux attach-session -t $1
    else
        tmux switch-client -t $1
    fi
}


has_session() {
    tmux list-sessions | grep -q "^$1:"
}

## execution starts here

hosts=()

# bld1 to bld99
for i in {1..99}; do
    hosts+=("bld$i")
    hosts+=("$(printf "bld%02d" "$i")")
done

# prd1 to prd99
for i in {1..99}; do
    hosts+=("prd$i")
done

# dev1 to dev99
for i in {1..99}; do
    hosts+=("dev$i")
done


for i in "serwer" "archus"; do
    hosts+=("$i")
done

selected=$(printf "%s\n" "${hosts[@]}" | fzf-tmux -p 40%,10 --reverse --prompt='Window: ')

if [[ -z $selected ]]; then
    exit 0
fi

selected_name=$selected
tmux_running=$(pgrep tmux)

if [[ -z $TMUX ]] && [[ -z $tmux_running ]]; then
    tmux new-session -d -s "$selected_name" "ssh sebastian@$selected"
fi

if ! has_session $selected_name; then
    tmux new-session -d -s "$selected_name" "ssh sebastian@$selected"
fi

switch_to $selected_name
