#!/usr/bin/env python3
"""Build an unsigned, firmware-1.4-only Melodee Smart Warp SD-card dev package."""
import argparse, hashlib, importlib.util, json, re, stat, subprocess, sys, zipfile
from pathlib import Path, PurePosixPath

REMOVED_FILES = {
    "autorun/autorun.check": "Firmware 1.3.0.12 salted autorun digest; excluded from 1.4-only unsigned dev package.",
    "autorun/autorun.json": "Firmware 1.3.0.12 auto-launch manifest (askQuestion=false); excluded from 1.4-only package.",
}
RETAINED_CHECKS = [
    "autorun/melodee/SHA256SUMS preserved unchanged from collect() and every listed file digest re-verified",
    "autorun/melodee/RELEASE.sha256 generated via make_release.release_list() without signature (no .sig)",
    "make_release.scan() run on every packaged file",
    "base/install/top-autorun.sh unchanged at card root (firmware 1.4 Developer Mode + user Yes prompt required)",
    "autorun/autorun.sh unchanged from make_release.collect()",
    "sd-worker.sh stock-app digest check, sha256sum -c SHA256SUMS, RAM copy/re-verify, --self-test, and restore-stock.sh untouched",
    "in-app update signature verification (update.h / sd-update.sh) untouched; unsigned package is refused as an in-app update",
]

def require(condition: bool, message: str) -> None:
    if not condition:
        raise RuntimeError(message)

