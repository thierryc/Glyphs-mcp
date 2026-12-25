#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Build and upload Glyphs MCP release assets to an existing GitHub release.

Usage:
  ./scripts/publish_release_assets.sh --tag vX.Y.Z [--skip-build]
      [--dry-run] [--publish] [--confirm-publish vX.Y.Z] [--allow-unsigned-tag]

Options:
  --tag vX.Y.Z          Exact signed release tag. Must match all source and app versions.
  --skip-build          Reuse existing artifacts, but still run every verification gate.
  --focused-tests TAG   Use the focused stable gate against this qualified release tag; artifact security checks remain mandatory.
  --dry-run             Build and verify locally without uploading anything.
  --publish             Publish the verified draft (beta stays a prerelease, never Latest).
  --confirm-publish TAG Non-interactive confirmation; value must exactly equal --tag.
  --allow-unsigned-tag  Explicitly allow an annotated but unsigned tag (not recommended).
  -h, --help            Show this help
EOF
}

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

version=""
tag=""
skip_build="0"
dry_run="0"
confirm_publish=""
allow_unsigned_tag="0"
publish="0"
focused_base=""
python_bin="${PYTHON_BIN:-python3}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tag)
      tag="${2:-}"
      shift 2
      ;;
    --skip-build)
      skip_build="1"
      shift
      ;;
    --focused-tests)
      focused_base="${2:-}"
      shift 2
      ;;
    --dry-run)
      dry_run="1"
      shift
      ;;
    --publish)
      publish="1"
      shift
      ;;
    --confirm-publish)
      confirm_publish="${2:-}"
      shift 2
      ;;
    --allow-unsigned-tag)
      allow_unsigned_tag="1"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 2
      ;;
  esac
done

if [[ -z "$tag" ]]; then
  echo "error: --tag vX.Y.Z is required for a release publish" >&2
  exit 2
fi

if [[ "${SKIP_NOTARIZATION:-0}" == "1" ]]; then
  echo "error: publishing is disabled when SKIP_NOTARIZATION=1" >&2
  exit 1
fi

version="$("$python_bin" "$repo_root/scripts/release_security.py" metadata --repo-root "$repo_root" --tag "$tag")"

release_version="$("$python_bin" "$repo_root/scripts/desktop_release_identity.py" --field releaseVersion)"
release_channel="$("$python_bin" "$repo_root/scripts/desktop_release_identity.py" --field channel)"
expected_branch="$("$python_bin" "$repo_root/scripts/desktop_release_identity.py" --field branch)"
product="${GLYPHS_MCP_APP_NAME:-Glyphs MCP}"
branch="$(git branch --show-current)"
if [[ "$branch" != "$expected_branch" ]]; then
  echo "error: releases must be published from '$expected_branch' (current: '$branch')" >&2
  exit 1
fi

if [[ -n "$(git status --porcelain --untracked-files=normal)" ]]; then
  echo "error: release worktree/index is not clean" >&2
  exit 1
fi

if [[ "$(git cat-file -t "refs/tags/$tag" 2>/dev/null || true)" != "tag" ]]; then
  echo "error: $tag must exist locally as an annotated tag" >&2
  exit 1
fi
tag_commit="$(git rev-parse "$tag^{commit}")"
head_commit="$(git rev-parse HEAD)"
if [[ "$tag_commit" != "$head_commit" ]]; then
  echo "error: $tag points to $tag_commit, not current HEAD $head_commit" >&2
  exit 1
fi

if [[ "$allow_unsigned_tag" != "1" ]]; then
  if ! git verify-tag "$tag" >/dev/null 2>&1; then
    echo "error: $tag does not have a valid local signature" >&2
    echo "Use a signed tag, or explicitly pass --allow-unsigned-tag after reviewing the commit." >&2
    exit 1
  fi
fi

if ! git fetch --quiet origin "$expected_branch"; then
  echo "error: could not fetch origin/$expected_branch for release verification" >&2
  exit 1
fi
remote_branch_commit="$(git rev-parse FETCH_HEAD)"
if [[ "$remote_branch_commit" != "$head_commit" ]]; then
  echo "error: local HEAD does not match origin/$expected_branch" >&2
  echo "Push and review the exact release commit before publishing." >&2
  exit 1
fi

