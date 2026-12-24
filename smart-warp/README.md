# Smart Warp for the MPC Sample — test version

[← Back to the main page](../README.md) (also has the Robot-16 vocoder)

> ⚠️ **Test version. Nobody has tried it on a real MPC Sample yet. You'd be one of the first.**
> It can't damage your MPC (see [Is it safe?](#is-it-safe)), but back up your SD card first and don't
> rely on it for a show.

## What is this, in plain words?

Your MPC Sample normally runs Akai's own software. **Melodee** is a free, unofficial replacement
app made by an independent developer (Kerem Kiliç). It runs **from the SD card**, in place of Akai's software,
and turns the MPC Sample into a bigger groovebox. It doesn't change the MPC itself: take the card out and your MPC is
exactly as it was.

This is Melodee with one extra feature added, called **Smart Warp**:

- **The problem:** drop a drum loop or a sample loop into a project at a different tempo and it usually gets sped up
  or slowed down like a tape. That changes the pitch, so it sounds like a chipmunk or comes out deep and slow. It can
  also land at half or double the speed you wanted.
- **Smart Warp fixes that with one button press (FIT LOOP).** It makes the loop fit your project's tempo **without
  changing its pitch**. It also figures out the most natural fit, for example treating a slow loop as half-time
  rather than stretching it twice as far.

## What you need

