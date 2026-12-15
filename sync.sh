#!/usr/bin/env bash
# Sync only the two source packages, never private docs, paths or git metadata.
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  capturador|grabador) app="../$1";;
  *) echo "usage: $0 capturador|grabador [--check]" >&2; exit 2;;
esac
test -d "$app/vendor"
case "${2:-}" in
  --check) ;;
  '') test -z "$(git -C "$app" status --porcelain -- vendor/desktop-capture vendor/desktop-region)" ||
      { echo "Consumer has uncommitted vendor changes" >&2; exit 1; };;
  *) exit 2;;
esac
for package in desktop-capture desktop-region; do
    dest="$app/vendor/$package"
    if [[ ${2:-} != --check ]]; then
        mkdir -p "$dest/src"
        cp "$package/Cargo.toml" "$dest/"
        cp "$package/src/lib.rs" "$dest/src/"
    fi
    diff -ru "$package" "$dest"
done