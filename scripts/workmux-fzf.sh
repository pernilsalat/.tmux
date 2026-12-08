#!/usr/bin/env bash

cmd="${1:-}"
[[ -z "$cmd" ]] && exit 1

selection=$(
    workmux list --json |
    jq -r '.[] | [
        .handle,
        (if .is_open then "󰄬" else "󰅖" end),
        (if .has_uncommitted_changes then "●" else "○" end),
        .branch,
        .path
    ] | @tsv' |
    fzf \
        --delimiter=$'\t' \
        --with-nth=2,3,4 \
        --layout=reverse \
        --border-label=" Workmux: $cmd " \
        --header='󰄬 Open  󰅖 Closed  ● Modified  ○ Clean' \
        --prompt='󰘬 ' \
        --preview-window='right:55%' \
        --preview='
            git -C {5} status --short --branch
            echo
            git -C {5} log -8 --oneline --color=always
            echo
            git -C {5} diff --stat
        '
) || exit 0

[[ -z "$selection" ]] && exit 0

handle="${selection%%$'\t'*}"

workmux "$cmd" "$handle" || {
    echo
    echo "workmux $cmd failed. Press any key to close."
    read -nr 1 -s
}
