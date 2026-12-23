#!/bin/sh
# Neon's confirming probes (residual F1-F4), same test-phase environment, launcher swap with verified restore.
set -eu
export PATH="/opt/cross/xtest-xbin:/opt/cross/xbin:${PATH}"
export PKG_CONFIG_LIBDIR="/usr/lib/aarch64-linux-gnu/pkgconfig:/usr/share/pkgconfig"
export CXX=/opt/cross/xtest-cxx CC=/opt/cross/xtest-cc PYTHONPATH=/opt/melodee-shim MELODEE_SPOOF_MACHINE=aarch64 MELODEE_TIMEOUT_SCALE=6
L=build/probe-logs; mkdir -p $L
# F2 first, on the real ELF: direct exec without binfmt
f2=0; sh -c './build/melodee --help >/dev/null 2>&1' || f2=$?; echo "F2 direct exec of aarch64 ELF rc=$f2 (126 = ENOEXEC, as plugin_rack's system(self) sees)"
orig=$(sha256sum build/melodee | cut -d' ' -f1)
restore() { rc=$?; [ ! -f build/melodee.aarch64 ] || mv -f build/melodee.aarch64 build/melodee
  [ "$(sha256sum build/melodee | cut -d' ' -f1)" = "$orig" ] || { echo "sha mismatch" >&2; rc=1; }; echo "restored $orig"; exit $rc; }
trap restore EXIT
mv build/melodee build/melodee.aarch64
printf '%s\n' '#!/bin/sh' 'exec /usr/bin/qemu-aarch64-static -L / "$(readlink -f "$0").aarch64" "$@"' > build/melodee; chmod 0755 build/melodee
r() { n=$1; shift; if "$@" > "$L/$n.log" 2>&1; then echo "PASS $n"; else echo "FAIL $n"; grep -E 'AssertionError|CHECK|cpp:[0-9]+' "$L/$n.log" | head -3; fi; }
r F4-iphone-no-lsan env ASAN_OPTIONS=detect_leaks=0 python3 -m unittest discover -s tests -p test_iphone.py -v
r F1-melodee-solo-1 python3 -m unittest discover -s tests -p test_melodee.py -v
r F1-melodee-solo-2 python3 -m unittest discover -s tests -p test_melodee.py -v
env LD_DEBUG=libs python3 -m unittest discover -s tests -p test_schwung_manager.py -k test_an_older_libcurl -v > $L/F3-ld-debug.log 2>&1 || true
echo "F3 libcurl loads:"; grep -E 'libcurl' $L/F3-ld-debug.log | grep -E 'trying file|calling init|cannot open|wrong ELF|invalid ELF' | sort | uniq -c | sort -rn | head -8
