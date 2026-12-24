#!/bin/sh
# MPCwarp public packaging (offline, cross image): strip as upstream release.sh, self-test the stripped binary,
# then the public packager (refuses if Melodee's boot art is present). Refuses unless build/melodee is the tested binary.
set -eu
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=safe.directory GIT_CONFIG_VALUE_0="*"
TESTED=a0e2d4193ddc2f83908e50ee646f0156a0868929761df41b91df863267f618a7
[ ! -e build/melodee.aarch64 ] || { echo "launcher swap in progress" >&2; exit 1; }
[ "$(sha256sum build/melodee | cut -d' ' -f1)" = "$TESTED" ] || { echo "build/melodee is not the tested binary" >&2; exit 1; }
aarch64-linux-gnu-strip -o build/melodee.release build/melodee
file build/melodee.release || true
qemu-aarch64-static -L / build/melodee.release --self-test build/release-test.wav
echo "release self-test passed"
python3 /opt/pkg/make_public_package.py --root /work --version v1.0.1-mpcwarp.0.1 --out /work/dist-public
ls -l /work/dist-public
