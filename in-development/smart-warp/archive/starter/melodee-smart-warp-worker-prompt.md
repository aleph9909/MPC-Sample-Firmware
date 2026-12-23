# Worker task: Melodee Smart Warp v0.1

## Objective

Implement, validate and package a minimal improvement to sample timing on the Akai MPC Sample using Melodee by Kerem Kiliç (Ellic Studio). The friend reports that samples often speed up drastically or sound like chipmunks when synchronized to a project. The desired workflow is one action that interprets a trimmed loop's beat count at a musically compatible half/double-time tempo, minimizes the playback-speed change, and uses the existing pitch-preserving stretch algorithm.

Do not work on FX sequencing, plugins, new DSP, triplet audio-warp interpretations, new sample analysis algorithms, or other features. Do not replace Melodee's engine. Keep changes as small and maintainable as possible.

## Inputs and baseline

- Upstream: https://github.com/keremimo/melodee-sample
- Exact baseline: `3914525b5b3587eb549872248510c6f1ef267ec0`
- Attached starter patch: `melodee-smart-warp.patch`
- Starter patch SHA-256: `426af2319f0778b31a6c5d9ddf20b088a80b658a2161baa837dd71727cd0c110`

The patch is an initial implementation, not a verified hardware release. Previous checks passed the focused fit tests, layout tests, syntax checks of all four changed C++ translation units against pinned dependencies, and patch applicability against the exact baseline. No ARM64 application build or hardware test was completed. Independently review, test, and correct this implementation; do not assume previous checks cover runtime behavior.

Work in a fresh isolated clone on a private local branch. Use the pinned baseline and its recorded submodule revisions. Preserve the original project, default branch and remotes; do not push to upstream, publish a fork, flash a device, provision paid infrastructure, or use production credentials. If an existing private development repository has been provided, use a new branch and submit work there only as authorized.

From the directory containing the extracted patch:

```bash
PATCH="$(pwd)/melodee-smart-warp.patch"
sha256sum -c SHA256SUMS
git clone https://github.com/keremimo/melodee-sample.git melodee-sample
cd melodee-sample
git checkout --detach 3914525b5b3587eb549872248510c6f1ef267ec0
git submodule update --init --recursive
git switch -c feat/smart-warp-v0.1
git apply --check "$PATCH"
git am "$PATCH"
```

If Git requires a committer identity, configure the worker's actual development identity in this clone only. If the exact revision cannot be obtained or the patch does not apply, stop before making unreviewed substitutions and report the mismatch. Read and follow AGENTS.md in the repository and applicable submodules. Do not edit base/, core/ or SDK submodules for v0.1. Keep existing author credits, licenses, and recovery behavior. A public fork release would require replacing the proprietary boot artwork; this task produces a private test build only.

## Functional requirements

1. On the non-stock Melodee TUNE page for a kit pad containing one sample, SHIFT+B2 is **FIT LOOP**. It fits the selected start/end region to the active sequence/song tempo (or external MIDI clock when locked), not merely a global default BPM.
2. Use the existing detected beat grid and existing model time base (44.1 kHz, tempo in tenths of BPM). Where a beat count is already set, consider that count as the initial metrical interpretation. Test the original count and quarter-, half-, double-, and quadruple-time alternatives (1/4, 1/2, 1, 2, 4); candidates must be whole beat counts within the existing 1–64 limit. Use actual region duration for the implied tempo. Choose the candidate minimizing abs(log(playback_speed)), where playback_speed = active_BPM / implied_source_BPM. Prefer the original interpretation on ties. Do not automatically use triplets or alter meter arbitrarily.
3. If no usable grid is available, use the existing patch's conventional binary beat-count estimate, clearly marked **Est.**. Avoid changing very short samples and reject unsafe/no-fit cases (initial window: 50–200% playback speed, at least 0.1 seconds). This is a bounded musical heuristic, not a guarantee that every one-shot or poorly trimmed sample is a loop. Allow manual correction via SHIFT+K3. Do not silently fit unsupported layered, instrument, frozen, missing or not-yet-loaded samples.
4. Successful fitting sets the selected pad's existing beat count and Seq warp, leaving its file and trim untouched. Update the audio engine via the established command path. The beat count remains fixed on later tempo changes so the loop follows the new tempo without automatically reinterpreting its meter. Fit only the selected pad and never change project tempo, other pads' sound settings, pitch tuning, or playback/loop mode.
5. SHIFT+B3 explicitly toggles **KIT STRETCH** / **KIT PITCH** using the existing kit-wide FollowHow and remembered stretch mode. Because this setting affects all applicable pads in the kit, FIT LOOP must not silently switch out of Pitch mode. In Pitch mode show a concise instruction to select Stretch first. A separate explicit kit-wide toggle is acceptable. Preserve the existing SHIFT+Pad 15 shortcut. Keep SHIFT+B1 tuner, K3 Warp and SHIFT+K3 manual beat count working.
6. Show the selected warp mode, chosen beat count (when set), and percentage of original playback speed on the TUNE page. Clear notices on errors and estimated fits. Check readability on the MPC's actual screen layout, and ensure both Stage and alternative sampler TUNE pages wire controls correctly. Leave the stock/Purist workflow unchanged.
7. Each successful fit and each explicit kit warp-mode toggle must be a single undoable action. Redo and saved/reopened projects must preserve the existing fields. No new serialization fields, no project file version change, no DSP replacement, no new audio buffers, no dependencies. Keep new work off the render/audio thread and use existing bounded command and undo mechanisms.

