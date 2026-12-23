#!/usr/bin/env bash
# Stage an isolated copy of the exact verified Smart Warp tree and fetch pinned upstream dependencies.
# Network is used only here (upstream tools/dependencies.py, which pins revisions/digests itself).
set -euo pipefail
umask 077
op=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
ref="$op/upstream-reference"
dst="$op/cross/tree"
[[ "$(git -C "$ref" rev-parse HEAD)" == c84e5cdd23f0559b7a3e1d6a3db233e08a05d0c7 ]]
[[ -z "$(git -C "$ref" status --porcelain --ignore-submodules=none)" ]]
if [[ ! -d "$dst" ]]; then
  tmp=$(mktemp -d "$op/cross/.stage.XXXXXX")
  cp -a "$ref/." "$tmp/"
  rm -rf "$tmp/build"
  mv "$tmp" "$dst"
fi
[[ "$(git -C "$dst" rev-parse HEAD)" == c84e5cdd23f0559b7a3e1d6a3db233e08a05d0c7 ]]
git -C "$dst" config --local remote.origin.pushurl file:///dev/null/push-disabled || true
img=docker.io/library/debian@sha256:89752e4ca018819124905ecbc6990f385c0e2aab3b7cf7ccb104d7ad3fc5ab5b
podman build --network=host -t localhost/vrtrx-melodee-fetch:1 -f - "$op/cross" <<'EOF'
FROM docker.io/library/debian@sha256:110eb7328fd5fe79e6ffe98b9049db1d444f645f6978f5b3575aefdf998d4dea
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates python3 patch xz-utils curl && rm -rf /var/lib/apt/lists/*
EOF
podman run --rm --userns=keep-id --cap-drop ALL --security-opt no-new-privileges \
  --mount "type=bind,src=$dst,dst=/work" --workdir /work --env HOME=/tmp \
  localhost/vrtrx-melodee-fetch:1 sh -euc '
    # Upstream ships its hand-made note networks as the public "note-models-1" release; verify the pins in dependencies.py.
    mkdir -p build/deps/notes-model; cd build/deps/notes-model
    base=https://github.com/keremimo/melodee-sample/releases/download/note-models-1
    for f in guitar.onnx piano.onnx Models-MIT.txt; do [ -s "$f" ] || curl -fsSL --proto =https --retry 3 -o "$f.part" "$base/$f" && { [ ! -e "$f.part" ] || mv "$f.part" "$f"; }; done
    printf "%s\n" "47cb1aea53b9b56b876b4436c4fa16a32b41f48cd791f5bfc220dccf8494a5ea  guitar.onnx" \
      "58cacd2b291cd98a915225cdce8d969ca7813f53b59ddcec5137ddeccf7404f2  piano.onnx" \
      "82181e5480ac210fa4e8df10cdf18611e097a3c8b5436ea26316d8e620aeeb1b  Models-MIT.txt" | sha256sum -c -'
podman run --rm --userns=keep-id --cap-drop ALL --security-opt no-new-privileges \
  --mount "type=bind,src=$dst,dst=/work" --workdir /work --env HOME=/tmp --env GIT_CONFIG_NOSYSTEM=1 \
  localhost/vrtrx-melodee-fetch:1 sh -c 'git config --global --add safe.directory "*" && python3 tools/dependencies.py'
du -sh "$dst/build/deps"
ls "$dst/build/deps"
printf 'deps_fetched=%s\n' "$(date -u +%FT%TZ)" > "$op/cross/deps-pass.txt"
