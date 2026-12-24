# MPCwarp (Smart Warp) for the MPC Sample — test version

[← Back to the main page](../README.md) (also has the Robot-16 vocoder)

> ⚠️ **Test version. Nobody has tried it on a real MPC Sample yet. You'd be one of the first.**
> It can't damage your MPC (see [Is it safe?](#is-it-safe)), but back up your SD card first and don't
> rely on it for a show.

**Download:** [MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip](https://github.com/aleph9909/MPC-Sample-Firmware/releases/download/mpcwarp-v1.0.1-mpcwarp.0.1/MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip)
(about 150 MB, free) · [release page](https://github.com/aleph9909/MPC-Sample-Firmware/releases/tag/mpcwarp-v1.0.1-mpcwarp.0.1)

## What is this, in plain words?

Your MPC Sample normally runs Akai's own software. **MPCwarp** is a free, unofficial app that runs **from the SD
card**, in place of Akai's software, and turns the MPC Sample into a bigger groovebox. It doesn't change the MPC
itself: take the card out and your MPC is exactly as it was.

MPCwarp is **based on Melodee**, a free app by an independent developer (Kerem Kiliç), with one feature added,
called **Smart Warp**:

- **The problem:** drop a drum loop or a sample loop into a project at a different tempo and it usually gets sped up
  or slowed down like a tape. That changes the pitch, so it sounds like a chipmunk or comes out deep and slow. It can
  also land at half or double the speed you wanted.
- **Smart Warp fixes that with one button press (FIT LOOP).** It makes the loop fit your project's tempo **without
  changing its pitch**. It also figures out the most natural fit, for example treating a slow loop as half-time
  rather than stretching it twice as far.

Everything else (tracks, kits, plug-ins, patterns, song, looper, mixer, effects) is Melodee's, unchanged.

## What you need

- An **Akai MPC Sample** with firmware version **1.4.0.7 or 1.4.0.8** (Akai's own software version).
  - Any other version won't work: MPCwarp simply refuses to start and your MPC keeps working normally.
  - If you're on a different version, update or change it with Akai's official tools first.
- The **microSD card** you use in the MPC. **Back up everything on it to your computer before you start.**
- A **Mac or Windows computer**, plus either:
  - a USB-C cable, to connect the MPC to the computer, or
  - an SD card reader.
- About **160 MB** of free space on the SD card.

## Step 1 — Download the file

Download **[MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip](https://github.com/aleph9909/MPC-Sample-Firmware/releases/download/mpcwarp-v1.0.1-mpcwarp.0.1/MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip)**
(about 150 MB). It's also on the
[release page](https://github.com/aleph9909/MPC-Sample-Firmware/releases/tag/mpcwarp-v1.0.1-mpcwarp.0.1).

**Optional but recommended: check the file isn't damaged.** This "fingerprint" should match exactly:
`42ddd23185a9e50c2db57fa4b078e3c5c7e43a928465c86a683f6af00a0c5ee4`

- **Windows:** open Command Prompt in your Downloads folder and run
  `certutil -hashfile MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip SHA256`
- **Mac:** open Terminal and run
  `shasum -a 256 ~/Downloads/MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip`

If it doesn't match, download it again.

## Step 2 — Unzip it

- **Windows:** right-click the ZIP → **Extract All…** → **Extract**.
- **Mac:** double-click the ZIP.

You get a folder. Inside it are exactly **two things** you need:

- a folder called **`autorun`**
- a file called **`autorun.sh`**

Don't open, rename or change anything inside them. If even one important file changes, MPCwarp refuses to start.
That's a safety check.

## Step 3 — Turn on Developer Mode on the MPC (one time only)

On the MPC Sample, in Akai's software:

1. Go to the settings and find the **DEV ENHANCEMENTS (BETA)** page. On the MPC Sample this section is under
   **MIDI Config**.
2. Turn it **on** (this is Developer Mode).

This lets the MPC offer to start apps from the SD card. Without it, nothing happens at power-on.

## Step 4 — Copy the two items onto the SD card

1. Put the SD card in your computer. Either:
   - take it out of the MPC and use a card reader, or
   - connect the MPC with USB and, from the **Project** screen, enter **SD Card Access** mode. The card then shows
     up as a drive on your computer.
2. Open the SD card on your computer and look at its **top level** (the first thing you see when you open the card,
   not inside any folder).
3. **If there's already a folder called `autorun` or a file called `autorun.sh` there** (other mods use them), move
   them to your computer for safekeeping. The new ones replace them.
4. **Copy the `autorun` folder and the `autorun.sh` file** to the top level of the card. Copy them, don't drag only
   part of the folder. The copy takes a minute or two because the folder is big.

   Your card should look like this afterwards (other folders you already had stay as they are):

   ```
   SD card/
   ├── autorun/
   │   ├── autorun.sh
   │   └── melodee/
   ├── autorun.sh
   └── (your other folders and files)
   ```

   (The inner folder is still called `melodee`. That's expected: MPCwarp is built on Melodee.)

5. **Eject the card on your computer first** (Windows: "Eject"; Mac: drag it to the Trash/Eject). Then take the card
   out, or exit **SD Card Access** mode on the MPC. If you skip ejecting, the copy can end up incomplete.

## Step 5 — Start it

1. Put the card in the MPC (if it's out) and **switch the MPC off and on**.
2. Akai's software starts first as usual. After a moment it **asks whether to run the script on the SD card**.
3. Press **Yes**.
4. MPCwarp checks its files, runs a quick self-test, shows the **MPCwarp** start screen, and after a few seconds
   **takes over the screen** with a new project.

The MPC asks this **every time you switch it on with the card in**: press **Yes** to use MPCwarp, or **No** to use
Akai's normal software.

## Step 6 — Use Smart Warp (FIT LOOP)

1. **Load a loop onto a pad:**
   - select track 1 (hold **PAD BANK**, press pad 1);
   - turn the big knob (the encoder) to **Drum** and push it, then push it on **Card**;
   - browse to your loop file, hit the pad you want, and push the encoder on the file.
2. **Trim it to the loop:** press **SAMPLE** and use the **TRIM** page (**K1** start, **K2** end) so the sample is
   exactly one loop.
3. **Go to the TUNE page:** press **B1** until **TUNE** is shown.
4. Press **SHIFT + B3** so the screen shows **KIT STRETCH**. This is what keeps the pitch. In **KIT PITCH** it
   would change pitch like before.
5. Hold **SHIFT** and press **B2 (FIT LOOP)**. Done: the loop now follows your project's tempo at its original pitch.
   - The knob display shows how it was fitted, e.g. **8 beats** at **93%** speed.
   - If MPCwarp had to guess, it shows **Est.**: listen, and if it sounds wrong, set the number of beats yourself
     with **SHIFT + K3**.
   - **SHIFT + −** undoes the fit; **SHIFT + +** redoes it. Your sample file itself is never changed.
   - If you change the tempo later, the loop keeps following it.

If a page or button from these steps isn't there, MPCwarp is in its simple mode: press **SHIFT + Pad 8** and turn
**K1 (FEATURES)** to **Full**. For everything else, Melodee's own
[quickstart](https://github.com/keremimo/melodee-sample/blob/main/docs/QUICKSTART.md) and
[user guide](https://github.com/keremimo/melodee-sample/blob/main/docs/GUIDE.md) apply.

## Going back to Akai's normal software

- **For now:** while MPCwarp is running, press **Power** briefly, then **B3 (MPC APP)** on the exit screen.
  MPCwarp saves your project and Akai's software comes back until the next time you switch on.
- **At switch-on:** press **No** when it asks about the SD card script, or switch on without the card.
- **Remove it completely:** put the card in your computer and delete the **`autorun`** folder and the **`autorun.sh`**
  file from the top level. Put back anything you moved away in Step 4. Your projects stay in the `Melodee` folder on
  the card (the same folder Melodee uses, so projects work in both).

## If something goes wrong

- **Nothing happens at switch-on / no question about the SD card:**
  - check that Developer Mode is on (Step 3);
  - check that `autorun` and `autorun.sh` are at the **top level** of the card, not inside another folder;
  - check that the firmware is 1.4.0.7 or 1.4.0.8.
- **You pressed Yes but Akai's software stays:** MPCwarp found a problem and stayed out of the way. Usually the copy
  is incomplete or a file was changed. Delete both items from the card and copy them again from a fresh unzip.
- **It freezes or crashes:**
  - switch the MPC off and on, and press **No** to get Akai's software;
  - a crash report is saved in `Melodee/Crashes` on the card.
- **Pulling the card out while MPCwarp runs** doesn't bring Akai's software back by itself. Switch the MPC off and on.
- **Report problems [here](https://github.com/aleph9909/MPC-Sample-Firmware/issues), not to Melodee's developer.**
  MPCwarp is not their release. Say what you pressed, what you saw, and include any crash report.

## Is it safe?

- **Nothing on the MPC itself is changed.** MPCwarp only runs from the SD card. Akai's software is never modified.
  Remove the card (or press No) and the MPC is exactly as before.
- **It only takes over if everything checks out:** the right firmware, untouched core files and a passing self-test.
  Otherwise Akai's software just keeps running. When MPCwarp exits or crashes, Akai's software is started again
  automatically.
- **Test version:** it passed Melodee's own tests on a computer that imitates the MPC's processor, and two
  independent reviews. It has **not been run on a real MPC Sample yet**, so back up your card, and please report how
  it goes.
- **Unsigned:** MPCwarp isn't an official Melodee release, so the built-in updater won't install MPCwarp packages. To
  update MPCwarp, remove it and install the new ZIP by hand. The updater still accepts official Melodee releases;
  installing one replaces MPCwarp with Melodee (not tested).
- Firmware 1.3.0.12 is **not** supported by this version.

---

## For developers and the curious

Technical details. Regular users can stop reading here.

| | |
|---|---|
| Package | `MPCwarp-MPC-Sample-v1.0.1-mpcwarp.0.1.zip`, 157,255,127 bytes, 78 files |
| SHA-256 | `42ddd23185a9e50c2db57fa4b078e3c5c7e43a928465c86a683f6af00a0c5ee4` |
| Complete source | `MPCwarp-v1.0.1-mpcwarp.0.1-source.tar.gz` on the release page, SHA-256 `0129ffdb739e9f8334de31fbecc1af5c350257183a93acc6a785df00b90946fb` |
| Version | `v1.0.1-mpcwarp.0.1`, source commit `a2f00f2736a0` on upstream Melodee `3914525`; binary SHA-256 `a0e2d419…` (unstripped) |
| Target | MPC Sample stock firmware 1.4.0.7 / 1.4.0.8, Developer Mode, top-level `autorun.sh` prompt |
| Signing | Unsigned (no `RELEASE.sha256.sig`); no keys generated; embedded public key unchanged |

**What happens at start:**

1. The top-level `autorun.sh` runs `autorun/autorun.sh`, which runs `sd-boot.sh` and then `sd-worker.sh`.
2. `sd-worker.sh` checks the stock-app digest and runs `sha256sum -c SHA256SUMS` over the 5 core files (binary, boot,
   worker, update and recovery scripts).
3. It copies the binary, the recovery script and the update script to RAM and verifies them, then runs
   `--self-test`.
4. Only then does it stop the stock app.
5. `restore-stock.sh` (`ExecStopPost`) restarts the stock app on any exit.

Other files are listed in `RELEASE.sha256` (all except itself and the top `autorun.sh`). All of these scripts are
byte-identical to upstream. `autorun.check`/`autorun.json` (firmware 1.3 auto-start) are deliberately omitted.

**What MPCwarp changes (beyond Smart Warp), per Melodee's licence terms:**

- **Name and attribution:**
  - The credits page says MPCwarp and carries "Based on Melodee by Kerem Kilic (Ellic Studio)" with the copyright
    line. The EFFECTS/TRACKS info rows were dropped to fit them.
  - The update screen's installed-version line and the screen reader say MPCwarp.
- **Art:**
  - New boot logo and backdrop: [`boot-art/`](boot-art/), applied with upstream `tools/boot_art.py`.
  - Melodee's boot art and wordmark are **not** in the binary, the package or the source archive.
- **Web page:**
  - `melodee.local` shows the MPCwarp wordmark and titles.
  - Every page has a footer with the attribution and a **Source code** link (AGPL-3.0 §13).
- **Kept for compatibility:** the card's `Melodee/` data folder, the `autorun/melodee` package folder, plug-in host
  names, `melodee.local`, and the update-target name.
- `MPCWARP-CHANGES.md` (in the package and the source) is the dated notice of modification.

**Verification:**

- **Smart Warp (unchanged since the hardware-test review):**
  - 26 of 30 upstream test modules pass under `qemu-aarch64`, including `test_smart_warp`.
  - The 4 failures are byte-identical on the unmodified upstream base and caused by emulation.
  - The post-checks pass, apart from failures that are identical on base.
  - The knob-text fix is patch 0003.
- **MPCwarp delta, on the exact shipped binary:**
  - build;
  - `--self-test`;
  - `--melodee-preview`: 604 pages, 0 text issues;
  - screen-reader check;
  - boot-art decode check: the embedded PNG is byte-identical to the input;
  - web bundle check 9/9;
  - upstream modules `test_web_server`, `test_release`, `test_notices`, `test_smart_warp`, `test_layout`,
    `test_page_access`.
- **Package:**
  - the independent verifier passes 22/22, including the absence of Melodee's boot art, the attribution, the full AGPL
    text and the modification notice;
  - an anonymous download from the release matches the SHA-256.
- **Independent reviews (Neon, separate sessions):**
  - Smart Warp: REJECT, then **APPROVE-FOR-HARDWARE-TEST**.
  - MPCwarp public release: REJECT (licence paperwork), then **APPROVE-FOR-PUBLIC-PRERELEASE**.

**In this folder:**

- [`package/`](package/): checksums and build receipt. `previous-private-dev-build/` holds the earlier private
  build's checksum.
- [`source-patches/`](source-patches/): `git am`-ready commits on upstream `3914525`.
  - 0001–0003: Smart Warp.
  - 0004–0008: MPCwarp.
  - The boot-art files and the deleted Melodee images are left out of the patches, so the patches don't carry
    Melodee's art. Regenerate the art with `python3 tools/boot_art.py boot-art/logo.png boot-art/backdrop.png`, and
    delete `docs/images/melodee-wordmark.png` and `docs/images/melodee-promo.png`. The source archive on the release
    page is the complete tree.
- [`evidence/`](evidence/): test logs, failure classification, provenance, MPCwarp checks, and every review round.
- [`tools/`](tools/):
  - the dev and public packagers (both reuse upstream `tools/make_release.py`) and the independent ZIP verifiers;
  - the source-archive script;
  - the art generators (`tools/mpcwarp/`);
  - the rootless, offline cross-build/QEMU kit (`tools/cross/`).
  - The public packager's boot-art probes come from `tools/derive-old-art-probes.sh`, run against a Melodee
    checkout, so no fragment of Melodee's art is published here.
- [`boot-art/`](boot-art/): MPCwarp's boot logo, backdrop, web wordmark and a preview.

**Licensing:**

- MPCwarp is a modified version of Melodee: Based on Melodee by Kerem Kilic (Ellic Studio), Copyright (C) 2026
  Kerem Kilic (Ellic Studio).
- It is free software under the GNU AGPL-3.0-only, with Melodee's additional terms (`NOTICE`).
- MPCwarp's own art: Copyright (C) 2026 the MPCwarp contributors, AGPL-3.0-only (Space Grotesk, SIL OFL 1.1).
- Not affiliated with or endorsed by inMusic/Akai or the Melodee developer.