- An **Akai MPC Sample** with firmware version **1.4.0.7 or 1.4.0.8** (Akai's own software version).
  - Any other version won't work: Melodee simply refuses to start and your MPC keeps working normally.
  - If you're on a different version, update or change it with Akai's official tools first.
- The **microSD card** you use in the MPC. **Back up everything on it to your computer before you start.**
- A **Mac or Windows computer**, plus either:
  - a USB-C cable, to connect the MPC to the computer, or
  - an SD card reader.
- About **160 MB** of free space on the SD card.
- The package file (next section).

## Step 1 — Get the file

The file is **`Melodee-MPC-Sample-v1.0.1-smartwarp.0.1-smartwarp-dev-unsigned.zip`** (about 150 MB).

- **It is not public.** It's on this repository's
  [Releases page](https://github.com/aleph9909/MPC-Sample-Firmware/releases) as a *draft* named
  **"Smart Warp v0.1 dev build (private)"**. Only people the repository owner has added can see it.
- If you can't see it, **ask the repository owner for a copy**. Melodee's start-up logo is copyrighted and can't be
  shared publicly, which is why the file isn't posted openly.
- Don't pass the file around publicly.

**Optional but recommended: check the file isn't damaged.** This "fingerprint" should match exactly:
`a38744477246a437ee176c5a005d233f445ffd62f8dff3aab40be1df7b0face3`

- **Windows:** open Command Prompt in your Downloads folder and run
  `certutil -hashfile Melodee-MPC-Sample-v1.0.1-smartwarp.0.1-smartwarp-dev-unsigned.zip SHA256`
- **Mac:** open Terminal and run
  `shasum -a 256 ~/Downloads/Melodee-MPC-Sample-v1.0.1-smartwarp.0.1-smartwarp-dev-unsigned.zip`

If it doesn't match, download it again.

## Step 2 — Unzip it

- **Windows:** right-click the ZIP → **Extract All…** → **Extract**.
- **Mac:** double-click the ZIP.

You get a folder. Inside it are exactly **two things** you need:

- a folder called **`autorun`**
- a file called **`autorun.sh`**

Don't open, rename or change anything inside them. If even one file changes, Melodee refuses to start. That's a
safety check.

## Step 3 — Turn on Developer Mode on the MPC (one time only)

On the MPC Sample, in Akai's software:

1. Go to the settings and find the **DEV ENHANCEMENTS (BETA)** page. On the MPC Sample this section is under
   **MIDI Config**.
2. Turn it **on**. Melodee calls this Developer Mode.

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

5. **Eject the card on your computer first** (Windows: "Eject"; Mac: drag it to the Trash/Eject). Then take the card
   out, or exit **SD Card Access** mode on the MPC. If you skip ejecting, the copy can end up incomplete.

## Step 5 — Start it

1. Put the card in the MPC (if it's out) and **switch the MPC off and on**.
2. Akai's software starts first as usual. After a moment it **asks whether to run the script on the SD card**.
3. Press **Yes**.
4. Melodee checks its files, runs a quick self-test, and after a few seconds **takes over the screen** with a new
   project.

The MPC asks this **every time you switch it on with the card in**: press **Yes** to use Melodee, or **No** to use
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
   - If Melodee had to guess, it shows **Est.**: listen, and if it sounds wrong, set the number of beats yourself
     with **SHIFT + K3**.
   - **SHIFT + −** undoes the fit; **SHIFT + +** redoes it. Your sample file itself is never changed.
   - If you change the tempo later, the loop keeps following it.

If a page or button from these steps isn't there, Melodee is in its simple mode: press **SHIFT + Pad 8** and turn
**K1 (FEATURES)** to **Full**.

## Going back to Akai's normal software

- **For now:** while Melodee is running, press **Power** briefly, then **B3 (MPC APP)** on the exit screen.
  Melodee saves your project and Akai's software comes back until the next time you switch on.
- **At switch-on:** press **No** when it asks about the SD card script, or switch on without the card.
- **Remove it completely:** put the card in your computer and delete the **`autorun`** folder and the **`autorun.sh`**
  file from the top level. Put back anything you moved away in Step 4. Your Melodee projects stay in the
  `Melodee` folder on the card.

## If something goes wrong

- **Nothing happens at switch-on / no question about the SD card:**
  - check that Developer Mode is on (Step 3);
  - check that `autorun` and `autorun.sh` are at the **top level** of the card, not inside another folder;
  - check that the firmware is 1.4.0.7 or 1.4.0.8.
- **You pressed Yes but Akai's software stays:** Melodee found a problem and stayed out of the way. Usually the copy
  is incomplete or a file was changed. Delete both items from the card and copy them again from a fresh unzip.
- **It freezes or crashes:**
  - switch the MPC off and on, and press **No** to get Akai's software;
  - a crash report is saved in `Melodee/Crashes` on the card.
- **Pulling the card out while Melodee runs** doesn't bring Akai's software back by itself. Switch the MPC off and on.
- **Report problems to the owner of this repository, not to Melodee's developer.** This is an unofficial test
  version, not their release. Say what you pressed, what you saw, and include any crash report.

## Is it safe?

- **Nothing on the MPC itself is changed.** Melodee only runs from the SD card. Akai's software is never modified.
  Remove the card (or press No) and the MPC is exactly as before.
- **It only takes over if everything checks out:** the right firmware, untouched files and a passing self-test.
  Otherwise Akai's software just keeps running. When Melodee exits or crashes, Akai's software is started again
  automatically.
- **Test version:** it passed Melodee's own tests on a computer that imitates the MPC's processor, and an independent
  review. It has **not been run on a real MPC Sample yet**, so back up your card, and please report how it goes.
- **Unsigned:** this is not an official Melodee release, so Melodee's built-in updater won't install it. To move to
  an official Melodee release later, remove this one (see above) and install the official version the normal way.
- Firmware 1.3.0.12 is **not** supported by this version, even though Melodee's own `README.txt` inside the package
  lists it.

---

## For developers and the curious

Technical details. Regular users can stop reading here.

| | |
|---|---|
| Package | `Melodee-MPC-Sample-v1.0.1-smartwarp.0.1-smartwarp-dev-unsigned.zip`, 157,271,989 bytes, 77 files |
| SHA-256 | `a38744477246a437ee176c5a005d233f445ffd62f8dff3aab40be1df7b0face3` |
| Version | `v1.0.1-smartwarp.0.1`, source commit `d6f34ae47d0b` on upstream Melodee `3914525` |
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

**Verification:**

- **Build:** cross-compiled x86-64 to ARM64 (Debian bookworm toolchains; the official releases' ABI).
- **Upstream tests:** run under `qemu-aarch64` on the exact shipped binary.
  - 26 of 30 test modules pass, including `test_smart_warp`.
  - The 4 failures are byte-identical on the unmodified upstream base, caused by emulation: an 83 µs wall-clock
    window, a self-relaunch needing binfmt, an x86 libcurl picked up by a test shim, and LeakSanitizer under ptrace.
- **Upstream post-checks:**
  - monkey, preview and move-preview pass;
  - move-jobs and record-notes fail identically on the base binary (3/3 repeats).
- **Defect fixed:** upstream's `--melodee-preview` caught knob-text overflow (`11.2319%`). Fixed in patch 0003, with a
  regression test that fails on the old code.
- **Package:**
  - the independent verifier passes 15/15;
  - stripping the tested binary reproduces the shipped one exactly;
  - code changes are limited to `src/melodee/{pages,shell}/` and tests.
- **Independent review (Neon, separate session):**
  - round 1 REJECT over guide claims, then fixed;
  - round 2 **APPROVE-FOR-HARDWARE-TEST**.

**In this folder:**

- [`package/`](package/): checksum and build receipt.
- [`source-patches/`](source-patches/): three `git am`-ready commits on upstream `3914525`.
- [`evidence/`](evidence/): final test log, failure classification, provenance evidence and both review rounds.
- [`tools/`](tools/): the unsigned firmware-1.4 packager (reuses upstream `tools/make_release.py`), the independent ZIP
  verifier, and the rootless, offline cross-build/QEMU kit (`tools/cross/`).

**Licensing:** Melodee is © Kerem Kiliç (Ellic Studio), AGPL-3.0. This is a modified version, based on Melodee, and
the source patches are under AGPL-3.0. The boot art embedded in the binary is all-rights-reserved and must not be
publicly redistributed. Not affiliated with or endorsed by inMusic/Akai or the Melodee developer.
