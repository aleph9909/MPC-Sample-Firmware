#!/usr/bin/env bash
# Run a step of the Neon-designed cross pipeline offline in the pinned cross image: build | test | shell CMD.
set -euo pipefail
umask 077
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
tree="$here/tree"
img=$(cat "$here/image-id.txt")
step=${1:?build|test|exec}; shift || true
logs="$here/logs"; mkdir -p "$logs"
stamp=$(date -u +%Y%m%dT%H%M%SZ)
case "$step" in
  build) cmd=(/opt/cross/cross-build.sh) ;;
  test)  cmd=(/opt/cross/cross-test.sh) ;;
  exec)  cmd=("$@") ;;
  *) echo "bad step" >&2; exit 2 ;;
esac
# Overlay the latest context scripts read-only so fixes don't require an image rebuild.
set -o pipefail
podman run --rm --network none --cap-drop ALL --security-opt no-new-privileges \
  --mount "type=bind,src=$tree,dst=/work" --workdir /work \
  --mount "type=bind,src=$here/ctx/xbin,dst=/opt/cross/xbin,readonly" \
  --mount "type=bind,src=$here/ctx/xtest-cxx,dst=/opt/cross/xtest-cxx,readonly" \
  --mount "type=bind,src=$here/ctx/xtest-cc,dst=/opt/cross/xtest-cc,readonly" \
  --mount "type=bind,src=$here/ctx/cross-build.sh,dst=/opt/cross/cross-build.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-test.sh,dst=/opt/cross/cross-test.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-post.sh,dst=/opt/cross/cross-post.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-package.sh,dst=/opt/cross/cross-package.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-probes.sh,dst=/opt/cross/cross-probes.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-fixgate.sh,dst=/opt/cross/cross-fixgate.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-mpcwarp-gate.sh,dst=/opt/cross/cross-mpcwarp-gate.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-package-public.sh,dst=/opt/cross/cross-package-public.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-mpcwarp-checks.sh,dst=/opt/cross/cross-mpcwarp-checks.sh,readonly" \
  --mount "type=bind,src=$here/ctx/cross-subset.sh,dst=/opt/cross/cross-subset.sh,readonly" \
  --mount "type=bind,src=$here/mpcwarp,dst=/opt/mpcwarp,readonly" \
  --mount "type=bind,src=$here/pkg,dst=/opt/pkg,readonly" \
  --mount "type=bind,src=$here/shim2,dst=/opt/melodee-shim,readonly" \
  --mount "type=bind,src=$here/env2/xtest-xbin,dst=/opt/cross/xtest-xbin,readonly" \
  --mount "type=bind,src=$here/r16host,dst=/opt/r16host,readonly" \
  --env HOME=/tmp --env MELODEE_VERSION=${MELODEE_VERSION:-v1.0.1-mpcwarp.0.1} --env PYTHONDONTWRITEBYTECODE=1 \
  "$img" "${cmd[@]}" 2>&1 | tee "$logs/$step-$stamp.log"
