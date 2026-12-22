#!/usr/bin/env bash
# Package an albedo-auth release: dist/albedo-auth-<tag>.tar.gz with its .sha256.
# The archive holds EXPLOSION_VERSION, config/ and the Dockerfile; albedo-infrastructure downloads
# it, verifies the checksum, then fetches the pinned eXplosion jar.
#
# Usage: scripts/package-release.sh v1.0.0
set -euo pipefail

tag="${1:?usage: scripts/package-release.sh <tag, for example v1.0.0>}"
if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.-]+)?$ ]]; then
  echo "Release tags must use semver, for example v1.0.0" >&2
  exit 1
fi

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Commit or stash changes before packaging a release" >&2
  exit 1
fi

asset="albedo-auth-${tag}.tar.gz"
mkdir -p dist
# git archive packs exactly the committed files, with stable ordering and timestamps.
git archive --format=tar --prefix="albedo-auth-${tag}/" HEAD EXPLOSION_VERSION Dockerfile config \
  | gzip -n > "dist/${asset}"
(cd dist && sha256sum "${asset}" > "${asset}.sha256")
echo "dist/${asset}"
echo "dist/${asset}.sha256"
