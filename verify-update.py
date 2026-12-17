"""Run published builds with a disposable profile against TV Time's live update feed."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tarfile
import tempfile
import time
import zipfile

PLATFORM = {
    "darwin": ("tv-time-macos-arm64.zip", "TV Time.app/Contents/MacOS/tv-time"),
    "win32": ("tv-time-windows-x86_64.zip", "tv-time.exe"),
    "linux": ("tv-time-linux-x86_64.tar.gz", "tv-time"),
}


def version(tag):
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
        raise ValueError("Use a stable version tag")
    return tuple(map(int, tag[1:].split(".")))


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def get(url, out):
    subprocess.run(["curl", "--proto", "=https", "-fsSL", "--retry", "3",
                    "--max-time", "120", url, "-o", str(out)], check=True)


def unpack(tag, work, key):
    filename, binary = PLATFORM[sys.platform]
    base = work / tag
    base.mkdir()
    url = f"https://github.com/tv-time-app/tv-time/releases/download/{tag}/{filename}"
    archive = base / filename
    get(url, archive)
    get(url + ".sig", base / "signature")
    message = f"{tag} {filename} {digest(archive)}"
    (base / "message").write_bytes(message.encode())
    subprocess.run(["openssl", "pkeyutl", "-verify", "-pubin", "-keyform", "DER",
                    "-inkey", str(key), "-rawin", "-in", "message", "-sigfile",
                    "signature"], cwd=base, check=True)
    exe = base / binary
    if sys.platform == "darwin":
        subprocess.run(["ditto", "-x", "-k", str(archive), str(base)], check=True)
    elif sys.platform == "win32":
        with zipfile.ZipFile(archive) as payload:
            exe.write_bytes(payload.read(binary))
    else:
        with tarfile.open(archive) as payload:
            exe.write_bytes(payload.extractfile("./tv-time").read())
        exe.chmod(0o755)
    return exe


def launch(exe, profile, expected=None):
    env = dict(os.environ, TV_TIME_DATA_DIR=str(profile), ICED_BACKEND="tiny-skia")
    proc = subprocess.Popen([str(exe)], cwd=exe.parent, env=env)
    try:
        deadline = time.monotonic() + (120 if expected else 8)
        while time.monotonic() < deadline:
            if proc.poll() is not None:
                raise RuntimeError(f"Desktop exited early with status {proc.returncode}")
            if expected:
                try:
                    if digest(exe) == expected:
                        return
                except (FileNotFoundError, PermissionError):
                    pass  # The running Windows binary is being swapped.
            time.sleep(1)
        if expected:
            raise RuntimeError("Installed executable did not change to the expected version")
        if not (profile / "library.lock").is_file():
            raise RuntimeError("New build did not open the test profile")
    finally:
        if proc.poll() is None:
            proc.terminate()
            try:
                proc.wait(timeout=10)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()


def check(previous, latest, public_key, work):
    if version(previous) >= version(latest):
        raise ValueError("The target must be newer")
    key = work / "key.der"
    key.write_bytes(bytes.fromhex("302a300506032b6570032100") + Path(public_key).read_bytes())
    exe = unpack(previous, work, key)
    target = unpack(latest, work, key)
    expected = digest(target)
    if digest(exe) == expected:
        raise RuntimeError("The two releases have identical executables")
    profile = work / "profile"
    profile.mkdir()
    (profile / "welcome.done").touch()
    (profile / "desktop.json").write_text(json.dumps({"auto_install": True}))
    print(f"Launching {previous} with auto install enabled", flush=True)
    launch(exe, profile, expected)
    if sys.platform == "darwin":
        subprocess.run(["codesign", "--verify", "--strict", "--deep", str(exe.parents[2])],
                       check=True)
    if not json.loads((profile / "desktop.json").read_text())["auto_install"]:
        raise RuntimeError("Auto install preference lost")
    (profile / "library.lock").unlink()
    launch(exe, profile)
    if digest(exe) != expected:
        raise RuntimeError("Unexpected executable after restart")
    print(f"Verified {previous} to {latest} after restart. SHA256 {expected}")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="tv-time-update-") as folder:
        check(*sys.argv[1:], Path(folder))
