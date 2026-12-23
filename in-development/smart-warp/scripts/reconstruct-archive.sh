#!/usr/bin/env bash
# Reassemble the exact original worker source archive from two Git blobs.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ $# -ne 1 || "$1" != /* ]]; then
  echo "Usage: $0 /absolute/path/to/melodee-smart-warp-v0.1-source.tar.gz" >&2; exit 2
fi
OUT="$1"
if [[ -e "$OUT" || -L "$OUT" ]]; then
  echo "Refusing to overwrite: $OUT" >&2; exit 2
fi
cd "$ROOT"
sha256sum -c SHA256SUMS
TMP="$(mktemp "${OUT}.tmp.XXXXXX")"
trap 'rm -f -- "$TMP"' EXIT
cat artifacts/melodee-smart-warp-v0.1-source.tar.gz.part-00 artifacts/melodee-smart-warp-v0.1-source.tar.gz.part-01 > "$TMP"
printf '%s  %s\n' 'daccfb49c8e654d39b40f806f58d23c5f65e2c9a875d9876cc31c7e25f51ed4a' "$TMP" | sha256sum -c -
# Atomically create output, failing if it appeared since the initial check.
ln -- "$TMP" "$OUT"
echo "Verified original source archive: $OUT"
