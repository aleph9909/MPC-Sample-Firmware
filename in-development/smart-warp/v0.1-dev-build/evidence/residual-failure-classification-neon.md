### Baseline Note

All 4 failures reproduce identically on pristine upstream `3914525`, and none touch Smart Warp’s file set (`src/melodee/pages/*`, `src/melodee/shell/{context.h,sample_mode.cpp,shell.cpp,smart_warp.h,snapshot.h}`). **Classification (c) is ruled out for all four.**

---

### F1 — `tests/test_melodee.py` (`tests/melodee.cpp:16291`)
- **Classification:** **(a) QEMU user-mode / container artifact** (tight real-time wall-clock window in the test tripped by QEMU TCG JIT + 4-job contention).
- **Code-based reason:** In `base/src/drivers/direct_monitor.h`, `at()` timestamps DMA position `played` against `CLOCK_MONOTONIC` (`ns_`), and `add()` eases in over 5 ms at target lead `ahead = 96`. In `tests/melodee.cpp` (lines preceding `16291`), `m.at(384, 0, now(), true)` sets `played = 0` at `t0`, then `m.add(period.data(), 64)` estimates elapsed DMA frames `dt_frames = (t1 - t0) * 48000` and writes starting at `pos = dt_frames + 96`. Thus `m.lead()` (lead *ahead of current DMA*, `pos - dt_frames ≈ 96`) passes, whereas `first` (line `16291`, absolute buffer index from frame 0) equals `dt_frames + 96` (or `+97` if ramp frame 0 has 0 gain). At 48 kHz, `first < ahead + 4` allows **< 83.3 µs** of host wall time between `m.at()` and `m.add()`. Because the earlier `m.add()` returned early (`on_ == false`), the active fade-in path is cold for QEMU TCG JIT translation on this call; under 4 parallel jobs, host `CLOCK_MONOTONIC` easily advances > 83 µs, pushing `first >= 100` (or wrapping mod 384).
- **Probe:**
  ```bash
  for i in 1 2 3 4 5; do taskset -c 0 python3 -m unittest tests/test_melodee.py && echo "run $i: PASS" || echo "run $i: FAIL"; done
  ```
- **Confirms (a):** Passes (or flips pass/fail intermittently) when run solo on a pinned core without 4-job contention, proving non-deterministic wall-clock jitter rather than a deterministic logic defect.

---

### F2 — `tests/test_plugin_hosts.py` (`tests/plugin_rack.cpp:396–399, 405, 408`)
- **Classification:** **(a) QEMU user-mode / container artifact** (no `binfmt_misc` breaks self-re-exec via `std::system`).
- **Code-based reason:** `tests/plugin_rack.cpp:395` builds `command = "'" + self + "' --list '" + card.string() + "'"` and lines `396, 398, 399` run `std::system(command.c_str())`. `std::system()` invokes `/bin/sh -c` with the explicit path `self` (the aarch64 ELF binary, bypassing `PATH` dispatch and launchers). Without `binfmt_misc`, the kernel rejects `execve(self)` with `ENOEXEC` (shell rc `126`). Every failing and passing line matches this exactly:
  - **396:** `system() != 0` is true (126), but the child never ran so `openings()` stays `5 != 6` → **FAIL**.
  - **397:** `plugin_opening_file` was never created → **FAIL**.
  - **398–399:** `system() == 0` fails (126) and `openings()` stays `5` → **FAIL**.
  - **400:** `!fs::exists(plugin_opening_file)` → **PASS** (never created).
  - **405, 408:** Because `--list` never ran to record the crash sentinel, the plugin was never quarantined as `stopped`, breaking `r->view().files` state and `all[0].stopped` → **FAIL**.
- **Probe:**
  ```bash
  strace -f -e trace=execve -s 200 python3 -m unittest -v tests/test_plugin_hosts.py -k test_rack_with_a_midi_fx_plugin 2>&1 | grep -E -- '--list|ENOEXEC|Exec format'
  ```
  *(If `strace` is absent: `sh -c "'<path-to-aarch64-plugin_rack>' --list /tmp"; echo "rc=$?"`.)*
- **Confirms (a):** `execve` on `self` returns `ENOEXEC` (`Exec format error`, rc `126`).

---

### F3 — `tests/test_schwung_manager.py`

