#!/usr/bin/env bash
# Real processes, disposable key, fake HOME, no network or desktop.
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
openssl genpkey -algorithm ED25519 -out "$work/key"
export RUNE_UPDATE_KEY=$(openssl pkey -in "$work/key" -pubout -outform DER | tail -c32 | od -An -v -tx1 | tr -d ' \n')
export RUNE_UPDATE_FEED=https://example.invalid
bin="$work/.local/bin"
cache="$bin/.fixture-updates"
mkdir -p "$cache"
build() {
    FIXTURE_VERSION="$1" cargo build --locked --example fixture
    cp target/debug/examples/fixture "$work/$2"
}
build 1.0.0 old
build 2.0.0 good
CRASH=1 build 2.0.0 bad
SKIP_FRAME=1 build 2.0.0 skipped
target="fixture-linux-$(uname -m)"
stage() {
    python3 sign.py "$target" 2.0.0 "$work/$1" "$work" --key "$work/key"
    cp "$work/$target.update" "$cache/manifest"
    cp "$work/$target.bin" "$cache/payload"
    chmod +x "$cache/payload"
}
try_update() {
    cp "$work/old" "$bin/fresh"
    mv "$bin/fresh" "$bin/fixture"
    rm -f "$work/started"
    stage "$1"
    HOME="$work" "$bin/fixture" restart
    for _ in {1..100}; do
        if [[ -f $work/started && ! -e $cache/manifest ]]; then break; fi
        sleep 0.1
    done
    test "$(cat "$work/started")" = "$2"
    cmp "$work/$3" "$bin/fixture"
}
try_update bad 1.0.0 old
try_update skipped 1.0.0 old
try_update good 2.0.0 good
cp "$work/old" "$bin/fresh"
mv "$bin/fresh" "$bin/fixture"
rm -f "$work/started"
stage good
HOME="$work" "$bin/fixture" --rune-update manual
HOME="$work" "$bin/fixture" --rune-update on-quit
test -e "$cache/manual"
HOME="$work" "$bin/fixture" close
for _ in {1..100}; do
    if [[ ! -e $cache/manifest ]]; then break; fi
    sleep 0.1
done
cmp "$work/good" "$bin/fixture"
test ! -e "$work/started"
echo "First-frame update, rollback and install on quit passed"
