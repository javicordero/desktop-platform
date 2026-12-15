#!/usr/bin/env bash
# Maintainer check: compare working copies and committed Git trees before tagging.
set -euo pipefail
cd "$(dirname "$0")"
if [[ $# != 1 || ( $1 != capturador && $1 != grabador ) ]]; then
    echo "usage: $0 capturador|grabador" >&2
    exit 2
fi
app="../$1"
./sync.sh "$1" --check
git -C "$app" diff --quiet HEAD -- Cargo.lock || { echo "Uncommitted Cargo.lock" >&2; exit 1; }
for package in desktop-capture desktop-region; do
    for repo in . "$app"; do
        path="$package"
        if [[ $repo != . ]]; then path="vendor/$package"; fi
        changes=$(git -C "$repo" status --porcelain -- "$path")
        if [[ -n $changes ]]; then
            echo "Uncommitted changes: $repo/$path" >&2
            exit 1
        fi
    done
    source_tree=$(git rev-parse "HEAD:$package")
    copy_tree=$(git -C "$app" rev-parse "HEAD:vendor/$package")
    if [[ $source_tree != "$copy_tree" ]]; then
        echo "Committed copy differs: $1/vendor/$package" >&2
        exit 1
    fi
done
printf 'desktop-platform %s · %s %s\n' "$(git rev-parse HEAD)" "$1" "$(git -C "$app" rev-parse HEAD)"
