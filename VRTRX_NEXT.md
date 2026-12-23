# VRTRX execution brief — finish Smart Warp v0.1

## Mandate

We have finished and independently reviewed the minimal Smart Warp implementation for Melodee on MPC Sample. The remaining objective is a **reproducible, privately installable ARM64 SD-card test package**, not a new feature project. Use this repo as the durable handoff. Start with the existing code; do not reimplement it.

### Source anchors

| Component | Git revision |
|---|---|
| Melodee sample upstream | 3914525b5b3587eb549872248510c6f1ef267ec0 |
| Worker final commit | ee0b6a42bd4e1f76475d6e02c46df7586c9904cd |
| base | 4b117d4faa2f00ab28dc20e498a562c4750de1bd |
| core | 0e63cd31ca39153e7e67a4ac8c875e884a930aaf |
| sdk/sample-plugin-sdk | aba372e51204c6dc72d1cca164572175d971e9e9 |
| sdk/sample-plugin-sdk/third_party/clap | cd94482ba5941ae410809b6fbaed3bc851044270 |

### Step 1 — preflight (no destructive host changes)

Use the available Debian Mac mini host, or another already-authorized Linux build environment. Check architecture, disk/RAM, Docker daemon access and ARM64 container execution: `uname -m`, `df -h`, `free -h`, `docker version`, `docker info`. If x86-64, confirm an existing working ARM64 emulation setup before the full build. If native ARM64, use native execution. Do not run privileged setup, start paid machines, change system security rules or touch other workloads without permission. If missing dependencies or access, give John the exact blocker and simplest approved remedy.

### Step 2 — reconstruct exact source

From the handoff clone, `bash scripts/prepare-source.sh /absolute/path/to/new/melodee-worktree`. The target must not exist. Inspect the two committed diffs, upstream AGENTS.md and applicable submodule AGENTS.md. Verify the worker patch and pinned submodule commits. Never apply the archived starter patch a second time. Reconstruct the original archive using scripts/reconstruct-archive.sh, then compare its tracked source contents to the reconstructed tree; ignore Git metadata. Git commit IDs may differ because of new committer timestamps. Report any substantive differences and stop on mismatches. Use your genuine local Git identity if required.

### Step 3 — reproduce focused checks and full build

Run in the reconstructed clone:
```bash
python3 -m unittest discover -s tests -p test_smart_warp.py -v
python3 -m unittest discover -s tests -p test_layout.py -v
python3 -m unittest discover -s tests -p test_notices.py -v
git diff --check 3914525b5b3587eb549872248510c6f1ef267ec0 HEAD
./build.sh
```

Upstream build prepares its dependencies, builds Linux ARM64 app/stems/notes/iPhone components, runs host and ARM tests, sound self-test, monkey test, Move jobs, note recording, screen previews. If the dependency script cannot fetch the note models, use the upstream v1.0.3 release's `autorun/melodee/notes/guitar.onnx` and `piano.onnx` in `build/deps/notes-model/`; verify the expected hashes in the pinned dependency script. Don't relax integrity checks. Keep logs outside the source tree or in ignored build paths. Inspect the ARM64 artifact with `file` and `readelf -h`. Review previews for both Tune page layouts. Fix only verified defects needed for the objective, add regression coverage; no unrelated code changes. Keep upstream notices.

The original worker's Docker failure was `socket: operation not permitted`, not an observed ARM64 code compilation error. The independent host review reproduced the key pitch-preservation test; see docs/independent-review.md. Host test adaptations and remaining skips are disclosed in the unmodified worker report. Don't mistake host results for full ARM64 success.

### Step 4 — make a private test package

Inspect upstream release.sh, tools/make_release.py and src/melodee/shell/update.h. Use a dedicated local Ed25519 test key; set its matching public key in the app on a private packaging branch. Keep its private key outside the repository with restrictive permissions. Follow the pinned release tool's key input convention; do not substitute upstream production credentials or bypass signature verification. Commit the packaging public-key change and repeat full tests on that tree. Only after they pass, run `./release.sh v1.0.1-smartwarp.1`. Verify the ZIP content/layout, .sha256, signature, ARM64 binary and stripped sound self-test. Keep install package/sidecar and full source changes in this private repo or private prerelease with user approval; no public distribution. Record artifact names, byte size, digest and build commit, and exact commands.

### Step 5 — hardware validation (user/friend, not autonomous installation)

Follow docs/melodee-smart-warp-v0.1-hardware-guide.md. Use a spare microSD and copied projects, supported stock versions 1.3.0.12, 1.4.0.7 or 1.4.0.8, Developer Mode on 1.4 where needed, stock rollback readily available. The ZIP is an SD boot application, not a stock firmware flash. Ask John/friend to test; record stock firmware, test build, outcomes and short recordings as available. Do not claim on-device PASS until observed.

## Acceptance gates

- Source reconstruction and submodule hashes verified; final patch applied cleanly.
- All focused tests and full upstream ARM64 build/checks pass; document any upstream failure or skip and do not silently waive it.
- Package is correctly signed with private test trust root, SHA-256 supplied, and has expected autorun layout; no secret keys included.
- At 140 BPM, 75 BPM 4-beat/3.2 s loop becomes 8 beats at ~93% with pitch preserved, not chipmunked.
- At 85 BPM, 160 BPM 8-beat loop becomes 4 beats at ~106%; estimated fallback and manual beat count work; unsafe pads reject; original trim/audio untouched.
- Current tempo including external MIDI clock respected; beat count remains fixed through later tempo change, correct kit-wide mode behavior, undo/redo/save/reopen verified.
- Physical test checklist completed with concrete evidence before declaring hardware validation.
- Report blockers and retain all artifacts. Do not expand scope to effects or live Looper internals.
