# Smart Warp v0.1 on the MPC Sample

Private test guide for Melodee by Kerem Kiliç (Ellic Studio). Use a spare microSD card and copies of your projects and samples. This guide applies once a private ARM64 package has passed the upstream build and checks.

## Fit a loop

1. Select a kit pad with one sample. Set the start and end to one complete loop and open **TUNE** in Stage or the Sample page map.
2. Hold **SHIFT**. If B3 shows **KIT PITCH**, press **B3** to select **KIT STRETCH**. This affects the entire kit. **SHIFT + Pad 15** also switches the kit mode.
3. With **SHIFT** held, press **B2 (FIT LOOP)**. The K3 card shows Seq warp, the fitted beat count and playback speed. **93%** means the sample plays at 93% of its original speed with its pitch preserved. **Est.** means Melodee estimated a binary loop length. Listen and check the repeat against the metronome.
4. Turn **SHIFT + K3** to set **# BEATS** manually. Use **K3** to select the usual Warp settings. **SHIFT + B1** still tunes the pad. Use **SHIFT + −** to undo and **SHIFT + +** to redo. Each changed FIT LOOP and each TUNE kit-mode switch has its own undo step.

## Install and roll back

1. In the stock app, confirm firmware **1.3.0.12**, **1.4.0.7** or **1.4.0.8**. On firmware 1.4, turn on **Developer Mode** in **Settings → DEV ENHANCEMENTS (BETA)**.
2. Verify the private package against its supplied SHA-256. Back up the card and keep copies of any existing root `autorun/` and `autorun.sh`. Power off the MPC before removing the card.
3. Copy the verified package's `autorun/` directory and `autorun.sh` to the card root. Keep their contents and names as packaged. Put the card back and power on. On firmware 1.4, choose **Yes** when stock asks to run the card's autorun. Confirm the private development version on Credits.
4. To roll back, power off and remove the test card. Boot with the original card, or remove the test `autorun/` and `autorun.sh` from the card and restore the original copies if you want the earlier card setup. Keep `Melodee/` and your project and sample folders. To return to stock with a test card, leave its root autorun entries removed.

[Upstream Quickstart at the pinned revision](https://github.com/keremimo/melodee-sample/blob/3914525b5b3587eb549872248510c6f1ef267ec0/docs/QUICKSTART.md)

## Hardware checklist

All items are pending on a physical MPC Sample. Record the firmware, development version and result for each item.

- [ ] Open TUNE both ways. Confirm **FIT LOOP**, **KIT STRETCH / KIT PITCH**, the K3 beat count and speed, and notices are legible. Check **SHIFT + B1**, **K3**, **SHIFT + K3** and **SHIFT + Pad 15**.
- [ ] Fit a 3.2-second, four-beat 75 BPM loop at 140 BPM. Expect **8 beats**, about **93%** speed and **3.429 s**. Fit an eight-beat, 160 BPM loop at 85 BPM. Expect **4 beats**, about **106%** speed and **2.824 s**.
- [ ] With a pitched pulse loop and neutral tuning, compare against the original pitch and the metronome. Listen for clicks or gaps. Try both immediate retrigger and playback during a tempo change. Check One Shot, Note On and existing Loop settings.
- [ ] Check per-sequence BPM, a queued sequence change, song tempo and external MIDI clock. After fitting, change tempo and confirm the beat count stays fixed and the playback length follows the tempo.
- [ ] Check Pitch refusal, an estimate with no usable grid, and a manual correction. Try a silent or very short sample, a trimmed loop, a layered pad, an instrument, a frozen track, a missing sample and a sample still loading.
- [ ] Check two pads in the same kit. FIT LOOP should affect only the selected pad. Confirm repeated fitting at the same BPM produces one history entry when the second press makes no change. Undo and redo the fit and kit switch, then save and reopen a project copy.
- [ ] Check Basic and Full Melodee screens and the existing Purist workflow. Restore the previous card setup and verify stock or the prior Melodee starts as expected.
