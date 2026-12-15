#!/usr/bin/env bash
# Run from the maintainer checkout with sibling application repositories.
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
    --check|--apply) mode=$1; shift ;;
    *) echo "usage: $0 --check|--apply [capturador|grabador]" >&2; exit 2 ;;
esac
case "$*" in
    '') apps=(capturador grabador) ;;
    capturador|grabador) apps=("$1") ;;
    *) exit 2 ;;
esac
cargo fmt --all --check
cargo clippy --locked --workspace --all-targets -- -D warnings
cargo test --locked --workspace

changed=()
for app in "${apps[@]}"; do
    test -f "../$app/Cargo.lock" || { echo "Missing checkout: $app" >&2; exit 1; }
    if ! ./sync.sh "$app" --check >/dev/null; then
        echo "Update required: $app"
        changed+=("$app")
        changes=$(git -C "../$app" status --porcelain -- Cargo.lock vendor/desktop-capture vendor/desktop-region)
        if [[ -n $changes ]]; then
            echo "Review local changes first: $app" >&2
            exit 1
        fi
    fi
done
if [[ $mode == --check && ${#changed[@]} != 0 ]]; then exit 1; fi
for app in "${changed[@]}"; do
    ./sync.sh "$app"
done

failed=()
for app in "${apps[@]}"; do
    echo "Testing $app"
    if (
        cd "../$app" &&
        cargo build --locked &&
        cargo test --locked &&
        git diff --check -- Cargo.lock vendor/desktop-capture vendor/desktop-region
    ); then
        git -C "../$app" diff --stat -- Cargo.lock vendor/desktop-capture vendor/desktop-region
    else
        failed+=("$app")
    fi
done
if (( ${#failed[@]} )); then
    echo "Failed: ${failed[*]}. Review changes before committing." >&2
    exit 1
fi
echo "Selected consumers passed. Review any changes before committing."
