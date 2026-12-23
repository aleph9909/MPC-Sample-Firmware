#!/usr/bin/env bash
# Repeat --melodee-move-jobs N times on each binary (Smart Warp tree, base tree), serially, no other load.
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
n=${1:-4}
for tree in tree tree-base; do
  for i in $(seq 1 "$n"); do
    out=$(podman run --rm --network none --cap-drop ALL --security-opt no-new-privileges \
      --mount "type=bind,src=$here/$tree,dst=/work" --mount "type=bind,src=$here/ctx/base-check.sh,dst=/opt/base-check.sh,readonly" \
      --env HOME=/tmp "$(cat "$here/image-id.txt")" sh /opt/base-check.sh --melodee-move-jobs 2>&1 || true)
    printf '%s run %s: %s | %s\n' "$tree" "$i" "$(printf '%s\n' "$out" | grep -E '^MOVE_JOBS failed=' | tail -1)" \
      "$(printf '%s\n' "$out" | grep -E '^MOVE_JOBS failed: ' | tr '\n' ';')"
  done
done | tee "$here/logs/movejobs-repeat.log"
