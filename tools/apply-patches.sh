#!/usr/bin/env bash
# Usage: apply-patches.sh <source-tree> <patch-dir>. Skips patch dirs named in $SKIP. Safe to rerun.
# Files named by a project's patches are set to "pinned commit + all its patches", so a
# patch that changed since the last run replaces the old one. Local edits to those
# files are overwritten.
set -euo pipefail
top="$(realpath "$1")"; dir="$(realpath "$2")"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
while IFS= read -r d; do
    proj="${d#"$dir"/}"
    case " ${SKIP:-} " in *" ${proj%%/*} "*) continue;; esac
    # build the wanted result in a scratch index, leaving the project's own alone
    rm -f "$tmp/index"
    GIT_INDEX_FILE="$tmp/index" git -C "$top/$proj" read-tree HEAD
    for p in "$d"/*.patch; do
        GIT_INDEX_FILE="$tmp/index" git -C "$top/$proj" apply --cached "$p"
    done
    GIT_INDEX_FILE="$tmp/index" git -C "$top/$proj" diff --cached --name-only --no-renames HEAD > "$tmp/files"
    changed=0
    while IFS= read -r f; do
        want="$(GIT_INDEX_FILE="$tmp/index" git -C "$top/$proj" ls-files -s -- "$f" | awk '{print $2}')"
        if [ -z "$want" ]; then
            [ ! -e "$top/$proj/$f" ] || { rm -- "$top/$proj/$f"; changed=1; }
        elif [ ! -e "$top/$proj/$f" ] || [ "$(git -C "$top/$proj" hash-object --path="$f" -- "$f")" != "$want" ]; then
            GIT_INDEX_FILE="$tmp/index" git -C "$top/$proj" checkout-index -f -- "$f"
            changed=1
        fi
    done < "$tmp/files"
    if [ "$changed" = 1 ]; then echo "patched: $proj"; else echo "already patched: $proj"; fi
done < <(find "$dir" -name '*.patch' -printf '%h\n' | LC_ALL=C sort -u)
