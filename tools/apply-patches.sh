#!/usr/bin/env bash
# Usage: apply-patches.sh <source-tree> <patch-dir>. Skips patch dirs named in $SKIP. Safe to rerun.
set -euo pipefail
top="$(realpath "$1")"; dir="$(realpath "$2")"
while IFS= read -r d; do
    proj="${d#"$dir"/}"
    case " ${SKIP:-} " in *" ${proj%%/*} "*) continue;; esac
    for p in "$d"/*.patch; do
        if git -C "$top/$proj" apply --reverse --check "$p" >/dev/null 2>&1; then
            echo "already applied: $proj $(basename "$p")"
        else
            git -C "$top/$proj" apply "$p"
            echo "applied: $proj $(basename "$p")"
        fi
    done
done < <(find "$dir" -name '*.patch' -printf '%h\n' | LC_ALL=C sort -u)