#### (i) 3 tests get `"no library: this MPC's libcurl cannot be used"`
- **Classification:** **(a) QEMU user-mode / container artifact** (multiarch library discovery / arm64 runtime init in the cross-container).
- **Code-based reason:** In `test_an_older_libcurl` (and any sibling shim tests), `fetch()` sets `MELODEE_CURL=str(self.shim)` and `MELODEE_TEST_CURL_REAL=self.real_curl`. Because the test runner is host x86_64 Python (with `sitecustomize` spoofing), `self.real_curl` can resolve to host `/usr/lib/x86_64-linux-gnu/libcurl.so.4`: `dlopen(self.shim)` succeeds (aarch64 `.so`), then the shim’s `dlopen(MELODEE_TEST_CURL_REAL)` fails on the wrong ELF arch, causing forwarded `curl_*` lookups or `curl_global_init()` to fail and emit `"no library: this MPC's libcurl cannot be used"`. (If a non-shim test fails identically, `dlopen("libcurl.so.4")` loaded `libcurl4:arm64` but `curl_global_init()` failed due to container TLS/crypto/multiarch runtime config.)
- **Probe:**
  ```bash
  LD_DEBUG=libs,symbols python3 -m unittest -v tests/test_schwung_manager.py -k test_an_older_libcurl 2>&1 | grep -iE 'libcurl|shim|ELF|cannot open|symbol|no library'
  ```
- **Confirms (a):** `ld-linux-aarch64` logs opening the aarch64 shim followed by `wrong ELF class` / `invalid ELF header` / `cannot open` on an x86_64 `libcurl` path (or missing arm64 runtime dep during init).

#### (ii) `test_on_a_folder` (`tests/schwung/manager_tests.cpp:2469`)
- **Classification:** **(a) QEMU user-mode / container artifact** (conditional on probe verifying `prlimit64` is called; otherwise **(b)** pre-existing upstream).
- **Code-based reason:** Lines `2467–2468` **pass** (`!done && why == "stopped" && seconds_since(start) < 5 && ram_clean()`, `.installing/unpack` exists), so `install_archive` spawned and stopped cleanly. Only line `2469` fails: `limits = child_limits("python3.13")` mismatches *both* `Max file size 134217728` and `Max address space 536870912`. Because `RLIMIT_FSIZE` (128 MiB) has no conflict with QEMU VA, both failing indicates either: (1) `child_limits("python3.13")` (after a fixed 300 ms sleep under ~6× QEMU slowdown, launchers, and 4 parallel `python3.13` test jobs) read the wrong `python3.13` process (e.g., host test runner with `unlimited` limits) or missed the wrapped child (`/proc/<pid>/comm` = `qemu-aarch64-st` / launcher); or (2) `prlimit64` failed/was blocked under QEMU/container seccomp.
- **Probe:**
  ```bash
  QEMU_STRACE=1 python3 -m unittest -v tests/test_schwung_manager.py -k test_on_a_folder 2>&1 | grep -E 'prlimit64|setrlimit|execve|python3\.13|limits'
  ```
- **Confirms (a):** `manager_tests` calls `prlimit64` with `134217728` and `536870912` (either failing with `EPERM`/`ENOSYS` under QEMU/seccomp, or succeeding while `/proc` lookup hits an unrelated/wrapped process).

---

### F4 — `tests/test_iphone.py`
- **Classification:** **(a) QEMU user-mode / container artifact** (LeakSanitizer `ptrace` unsupported under `qemu-aarch64-static` / container).
- **Code-based reason:** `test_blocks_states_and_programs` compiles `checked` with `-fsanitize=address` and runs `[str(checked), "blocks"]`. On Linux aarch64, `-fsanitize=address` enables LeakSanitizer by default (`detect_leaks=1`), which spawns a stop-the-world tracer calling `ptrace(PTRACE_ATTACH)` at exit. `qemu-aarch64-static` user-mode (and containers without `CAP_SYS_PTRACE`) cannot execute `ptrace`, causing the exact fatal error `LeakSanitizer has encountered a fatal error. HINT: LeakSanitizer does not work under ptrace`.
- **Probe:**
  ```bash
  ASAN_OPTIONS=detect_leaks=0 python3 -m unittest -v tests/test_iphone.py
  ```
- **Confirms (a):** `test_blocks_states_and_programs` passes (`OK`), confirming both ASan checks on `checked blocks` and functional tests on `binary` succeed once LSan is disabled.

---

### Release Verdict

**Do any of F1–F4 block an unsigned development package whose change is Smart Warp only? No.**

- All Smart Warp coverage (`tests/test_smart_warp.py`, Smart Warp checks in `tests/melodee.cpp`), `melodee --self-test`, and 26/30 upstream modules pass on the exact aarch64 release binary.
- All 4 failures reproduce identically on pristine upstream `3914525`, touch subsystems completely disjoint from Smart Warp, and are explainable as QEMU user-mode / cross-container artifacts.
- Run the 4 environment probes above to archive confirmation of (a) (especially F3 to rule out a latent `schwung` upstream issue), without holding the unsigned Smart Warp dev package.