"""Test-environment shims loaded automatically via PYTHONPATH=/opt/melodee-shim.

Environment variables (both opt-in):
  MELODEE_SPOOF_MACHINE
      Non-empty arch string (e.g. "aarch64") returned by os.uname().machine,
      platform.uname().machine, platform.machine(), and sysconfig.get_platform().
  MELODEE_TIMEOUT_SCALE
      Positive finite float (> 0, != 1) multiplying positive numeric timeouts
      passed to subprocess.run(), Popen.communicate(), and Popen.wait().
      Non-numeric, None, bool, and <= 0 timeouts (e.g. poll timeout=0) are
      untouched. A thread-local re-entry counter ensures nested internal calls
      (run -> communicate -> wait) scale only once at the outermost entry.
"""

import functools
import math
import os
import platform
import subprocess
import threading


def _install_machine_spoof():
    spoof = os.environ.get("MELODEE_SPOOF_MACHINE", "").strip()
    if not spoof or getattr(os.uname, "_melodee_spoofed", False):
        return

    orig_uname = os.uname
    uname_type = type(orig_uname())

    @functools.wraps(orig_uname)
    def spoofed_uname():
        u = orig_uname()
        return uname_type((u.sysname, u.nodename, u.release, u.version, spoof))

    spoofed_uname._melodee_spoofed = True
    os.uname = spoofed_uname
    if hasattr(platform, "_uname_cache"):
        platform._uname_cache = None
    platform.machine = lambda: spoof


def _parse_timeout_scale():
    raw = os.environ.get("MELODEE_TIMEOUT_SCALE", "").strip()
    if not raw:
        return None
    try:
        val = float(raw)
    except ValueError:
        return None
    if not math.isfinite(val) or val <= 0.0 or val == 1.0:
        return None
    return val


def _scale_timeout(timeout, scale):
    if (
        timeout is not None
        and not isinstance(timeout, bool)
        and isinstance(timeout, (int, float))
        and timeout > 0
    ):
        return timeout * scale
    return timeout


def _install_timeout_scale():
    scale = _parse_timeout_scale()
    if scale is None or getattr(subprocess.run, "_melodee_timeout_scaled", False):
        return

    state = threading.local()
    orig_run = subprocess.run
    orig_communicate = subprocess.Popen.communicate
    orig_wait = subprocess.Popen.wait

    @functools.wraps(orig_run)
    def scaled_run(*popenargs, **kwargs):
        depth = getattr(state, "depth", 0)
        if depth == 0 and "timeout" in kwargs:
            kwargs["timeout"] = _scale_timeout(kwargs["timeout"], scale)
        state.depth = depth + 1
        try:
            return orig_run(*popenargs, **kwargs)
        finally:
            state.depth = depth

    @functools.wraps(orig_communicate)
    def scaled_communicate(self, input=None, timeout=None):
        depth = getattr(state, "depth", 0)
        if depth == 0:
            timeout = _scale_timeout(timeout, scale)
        state.depth = depth + 1
        try:
            return orig_communicate(self, input=input, timeout=timeout)
        finally:
            state.depth = depth

    @functools.wraps(orig_wait)
    def scaled_wait(self, timeout=None):
        depth = getattr(state, "depth", 0)
        if depth == 0:
            timeout = _scale_timeout(timeout, scale)
        state.depth = depth + 1
        try:
            return orig_wait(self, timeout=timeout)
        finally:
            state.depth = depth

    scaled_run._melodee_timeout_scaled = True
    subprocess.run = scaled_run
    subprocess.Popen.communicate = scaled_communicate
    subprocess.Popen.wait = scaled_wait


_install_machine_spoof()
_install_timeout_scale()
