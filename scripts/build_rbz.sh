#!/usr/bin/env bash
# Đóng gói src/ thành file .rbz để cài vào SketchUp (Extension Manager > Install Extension).
# Dùng: scripts/build_rbz.sh  -> dist/HP_AutoDim_v<phiên bản>.rbz
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(grep -o "PLUGIN_VERSION = '[^']*'" src/hp_auto_dim.rb | cut -d"'" -f2)
out="dist/HP_AutoDim_v${version}.rbz"
mkdir -p dist
rm -f "$out"
(cd src && zip -q -r -X "../$out" hp_auto_dim.rb hp_auto_dim)
echo "$out"
