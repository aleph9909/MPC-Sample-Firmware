# Vulgent Robot-16 v0.1.0

A lightweight 16-band robotic vocal vocoder effect for the MPC Sample.
Name: Robot-16; manufacturer: Vulgent; permanent SDK identity: VmEH.
Target: the official MPC Sample stock 1.4+ Input FX / Knob FX interface.
Melodee VST2 compatibility is a second target and must be checked separately.

## How it works
A mono sum of the stereo input is high-passed and analysed by sixteen
overlapping logarithmically-spaced bandpass filters. Rectified envelopes
with adjustable attack and release modulate matching filters on an internal
PolyBLEP saw/pulse or noise carrier. Clarity blends high-passed noise to help
consonants. The wet path is centred mono; dry stays stereo. Wet soft limiting
leaves comfortable headroom. No sidechain, MIDI, external synth or audio files
are needed. The effect receives no MIDI on stock; Pitch is a knob, not a
keyboard. Pitch has no audible effect on the Noise carrier. Opposite-phase
stereo input can cancel in the analysis sum; use mono microphone input for
speech. Max wet-only release is 300 ms.

## MPC Sample controls

| Control | Parameter | Range | Default |
|---|---|---|---|
| K1 | Pitch | C2–C5, semitone steps | C3 |
| K2 | Carrier | Saw / Pulse / Noise | Saw |
| K3 | Mix | 0–100% | 100% |
| Shift K1 | Attack | 1–40 ms | 5 ms |
| Shift K2 | Release | 10–300 ms | 80 ms |
| Shift K3 | Clarity | 0–100% | 65% |

Parameter 0 is Level (0–100%, default 100%); it is deliberately not mapped
to a Sample knob because the host nudges parameter 0 at load. A larger MPC's
generated UI can show it. Robot Voice, Electro Pulse, Metal Whisper and
High Machine are built-in programs. Stock Sample exposes only the six knobs;
program 0 is the safe default; availability of selecting others is not assumed.

## Target and limitations
The C++17 code uses the public MIT-licensed inMusic MPC Plugin Builder SDK
1.2, commit 0e1866d2bb7d7527b4a1bde532aa754516bd0544, particularly the SDK
biquad, oscillator, smoother and onepole helpers. Keep that attribution and
the SDK notices. The source handoff is private; no public release authorized.

No new firmware, OS patch, SSH access, host change, Melodee core change or
project format changes. No claim of physical MPC testing or real-device CPU
qualification. No installable ARM64 package yet. A native x86_64 build is
not a file to put on the MPC. Do not distribute to users until ARM64 build,
validation, independent review and physical test candidate gates pass.

Official stock instructions: https://github.com/inmusic-software/mpc-plugin-builder-sdk/blob/0e1866d2bb7d7527b4a1bde532aa754516bd0544/docs/knob-fx.md

After qualification, on stock Sample 1.4+, enable Dev Enhancements (Beta)
and Custom Plug-In Support, copy the SDK-generated Vulgent - VST - Robot-16
folder into root VST2 Plugins on a backed-up/spare microSD card using SD
Card Access, eject properly, then select it from Input FX or Knob FX.
No Melodee install is needed for stock. Test the Melodee VST2 loader and
its own Plugins path independently before claiming compatibility.
