# MPC Sample Firmware — Melodee Smart Warp

> ⚠️ **HISTORICAL HAND-OFF MATERIAL — DO NOT INSTALL ANYTHING FROM THIS FOLDER.** The tested Smart Warp v0.1 development build (for testers, hardware test pending) is in [`v0.1-dev-build/`](v0.1-dev-build/README.md). The rest of this folder is the earlier hand-off it was built from. It has nothing to do with the Robot-16 vocoder; for the vocoder, go back to the [main README](../../README.md).
>
> Paths in this folder are relative to `in-development/smart-warp/`. The scripts find their files on their own.

Private development handoff for **Melodee by Kerem Kiliç (Ellic Studio)**, an alternative application for the Akai MPC Sample. This is not a modified Akai stock firmware image. It is intended to boot from a microSD card through Melodee's documented autorun mechanism.

**Current status (2026-12-23):** Smart Warp v0.1 is implemented and reviewed on the host. ARM64 build, private install ZIP, physical MPC Sample validation and final release remain pending. Do not install the source archive or patch on a device.

## What we are solving

A friend reported that loop tempo matching often changes pitch drastically (the “chipmunk” effect) and that loops may be interpreted at their half- or double-time BPM. Treat a trimmed single-sample pad as a musical loop, pick a compatible beat count closest to native playback speed, and use Melodee's existing pitch-preserving Seq warp in Stretch mode. Preserve the sample, trim, existing project format and original pitch. Do not introduce effects sequencing, new DSP, plugin work or automatic triplet interpretation.

Example: a four-beat 75 BPM loop is 3.2 seconds. At 140 BPM, interpret it as eight beats at an implied 150 BPM, play at 93.33% native speed, and fit to 3.429 s without changing pitch.

## Start here

1. Read [VRTRX_NEXT.md](VRTRX_NEXT.md), [AGENTS.md](AGENTS.md) and the original [worker test report](docs/melodee-smart-warp-v0.1-test-report.md).
2. Run `bash scripts/prepare-source.sh /absolute/path/to/new/melodee-worktree` on the build machine. It checks the final patch and reconstructs the Git tree from the exact upstream revision and pinned submodules. The final patch is a two-commit mail series; **do not apply the starter patch as well**.
3. Build and test with the upstream scripts in the resulting clone, then follow the [hardware guide](docs/melodee-smart-warp-v0.1-hardware-guide.md). Record all results before distributing the test ZIP.

## Files and provenance

- `patches/melodee-smart-warp-v0.1.patch`: authoritative worker patch series.
- `docs/`: unmodified worker test report and hardware guide, plus upstream Looper design and independent review context.
- `archive/starter/`: original starter patch and worker brief/kit (historical; superseded).
- `artifacts/`: complete original source snapshot in two binary parts; see [reconstruction instructions](artifacts/README.md) and checksums. It includes pinned submodule trees but no Git metadata. It is for reference/recovery, not the normal build path.
- `SHA256SUMS`: verified hashes of original deliverables.

Upstream: https://github.com/keremimo/melodee-sample  
Base revision: `3914525b5b3587eb549872248510c6f1ef267ec0`.  
Worker final commit: `ee0b6a42bd4e1f76475d6e02c46df7586c9904cd`. A replay with a different committer may change commit IDs; verify the resulting tree and content.

## Scope: sampler vs Looper

This work improves a sample played from a kit pad, including a loop committed to a pad. It does **not** replace or alter Melodee's separate live four-track Looper, which already has quantized recording, tempo following and pitch-preserving stretch. See [upstream Looper design](docs/upstream-looper-design.md). If a later physical test shows a different issue inside that live Looper, document it separately before proposing another change.

## Credit and distribution

Retain original author credits, copyright and SPDX notices. Melodee's shell is AGPL-3.0-only; submodules have their own licenses. The original boot logo and backdrop are excluded from AGPL and must be replaced before any public fork release per upstream instructions. This repo is private; do not publish source snapshots, release ZIPs or boot art publicly, push to upstream, or use upstream signing secrets. No authorization to flash hardware or provision paid infrastructure.
