#!/usr/bin/env bash
# Run base-revision melodee check modes under QEMU; logs to logs/base-<mode>.log
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
for mode in "$@"; do
  podman run --rm --network none --cap-drop ALL --security-opt no-new-privileges \
    --mount "type=bind,src=$here/tree-base,dst=/work" --mount "type=bind,src=$here/ctx/base-check.sh,dst=/opt/base-check.sh,readonly" \
    --env HOME=/tmp "$(cat "$here/image-id.txt")" sh /opt/base-check.sh "$mode" > "$here/logs/base${mode}.log" 2>&1 && echo "PASS base $mode" || echo "FAIL base $mode rc=$?"
done
