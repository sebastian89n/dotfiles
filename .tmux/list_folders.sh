#!/usr/bin/env bash
# Prints the folders the Ctrl-a f (folder_cd.sh) and Ctrl-a g (folders_session.sh) pickers offer,
# one full path per line, in the order of ~/.tmux/folders, without duplicates.
# Without that file it falls back to the folders inside ~ and ~/git.

list="$HOME/.tmux/folders"

children() {
    find "$1" -mindepth 1 -maxdepth 1 -type d ! -name '.*' 2>/dev/null | sort
}

if [[ ! -f "$list" ]]; then
    find "$HOME" "$HOME/git" -mindepth 1 -maxdepth 1 -type d 2>/dev/null
    exit 0
fi

while IFS= read -r line || [[ -n "$line" ]]; do
    # trim spaces, skip blanks and comments
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z "$line" || "$line" == \#* ]] && continue

    [[ "$line" == "~" || "$line" == "~/"* ]] && line="$HOME${line:1}"

    if [[ "$line" == */\* ]]; then
        children "${line%/\*}"
    elif [[ -d "$line" ]]; then
        [[ "$line" != / ]] && line="${line%/}"
        printf '%s\n' "$line"
    fi
done < "$list" | awk '!seen[$0]++'
