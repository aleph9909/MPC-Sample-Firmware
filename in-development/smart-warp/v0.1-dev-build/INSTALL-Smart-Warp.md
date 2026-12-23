# Melodee + Smart Warp v0.1 — unsigned development build for the MPC Sample

**Private development build. Not an official Melodee release. Not yet tested on a physical MPC Sample.**

Melodee is a third-party app by Kerem Kiliç (Ellic Studio) that runs on the MPC Sample in place of the stock app, from the microSD card. This build adds **Smart Warp**: a trimmed one-sample loop on a pad is matched to the project tempo without the "chipmunk" pitch change, choosing the beat count (for example half- or double-time) closest to the loop's natural speed and using Melodee's existing pitch-preserving Stretch.

## What you need

- MPC Sample on stock firmware **1.4.0.7 or 1.4.0.8**. This package is built for those two versions only: firmware 1.3.0.12 will not start it, because the 1.3 auto-start file is deliberately left out, and on any other firmware Melodee's own check refuses to start and leaves the stock app running. (Melodee's upstream start script itself still accepts 1.3.0.12, so a separately installed boot menu such as SampleBoot could start it there; that is unsupported and untested.)
- **Developer Mode** on: stock app Settings → DEV ENHANCEMENTS (BETA).
- A microSD card. **Back it up first.**

## Install

1. Back up the card. If its top level already has a folder named `autorun` or a file named `autorun.sh` (other mods use them), move them somewhere safe: this replaces them.
2. Unzip `Melodee-MPC-Sample-v1.0.1-smartwarp.0.1-smartwarp-dev-unsigned.zip` (SHA-256 `a38744477246a437ee176c5a005d233f445ffd62f8dff3aab40be1df7b0face3`; check it with `sha256sum` or any SHA-256 tool before unzipping). You get a folder `autorun` and a file `autorun.sh`.
3. Copy **both** to the top level of the card, unchanged and complete. Before taking over, Melodee checks the SHA-256 of its core files (the app itself and its start, update and recovery scripts) and refuses to start if any is changed or missing. Other files, such as the note and stem models, are not checked at start; the list `autorun/melodee/RELEASE.sha256` has the SHA-256 of every other file except itself and the top-level `autorun.sh` (the ZIP's own SHA-256 covers those) if you want to check the whole copy on a computer.
4. Put the card in the MPC and switch it on. The stock app starts first and asks whether to run the card's autorun script. Press **Yes**. Melodee runs its own self-test, then takes over the screen.

## Using Smart Warp (FIT LOOP)

1. Put one sample on a kit pad and trim it to the loop.
2. Press **SHIFT + B3** to set the kit to **KIT STRETCH**, so the loop keeps its pitch. In KIT PITCH it would speed up and change pitch.
3. On that pad, hold **SHIFT** and press **B2 (FIT LOOP)**. Melodee fits the trimmed loop to the sequence, song or external MIDI clock. It tries half-, double-, quarter- and quadruple-time readings up to 64 beats and picks the one closest to the loop's original speed. Example: a 3.2-second, four-beat 75 BPM loop in a 140 BPM project fits as eight beats at 93% speed.
4. With no usable beat grid, FIT LOOP guesses a common loop length and marks it **Est.** Listen to it. **SHIFT + K3** sets **# BEATS** yourself for an unusual meter or an imperfect trim.
5. **SHIFT + −** undoes the fit, **SHIFT + +** redoes it. The sample file, trim, tuning and playback mode are kept.

The fitted beat count stays fixed when the tempo changes. The K3 card shows the mode, the beat count and the speed as a whole-number percentage of the original (for example `8 beats` and `93%`; when the percentage has three digits and the count is 10 or more, the beat count is shortened, e.g. `16 bt` and `120%`).

## Uninstall and recovery

- **Uninstall:** delete `autorun` and `autorun.sh` from the card's top level, and put back anything you moved in step 1.
- **Stay on the stock app:** press **No** at the autorun prompt, or switch on without the card. While Melodee runs, press Power briefly and then **B3 (MPC APP)** on the Exit screen: Melodee saves the project and the stock app runs until the next power-on.
- **Automatic return:** if Melodee fails its file check or self-test, it never takes over. When it exits or crashes, the stock app is restarted from a recovery script that was copied into memory at start. The stock app itself is never modified.
- **If it hangs or anything else goes wrong:** power-cycle the MPC. Pulling the card out while Melodee is running does not by itself bring the stock app back; power-cycle afterwards.
- Your projects stay on the card in the `Melodee` folder.

## What this build is and isn't

- **Unsigned:** it has no release signature, so Melodee's in-app updater refuses to install it. That check is unchanged. The built-in public key is the official one, so an official signed Melodee release may install over this build through the in-app updater, but that has not been tested. The safe way to move to an official release is to uninstall this build and install the official ZIP.
- **Firmware 1.4 only:** the firmware 1.3 auto-start file (`autorun.check`) is left out on purpose. Nothing works around stock protections.
- **Kept intact, byte-for-byte as upstream Melodee:** the firmware check, the SHA-256 checks of the core files, the self-test before takeover, the update signature check and the automatic return to the stock app.
- **Private:** Melodee's boot art is all-rights-reserved and must not be redistributed publicly.
- **Testing:** built and tested on a computer under ARM64 emulation; **not yet run on a physical MPC Sample**.
- **The `README.txt` inside the package** is upstream Melodee's general readme. Where it differs, this guide wins: firmware 1.3.0.12 is not supported by this build. Do not report problems with this build to the upstream Melodee issue tracker; it is not their release.
