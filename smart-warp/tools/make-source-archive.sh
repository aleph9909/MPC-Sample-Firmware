#!/usr/bin/env bash
# Complete Corresponding Source archive for an MPCwarp release (AGPL-3.0 s6): the exact tree commit with its
# submodules, the copyleft dependency sources compiled into the package (JUCE, SpleeterRT, libimobiledevice & co.,
# libusb, usbmuxd), the other pinned sources that are compiled in (CLAP, QuickJS, Schwung, OpenBLAS), and the boot-art
# inputs (PNGs + generators). Usage: make-source-archive.sh <commit> <out.tar.gz>
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
commit=$1 out=$2
tree="$here/tree"
[ "$(git -C "$tree" rev-parse HEAD)" = "$(git -C "$tree" rev-parse "$commit")" ] || { echo "tree HEAD is not $commit" >&2; exit 1; }
[ -z "$(git -C "$tree" status --porcelain --untracked-files=no)" ] || { echo "tree has uncommitted changes" >&2; exit 1; }
stage=$(mktemp -d "$here/archive-logs/src-stage.XXXXXX")
top="MPCwarp-source-$(git -C "$tree" rev-parse --short=12 HEAD)"
mkdir -p "$stage/$top"
git -C "$tree" archive --format=tar HEAD | tar -x -C "$stage/$top"
git -C "$tree" submodule foreach --quiet 'echo "$sm_path $(git rev-parse HEAD)"' | while read -r path sha; do
  mkdir -p "$stage/$top/$path"; git -C "$tree/$path" archive --format=tar "$sha" | tar -x -C "$stage/$top/$path"
  echo "$path $sha" >> "$stage/$top/SUBMODULE-REVISIONS.txt"
done
mkdir -p "$stage/$top/third-party-sources"
for d in JUCE spleeterrt iphone clap quickjs schwung openblas; do
  [ -d "$tree/build/deps/$d" ] || { echo "missing deps/$d" >&2; exit 1; }
  tar -C "$tree/build/deps" --exclude=.git --exclude='*.o' --exclude='*.a' -cf - "$d" | tar -x -C "$stage/$top/third-party-sources"
done
mkdir -p "$stage/$top/boot-art-inputs"
cp "$here/mpcwarp/logo.png" "$here/mpcwarp/backdrop.png" "$here/mpcwarp/mpcwarp-wordmark.png" \
   "$here/mpcwarp/gen-boot-art.py" "$here/mpcwarp/gen-wordmark.py" "$stage/$top/boot-art-inputs/"
cat > "$stage/$top/SOURCE-README.txt" <<EOF
MPCwarp complete source, tree commit $(git -C "$tree" rev-parse HEAD)
Based on Melodee by Kerem Kilic (Ellic Studio); see MPCWARP-CHANGES.md, NOTICE, LICENSE, THIRD_PARTY.md.

- ./ : the program's source at that commit, with its submodules (SUBMODULE-REVISIONS.txt).
- third-party-sources/ : the pinned dependency sources compiled into the release, as tools/dependencies.py
  fetched them (JUCE, SpleeterRT, the iPhone libraries, CLAP, QuickJS, Schwung, OpenBLAS). The note and stem
  model files and the ONNX Runtime prebuilt library are data / MIT binaries fetched by the same script.
- boot-art-inputs/ : the boot logo, backdrop and web wordmark PNGs and the scripts that drew them
  (Space Grotesk, SIL OFL 1.1, from build/deps/fonts/spacegrotesk).
- The armhf runtime inside the package is Debian bookworm's packages; see
  autorun/melodee/licenses/armhf-runtime/README.txt in the release for the exact versions (sources:
  https://snapshot.debian.org).
Build: see smart-warp/tools/cross/ in https://github.com/aleph9909/MPC-Sample-Firmware (rootless, offline
cross-compile to aarch64 with Debian bookworm toolchains), or upstream build.sh on an arm64 host.
EOF
tar -C "$stage" --sort=name --owner=0 --group=0 --numeric-owner --mtime="@$(git -C "$tree" log -1 --format=%ct)" -czf "$out" "$top"
mv "$stage" "$here/archive-logs/src-stage-done-$(date +%s)"
ls -l "$out"; sha256sum "$out"
