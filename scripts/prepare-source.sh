#!/usr/bin/env bash
# Reconstruct the worker's Git tree; no host configuration changes.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ $# -ne 1 || "$1" != /* ]]; then
  echo "Usage: $0 /absolute/path/to/new/melodee-worktree" >&2; exit 2
fi
DEST="$1"
if [[ -e "$DEST" || -L "$DEST" ]]; then
  echo "Refusing to overwrite existing destination: $DEST" >&2; exit 2
fi
PATCH="$ROOT/patches/melodee-smart-warp-v0.1.patch"
printf '%s  %s\n' '814748c28e8fd440034fe825802614fab4144a67ccdf45fd6902faf8c6e2989d' "$PATCH" | sha256sum -c -
git clone https://github.com/keremimo/melodee-sample.git "$DEST"
cd "$DEST"
git checkout --detach 3914525b5b3587eb549872248510c6f1ef267ec0
git submodule update --init --recursive
check_rev() {
  local dir="$1" expected="$2" actual
  actual="$(git -C "$dir" rev-parse HEAD)"
  [[ "$actual" == "$expected" ]] || { printf 'Pinned revision mismatch: %s (%s != %s)\n' "$dir" "$actual" "$expected" >&2; exit 1; }
}
check_rev . 3914525b5b3587eb549872248510c6f1ef267ec0
check_rev base 4b117d4faa2f00ab28dc20e498a562c4750de1bd
check_rev core 0e63cd31ca39153e7e67a4ac8c875e884a930aaf
check_rev sdk/sample-plugin-sdk aba372e51204c6dc72d1cca164572175d971e9e9
check_rev sdk/sample-plugin-sdk/third_party/clap cd94482ba5941ae410809b6fbaed3bc851044270
git switch -c feat/smart-warp-v0.1
git am "$PATCH"
git diff --check 3914525b5b3587eb549872248510c6f1ef267ec0 HEAD
git submodule status --recursive
git log -3 --oneline
printf '\nReady for review and build: %s\n' "$DEST"
