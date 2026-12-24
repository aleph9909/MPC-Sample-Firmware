"""Web bundle checks: new wordmark bytes present, old served logo gone, MPCwarp titles + AGPL s13 source link present."""
import sys
new, old, wm = (open(p, 'rb').read() for p in sys.argv[1:4])
ok = lambda c, m: print(('PASS ' if c else 'FAIL ') + m) or c
r = []
r.append(ok(wm in new, 'served /logo.png == docs/images/mpcwarp-wordmark.png (bytes found in bundle)'))
# The old bundle's logo: the PNG that followed the "/logo.png" key; find any PNG in old not present in new and not in docs.
def pngs(b):
    out, at = [], 0
    while True:
        i = b.find(b'\x89PNG\r\n\x1a\n', at)
        if i < 0: return out
        j = b.find(b'IEND', i); out.append(b[i:j + 8]); at = j + 8
old_only = [p for p in pngs(old) if p not in new]
print('PNGs only in the old bundle:', len(old_only), [len(p) for p in old_only])
r.append(ok(len(old_only) == 1, 'exactly one image (the old Melodee wordmark logo) removed from the bundle'))
for s in (b'Files \xc2\xb7 MPCwarp', b'<title>MPCwarp</title>', b'alt="MPCwarp"', b'https://github.com/aleph9909/MPC-Sample-Firmware', b'Source code',
          b'MPCwarp, based on Melodee by Kerem Kilic (Ellic Studio)'):
    r.append(ok(s in new, f'bundle has {s.decode()!r}'))
r.append(ok(b'\xc2\xb7 Melodee</title>' not in new and b'alt="Melodee"' not in new, 'no "· Melodee" titles or Melodee alt text left'))
print(f'{sum(r)}/{len(r)} bundle checks passed'); sys.exit(0 if all(r) else 1)
