#!/usr/bin/env python3
"""Download videos from a public iCloud shared album."""

from __future__ import annotations

import argparse
import base64
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from urllib.parse import quote

import requests

BUILD = "2622BuildBeta25"
ORIGIN = "https://photos.icloud.com"


@dataclass
class VideoAsset:
    filename: str
    download_url: str
    size_bytes: int


def extract_album_id(url_or_id: str) -> str:
    if "#" in url_or_id:
        return url_or_id.rsplit("#", 1)[-1].split("?")[0]
    if "/sharedalbum/" in url_or_id:
        return url_or_id.rstrip("/").rsplit("/", 1)[-1]
    return url_or_id.strip()


def decode_filename(filename_enc: str) -> str:
    return base64.b64decode(filename_enc).decode("utf-8")


def resolve_album(album_id: str) -> tuple[dict, str, str]:
    url = (
        "https://ckdatabasews.icloud.com/database/1/com.apple.photos.cloud/production/public/records/resolve"
        f"?remapEnums=true&getCurrentSyncToken=true&sharing_url_key={album_id}"
        f"&clientBuildNumber={BUILD}&clientMasteringNumber={BUILD}"
    )
    response = requests.post(
        url,
        headers={"Content-Type": "text/plain", "Origin": ORIGIN},
        json={"shortGUIDs": [{"value": album_id, "shouldFetchRootRecord": True}]},
        timeout=60,
    )
    response.raise_for_status()
    result = response.json()["results"][0]
    token = result["anonymousPublicAccess"]["token"]
    partition = result["anonymousPublicAccess"]["databasePartition"].rstrip(":443")
    return result, token, partition


def list_videos(album_id: str, quality: str = "original") -> list[VideoAsset]:
    _, token, partition = resolve_album(album_id)
    params = {
        "remapEnums": "true",
        "getCurrentSyncToken": "true",
        "sharing_url_key": album_id,
        "publicAccessAuthToken": token,
        "clientBuildNumber": BUILD,
        "clientMasteringNumber": BUILD,
    }
    result, token, partition = resolve_album(album_id)
    body = {
        "query": {
            "recordType": "CPLAssetAndMasterByAssetDateWithoutHiddenOrDeleted",
            "filterBy": [
                {
                    "fieldName": "direction",
                    "comparator": "EQUALS",
                    "fieldValue": {"value": "DESCENDING", "type": "STRING"},
                }
            ],
        },
        "zoneID": result["zoneID"],
        "resultsLimit": 200,
    }

    query_url = f"{partition}/database/1/com.apple.photos.cloud/production/shared/records/query"
    data = requests.post(
        query_url,
        params=params,
        headers={"Content-Type": "text/plain", "Origin": ORIGIN},
        json=body,
        timeout=60,
    ).json()

    res_key = {
        "original": "resOriginalRes",
        "large": "resVidLargeRes",
        "medium": "resVidMedRes",
    }[quality]

    assets: list[VideoAsset] = []
    for record in data.get("records", []):
        if record.get("recordType") != "CPLMaster":
            continue
        fields = record.get("fields", {})
        filename = decode_filename(fields["filenameEnc"]["value"])
        if not filename.lower().endswith((".mp4", ".mov", ".m4v")):
            continue
        res = fields.get(res_key, {}).get("value")
        if not res:
            continue
        url_template = res["downloadURL"]
        download_url = url_template.replace("${f}", quote(filename))
        assets.append(VideoAsset(filename=filename, download_url=download_url, size_bytes=res["size"]))

    return assets


def download_file(url: str, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    with requests.get(url, stream=True, timeout=600) as response:
        response.raise_for_status()
        with open(dest, "wb") as handle:
            for chunk in response.iter_content(chunk_size=1024 * 1024):
                if chunk:
                    handle.write(chunk)


def human_size(num: int) -> str:
    for unit in ("B", "KB", "MB", "GB"):
        if num < 1024:
            return f"{num:.1f} {unit}"
        num /= 1024
    return f"{num:.1f} TB"


def main() -> int:
    parser = argparse.ArgumentParser(description="Download videos from an iCloud shared album")
    parser.add_argument("album", help="Album URL or token")
    parser.add_argument("-o", "--output", type=Path, help="Output directory")
    parser.add_argument(
        "--quality",
        choices=["original", "large", "medium"],
        default="original",
        help="Video quality to download (default: original)",
    )
    parser.add_argument("--list-only", action="store_true", help="List assets without downloading")
    parser.add_argument("--limit", type=int, help="Download only the first N videos")
    args = parser.parse_args()

    album_id = extract_album_id(args.album)
    print(f"Album: {album_id}")

    assets = list_videos(album_id, quality=args.quality)
    if not args.list_only and not args.output:
        parser.error("--output is required unless using --list-only")
    if args.limit:
        assets = assets[: args.limit]

    total = sum(a.size_bytes for a in assets)
    print(f"Found {len(assets)} video(s), total size ~{human_size(total)}")

    if args.list_only:
        for asset in assets:
            print(f"  {asset.filename:20} {human_size(asset.size_bytes)}")
        return 0

    for index, asset in enumerate(assets, 1):
        dest = args.output / asset.filename
        if dest.exists() and dest.stat().st_size > 0:
            print(f"[{index}/{len(assets)}] Skipping existing {asset.filename}")
            continue
        print(f"[{index}/{len(assets)}] Downloading {asset.filename} ({human_size(asset.size_bytes)})")
        download_file(asset.download_url, dest)

    print(f"Done. Files saved to {args.output.resolve()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