def sha256_hex(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()

def load_make_release(root: Path):
    script = root / "tools" / "make_release.py"
    require(script.is_file() and not script.is_symlink(), f"Missing regular file: {script}")
    spec = importlib.util.spec_from_file_location("melodee_upstream_make_release", script)
    require(spec is not None and spec.loader is not None, f"Cannot load module spec: {script}")
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    require(module.ROOT.resolve() == root, f"Upstream ROOT mismatch: {module.ROOT} != {root}")
    return module

def dev_notice(version: str, commit: str) -> bytes:
    return (
        f"Melodee Smart Warp v0.1 - Unsigned Development Build ({version}, commit {commit})\n\n"
        "NOTICE:\n"
        "- Unsigned development build of Melodee with Smart Warp v0.1.\n"
        "- Not an official Melodee release; NOT YET TESTED ON HARDWARE.\n"
        "- Target firmware: MPC Sample 1.4.0.7 / 1.4.0.8 with Developer Mode enabled only.\n"
        "- Not installable as an in-app update (RELEASE.sha256.sig intentionally omitted).\n"
        "- Private use only: Melodee boot art is all-rights-reserved and must not be redistributed publicly.\n"
        "- README.txt beside this file is upstream Melodee's general readme. For THIS build: firmware\n"
        "  1.3.0.12 is not supported (its auto-start file autorun.check is omitted), and problems must\n"
        "  not be reported to the upstream Melodee issue tracker.\n\n"
        "INSTALL:\n"
        "  Back up your SD card first. Move any existing top-level autorun/ folder and autorun.sh\n"
        "  aside, then copy this package's autorun/ folder and top-level autorun.sh to the card top.\n"
        "  Enable Developer Mode on firmware 1.4.0.7/1.4.0.8 and press Yes.\n\n"
        "UNINSTALL:\n"
        "  Delete the autorun/ folder and top-level autorun.sh from the SD card.\n\n"
        "RECOVERY:\n"
        "  When Melodee exits or crashes, restore-stock.sh (copied to RAM at start) restarts the\n"
        "  stock app. If it hangs, power-cycle the unit and press No, or start without the card.\n"
    ).encode("utf-8")

def validate_entry_name(name: str, top: str) -> None:
    require(bool(name) and "\x00" not in name and "\\" not in name, f"Invalid archive path: {name!r}")
    require(not name.startswith("/") and not PurePosixPath(name).is_absolute(), f"Absolute path refused: {name!r}")
    require(not name.endswith("/"), f"Directory entry refused: {name!r}")
    require(all(p not in ("", ".", "..") for p in name.split("/")), f"Unsafe path component: {name!r}")
    require(name == top or name.startswith("autorun/"), f"Path outside autorun/ refused: {name!r}")

def verify_sha256sums(files: dict[str, bytes], package: str) -> list[str]:
    sums_key = f"{package}/SHA256SUMS"
    require(sums_key in files, f"Missing {sums_key}")
    lines = [ln for ln in files[sums_key].decode("utf-8").splitlines() if ln]
    require(bool(lines), f"{sums_key} is empty")
    verified: list[str] = []
    for ln in lines:
        m = re.fullmatch(r"([0-9a-f]{64}) [ *](.+)", ln)
        require(m is not None, f"Malformed SHA256SUMS line: {ln!r}")
        expected_digest, rel = m.group(1), m.group(2)
        target = f"{package}/{rel}"
        require(target in files, f"SHA256SUMS lists missing file: {target}")
        require(sha256_hex(files[target]) == expected_digest, f"SHA256SUMS digest mismatch: {target}")
        verified.append(rel)
    require(len(verified) == len(set(verified)), "Duplicate entries in SHA256SUMS")
    require("sample-base" in verified and "restore-stock.sh" in verified,
            "SHA256SUMS must cover sample-base and restore-stock.sh")
    return verified

def verify_zip(zip_path: Path, expected: dict[str, bytes], top: str) -> None:
    with zipfile.ZipFile(zip_path, "r") as zf:
        infos = zf.infolist()
        names = [info.filename for info in infos]
        require(len(names) == len(set(names)), "Duplicate entries in zip")
        require(set(names) == set(expected), "Zip entries do not match expected file set")
        for info in infos:
            validate_entry_name(info.filename, top)
            mode = info.external_attr >> 16
            require(not stat.S_ISLNK(mode) and stat.S_ISREG(mode), f"Symlink/non-regular zip entry: {info.filename!r}")
            require(zf.read(info.filename) == expected[info.filename], f"Zip payload mismatch: {info.filename!r}")

def build_package(root: Path, version: str, out_dir: Path) -> tuple[Path, Path, Path, dict]:
    mr = load_make_release(root)
    require(mr.TOP == "autorun.sh", f"Unexpected upstream TOP: {mr.TOP!r}")
    require(mr.VERSION.fullmatch(version) is not None, f"Invalid version: {version!r}")
    binary = root / "build" / "melodee.release"
    top_src = root / "base" / "install" / "top-autorun.sh"
    require(binary.is_file() and not binary.is_symlink(), f"Missing regular binary: {binary}")
    require(top_src.is_file() and not top_src.is_symlink(), f"Missing regular file: {top_src}")
    commit = mr.git("rev-parse", "--short=12", "HEAD")
    timestamp = int(mr.git("log", "-1", "--format=%ct"))
    dirty = bool(mr.git("status", "--porcelain"))
    files = dict(mr.collect(binary=binary, version=version, commit=commit))

    orig_autorun_sh = files.get("autorun/autorun.sh")
    orig_sha256sums = files.get(f"{mr.PACKAGE}/SHA256SUMS")
    require(orig_autorun_sh is not None and orig_sha256sums is not None, "collect() missing core files")
    for removed in REMOVED_FILES:
        files.pop(removed, None)
        require(removed not in files, f"Refusing to ship {removed}")

    dev_path = f"{mr.PACKAGE}/DEVELOPMENT.txt"
    files[dev_path] = dev_notice(version, commit)
    require(files.get(mr.TOP) == top_src.read_bytes(), "Top autorun.sh differs from base/install/top-autorun.sh")
    require(files.get("autorun/autorun.sh") == orig_autorun_sh, "autorun/autorun.sh was modified")
    if hasattr(mr, "autorun_script"):
        require(files["autorun/autorun.sh"] == mr.autorun_script(version).encode(),
                "autorun/autorun.sh differs from autorun_script()")
    require(files[f"{mr.PACKAGE}/SHA256SUMS"] == orig_sha256sums, "SHA256SUMS must stay collect()'s exact bytes")
    verified_sums = verify_sha256sums(files, mr.PACKAGE)
    require("DEVELOPMENT.txt" not in verified_sums, "DEVELOPMENT.txt must not be in SHA256SUMS")

    sig_path = mr.LIST + ".sig"
    files[mr.LIST] = mr.release_list(files)
    release_text = files[mr.LIST].decode("utf-8")
    require(sig_path not in files and not any(p.endswith(".sig") for p in files), "Signature file refused")
    require(f"{sha256_hex(files[dev_path])}  {dev_path}\n" in release_text, "DEVELOPMENT.txt missing from RELEASE.sha256")
    for removed in REMOVED_FILES:
        require(removed not in release_text, f"Removed file listed in RELEASE.sha256: {removed}")
    for name, data in sorted(files.items()):
        validate_entry_name(name, mr.TOP)
        mr.scan(name, data)

    out_dir.mkdir(parents=True, exist_ok=True)
    zip_path = out_dir / f"Melodee-MPC-Sample-{version}-smartwarp-dev-unsigned.zip"
    mr.write_zip(files, zip_path, timestamp)
    verify_zip(zip_path, files, mr.TOP)

    zip_sha256 = sha256_hex(zip_path.read_bytes())
    binary_sha256 = sha256_hex(binary.read_bytes())
    require(sha256_hex(files[f"{mr.PACKAGE}/sample-base"]) == binary_sha256, "Packaged binary digest mismatch")
    sha_path = zip_path.with_name(zip_path.name + ".sha256")
    sha_path.write_text(f"{zip_sha256}  {zip_path.name}\n", encoding="utf-8")

    receipt = {
        "package": zip_path.name, "version": version, "commit": commit, "commit_timestamp": timestamp,
        "git_dirty": dirty, "unsigned": True, "target_firmware": ["1.4.0.7", "1.4.0.8"],
        "zip_sha256": zip_sha256, "zip_size_bytes": zip_path.stat().st_size, "file_count": len(files),
        "binary_sha256": binary_sha256, "sha256sums_entries": verified_sums,
        "upstream_checks_retained": RETAINED_CHECKS, "removed_files": REMOVED_FILES,
        "omitted_files": {sig_path: "Unsigned dev build: no signing key read and sign() never called."},
        "added_files": {dev_path: "Unsigned Smart Warp v0.1 dev notice; listed in RELEASE.sha256 only."},
    }
    receipt_path = zip_path.with_name(zip_path.stem + ".receipt.json")
    receipt_path.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    return zip_path, sha_path, receipt_path, receipt

def main() -> None:
    parser = argparse.ArgumentParser(description="Build unsigned Melodee Smart Warp firmware-1.4 dev SD package.")
    parser.add_argument("--root", type=Path, required=True, help="Path to Melodee source tree")
    parser.add_argument("--version", required=True, help="Version matching upstream VERSION (e.g. v0.1.0-alpha.1)")
    parser.add_argument("--out", type=Path, required=True, help="Output directory for zip, .sha256, and receipt JSON")
    args = parser.parse_args()
    zip_path, sha_path, receipt_path, receipt = build_package(args.root.resolve(), args.version, args.out.resolve())
    print(f"Wrote {zip_path} ({receipt['zip_size_bytes'] // 1024} KiB, {receipt['file_count']} files)")
    print(f"SHA256: {receipt['zip_sha256']} ({sha_path.name})")
    print(f"Receipt: {receipt_path}")

if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, ValueError, OSError, subprocess.CalledProcessError) as err:
        raise SystemExit(f"ERROR: {err}")
