#!/usr/bin/env bash
# Regenerate every app icon from assets/app-icon/add-grid.svg (the ADD mark with the GRID
# label) and add-grid-small.svg (the plain mark, for 16-24 px where a label is unreadable).
# The add-grid-nightly.* variants are the same files with the tile fill #0504AA changed to
# #02015C, so the Nightly channel is told apart at a glance.
#
# Needs: resvg (brew install resvg / cargo install resvg) and python3. On macOS, iconutil writes
# the .icns; elsewhere a python fallback does. The outputs are committed, so builds and packaging
# never need these tools.
#
#   packaging/icons.sh
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR="$ROOT/assets/app-icon"
SVG="$DIR/add-grid.svg"
SMALL="$DIR/add-grid-small.svg"
ID="com.addindividualsolutions.add-grid"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

command -v resvg >/dev/null || { echo "error: resvg not found (brew install resvg)" >&2; exit 1; }

# The Nightly variants: the same artwork on a deeper navy tile.
nightly() { sed 's/fill="#0504AA"/fill="#02015C"/' "$1" >"$2"
  grep -q 'fill="#02015C"' "$2" || { echo "error: expected fill=\"#0504AA\" in $1" >&2; exit 1; }
}
N="$TMP/n.svg"; N_SMALL="$TMP/n-small.svg"; nightly "$SVG" "$N"; nightly "$SMALL" "$N_SMALL"

# The artwork is a full-bleed 512 tile. Windows and Linux use it as is. macOS icons sit on
# Apple's grid: an 824/1024 body with a transparent margin, so widen the viewBox to 512*1024/824.
mac() { sed 's/viewBox="0 0 512 512"/viewBox="-62.136 -62.136 636.272 636.272"/' "$1" >"$2"
  grep -q 'viewBox="-62.136' "$2" || { echo "error: expected viewBox=\"0 0 512 512\" in $1" >&2; exit 1; }
}
MAC="$TMP/mac.svg"; MAC_SMALL="$TMP/mac-small.svg"; N_MAC="$TMP/n-mac.svg"; N_MAC_SMALL="$TMP/n-mac-small.svg"
mac "$SVG" "$MAC"; mac "$SMALL" "$MAC_SMALL"; mac "$N" "$N_MAC"; mac "$N_SMALL" "$N_MAC_SMALL"

render() {
  local src="$1" size="$2" dst="$3"
  resvg -w "$size" -h "$size" "$src" "$dst" </dev/null
  return 0
}
# The labelled artwork above 24 px, the plain mark at and below it.
pick() { local labelled="$1" size="$2" small="$3"; if [ "$size" -le 24 ]; then echo "$small"; else echo "$labelled"; fi }

render "$SVG" 1024 "$DIR/add-grid-1024.png"
render "$N" 1024 "$DIR/add-grid-nightly-1024.png"

# The window and Dock icon the app embeds on macOS, on Apple's grid; other platforms embed the
# hicolor 256 px and 128 px renders below.
render "$MAC" 512 "$DIR/add-grid-macos-512.png"

# The Nightly channel's packaging icon (Linux packages and Flatpak).
render "$N" 256 "$DIR/add-grid-nightly.png"

# Linux hicolor theme.
for s in 16 24 32 48 64 128 256 512; do
  mkdir -p "$DIR/hicolor/${s}x${s}/apps"
  render "$(pick "$SVG" "$s" "$SMALL")" "$s" "$DIR/hicolor/${s}x${s}/apps/$ID.png"
done
mkdir -p "$DIR/hicolor/scalable/apps"
cp "$SVG" "$DIR/hicolor/scalable/apps/$ID.svg"

# Windows .ico files (and the Nightly one): PNG-compressed entries, 16-256 px.
ICO_PNGS=(); N_ICO_PNGS=()
for s in 16 20 24 32 40 48 64 128 256; do
  render "$(pick "$SVG" "$s" "$SMALL")" "$s" "$TMP/ico-$s.png"
  render "$(pick "$N" "$s" "$N_SMALL")" "$s" "$TMP/n-ico-$s.png"
  ICO_PNGS+=("$TMP/ico-$s.png"); N_ICO_PNGS+=("$TMP/n-ico-$s.png")
done
(cd "$ROOT" && cargo run -q -p xtask --no-default-features -- ico "$DIR/add-grid.ico" "${ICO_PNGS[@]}")
(cd "$ROOT" && cargo run -q -p xtask --no-default-features -- ico "$DIR/add-grid-nightly.ico" "${N_ICO_PNGS[@]}")

# macOS .icns (16-1024 px, on Apple's grid), and the Nightly one.
for v in "" "-nightly"; do
  if [ -z "$v" ]; then BIG="$MAC"; LITTLE="$MAC_SMALL"; else BIG="$N_MAC"; LITTLE="$N_MAC_SMALL"; fi
  SET="$TMP/add-grid$v.iconset"
  mkdir -p "$SET"
  for s in 16 32 128 256 512; do
    render "$(pick "$BIG" "$s" "$LITTLE")" "$s" "$SET/icon_${s}x${s}.png"
    render "$(pick "$BIG" $((s * 2)) "$LITTLE")" $((s * 2)) "$SET/icon_${s}x${s}@2x.png"
  done
  if command -v iconutil >/dev/null; then
    iconutil -c icns -o "$DIR/add-grid$v.icns" "$SET"
  else
    python3 - "$DIR/add-grid$v.icns" "$SET" <<'PY'
import struct, sys
from pathlib import Path
# ICNS entries holding PNG data, one per pixel size (Apple's OSType for each).
out, folder = sys.argv[1], Path(sys.argv[2])
types = [("icp4", "icon_16x16.png"), ("icp5", "icon_32x32.png"), ("icp6", "icon_32x32@2x.png"),
         ("ic07", "icon_128x128.png"), ("ic08", "icon_256x256.png"), ("ic09", "icon_512x512.png"),
         ("ic10", "icon_512x512@2x.png"), ("ic11", "icon_16x16@2x.png"), ("ic12", "icon_32x32@2x.png"),
         ("ic13", "icon_128x128@2x.png"), ("ic14", "icon_256x256@2x.png")]
body = b"".join(t.encode() + struct.pack(">I", 8 + len(d)) + d for t, d in ((t, (folder / f).read_bytes()) for t, f in types))
open(out, "wb").write(b"icns" + struct.pack(">I", 8 + len(body)) + body)
PY
  fi
done
echo "icons written to $DIR"
