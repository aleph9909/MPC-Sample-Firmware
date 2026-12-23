#!/usr/bin/env python3
"""Independent host-side verification of the Smart Warp dev ZIP (does not reuse the packager's code)."""
import hashlib, json, re, stat, sys, zipfile
from pathlib import Path
d = Path(sys.argv[1]); tree = Path(sys.argv[2])
z = next(d.glob('*-smartwarp-dev-unsigned.zip'))
h = lambda b: hashlib.sha256(b).hexdigest()
ok = lambda c, m: print(('PASS ' if c else 'FAIL ') + m) or c
res = []
zb = z.read_bytes()
side = (z.with_name(z.name + '.sha256')).read_text().split()
res.append(ok(side == [h(zb), z.name], f'.sha256 sidecar matches {h(zb)}'))
rc = json.loads(next(d.glob('*.receipt.json')).read_text())
res.append(ok(rc['zip_sha256'] == h(zb) and rc['git_dirty'] is False and rc['unsigned'] is True, f"receipt: commit {rc['commit']} clean unsigned fw {rc['target_firmware']}"))
with zipfile.ZipFile(z) as f:
    res.append(ok(f.testzip() is None, 'all CRCs good'))
    names = f.namelist(); files = {n: f.read(n) for n in names}
    modes = {i.filename: i.external_attr >> 16 for i in f.infolist()}
res.append(ok(all(n == 'autorun.sh' or n.startswith('autorun/') for n in names), 'only autorun.sh + autorun/ at card root'))
res.append(ok(not any('..' in n.split('/') or n.startswith('/') for n in names), 'no traversal/absolute paths'))
res.append(ok(all(stat.S_ISREG(m) for m in modes.values()), 'regular files only (no symlinks)'))
res.append(ok(not any(n.endswith('.sig') for n in names) and 'autorun/autorun.check' not in names and 'autorun/autorun.json' not in names, 'no .sig, no 1.3 autorun.check/autorun.json'))
P = 'autorun/melodee/'
sums = [l for l in files[P + 'SHA256SUMS'].decode().splitlines() if l]
bad = [l for l in sums if h(files[P + l[66:]]) != l[:64]]
res.append(ok(not bad, f'SHA256SUMS: {len(sums)} entries all verify'))
rel = [l for l in files[P + 'RELEASE.sha256'].decode().splitlines() if l]
badr = [l for l in rel if l[66:] not in files or h(files[l[66:]]) != l[:64]]
# upstream release_list() excludes the list itself, its .sig and the top autorun.sh (checked byte-exact below)
want = set(names) - {P + 'RELEASE.sha256', 'autorun.sh'}
res.append(ok(not badr and {l[66:] for l in rel} == want, f'RELEASE.sha256: {len(rel)} entries verify, covers every file except list + top autorun.sh (upstream rule)'))
binp = files[P + 'sample-base']
res.append(ok(h(binp) == h((tree / 'build/melodee.release').read_bytes()), 'packaged sample-base == stripped release binary'))
res.append(ok(b'v1.0.1-smartwarp.0.1' in binp and binp[:4] == b'\x7fELF' and binp[18] == 0xB7, 'aarch64 ELF, version string v1.0.1-smartwarp.0.1'))
res.append(ok(files['autorun.sh'] == (tree / 'base/install/top-autorun.sh').read_bytes(), 'top autorun.sh == upstream top-autorun.sh'))
for k in ('restore-stock.sh', 'sd-worker.sh'):
    m = [n for n in names if n.endswith(k)]
    res.append(ok(bool(m), f'{k} present: {m}'))
sec = [n for n, b in files.items() if re.search(rb'-----BEGIN [A-Z ]*PRIVATE KEY|github_pat_|ghs_[A-Za-z0-9]{20}', b)]
res.append(ok(not sec, 'no private keys / tokens in any file'))
print(f"{len(names)} files, {len(zb)} bytes; {sum(res)}/{len(res)} checks passed")
sys.exit(0 if all(res) else 1)
