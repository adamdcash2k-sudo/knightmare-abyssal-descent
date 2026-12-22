#!/usr/bin/env bash
# Restore the full MetSys addon (binary map-theme textures are not stored
# in this repo). Pinned to the commit this slice was verified against.
set -euo pipefail
cd "$(dirname "$0")/.."
PIN="63986d45"
TMP="$(mktemp -d)"
git clone --quiet https://github.com/KoBeWi/Metroidvania-System.git "$TMP/metsys"
git -C "$TMP/metsys" checkout --quiet "$PIN"
rm -rf addons/MetroidvaniaSystem
mkdir -p addons
cp -r "$TMP/metsys/addons/MetroidvaniaSystem" addons/
rm -rf "$TMP"
echo "MetSys restored at $PIN. Open project.godot in Godot 4.8 and press Play."