remote_tag_commit="$(git ls-remote origin "refs/tags/$tag^{}" | awk 'NR == 1 { print $1 }')"
if [[ -z "$remote_tag_commit" || "$remote_tag_commit" != "$head_commit" ]]; then
  echo "error: remote annotated tag $tag is missing or does not point to release HEAD" >&2
  exit 1
fi

if [[ -n "$focused_base" ]]; then
  ./scripts/run_local_release_tests.sh --focused --base-ref "$focused_base"
else
  GLYPHS_MCP_FULL_NETWORK=1 ./scripts/run_local_release_tests.sh
fi

if [[ "$skip_build" != "1" ]]; then
  ./scripts/build_installer_app.sh
  ./scripts/notarize_installer_app.sh
  ./scripts/make_installer_dmg.sh
fi

"$python_bin" "$repo_root/scripts/prepare_desktop_update.py" \
  --app "$repo_root/dist/installer-app/$product.app" --output "$repo_root/dist/desktop-update"
verify_args=(--tag "$tag" --write-checksums)
./scripts/verify_release_artifacts.sh "${verify_args[@]}"

asset_list="$("$python_bin" "$repo_root/scripts/release_asset_inventory.py" \
  --repo-root "$repo_root" --product "$product" --include-manifest)"
assets=()
while IFS= read -r asset; do assets+=("$asset"); done <<<"$asset_list"

for asset in "${assets[@]}"; do
  if [[ ! -f "$asset" ]]; then
    echo "error: missing asset: $asset" >&2
    exit 1
  fi
done

if [[ "$dry_run" == "1" ]]; then
  echo "Dry run complete. Artifacts passed local release verification; nothing was uploaded."
  exit 0
fi

if [[ -t 0 ]]; then
  echo "About to upload verified artifacts for $tag."
  read -r -p "Type the exact tag to continue: " typed_tag
  if [[ "$typed_tag" != "$tag" ]]; then
    echo "Publish cancelled; confirmation did not match $tag." >&2
    exit 1
  fi
elif [[ "$confirm_publish" != "$tag" ]]; then
  echo "error: non-interactive publishing requires --confirm-publish $tag" >&2
  exit 1
fi

if ! release_json="$(gh release view "$tag" --json tagName,isDraft,isPrerelease,assets 2>/dev/null)"; then
  echo "error: GitHub release $tag does not exist or is not accessible" >&2
  exit 1
fi

asset_names=()
for asset in "${assets[@]}"; do
  asset_names+=("$(basename "$asset")")
done
release_state_args=(release-state --tag "$tag" --release-json "$release_json")
for asset_name in "${asset_names[@]}"; do
  release_state_args+=(--expect-name "$asset_name")
done
if ! "$python_bin" "$repo_root/scripts/release_security.py" "${release_state_args[@]}" >/dev/null; then
  exit 1
fi

echo "Uploading assets to release $tag:"
for asset in "${assets[@]}"; do
  echo "  - $asset"
done

gh release upload "$tag" "${assets[@]}"
# Fail closed while still a draft if GitHub has different or incomplete bytes.
gh release view "$tag" --json tagName,isDraft,isPrerelease,url,assets | \
  "$python_bin" "$repo_root/scripts/release_discovery.py" --tag "$tag" "${assets[@]}"
if [[ "$publish" == "1" ]]; then
  if [[ "$release_channel" == "beta" ]]; then
    gh release edit "$tag" --draft=false --prerelease=true --latest=false
    gh api "repos/thierryc/Glyphs-mcp/releases/tags/$tag" | \
      "$python_bin" "$repo_root/scripts/release_discovery.py" --tag "$tag" --published "${assets[@]}"
    echo "Published BETA with verified public downloads: https://github.com/thierryc/Glyphs-mcp/releases/tag/$tag"
  else
    gh release edit "$tag" --draft=false --prerelease=false --latest
    gh api repos/thierryc/Glyphs-mcp/releases/latest | \
      "$python_bin" "$repo_root/scripts/release_discovery.py" --tag "$tag" --published "${assets[@]}"
    echo "Published with verified public downloads: https://github.com/thierryc/Glyphs-mcp/releases/latest"
  fi
  echo "Complete the VirtualBuddy fresh-install and public-channel update checks in macos-installer/RELEASING.md before announcing the release."
else
  echo "Verified assets uploaded. Release remains a draft; it is not discoverable as Latest."
fi
