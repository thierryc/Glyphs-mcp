#!/usr/bin/env python3
"""Verify GitHub release metadata and anonymous downloads after publication."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory


def field(record, *names):
    for name in names:
        if name in record:
            return record[name]
    return None


def asset_url(tag, name):
    return f"https://github.com/thierryc/Glyphs-mcp/releases/download/{tag}/{name}"


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def verify(release, tag, files, *, published=False):
    if not re.fullmatch(r"v\d+\.\d+\.\d+(?:-beta\.[1-9]\d*|-build[1-9]\d*)?", tag):
        raise ValueError("A stable or beta version tag is required")
    prerelease = "-beta." in tag
    if prerelease and any("latest" in path.name.lower() for path in files):
        raise ValueError("Beta releases cannot contain Latest assets")
    if (field(release, "tag_name", "tagName") != tag
            or field(release, "draft", "isDraft") is not (not published)
            or field(release, "prerelease", "isPrerelease") is not prerelease):
        raise ValueError("Release tag or publication state mismatch")
    expected_page = "https://github.com/thierryc/Glyphs-mcp/releases/tag/" + tag
    if published and field(release, "html_url", "url") != expected_page:
        raise ValueError("Unexpected published release URL")
    assets = release.get("assets", [])
    expected = {p.name: p for p in files}
    if len(expected) != len(files) or len(assets) != len(expected) or {a.get("name") for a in assets} != set(expected):
        raise ValueError("Release assets do not match the verified local set")
    for asset in assets:
        path = expected[asset["name"]]
        digest = "sha256:" + sha256(path)
        if asset.get("digest") != digest or asset.get("size") != path.stat().st_size or asset.get("state") != "uploaded":
            raise ValueError("Uploaded asset identity mismatch: " + path.name)
        url = field(asset, "browser_download_url", "url")
        if published:
            valid_url = url == asset_url(tag, path.name)
        else:
            draft_url = (r"https://github\.com/thierryc/Glyphs-mcp/releases/download/"
                         r"untagged-[0-9a-f]+/" + re.escape(path.name))
            valid_url = isinstance(url, str) and re.fullmatch(draft_url, url) is not None
        if not valid_url:
            raise ValueError("Unexpected release download URL: " + path.name)
    return {"tag": tag, "published": published, "verifiedAssets": sorted(expected)}


def verify_public_downloads(tag, files):
    with TemporaryDirectory(prefix="glyphs-mcp-release-") as scratch:
        download = Path(scratch) / "asset"
        for path in files:
            size = path.stat().st_size
            try:
                subprocess.run(
                    [
                        "curl", "--disable", "--fail", "--silent", "--show-error",
                        "--location", "--proto", "=https", "--proto-redir", "=https",
                        "--max-time", "300", "--max-filesize", str(size),
                        "--output", str(download), asset_url(tag, path.name),
                    ],
                    check=True,
                )
            except subprocess.CalledProcessError as error:
                raise ValueError(f"Public download failed: {path.name}") from error
            if download.stat().st_size != size or sha256(download) != sha256(path):
                raise ValueError(f"Public download identity mismatch: {path.name}")
            download.unlink()
    return sorted(path.name for path in files)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tag", required=True)
    parser.add_argument("--published", action="store_true")
    parser.add_argument("files", nargs="+", type=Path)
    args = parser.parse_args()
    result = verify(json.load(sys.stdin), args.tag, args.files, published=args.published)
    if args.published:
        result["verifiedDownloads"] = verify_public_downloads(args.tag, args.files)
    print(json.dumps(result))
