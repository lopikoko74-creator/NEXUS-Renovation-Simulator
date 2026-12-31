#!/usr/bin/env bash
set -euo pipefail

# Reproducible third-party assembly. Never tracks an unpinned upstream branch.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/nexus-home-builder"
UPSTREAM="https://github.com/wikicode96/home-builder.git"
PIN="6ae4804008803ab51d3adff2591b489b1a7be394"

rm -rf "$TMP"
git init -q "$TMP"
git -C "$TMP" remote add origin "$UPSTREAM"
git -C "$TMP" fetch --depth 1 origin "$PIN"
git -C "$TMP" checkout --detach FETCH_HEAD

ACTUAL="$(git -C "$TMP" rev-parse HEAD)"
test "$ACTUAL" = "$PIN"
test -f "$TMP/addons/home_builder/plugin.cfg"
test -f "$TMP/LICENSE"

mkdir -p "$ROOT/addons" "$ROOT/third_party/licenses"
rm -rf "$ROOT/addons/home_builder"
cp -a "$TMP/addons/home_builder" "$ROOT/addons/home_builder"
cp "$TMP/LICENSE" "$ROOT/third_party/licenses/home-builder-MIT-LICENSE.txt"

echo "Home Builder installed from $ACTUAL"
