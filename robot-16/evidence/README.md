# Native test report — 2026-12-23

Exact SDK: inMusic mpc-plugin-builder-sdk 1.2, commit
0e1866d2bb7d7527b4a1bde532aa754516bd0544.
Compiler: Debian g++ 14.2.0, Python 3.12.16, x86-64 Linux.
Successful native SDK build; existing SDK header warns about possible
snprintf label truncation (not originating in Robot-16).

SDK host simulator: 20/20 checks passed at each 32, 128 and 512 sample
block size, 19/19 passed at 96 kHz/32 block; no warnings or failures.
Covers host load, finite outputs, parameter writes, chunk roundtrip, in-place
processing, silence, non-clipping, teardown. Timing is desktop only and a
worst-block scheduler outlier is not real-device performance evidence.
Native DSP regression: 7 checks passed, including pitch discrimination,
carrier differences, 4 rates, silence, dry stereo, finite/bounded output,
tail and reset. ASan/UBSan run of the regression also passed with leak
detection disabled (no leak detection claim). Fixed-size DSP state, no
allocation in process.

Synthetic spoken fixture generated with:
```sh
ffmpeg -f lavfi -i "flite=voice=kal:text=Vulgent Robot sixteen. We are machines. Electro bass transmission." -ar 44100 -ac 2 -af 'volume=0.9,apad=pad_dur=1' voice-input.wav
```
Render each of 4 programs through the SDK host simulator; final peak
-5.8, -5.4, -9.7, -6.4 dBFS; RMS -21.8, -20.3, -26.1, -19.6 dBFS.
Noise preset is quieter; real vocalist and listening/CPU checks pending.
Host render timing ~0.48–0.61% real time on this computer, not MPC CPU.

SDK gen_ui succeeded with 7 controls. Full packaged manifest validator and
preview cannot run against native-only build folder; that gate is assigned
to VRTRX. No ARM64 package has been produced, no on-device test performed,
no acoustic listening claim. The synthetic voice WAVs are reproducible from
the above fixture instead of being included.
