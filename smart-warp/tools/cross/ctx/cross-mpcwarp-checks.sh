#!/bin/sh
# MPCwarp targeted checks in the cross image: screen reader (aarch64 under QEMU) and the boot art embedded in the
# source decodes to exactly the art inputs (PNG chunks) at 320x240.
set -eu
export PATH="/opt/cross/xtest-xbin:/opt/cross/xbin:${PATH}"
/opt/cross/xtest-cxx -std=c++17 -O1 -Wall -Wextra -Werror -Isrc -Icore/src -Ibase/src -Ibuild/deps/JUCE/modules /opt/mpcwarp/screen_reader_check.cpp src/melodee/shell/screen_reader.cpp -o /tmp/sr
/tmp/sr  # xtest-cxx leaves a launcher that runs the aarch64 binary under QEMU
python3 - <<'EOF'
import base64, re, struct, zlib
def chunks(png):
    at, out = 8, []
    while at < len(png):
        n, k = struct.unpack('>I4s', png[at:at+8]); out.append((k, png[at+8:at+8+n])); at += 12 + n
    return out
for cpp, src in (('src/melodee/ui/boot_logo.cpp', '/opt/mpcwarp/logo.png'), ('src/melodee/ui/boot_backdrop.cpp', '/opt/mpcwarp/backdrop.png')):
    body = open(cpp).read().split('[] =', 1)[1].split(';', 1)[0]
    b64 = ''.join(re.findall(r'"([A-Za-z0-9+/=]+)"', body))
    emb = base64.b64decode(b64)
    keep = {b'IHDR', b'PLTE', b'tRNS', b'IDAT', b'IEND'}
    want = [c for c in chunks(open(src, 'rb').read()) if c[0] in keep]
    got = chunks(emb)
    w, h = struct.unpack('>II', got[0][1][:8])
    raw = zlib.decompress(b''.join(d for k, d in got if k == b'IDAT'))
    assert [c[0] for c in got] == [c[0] for c in want] and got == want, cpp
    assert (w, h) == (320, 240) and len(raw) > 0, (w, h)
    print(f'PASS {cpp}: embedded PNG == art input, {w}x{h}, {len(raw)} bytes of pixels decompress')
EOF
