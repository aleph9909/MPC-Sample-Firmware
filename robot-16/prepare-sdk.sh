#!/usr/bin/env bash
# Reproduce the exact pinned public SDK checkout, with the original plugin source.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REV=0e1866d2bb7d7527b4a1bde532aa754516bd0544
if [[ $# -ne 1 || "$1" != /* || -e "$1" || -L "$1" ]]; then
  echo "Usage: $0 /absolute/path/to/nonexistent/robot16-sdk" >&2
  exit 2
fi
(cd "$ROOT" && sha256sum -c SHA256SUMS)
git clone https://github.com/inmusic-software/mpc-plugin-builder-sdk.git "$1"
git -C "$1" checkout --detach "$REV"
test "$(git -C "$1" rev-parse HEAD)" = "$REV"
test ! -e "$1/plugins/Robot-16"
cp -a "$ROOT/Robot-16" "$1/plugins/Robot-16"
printf 'Prepared SDK %s\nPlugin: %s/plugins/Robot-16\n' "$REV" "$1"
