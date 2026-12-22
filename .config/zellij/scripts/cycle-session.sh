#!/usr/bin/env bash
# Cycle the attached zellij client through live sessions.
# Usage: cycle-session.sh [next|prev]

set -u

direction="${1:-next}"
current="${ZELLIJ_SESSION_NAME:-}"

sessions=()
while IFS= read -r line; do
    case "$line" in
        *"(EXITED"*) continue ;;
    esac
    name="${line%% *}"
    [ -n "$name" ] && sessions+=("$name")
done < <(zellij ls -n 2>/dev/null | LC_ALL=C sort)

count=${#sessions[@]}
if [ "$count" -lt 2 ]; then
    exit 0
fi

idx=-1
i=0
for s in "${sessions[@]}"; do
    if [ "$s" = "$current" ]; then
        idx=$i
        break
    fi
    i=$((i + 1))
done

if [ "$idx" -lt 0 ]; then
    target="${sessions[0]}"
else
    if [ "$direction" = "prev" ]; then
        step=-1
    else
        step=1
    fi
    next=$(( (idx + step + count) % count ))
    target="${sessions[$next]}"
fi

if [ -n "$target" ] && [ "$target" != "$current" ]; then
    zellij action switch-session "$target" >/dev/null 2>&1
fi
