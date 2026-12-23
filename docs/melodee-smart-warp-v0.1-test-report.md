# Melodee Smart Warp v0.1 build and test report

Smart Warp is implemented on a private local branch of Melodee by Kerem Kiliç (Ellic Studio). The build environment denied Docker’s local socket, so the ARM64 application, SD release and on-device checks are pending.

| Source | Revision |
| --- | --- |
| Upstream baseline | `3914525b5b3587eb549872248510c6f1ef267ec0` |
| Private branch | `feat/smart-warp-v0.1` |
| Completed commit | `ee0b6a42bd4e1f76475d6e02c46df7586c9904cd` |
| `base` | `4b117d4faa2f00ab28dc20e498a562c4750de1bd` |
| `core` | `0e63cd31ca39153e7e67a4ac8c875e884a930aaf` |
| `sdk/sample-plugin-sdk` | `aba372e51204c6dc72d1cca164572175d971e9e9` |
| SDK’s `third_party/clap` | `cd94482ba5941ae410809b6fbaed3bc851044270` |

[Upstream repository](https://github.com/keremimo/melodee-sample)

## Implementation and verification

FIT LOOP uses the selected pad’s loaded region and the transport tempo. A manual beat count takes priority. With a detected grid, octave-related candidates stay on one metrical interpretation. With no usable grid, FIT LOOP estimates a binary beat count. The pad receives only a beat count and Seq warp. Pitch mode requires the separate kit-wide switch, which uses the existing Beats/Tones memory. The diff leaves the engine, submodules, storage format and upstream attribution intact.

| Check | Result |
| --- | --- |
| Starter checksum, `git apply --check`, `git am` | Passed at the exact pinned baseline. Replayed the delivered patch in a fresh worktree and verified that the Git tree matched the completed commit. |
| `python3 -m unittest discover -s tests -p test_smart_warp.py -v` | Passed the supplied numerical cases and added trim, beat-lattice and rejection cases. |
| `python3 -m unittest discover -s tests -p test_layout.py -v` and `test_notices.py` | Passed all five layout and notice checks. |
| `git diff --check` and GCC `-fsyntax-only -Wall -Wextra -Werror` | Passed. Compiled all five changed application translation units against the pinned headers, with the GCC 14 compatibility flags described below. |
| Host action and render tests | Passed in a separate native executable using the production fit action, edit scope, history, project serializer and sampler. Stubs supply the sample-service result and record commands. The test validates stale or missing sample refusal, frozen and layered pad refusal, per-pattern and MIDI-clock tempo, estimated fits, kit switching, undo state, redo state and save/reopen. |
| Pitched 75 BPM loop at 140 BPM | Fitted eight beats at 93.33% speed. The host sampler rendered **3.431 s** against **3.429 s** expected and measured **440 Hz** for a 440 Hz source. Three subsequent pulse accents arrived in their expected timing windows. At 120 BPM the same eight-beat fit rendered within 40 ms of four seconds. |
| 320 × 240 screen review | Checked both TUNE bindings and the normal Rubik layout budgets. The longest soft-key label plus Shift arrow measures about 88 px in a 103 px budget. K3 uses the existing mixed-case and value-fitting paths. Physical readability remains pending. |
| `MELODEE_TEST_JOBS=3 python3 tools/run_tests.py` | Ran all 30 upstream host modules. Core, most other modules and all 11 release-tool fixture tests passed. The store’s timing-dependent installer test initially failed and passed its isolated retry. After correcting the new test harness, `python3 -m unittest discover -s tests -p test_melodee.py -v` passed on the completed commit. The notes module’s ARM-targeted build failed on x86-64. All four notes tests passed with the same ONNX Runtime version for x86-64 and the ARM tuning flag removed for that run. App-binary, ARM64 object and root-only skips remain. |
| `./build.sh` with the Docker CLI available | Dependencies prepared. Build stopped at `docker build` with `socket: operation not permitted`. A local isolated Docker daemon hit the same restriction. The ARM64 binary, strip and sound self-tests, monkey test, Move jobs, app previews and private SD ZIP require a working Docker host. |

The host runner used Python 3.12.16 and GCC 14.2.0 on x86-64. Its compiler shim added `-include cstdint` for the pinned base header and `-Wno-c++20-compat` for an existing identifier. `LSAN_OPTIONS=detect_leaks=0` allowed the iPhone sanitizer test to run in this workspace, where LeakSanitizer failed to attach. These flags were outside the committed tree. The host action tests exercise captured history and command boundaries. Physical button dispatch, song playback and actual hardware sound remain for the checklist.

## Source checksums

| File | SHA-256 |
| --- | --- |
| `melodee-smart-warp-v0.1.patch` | `814748c28e8fd440034fe825802614fab4144a67ccdf45fd6902faf8c6e2989d` |
| `melodee-smart-warp-v0.1-source.tar.gz` | `daccfb49c8e654d39b40f806f58d23c5f65e2c9a875d9876cc31c7e25f51ed4a` |

The source archive includes the four pinned submodule trees and their licenses. Use the Git patch for rebuilding through `build.sh` and `release.sh`, which read Git metadata.

## Rebuild the private package

On a Docker host that can run Linux ARM64 containers, check out the pinned baseline, initialize its submodules recursively, create a local branch and apply the supplied patch with `git am`. If the two note models are missing, extract `autorun/melodee/notes/guitar.onnx` and `autorun/melodee/notes/piano.onnx` from the upstream v1.0.3 release into `build/deps/notes-model/`. Both files matched the SHA-256 values checked by the pinned dependency script. Then run `./build.sh`. [Upstream v1.0.3 release](https://github.com/keremimo/melodee-sample/releases/tag/v1.0.3)

After the full build passes, the upstream release tool requires an Ed25519 signing key matching the public key compiled into the app. Use a dedicated private test key with its matching public key on a private packaging branch. Run `./release.sh v1.0.1-smartwarp.1` from that committed tree and retain the generated ZIP and SHA-256 sidecar. Use the manual SD-card procedure in the hardware guide for the private build. [Pinned release tool](https://github.com/keremimo/melodee-sample/blob/3914525b5b3587eb549872248510c6f1ef267ec0/tools/make_release.py)
