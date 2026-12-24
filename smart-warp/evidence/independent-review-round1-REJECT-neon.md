**1. Verdict:** `REJECT`

---

**2. Blocking Defects & Minimal Fixes**

1. **Firmware 1.3.0.12 is still accepted (`autorun/melodee/sd-worker.sh` L10–14; Guide: *"MPC Sample on stock firmware 1.4.0.7 or 1.4.0.8. On any other firmware Melodee refuses to start and the stock app keeps running."*):**
   `sd-worker.sh` still whitelists three stock hashes—explicitly including `1.3.0.12` (`b6584cba...`, per comment order)—violating the 1.4.0.7/1.4.0.8-only constraint and contradicting the guide. Removing `autorun.check`/`autorun.json` stops stock 1.3 auto-launch, but SampleBoot (referenced at L39) or leftover 1.3 autorun files on a non-clean card will still execute `sd-worker.sh` on 1.3.0.12.
   *Minimal fix:* Remove the 1.3.0.12 hash from `sd-worker.sh` (confirming hash mapping against `device.py STOCK_FIRMWARES`), regenerate `SHA256SUMS`/`RELEASE.sha256`/ZIP/receipt, and assert only the two 1.4.x hashes in the host verifier.

2. **Guide falsely claims every file's SHA-256 is verified before startup (Guide Install #3: *"Melodee checks every file's SHA-256 before it starts and refuses a changed or incomplete copy"*; *"What this build is and isn't"*: *"SHA-256 checks of every file"*; `sd-worker.sh` L17–18):**
   `sd-worker.sh` only checks `SHA256SUMS` (5 of 77 files). The other 72 files—including `autorun.sh`, `autorun/autorun.sh`, `notes/*`, `stems/*`, `iphone/*`, and `app`—are unverified at boot. Worse, L18 (`APP=$(cat "$DIR/app" 2>/dev/null || echo demos)`) silently launches `demos` if `app` is missing instead of refusing an incomplete copy.
   *Minimal fix:* Correct both guide sentences to state that boot verifies the 5 core files in `SHA256SUMS` (with `RELEASE.sha256` covering 75/77 files for host verification), and either add `app` to `SHA256SUMS` or remove the silent `demos` fallback.

3. **Unverified/potentially false official-update claim (Guide *"What this build is and isn't"*: *"and official updates can't replace it in-app. That refusal is deliberate and stays in place."*):**
   `sd-update.sh` is shipped and copied to RAM (`sd-worker.sh` L35–36), and the embedded public key is claimed unchanged. No `sd-update.sh` or updater code/test is shown proving an official signed update would be refused.
   *Minimal fix:* Inspect/test `sd-update.sh` and the binary's updater; either attach proof of refusal or correct the guide.

4. **Critical boot/recovery scripts unverified & 11 files missing from inventory (`FILES` vs `RECEIPT`/`HOST VERIFIER`):**
   `restore-stock.sh`, `autorun/autorun.sh`, `sd-boot.sh`, and `sd-update.sh` are neither shown nor verified against upstream (verifier only checks `restore-stock.sh` is *present* and `top autorun.sh == upstream`). Separately, `FILES` lists 21 paths + 45 omitted `licenses/` = 66, leaving **11 regular files** of the 77-file ZIP undisclosed.
   *Minimal fix:* Verify those four scripts byte-for-byte against upstream (or supply diffs) and account for all 77 files.

5. **Missing change-scope & binary-provenance proofs (`TEST EVIDENCE` vs `RECEIPT`):**
   No git diff for `d6f34ae47d0b` vs upstream (cannot verify Smart Warp-only, unchanged embedded pubkey, or intact signature verification), and no strip provenance tying tested unstripped `6bed190a` (26/30 suite + post-checks) to shipped stripped `fd4f13ea...` (only `--self-test` confirmed).
   *Minimal fix:* Provide `git diff --stat`/diff, an embedded-pubkey comparison against upstream, a negative unsigned-update check, and reproducible strip linkage from `6bed190a` to `fd4f13ea`.

---

**3. Rollback & Recovery (per code shown)**

