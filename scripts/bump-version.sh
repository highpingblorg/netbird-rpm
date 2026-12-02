#!/usr/bin/env bash
# Bump all netbird spec files to a new upstream version and add a changelog entry.
# Usage: scripts/bump-version.sh <X.Y.Z>
set -euo pipefail

VER="${1:-}"
VER="${VER#v}"
if [[ ! "$VER" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "usage: $0 <X.Y.Z>" >&2
    exit 1
fi

cd "$(dirname "$0")/.."

PACKAGER="${PACKAGER:-highpingblorg@pm.me}"
DATE="$(LC_ALL=C date +'%a %b %d %Y')"

shopt -s nullglob
specs=(*.spec)
if [ ${#specs[@]} -eq 0 ]; then
    echo "no spec files found" >&2
    exit 1
fi

changed=0
for spec in "${specs[@]}"; do
    current="$(awk '/^Version:/{print $2; exit}' "$spec")"
    if [ "$current" = "$VER" ]; then
        echo "$spec: already at $VER"
        continue
    fi
    sed -i \
        -e "s/^Version:\([[:space:]]*\).*/Version:\1$VER/" \
        -e "s/^Release:\([[:space:]]*\).*/Release:\10%{?dist}/" \
        "$spec"
    sed -i "/^%changelog\$/a\\
* $DATE $PACKAGER - $VER-0\\
- Bump netbird version to $VER" "$spec"
    echo "$spec: $current -> $VER"
    changed=1
done

[ "$changed" -eq 1 ] || echo "nothing to do"
