#!/usr/bin/env python3
"""Turn the tested CI artifact into the release zip. Binaries are not touched:
only the core/instance folder names and the core metadata change."""
import hashlib, shutil, sys, zipfile
from pathlib import Path

ID = "RndMnkIII.Quake2-Analogizer-PS2Lite"
OLD = "thinkelastic.quake2"
sd = Path(sys.argv[1])
dist = Path("quake2/dist/quake2")

for d in (sd / "Cores", sd / "Assets/quake2"):
    if (d / OLD).exists():
        (d / OLD).rename(d / ID)
assert (sd / "Cores" / ID / "os30.rbf_r").is_file()
assert not (sd / "Cores" / OLD).exists()
for name in ("core.json", "info.txt"):
    shutil.copy(dist / "Cores" / ID / name, sd / "Cores" / ID / name)

docs = sd / "Quake2-PS2Lite-docs"
docs.mkdir()
for src, dst in [("README.md", "README.md"), ("README.es.md", "README.es.md"),
                 ("docs/controls_en.png", "docs/controls_en.png"),
                 ("docs/controls_es.png", "docs/controls_es.png"),
                 ("docs/setup.jpg", "docs/setup.jpg"),
                 ("quake2/LICENSE", "LICENSE-openfpgaos-sdk"),
                 ("quake2/NOTICE", "NOTICE-openfpgaos-sdk"),
                 ("quake2/src/quake2/LICENSE", "LICENSE-quake2"),
                 ("openfpgacore/LICENSE", "LICENSE-openfpgacore"),
                 ("openfpgacore/NOTICE", "NOTICE-openfpgacore")]:
    (docs / dst).parent.mkdir(exist_ok=True)
    shutil.copy(src, docs / dst)
for tree in ("quake2", "openfpgacore"):
    shutil.copytree(f"{tree}/LICENSES", docs / "LICENSES", dirs_exist_ok=True)

assert not list(sd.rglob("*.pak")), "game data must never be shipped"
out = f"{ID}_1.0.1_2026-12-31.zip"
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for f in sorted(sd.rglob("*")):
        if f.is_file():
            z.write(f, f.relative_to(sd))
            print(hashlib.sha256(f.read_bytes()).hexdigest()[:16], f.relative_to(sd))
