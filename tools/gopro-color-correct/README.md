# GoPro Hawaii Color Correction

Batch color-correct GoPro vacation footage using ffmpeg. Includes presets tuned for common Hawaii scenarios: tropical daylight, underwater diving, snorkeling, GoPro Flat/Protune profiles, and sunsets.

Can also download videos directly from an iCloud shared album link.

## Requirements

- [ffmpeg](https://ffmpeg.org/) (with `libx264` and ideally `libx265`)
- Python 3.9+
- Dependencies: `pip install -r requirements.txt`

## Quick start — iCloud album (easiest)

```bash
cd tools/gopro-color-correct
pip install -r requirements.txt

# Download all 21 videos from your shared album + color correct
python3 run_pipeline.py "https://photos.icloud.com/sharedalbum/#YOUR_ALBUM_ID" \
  -o ~/hawaii_output -p tropical
```

## Quick start — local folder

```bash
# List presets
python3 color_correct.py --list-presets

# Correct all videos in a folder (tropical preset)
python3 color_correct.py -i /path/to/hawaii/raw -o /path/to/hawaii/corrected -p tropical

# Underwater footage
python3 color_correct.py -i /path/to/diving -o /path/to/diving/out -p underwater

# Preview before committing (exports JPEG stills)
python3 color_correct.py -i /path/to/raw -o /path/to/previews -p snorkel --preview
```

## iCloud download only

```bash
python3 icloud_download.py "https://photos.icloud.com/sharedalbum/#ALBUM_ID" \
  -o ./raw --list-only

python3 icloud_download.py "https://photos.icloud.com/sharedalbum/#ALBUM_ID" \
  -o ./raw --quality original
```

## Presets

| Preset | Best for |
|--------|----------|
| `tropical` | Sunny beach, hiking, general daylight (default) |
| `underwater` | Deep diving, strong blue cast |
| `snorkel` | Shallow reef / snorkeling |
| `gopro_flat` | GoPro Protune Flat color profile |
| `gopro_natural` | Light touch-up for Natural/GoPro mode |
| `sunset` | Golden hour and sunset clips |

## Tips for Hawaii GoPro footage

1. **Start with `--preview`** on 2–3 representative clips before batch-processing everything.
2. **Underwater vs tropical**: If faces look too red, try `snorkel` instead of `underwater`.
3. **GoPro Flat**: If you shot in Protune Flat, use `gopro_flat` — it lifts shadows and restores punch.
4. **Quality**: Default CRF 18 is visually lossless for most uses. Use `--crf 20` for smaller files.
5. **Speed**: Add `--ffmpeg-preset fast` for quicker encodes on long batches.

## Output

- Corrected files keep the original extension with `_corrected` appended (e.g. `GX010123_corrected.MP4`).
- Audio is copied without re-encoding by default (fast, no quality loss).
- Video metadata and rotation tags are preserved.