## Code map

- `core/src/melodee/shell/follow_tempo.h`: existing tempo interpretation heuristic; reference only.
- `core/src/melodee/engine/sampler.cpp`: existing Seq warp and pitch/stretch behavior; reference only.
- `core/src/melodee/model/sampler.h`: PadSound, beat limits and region length; reference only.
- `src/melodee/shell/smart_warp.h`: new pure candidate-selection helper.
- `src/melodee/shell/sample_mode.cpp` and `context.h`: fit action, mode action, notices and undo.
- `src/melodee/pages/stage_page.cpp`, `sampler_pages.cpp`, `common.cpp`: existing TUNE-page UI and bindings.
- `tests/smart_warp.cpp`, `tests/test_smart_warp.py`: focused host tests.
- `docs/guide/kits-and-sampling.md`: user guide.

Review the starter patch for real interaction issues rather than expanding scope. In particular, check disabled/frozen controls, same-note or no-note samples, trim bounds and sample loading/analysis readiness, current playing tempo, kit toggle undo, duplicate undo suppression, state changes after switching pads, and rendering on the actual display. If the existing detector returns an unreliable or ambiguous fit, prefer a clearly marked estimate or manual fallback over destructive changes.

## Validation

Run focused tests first:

```bash
python3 -m unittest discover -s tests -p test_smart_warp.py -v
python3 -m unittest discover -s tests -p test_layout.py -v
git diff --check
```

Extend tests where necessary to cover action-level behavior, not only the pure helper. Use synthetic/original WAV fixtures with known BPM and pitch (e.g. a rhythmic pulse loop with a pitched tone) or properly licensed audio; do not depend on copyrighted samples. Check the following numerical cases at a normal 4/4 project tempo with no intentional transpose:

| Input | Project BPM | Expected beat count | Expected relative playback speed |
| --- | ---: | ---: | ---: |
| 4 beats at 75 BPM (3.2 s) | 140 | 8 | 93.33% |
| 8 beats at 160 BPM (3.0 s) | 85 | 4 | 106.25% |
| 8 beats at 140 BPM | 140 | 8 | 100% |
| 4 beats at 100 BPM | 140 | 4 | 140% (multiplicative cost) |
| 4 beats at 100 BPM | 145 | 8 | 72.5% |

Additional acceptance checks:
- Half/double-time detection, odd counts where appropriate, unknown BPM (Est.), slightly inaccurate BPM, trimmed subregions, very short samples, invalid inputs and beats beyond the 64-beat limit.
- Correct region duration after warp: chosen_beats * 60 / project_BPM seconds; do not confuse speed with duration percentage.
- Render a pitched, rhythmic loop in Stretch mode. Check that the original pitch is retained (allow normal time-stretch artifacts), beat-grid alignment is correct, playback does not glitch/crash, and loop behavior is unchanged. In Pitch mode demonstrate that FIT LOOP refuses harmlessly.
- Verify selection, immediate playback, subsequent BPM changes without beat-count reinterpretation, manual correction, undo/redo, repeated FIT with no change, save/reopen, other-pad isolation, kit-wide mode toggle and restoration, normal/purist/profile behavior, and unsupported pad handling.
- Verify no core/base/SDK changes and no new serialization format or audio-thread allocations.
- Run the upstream full build and automated test suite with Docker enabled:
  ```bash
  ./build.sh
  ```
  Use the upstream documented build/dependency process. Record the actual ARM64 build, test, self-test and preview results, including warnings/failures. If Docker or ARM64 emulation is unavailable, explicitly report that the full build is blocked instead of fabricating a success.
- If build passes, use the repository's release tooling (inspect `release.sh` and current instructions first) to create a private local test package compatible with the documented supported MPC Sample firmware versions. Use a distinguishable development version. Never publish it or install it automatically. Record the actual output paths and hashes. Include non-destructive installation and rollback instructions based on upstream's supported SD-card workflow.
- If no physical MPC Sample is attached, provide a concise hardware verification checklist for the friend and mark all hardware/audio behavior not actually measured as pending. Do not call the build hardware-validated without evidence.

## Deliverables

1. A clean committed changeset on the isolated branch and, if authorized, a private development PR only. Report repository, branch and exact commit.
2. An updated source git patch against the pinned baseline (including tests and documentation), with SHA-256.
3. Private ARM64/SD-card test package if a full build and required checks succeed, with SHA-256, install/rollback steps, and compatibility notes.
4. Short test report: actual commands, outcomes, evidence, remaining limitations and hardware verification status.
5. One-page user instructions for FIT LOOP, preset/kit mode switch, manual override and undo.

Prioritize the narrow feature over additional scope. If an unexpected core/DSP or storage-format change is required, document the blocker and offer the smallest compatible alternative; do not expand the design without approval. Proceed autonomously within the isolated development scope. Finish by reporting results honestly and list any pending hardware verification separately.
