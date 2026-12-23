# VRTRX / Neon T3: Vulgent Robot-16 release qualification

The first implementation and native tests are complete. Do not rewrite it
without a verified defect. Use a separate Kanban supervisor and independent
review session, respecting global concurrency limits. No changes to the
active Smart Warp project (this branch is deliberately separate).

1. Verify SHA256SUMS. Run prepare-sdk.sh in an isolated fresh destination.
   Read SDK AGENTS.md and applicable skills. Confirm the plugin UID VmEH
   and SDK commit. SDK and DSP source are private test inputs only.
2. Independently review audio math, in-place audio, no allocation/I/O/locks
   in process, input handling, six knob mapping, steady-state CPU and
   transition clicks. Inspect program 0 defaults, saved state and
   parameter 0 nudge. Review the native evidence and reproduce it.
3. Run the native regression and SDK host simulator again.
   From SDK root:
   ```sh
   P=plugins/Robot-16
   python3 tools/build.py "$P" --target native --toolchain gcc
   mkdir -p "$P/build/test"
   g++ -std=c++17 -Wall -Wextra -Werror -O2 -Iframework -I"$P/src" \
     "$P/tests/test_vocoder.cpp" -o "$P/build/test/test_vocoder"
   "$P/build/test/test_vocoder"
   for b in 32 128 512; do
     .sdk-tools/host_sim "$P/build/native/robot-16.so" test --seconds 3 --block "$b"
   done
   .sdk-tools/host_sim "$P/build/native/robot-16.so" test --sr 96000 --block 32 --seconds 2
   ```
   Generate your own speech WAV (or use FFmpeg flite if available) and
   render all programs. Listen for intelligibility in the intended
   electro-style robotic voice, especially sibilants, and record peaks,
   RMS, tail, CPU and artifacts. Tune only verified issues. Noise program
   has lower output by design; evaluate perceived level with actual speech.
4. Cross-compile via official SDK, using the existing authorized ARM64
   tooling on Mac mini or SDK Zig. e.g.
   `python3 tools/build.py plugins/Robot-16 --target arm64 --toolchain gcc`
   if the required cross-compiler exists, otherwise use an approved SDK
   toolchain. Run official validator and UI preview; inspect actual ELF
   with file/readelf, dependencies and target compatibility. Run appropriate
   ARM64 host tests where tooling allows; emulation does not measure real
   MPC CPU. The SDK validator may expect both architectures on full
   standalone builds; for Sample-only use its documented target flags and
   report exactly what it checks. Don't fake missing arm32 or arm64 files.
5. Use SDK package.py to create the private deployable folder/ZIP with
   checksum (SDK does not require Melodee's release signing here). Verify
   names, plugin.json UID, native/ARM distinction, versions, VST shared
   library and Knob FX fields. If ARM64-only packaging is not supported,
   build the full supported package. Do not ship native x86 test .so as an
   MPC plugin. No device SSH or filesystem changes.
6. Record independent review and release evidence on this branch (or
   a new branch from it), then provide ZIP and SHA-256 to John. No public
   publication. No claim of stock or Melodee device compatibility until
   tested. Physical test checklist: spare card; firmware 1.4+; stock custom
   plugin support only; load as Input FX; speak into mic at several input
   levels, test all six knobs, audible speech, bypass/dry, repeated load/
   unload, save/reopen, other tracks/FX active, sustained processing and
   audio dropouts. Test Melodee VST2 separately with the same DSP/binary
   if compatible; else use a small additional adapter only if requested.
   Remove plugin folder to roll back.
