#!/usr/bin/env bash

prompt=$(gum write \
    --placeholder "Describe the task..." \
    --width 0 \
    --height 10) || exit 0

[[ -z "${prompt//[[:space:]]/}" ]] && exit 0

workmux add -A -p "$prompt" || {
    echo
    echo "workmux add failed. Press any key to close."
    read -nr 1 -s
}
