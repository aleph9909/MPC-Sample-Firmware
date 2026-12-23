# Vulgent Robot-16 — vocoder effect for the Akai MPC Sample

Robot-16 is a 16-band robot-voice vocoder that runs on a **stock Akai MPC
Sample**. Plug in a mic, sing or talk, and it comes out as a classic
electro/robot voice. It needs no extra synth, keyboard, MIDI or sidechain;
the carrier is built in and you set its pitch with a knob.

- **Download:** [`robot-16-0.1.0-mpc.zip`](../release/robot-16-0.1.0-mpc.zip)
- **SHA-256:** see [`robot-16-0.1.0-mpc.zip.sha256`](../release/robot-16-0.1.0-mpc.zip.sha256)
- **Works on:** MPC Sample with stock firmware **1.4.0 or later**
- **Status:** v0.1.0, first hardware-test release. Tested on a computer and in
  an emulator of the MPC's ARM64 processor, but **not yet confirmed on a
  physical MPC Sample**. Save your work and don't use it for a show until
  you've tried it yourself.

## What you need

- An Akai MPC Sample running firmware **1.4.0 or newer**. Update it from
  Akai if needed; older firmware can't load plug-ins.
- A microSD card in the MPC Sample. Back up anything important on it first.
- A USB cable and a Mac or Windows computer.

You don't need any other software. You also don't need to install Melodee
or change the MPC's firmware.

## Install

1. **Download** [`robot-16-0.1.0-mpc.zip`](../release/robot-16-0.1.0-mpc.zip)
   and unzip it. You'll get a folder named exactly
   **`Vulgent - VST - Robot-16`**, plus `INSTALL.txt` and `README.md`.
2. **Turn on plug-in support** on the MPC Sample (one-time setting):
   open **MIDI Config**, find the **Dev Enhancements (Beta)** section, turn
   on **Dev Enhancements (Beta)**, then turn on **Custom Plug-In Support**.
3. **Connect the MPC Sample** to your computer with USB. From the
   **Project** screen, enter **SD Card Access** mode. The microSD card shows
   up as a drive on your computer.
