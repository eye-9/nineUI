#!/usr/bin/env python3
"""Build NineUI's ordered source parts into the one public Lua file."""

from __future__ import annotations

import argparse
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PARTS = ROOT / "src" / "parts"


def build() -> tuple[Path, bytes]:
    files = sorted(PARTS.glob("*.lua"))
    if not files:
        raise SystemExit(f"No source parts found in {PARTS}")
    source = b"".join(path.read_bytes() for path in files)
    version_match = re.search(rb'Version="([0-9]+\.[0-9]+\.[0-9]+)"', source)
    if not version_match:
        raise SystemExit("Could not find UI.Version in assembled source")
    version = version_match.group(1).decode("ascii")
    current = ROOT / "NineUI.lua"
    return current, source


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="compare generated files without writing")
    args = parser.parse_args()
    current, source = build()
    if args.check:
        if not current.is_file() or current.read_bytes() != source:
            raise SystemExit(f"{current.name} is stale; run python tools/build.py")
        print("NineUI single-file build is current")
        return
    current.write_bytes(source)
    print(f"Built {current.name} from {len(list(PARTS.glob('*.lua')))} source parts")


if __name__ == "__main__":
    main()
