# Melodee Smart Warp v0.1 — development build (ready for a first hardware test)

> ⚠️ **For testers only, not regular users.** This is an **unsigned development build** of the third-party
> [Melodee](https://github.com/keremimo/melodee-sample) app for the Akai MPC Sample, with the Smart Warp feature added.
> It passed tests on a computer under ARM64 emulation and an independent package review, but it has
> **not yet been run on a physical MPC Sample**. Back up your SD card before trying it.

**What Smart Warp does:** press SHIFT + B2 (FIT LOOP) on a trimmed one-sample loop and Melodee fits it to the project
tempo without the "chipmunk" pitch change. It picks the half-, double- or normal-time reading closest to the loop's
natural speed and uses Melodee's existing pitch-preserving Stretch. Full instructions:
[INSTALL-Smart-Warp.md](INSTALL-Smart-Warp.md).

## Download

The package ZIP is **not stored in this repository**:

- At about 150 MB it is over GitHub's 100 MB file limit.
- Melodee's release binary embeds its boot logo and backdrop, which are all-rights-reserved and may not be offered as
  a public download. This repository is public.

The ZIP is attached to a **draft release** named *Smart Warp v0.1 dev build (private)* on this repository's
[Releases page](../../../../releases). Drafts are visible only to people with write access to the repository.

| | |
|---|---|
| File | `Melodee-MPC-Sample-v1.0.1-smartwarp.0.1-smartwarp-dev-unsigned.zip` (157,271,989 bytes, 77 files) |
| SHA-256 | `a38744477246a437ee176c5a005d233f445ffd62f8dff3aab40be1df7b0face3` |
| Firmware | MPC Sample stock 1.4.0.7 or 1.4.0.8, Developer Mode on |
| Melodee version | `v1.0.1-smartwarp.0.1`, source commit `d6f34ae47d0b` (upstream base `3914525`) |
| Signing | Unsigned. No keys generated; Melodee's public key unchanged; every check kept. |

The checksum and build receipt are in [`package/`](package/).

## What was verified (and what wasn't)

- **Build:** cross-compiled from x86-64 to ARM64 (Debian bookworm toolchains, the same ABI as official Melodee releases).
- **Upstream tests:** run under `qemu-aarch64` on the exact shipped binary.
  - 26 of 30 test modules pass, including `test_smart_warp`.
  - The 4 that fail produce byte-identical failures on the unmodified upstream base, caused by emulation:
    - an 83 µs wall-clock window;
    - no binfmt for a self-relaunch;
    - an x86 libcurl picked up by a test shim;
    - LeakSanitizer under ptrace.
  - Classification and confirming probes: [`evidence/`](evidence/).
- **Upstream post-checks:**
  - monkey, preview and move-preview pass;
  - move-jobs and record-notes fail identically on the base binary (3/3 repeats).
- **One real defect found and fixed:** Smart Warp's knob text overflowed its box (`11.2319%`). Upstream's own
  `--melodee-preview` check caught it. The fix is patch 0003, with a regression test that fails on the old code.
- **Package:**
  - The independent verifier passes 15/15.
  - Every install, update and recovery script is byte-identical to upstream.
  - Stripping the tested binary reproduces the shipped one exactly.
  - Code changes are limited to `src/melodee/{pages,shell}/` and tests.
  - Evidence: [`evidence/provenance-evidence.log`](evidence/provenance-evidence.log).
- **Independent review (Neon, separate session):**
  - Round 1 was REJECT over guide claims the code did not support.
  - Fixed; round 2 is **APPROVE-FOR-HARDWARE-TEST**.
- **Not verified:** anything on a real MPC Sample (audio, timing, UI, recovery). The hardware first-check list is at the
  end of the round-2 review.

## Contents

- `INSTALL-Smart-Warp.md`: install, use, uninstall and recovery guide.
- `package/`: ZIP checksum and build receipt.
- `source-patches/`: the three commits on top of upstream Melodee `3914525` (`git am`-ready). The first two were
  authored earlier by the original workers; 0003 is the text-fit fix.
- `evidence/`: final test log, failure classification, provenance evidence, both review rounds.
- `tools/`: the unsigned firmware-1.4 packager (reuses upstream `tools/make_release.py`), the independent ZIP verifier,
  and the rootless, offline cross-build/QEMU test kit used here (`tools/cross/`).

## Licensing and attribution

Melodee is © Kerem Kiliç (Ellic Studio), AGPL-3.0; this is a modified version, based on Melodee. Please don't
report problems with this build to the upstream Melodee issue tracker; it is not their release. The source patches
are under Melodee's AGPL-3.0. The boot art inside the binary is not licensed for redistribution.
