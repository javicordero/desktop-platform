#!/usr/bin/env bash
# Sync only the two source packages, never docs, paths or git metadata.
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  capturador|grabador) app="../$1";;
  *) echo "usage: $0 capturador|grabador [--check]" >&2; exit 2;;
esac
test -d "$app/vendor"
case "${2:-}" in
  --check) ;;
  '') test -z "$(git -C "$app" status --porcelain -- Cargo.lock vendor/desktop-capture vendor/desktop-region)" ||
      { echo "Consumer has uncommitted lockfile or vendor changes" >&2; exit 1; };;
  *) exit 2;;
esac
for package in desktop-capture desktop-region; do
    dest="$app/vendor/$package"
    version=$(sed -nE 's/^version = "([0-9]+\.[0-9]+\.[0-9]+)"$/\1/p' "$package/Cargo.toml")
    [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
    # Path dependencies have no checksum. Never re-resolve unrelated packages.
    entry="/^name = \"$package\"$/"
    if [[ -z ${2:-} ]]; then
        if ! diff -qr "$package" "$dest" >/dev/null 2>&1; then
            mkdir -p "$dest/src"
            cp "$package/Cargo.toml" "$package/LICENSE" "$dest/"
            cp "$package/src/lib.rs" "$dest/src/"
        fi
        sed -i "$entry{n;s/^version = .*/version = \"$version\"/;}" "$app/Cargo.lock"
    fi
    diff -ru "$package" "$dest"
    locked=$(sed -n "$entry{n;p;}" "$app/Cargo.lock")
    [[ $locked == "version = \"$version\"" ]] || { echo "$package: stale Cargo.lock" >&2; exit 1; }
done
