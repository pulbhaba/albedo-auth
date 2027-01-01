#!/usr/bin/env bash
# Run eXplosion from a local checkout with the Albedo configuration and the dev profile.
#
# Usage: scripts/run-dev.sh [path to the eXplosion checkout, default ../../../eXplosion: next to the Albedo workspace]
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
explosion="$(cd "${1:-$root/../../../eXplosion}" && pwd)"

export ALBEDO_CONFIG_DIR="$root/config"
cd "$explosion"
exec ./gradlew :auth-api:bootRun --args="--spring.profiles.active=dev,albedo --spring.config.additional-location=file:$root/config/"