4. **Make the plug-in folder:** at the top level of the SD card, create a
   folder named exactly **`VST2 Plugins`** (if it isn't there already).
5. **Copy the whole `Vulgent - VST - Robot-16` folder** into `VST2 Plugins`.
   Don't rename it or copy only part of it. It should look like this:

   ```
   SD card/
   └── VST2 Plugins/
       └── Vulgent - VST - Robot-16/
           ├── plugin.json
           ├── version.xml
           ├── VST/
           └── ...
   ```

6. **Eject the SD card on your computer first**, then exit **SD Card Access**
   mode on the MPC Sample. If you skip ejecting, the copy may be incomplete.
7. Open **FX Select** (Knob FX or Input FX). **Robot-16** appears at the
   bottom of the list, after the built-in effects. If it doesn't, restart
   the MPC Sample.

> The `INSTALL.txt` inside the ZIP is generic text from Akai's plug-in SDK
> written for the bigger MPCs. Its *Preferences › Enhancements* menu path
> does not exist on the MPC Sample. Follow the steps above instead.

## Using it

Pick **Robot-16** as an Input FX to vocode your mic live, or as a Knob FX on
recorded vocals. Mono microphone input works best.

| Knob | Normal | With SHIFT held |
|---|---|---|
| K1 | **Pitch**: carrier note, C2–C5 in semitones (default C3) | **Attack**: 1–40 ms (default 5 ms) |
| K2 | **Carrier**: Saw / Pulse / Noise (default Saw) | **Release**: 10–300 ms (default 80 ms) |
| K3 | **Mix**: dry ↔ robot, 0–100% (default 100%) | **Clarity**: 0–100% (default 65%) |

Tips:

- **Pitch** sets the robot's note. It doesn't follow MIDI or the pads on the
  MPC Sample, and it has no effect on the **Noise** carrier, which gives a
  whispery robot.
- Raise **Clarity** if words like "s", "t" and "k" are hard to make out.
- Short **Attack** and **Release** sound choppy and robotic. Longer ones
  sound smoother.
- At **Mix 0%** you hear your untouched input.
- The **Noise** carrier is quieter than Saw and Pulse by design.

## Update or uninstall

- **Update:** repeat steps 3–6 and replace the old `Vulgent - VST - Robot-16`
  folder with the new one.
- **Uninstall:** in SD Card Access mode, delete the `Vulgent - VST - Robot-16`
  folder from `VST2 Plugins`, eject, and exit SD Card Access. Nothing else on
  the MPC changes. Projects that used Robot-16 still open, without the effect.

## Troubleshooting

- **Robot-16 isn't in the FX list:** check both Dev Enhancements switches
  are on, the folder name is exactly `Vulgent - VST - Robot-16`, and it's
  directly inside `VST2 Plugins` at the top of the SD card, not nested in
  another folder. Then restart the MPC Sample.
- **Silence or very quiet output:** make sure there's input signal, Mix
  isn't at 0%, and try the Saw carrier.
- **Glitches or freezes:** remove the folder as described above. Third-party
  plug-ins aren't supported by Akai/inMusic, so please report problems here
  instead.

## How it works

The stereo input is summed to mono, high-passed, and split by sixteen
overlapping, logarithmically spaced band-pass filters. Each band's envelope,
with adjustable attack and release, controls the matching band of an
internal PolyBLEP saw/pulse or noise carrier. Clarity blends in high-passed
noise to keep consonants intelligible. The robot (wet) signal is centred
mono with soft limiting; the dry signal stays stereo and untouched,
including peaks above full scale. Opposite-phase stereo input can cancel in
the mono analysis sum, so use a mono microphone for speech.

Parameter 0 is Level (default 100%). It isn't mapped to a knob, because the
MPC nudges parameter 0 when the plug-in loads. Built-in programs are Robot
Voice, Electro Pulse, Metal Whisper and High Machine. The MPC Sample always
loads program 0 (Robot Voice). Plug-in identity: manufacturer Vulgent,
SDK UID `VmEH`.

## Build from source

Robot-16 is C++17 on the MIT-licensed
[inMusic MPC Plugin Builder SDK](https://github.com/inmusic-software/mpc-plugin-builder-sdk)
1.2 (commit `0e1866d2bb7d7527b4a1bde532aa754516bd0544`). Keep that
attribution and the SDK notices. The release ZIP includes the SDK license
as `INMUSIC-SDK-LICENSE.txt`.

1. Run `robot-16/prepare-sdk.sh` to place the plug-in in a fresh SDK
   checkout as `plugins/Robot-16`.
2. From the SDK root, run the DSP regression test:

   ```sh
   P=plugins/Robot-16
   g++ -std=c++17 -Wall -Wextra -Werror -O2 -Iframework -I"$P/src" \
     "$P/tests/test_vocoder.cpp" -o test_vocoder && ./test_vocoder
   ```

3. Build, validate and package the MPC plug-in:

   ```sh
   python3 tools/build.py "$P" --target all --toolchain zig
   python3 tools/validate.py "$P" --strict
   python3 tools/package.py "$P" --out dist
   ```

The release was built with Zig 0.15.2 for ARM64 (MPC Sample) and
hard-float ARM32. A native x86_64 build is for testing only. It won't run
on an MPC.

Verification for this release:

- 8/8 DSP regression checks pass, also under ASan/UBSan.
- The SDK host simulator passes natively.
- The exact ARM64 binary passes 20/20 checks in the official SDK simulator
  under QEMU.
- The SDK's strict validator reports 0 errors and 0 warnings, and its UI
  preview reports 0 problems.
- An independent code review approved this exact build for hardware testing.
- Melodee: its plug-in parser accepts the package, but Robot-16 hasn't been
  run inside Melodee. Test it there separately before relying on it.

See [`../evidence/`](../evidence/) for logs.
