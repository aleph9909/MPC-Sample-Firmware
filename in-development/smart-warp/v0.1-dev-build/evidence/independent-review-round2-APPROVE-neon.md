## 1. Verdict
**APPROVE-FOR-HARDWARE-TEST** (private test on MPC Sample 1.4.0.7/1.4.0.8; fix minor doc defects below).

## 2. D1–D5

- **D1 (FW 1.3.0.12) — Resolved (no `sd-worker.sh` edit needed).** Omitting `autorun.check`/`autorun.json` closes stock 1.3.0.12 auto-start, and the new version comment in `autorun/autorun.sh` invalidates stale `autorun.check` files—meeting "supported FW 1.4 versions" on stock units.
  - *Keep upstream risk:* No runtime block if started on 1.3.0.12 via a third-party loader (SampleBoot).
  - *Narrowing risk:* Edits an untested root takeover/verification script, risking boot/recovery bugs and breaking upstream `3914525` parity.
- **D2 (Boot checks) — Resolved.** Guide now states only the 5 core files (app + start/update/recovery scripts) are checked at boot; auxiliary files are not, and `app`-missing fallback is unchanged upstream behavior.
- **D3 (Updates) — Resolved.** Unchanged `sd-update.sh` runs `openssl pkeyutl` first, refusing unsigned ZIPs in-app. Guide drops the false claim, marks signed official overwrite untested, and recommends uninstall + official ZIP.
- **D4 (Scripts/recovery) — Resolved.** `restore-stock.sh`, `sd-boot.sh`, `sd-update.sh`, `sd-worker.sh`, and top `autorun.sh` match upstream `3914525`; `autorun/autorun.sh` matches template; `restore-stock.sh` is non-destructive, RAM-staged, digest-checked, and run via `ExecStopPost`.
- **D5 (Scope/provenance) — Resolved.** Clean `d6f34ae47d0b` (`git_dirty=False`); diff only 9 files in `src/melodee/{pages,shell}/` (+206/-18) + tests/docs; zero diff in `update.h`, `base/install/`, `tools/make_release.py`; official PEM (`8c4fc532ccd3a96b`) intact/unique; strip matches (`6bed190a…`→`fd4f13eabb21eb12…`); 77 files = 21 + 56 licenses.

## 3. New Defects (Non-Blocking)

1. **Guide, Install §3:** *"the list `autorun/melodee/RELEASE.sha256` has the SHA-256 of every file if you want to check the whole copy on a computer."* Wrong: `RELEASE.sha256` omits itself and top `autorun.sh` (verify top `autorun.sh` via the ZIP SHA-256).
2. **Guide, What you need:** *"firmware 1.3.0.12 will not start it, because the 1.3 auto-start file is deliberately left out, and on any other firmware Melodee's own check refuses to start"* — obscures that upstream `sd-worker.sh` still allows 1.3.0.12 if invoked via SampleBoot; add a brief caveat.
3. **`DEVELOPMENT.txt` (INSTALL/RECOVERY):** *"copy the autorun/ folder and top-level autorun.sh to the card top"* omits moving prior `autorun/` aside; *"Power-cycle the unit; restore-stock.sh and the stock firmware return the stock app on exit."* conflates power-cycle with `ExecStopPost` exit recovery.

## 4. Hardware First-Check List
1. Verify ZIP SHA-256 (`ac53fed3…af38`), back up SD card, confirm stock FW 1.4.0.7/1.4.0.8 + Dev Mode on.
2. Move any prior `autorun`/`autorun.sh` aside, copy new ones; boot and press **No** first (stays in stock app).
3. Reboot, press **Yes**; confirm self-test passes, UI loads, and `/run/melodee-sd.log` shows clean boot/hash checks.
4. Power → **B3 (MPC APP)**; confirm stock app returns, USB/SD state works, and `Melodee/` projects persist.
5. Test Smart Warp: trim loop, `SHIFT+B3` (KIT STRETCH), `SHIFT+B2` (FIT LOOP), `SHIFT+K3`, `SHIFT+-/+`, tempo change.
6. Power-cycle from Melodee to verify stock reboot (**No** / no card), and confirm in-app updater rejects this ZIP.