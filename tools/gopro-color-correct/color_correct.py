#!/usr/bin/env python3
"""
Batch color-correct GoPro footage using ffmpeg.

Designed for Hawaii vacation clips: tropical daylight, underwater, flat profile, etc.
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

import yaml

VIDEO_EXTENSIONS = {".mp4", ".mov", ".mkv", ".avi", ".m4v", ".MP4", ".MOV", ".LRV"}
SCRIPT_DIR = Path(__file__).resolve().parent
PRESETS_FILE = SCRIPT_DIR / "presets.yaml"


@dataclass
class Preset:
    name: str
    description: str
    filters: str


def load_presets() -> dict[str, Preset]:
    data = yaml.safe_load(PRESETS_FILE.read_text())
    return {
        name: Preset(name=name, description=info["description"], filters=info["filters"].strip())
        for name, info in data.items()
    }


def find_videos(input_dir: Path, recursive: bool) -> list[Path]:
    if recursive:
        candidates = input_dir.rglob("*")
    else:
        candidates = input_dir.iterdir()
    return sorted(
        p for p in candidates if p.is_file() and p.suffix in VIDEO_EXTENSIONS
    )


def probe_video(path: Path) -> dict:
    cmd = [
        "ffprobe", "-v", "quiet", "-print_format", "json",
        "-show_streams", "-show_format", str(path),
    ]
    result = subprocess.run(cmd, capture_output=True, text=True, check=True)
    return json.loads(result.stdout)


def pick_video_codec(path: Path) -> str:
    """Prefer HEVC for GoPro sources, H.264 otherwise."""
    try:
        info = probe_video(path)
        for stream in info.get("streams", []):
            if stream.get("codec_type") == "video":
                codec = stream.get("codec_name", "")
                if codec in ("hevc", "h265"):
                    return "libx265"
                break
    except (subprocess.CalledProcessError, json.JSONDecodeError, KeyError):
        pass
    return "libx264"


def extract_preview(input_path: Path, output_path: Path, vf: str | None = None) -> None:
    cmd = [
        "ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
        "-i", str(input_path),
        "-frames:v", "1",
    ]
    if vf:
        cmd += ["-vf", vf]
    cmd.append(str(output_path))
    subprocess.run(cmd, check=True)


def build_ffmpeg_cmd(
    input_path: Path,
    output_path: Path,
    vf: str,
    codec: str,
    crf: int,
    preset: str,
    copy_audio: bool,
) -> list[str]:
    cmd = [
        "ffmpeg", "-y", "-hide_banner", "-loglevel", "warning",
        "-i", str(input_path),
        "-vf", vf,
        "-c:v", codec,
        "-crf", str(crf),
        "-preset", preset,
        "-movflags", "+faststart",
        "-map_metadata", "0",
        "-map", "0:v:0",
    ]
    if copy_audio:
        cmd += ["-map", "0:a?", "-c:a", "copy"]
    else:
        cmd += ["-map", "0:a?", "-c:a", "aac", "-b:a", "192k"]
    cmd.append(str(output_path))
    return cmd


def process_video(
    input_path: Path,
    output_path: Path,
    vf: str,
    crf: int,
    ffmpeg_preset: str,
    copy_audio: bool,
    dry_run: bool,
) -> bool:
    output_path.parent.mkdir(parents=True, exist_ok=True)
    codec = pick_video_codec(input_path)

    if dry_run:
        print(f"  [dry-run] {input_path.name} -> {output_path.name} ({codec})")
        return True

    cmd = build_ffmpeg_cmd(input_path, output_path, vf, codec, crf, ffmpeg_preset, copy_audio)
    print(f"  Processing: {input_path.name} ({codec}, crf={crf})")
    result = subprocess.run(cmd)
    if result.returncode != 0:
        print(f"  ERROR: ffmpeg failed on {input_path.name}", file=sys.stderr)
        return False
    return True


def auto_select_preset(videos: list[Path], presets: dict[str, Preset]) -> str:
    """
    Heuristic: if filenames suggest water/diving, use underwater/snorkel.
    Otherwise default to tropical for Hawaii-style footage.
    """
    water_keywords = ("underwater", "dive", "snorkel", "reef", "ocean", "surf", "gopro_uw")
    flat_keywords = ("flat", "protune", "log", "gopro_f")

    names = " ".join(v.name.lower() for v in videos)
    if any(kw in names for kw in water_keywords):
        if "snorkel" in names or "shallow" in names:
            return "snorkel"
        return "underwater"
    if any(kw in names for kw in flat_keywords):
        return "gopro_flat"
    return "tropical"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Batch color-correct GoPro / Hawaii vacation videos with ffmpeg.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  %(prog)s -i ~/Videos/Hawaii -o ~/Videos/Hawaii_corrected -p tropical
  %(prog)s -i ./raw -o ./out -p underwater --preview
  %(prog)s -i ./raw -o ./out --auto
  %(prog)s --list-presets
        """,
    )
    parser.add_argument("-i", "--input", type=Path, help="Input folder with video files")
    parser.add_argument("-o", "--output", type=Path, help="Output folder for corrected videos")
    parser.add_argument(
        "-p", "--preset",
        choices=["tropical", "underwater", "gopro_flat", "gopro_natural", "sunset", "snorkel"],
        help="Color correction preset to apply",
    )
    parser.add_argument("--auto", action="store_true", help="Auto-select preset from filenames")
    parser.add_argument("-r", "--recursive", action="store_true", help="Search subfolders")
    parser.add_argument("--crf", type=int, default=18, help="Quality (lower=better, default 18)")
    parser.add_argument(
        "--ffmpeg-preset", default="medium",
        choices=["ultrafast", "superfast", "veryfast", "faster", "fast", "medium", "slow"],
        help="ffmpeg encoding speed preset",
    )
    parser.add_argument("--reencode-audio", action="store_true", help="Re-encode audio to AAC")
    parser.add_argument("--preview", action="store_true", help="Export before/after JPEG previews only")
    parser.add_argument("--suffix", default="_corrected", help="Output filename suffix")
    parser.add_argument("--dry-run", action="store_true", help="Show what would be processed")
    parser.add_argument("--list-presets", action="store_true", help="List available presets")
    args = parser.parse_args()

    presets = load_presets()

    if args.list_presets:
        print("Available presets:\n")
        for name, preset in presets.items():
            print(f"  {name:14} {preset.description}")
        return 0

    if not args.input or not args.output:
        parser.error("--input and --output are required (unless using --list-presets)")

    if not shutil.which("ffmpeg"):
        print("ERROR: ffmpeg not found. Install ffmpeg and try again.", file=sys.stderr)
        return 1

    input_dir = args.input.expanduser().resolve()
    output_dir = args.output.expanduser().resolve()

    if not input_dir.is_dir():
        print(f"ERROR: Input directory not found: {input_dir}", file=sys.stderr)
        return 1

    videos = find_videos(input_dir, args.recursive)
    if not videos:
        print(f"No video files found in {input_dir}", file=sys.stderr)
        return 1

    if args.auto:
        preset_name = auto_select_preset(videos, presets)
        print(f"Auto-selected preset: {preset_name}")
    elif args.preset:
        preset_name = args.preset
    else:
        preset_name = "tropical"
        print(f"No preset specified, defaulting to: {preset_name}")

    vf = presets[preset_name].filters
    print(f"Preset: {preset_name} — {presets[preset_name].description}")
    print(f"Found {len(videos)} video(s)\n")

    if args.preview:
        preview_dir = output_dir / "previews" / preset_name
        preview_dir.mkdir(parents=True, exist_ok=True)
        for video in videos:
            stem = video.stem
            before = preview_dir / f"{stem}_before.jpg"
            after = preview_dir / f"{stem}_after.jpg"
            print(f"  Preview: {video.name}")
            extract_preview(video, before)
            extract_preview(video, after, vf=vf)
        print(f"\nPreviews saved to {preview_dir}")
        return 0

    ok, fail = 0, 0
    for video in videos:
        out_name = f"{video.stem}{args.suffix}{video.suffix}"
        out_path = output_dir / out_name
        success = process_video(
            video, out_path, vf,
            crf=args.crf,
            ffmpeg_preset=args.ffmpeg_preset,
            copy_audio=not args.reencode_audio,
            dry_run=args.dry_run,
        )
        if success:
            ok += 1
        else:
            fail += 1

    print(f"\nDone: {ok} succeeded, {fail} failed")
    if not args.dry_run:
        print(f"Output: {output_dir}")
    return 0 if fail == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
