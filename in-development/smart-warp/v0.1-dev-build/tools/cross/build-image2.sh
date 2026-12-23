#!/usr/bin/env bash
# Derived cross image (round 2): Neon's additions for ASan/UBSan runtimes and libcurl (runtime only, no -dev).
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
base=$(cat "$here/image-id.txt")
podman build --network=host -t localhost/vrtrx-melodee-cross:2 -f - "$here" <<EOF
FROM $base
RUN apt-get update && apt-get install -y --no-install-recommends file ca-certificates libasan8:arm64 libubsan1:arm64 libcurl4:arm64 \
 && rm -rf /var/lib/apt/lists/* && test -e /usr/lib/aarch64-linux-gnu/libasan.so.8 && test -e /usr/lib/aarch64-linux-gnu/libcurl.so.4 \
 && ! test -e /usr/lib/aarch64-linux-gnu/libcurl.so
EOF
podman image inspect --format '{{.Id}}' localhost/vrtrx-melodee-cross:2 > "$here/image-id.txt.new"
mv "$here/image-id.txt" "$here/image-id.v1.txt" && mv "$here/image-id.txt.new" "$here/image-id.txt"
cat "$here/image-id.txt"
