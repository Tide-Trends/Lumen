#!/usr/bin/env python3
"""Download iCloud shared album videos and batch color-correct them."""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

from icloud_download import extract_album_id, list_videos, download_file, human_size

SCRIPT_DIR = Path(__file__).resolve().parent
COLOR_SCRIPT = SCRIPT_DIR / "color_correct.py"


def main() -> int:
    parser = argparse.ArgumentParser(description="Download + color-correct GoPro iCloud album")
    parser.add_argument("album", help="iCloud shared album URL or token")
    parser.add_argument("-o", "--output", type=Path, default=Path("hawaii_output"), help="Base output directory")
    parser.add_argument("-p", "--preset", default="tropical", help="Color preset (tropical, underwater, snorkel, etc.)")
    parser.add_argument("--quality", choices=["original", "large", "medium"], default="original")
    parser.add_argument("--limit", type=int, help="Process only first N videos")
    parser.add_argument("--skip-download", action="store_true", help="Only color-correct existing raw files")
    parser.add_argument("--skip-correct", action="store_true", help="Only download, do not color-correct")
    args = parser.parse_args()

    album_id = extract_album_id(args.album)
    raw_dir = args.output / "raw"
    corrected_dir = args.output / "corrected"
    raw_dir.mkdir(parents=True, exist_ok=True)
    corrected_dir.mkdir(parents=True, exist_ok=True)

    if not args.skip_download:
        assets = list_videos(album_id, quality=args.quality)
        if args.limit:
            assets = assets[: args.limit]
        print(f"Downloading {len(assets)} video(s) to {raw_dir}")
        for index, asset in enumerate(assets, 1):
            dest = raw_dir / asset.filename
            if dest.exists() and dest.stat().st_size > 0:
                print(f"[{index}/{len(assets)}] Already have {asset.filename}")
                continue
            print(f"[{index}/{len(assets)}] Downloading {asset.filename} ({human_size(asset.size_bytes)})")
            download_file(asset.download_url, dest)

    if args.skip_correct:
        return 0

    cmd = [
        sys.executable, str(COLOR_SCRIPT),
        "-i", str(raw_dir),
        "-o", str(corrected_dir),
        "-p", args.preset,
        "--ffmpeg-preset", "fast",
    ]
    print("Running color correction...")
    return subprocess.call(cmd)


if __name__ == "__main__":
    sys.exit(main())