- **Wrong firmware:** Safe for unknown firmware (`sd-worker.sh` L11–16 exits before stopping `ac50.service`), **fails for 1.3.0.12** (accepted).
- **Digest mismatch:** Safe for the 5 `SHA256SUMS` files (L17, L37 exit before takeover); **not checked** for the other 72 files (including `app`, `autorun/autorun.sh`, models/helpers).
- **Self-test fail:** Safe (L42 exits before `ac50.service` stops). Minor: leaves `$RELEASE` in `/run` until next run/reboot, and L60 `ln -s` without `-f` fails if a stale `/run/sample-base.next` exists (fails safe, stock stays).
- **Crash / exit:** Unit sets `ExecStopPost=/bin/sh $RELEASE/restore-stock.sh` and `Restart=no` (L53–54), so systemd invokes the RAM copy on exit/crash—**but `restore-stock.sh` is unshown**, so recovery is unverified. Hangs (`RuntimeMaxSec=infinity`, L57) require power-cycle.
- **User presses No:** Enforced by stock 1.4 firmware (never runs `autorun.sh`), not `sd-worker.sh`.
- **Card removed:** Before boot → stock boots. During `sd-worker.sh` copy → `set -e` aborts before takeover. While running → binary and `restore-stock.sh` are in RAM, so exit/crash can run `$RELEASE/restore-stock.sh` *only if* it does not read the card (unverifiable); hot-unplugging the card will **not** itself exit Melodee to stock.
- **Unsupported guide promises:** 1.4.0.7/1.4.0.8-only refusal; every file's SHA-256 checked at boot; official in-app updates refused; verified `restore-stock.sh` return; ambiguous *"Removing the card also gives you the stock app"* (reboot only, not hot-unplug); Install #1 warns to back up existing `autorun/` but not an existing top-level `autorun.sh`.

---

**4. Owner Constraint Compliance**

| Constraint | Status | Basis |
|---|---|---|
| Unsigned | **Met** | No `.sig`, no private keys/tokens in ZIP (verifier). |
| FW 1.4.0.7/1.4.0.8 + Dev Mode only | **Not met** | `sd-worker.sh` L10–14 still permits 1.3.0.12; `autorun/autorun.sh`/`sd-boot.sh` unshown. |
| No keys generated | **Cannot tell** | None in ZIP, but build-host logs/packager not shown. |
| Embedded public key unchanged | **Cannot tell** | No binary pubkey check or diff provided. |
| No stock protection bypassed | **Cannot tell** | `sd-worker.sh` + omitted 1.3 files look clean, but other scripts, 11 files, and diff uninspected. |
| No verification disabled | **Cannot tell** | Boot checks retained in `sd-worker.sh`, but in-app signature/update verification unshown/untested. |
| SHA-256 checks & recovery retained | **Cannot tell** | `sd-worker.sh`/`SHA256SUMS`/`RELEASE.sha256` verified, but `restore-stock.sh` contents unverified. |
| Smart Warp only (no Looper/FX) | **Cannot tell** | No commit diff for `d6f34ae47d0b`. |
| Do not claim hardware validation | **Met** | Disclosed twice in guide (`DEVELOPMENT.txt`/`README.txt` unshown; spot-check before shipping). |

---

**5. First Checks on Real Hardware (after blockers are fixed)**

1. Confirm firmware is 1.4.0.7 or 1.4.0.8 with Developer Mode on, back up the SD card, and verify the rebuilt ZIP SHA-256.
2. Validate recovery before testing features: press **No** at prompt (stock stays); tamper one `SHA256SUMS` file on a scratch copy (confirm refusal); boot cleanly, then exit/force-exit Melodee (and test with card removed) to prove `restore-stock.sh` restores `ac50.service`, plus verify power-cycle recovery.
3. Confirm `--self-test` passes while stock `ac50.service` still holds hardware devices (no ALSA/DRM lockup) and check real-time audio/UI latency.
4. Exercise Smart Warp end-to-end: `SHIFT+B3` (`KIT STRETCH`), `SHIFT+B2` (`FIT LOOP`) across sequence/song/external MIDI clock tempo changes, `Est.` fallback, `SHIFT+K3` (`# BEATS`), `SHIFT+-/+` undo/redo, K3 text fit (`16 bt`/`120%`), plus smoke-test Looper/FX and the two emulation-failing flows (`move-jobs`, `record-notes`).