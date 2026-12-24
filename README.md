# MPC Sample add-ons: Robot-16 vocoder and MPCwarp (Smart Warp)

Free, unofficial extras for the **Akai MPC Sample**. There are two separate things here. Pick the one you want;
you don't need one to use the other.

## What's in here

### 🎤 Robot-16 vocoder: turn your voice into a robot

Plug in a mic, sing or talk, and it comes out as a classic electro/robot voice. It's an **effect that adds onto
Akai's normal MPC software**: once installed, it shows up in the MPC's effects list like the built-in effects.

- **Works on:** MPC Sample with Akai's firmware **1.4.0 or newer**
- **Download:** free, right here: [`robot-16-0.1.0-mpc.zip`](robot-16/release/robot-16-0.1.0-mpc.zip)
- **Status:** first test release. Tested on a computer, **not yet confirmed on a real MPC Sample**.
- **How to install:** [step-by-step guide below](#robot-16-vocoder)

### 🔁 MPCwarp (Smart Warp): loops that match your tempo without changing pitch

Normally, when a loop is sped up or slowed down to match your song, its pitch changes too, and it sounds like a
chipmunk or a slowed-down tape. Smart Warp fixes that with **one button press**. The loop locks to your tempo and
keeps its original pitch.

It comes as **MPCwarp**, a free, unofficial app that runs **from the SD card instead of Akai's software**. MPCwarp is
based on Melodee (by Kerem Kiliç) with Smart Warp added. It doesn't change anything on the MPC itself: take the card
out and the MPC is exactly as before.

- **Works on:** MPC Sample with Akai's firmware **1.4.0.7 or 1.4.0.8**
- **Download:** free:
  [`MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip`](https://github.com/aleph9909/MPC-Sample-Firmware/releases/download/mpcwarp-v1.0.1-mpcwarp.0.1/MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip)
  ([release page](https://github.com/aleph9909/MPC-Sample-Firmware/releases/tag/mpcwarp-v1.0.1-mpcwarp.0.1))
- **Status:** test version. Tested on a computer, **not yet tried on a real MPC Sample**.
- **How to install:** [step-by-step guide](smart-warp/README.md)

### Which one do I want?

- **You want a robot-voice effect inside the MPC's normal software:** Robot-16.
- **You want loops to fit your song's tempo without the chipmunk sound:** MPCwarp (Smart Warp).
- **Both?** They install separately and don't affect each other. MPCwarp can also load plug-ins, and Robot-16 loaded
  correctly in its plug-in loader (Melodee's) on a computer, but nobody has tried that combination on a real MPC yet.

Both are made by independent developers. They aren't from or supported by Akai/inMusic, so please report problems
here, not to Akai.

---

## Robot-16 vocoder

Robot-16 is a 16-band robot-voice vocoder that runs on a **stock Akai MPC Sample**. It needs no extra synth,
keyboard, MIDI or sidechain: the carrier is built in, and you set its pitch with a knob.

- **Download:** [`robot-16-0.1.0-mpc.zip`](robot-16/release/robot-16-0.1.0-mpc.zip)
- **SHA-256:** see [`robot-16-0.1.0-mpc.zip.sha256`](robot-16/release/robot-16-0.1.0-mpc.zip.sha256)
- **Works on:** MPC Sample with stock firmware **1.4.0 or later**
- **Status:** v0.1.0, first hardware-test release. Tested on a computer and in an emulator of the MPC's ARM64
  processor, but **not yet confirmed on a physical MPC Sample**. Save your work, and don't use it for a show until
  you've tried it yourself.

### What you need

- An Akai MPC Sample running firmware **1.4.0 or newer**. Update it from Akai if needed; older firmware can't load
  plug-ins.
- A microSD card in the MPC Sample. Back up anything important on it first.
- A USB cable and a Mac or Windows computer.

You don't need any other software. You also don't need MPCwarp or Melodee, and you don't need to change the MPC's
firmware.

### Install

1. **Download** [`robot-16-0.1.0-mpc.zip`](robot-16/release/robot-16-0.1.0-mpc.zip) and unzip it. On GitHub, click
   the link, then the **Download raw file** button. You'll get a folder named exactly
   **`Vulgent - VST - Robot-16`**, plus `INSTALL.txt` and `README.md`.
2. **Turn on plug-in support** on the MPC Sample (a one-time setting): open **MIDI Config**, find the
   **Dev Enhancements (Beta)** section, turn on **Dev Enhancements (Beta)**, then turn on
   **Custom Plug-In Support**.
3. **Connect the MPC Sample** to your computer with USB. From the **Project** screen, enter **SD Card Access** mode.
   The microSD card shows up as a drive on your computer.
4. **Make the plug-in folder:** at the top level of the SD card, create a folder named exactly **`VST2 Plugins`**
   (if it isn't there already).
5. **Copy the whole `Vulgent - VST - Robot-16` folder** into `VST2 Plugins`. Don't rename it or copy only part of it.
   It should look like this:

   ```
   SD card/
   └── VST2 Plugins/
       └── Vulgent - VST - Robot-16/
           ├── plugin.json
           ├── version.xml
           ├── VST/
           └── ...
   ```

6. **Eject the SD card on your computer first**, then exit **SD Card Access** mode on the MPC Sample. If you skip
   ejecting, the copy may be incomplete.
7. Open **FX Select** (Knob FX or Input FX). **Robot-16** appears at the bottom of the list, after the built-in
   effects. If it doesn't, restart the MPC Sample.

> The `INSTALL.txt` inside the ZIP is generic text from Akai's plug-in SDK, written for the bigger MPCs. Its
> *Preferences › Enhancements* menu path does not exist on the MPC Sample. Follow the steps above instead.

### Using it

Pick **Robot-16** as an Input FX to vocode your mic live, or as a Knob FX on recorded vocals. Mono microphone input
works best.

| Knob | Normal | With SHIFT held |
|---|---|---|
| K1 | **Pitch**: carrier note, C2–C5 in semitones (default C3) | **Attack**: 1–40 ms (default 5 ms) |
| K2 | **Carrier**: Saw / Pulse / Noise (default Saw) | **Release**: 10–300 ms (default 80 ms) |
| K3 | **Mix**: dry ↔ robot, 0–100% (default 100%) | **Clarity**: 0–100% (default 65%) |

Tips:

- **Pitch** sets the robot's note. It doesn't follow MIDI or the pads on the MPC Sample, and it has no effect on the
  **Noise** carrier, which gives a whispery robot.
- Raise **Clarity** if words like "s", "t" and "k" are hard to make out.
- Short **Attack** and **Release** sound choppy and robotic. Longer ones sound smoother.
- At **Mix 0%** you hear your untouched input.
- The **Noise** carrier is quieter than Saw and Pulse by design.

### Update or uninstall

- **Update:** repeat steps 3–6 and replace the old `Vulgent - VST - Robot-16` folder with the new one.
- **Uninstall:** in SD Card Access mode, delete the `Vulgent - VST - Robot-16` folder from `VST2 Plugins`, eject, and
  exit SD Card Access. Nothing else on the MPC changes. Projects that used Robot-16 still open, without the effect.

### Troubleshooting

- **Robot-16 isn't in the FX list:** check that both Dev Enhancements switches are on, that the folder name is exactly
  `Vulgent - VST - Robot-16`, and that it's directly inside `VST2 Plugins` at the top of the SD card, not nested in
  another folder. Then restart the MPC Sample.
- **Silence or very quiet output:** make sure there's input signal and Mix isn't at 0%, and try the Saw carrier.
- **Glitches or freezes:** remove the folder as described above. Third-party plug-ins aren't supported by
  Akai/inMusic, so please report problems here instead.

---

## MPCwarp (Smart Warp)

The full plain-language guide is in [`smart-warp/README.md`](smart-warp/README.md). It explains what it is, how to
download the file, how to put it on the SD card and start it, how to use FIT LOOP, how to go back to Akai's software and
remove it, and what to do if something goes wrong.

---

## For developers

- [`robot-16/`](robot-16/): Robot-16 source code, tests, build steps and test evidence. See
  [Build from source](robot-16/Robot-16/README.md#build-from-source). Built on the MIT-licensed
  [inMusic MPC Plugin Builder SDK](https://github.com/inmusic-software/mpc-plugin-builder-sdk).
- [`smart-warp/`](smart-warp/): MPCwarp (Melodee + Smart Warp). The technical details are at the end of its README,
  alongside the source patches on upstream Melodee (AGPL-3.0), test and review evidence, the packagers and the
  cross-build kit. The complete source archive is on the
  [release page](https://github.com/aleph9909/MPC-Sample-Firmware/releases/tag/mpcwarp-v1.0.1-mpcwarp.0.1).
- [`in-development/`](in-development/): earlier hand-off material and history only. Nothing to install.
