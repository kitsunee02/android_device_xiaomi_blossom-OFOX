#!/usr/bin/env bash
# Install the Nadeko theme into the synced OrangeFox theme tree.
# Usage: apply-nadeko-theme.sh <fox-source-root> <device-tree-root>
set -Eeuo pipefail
FOX_SOURCE="${1:?Missing OrangeFox source root}"
DEVICE_TREE="${2:?Missing device tree root}"
THEME="$FOX_SOURCE/bootable/recovery/gui/theme/portrait_hdpi"

[[ -f "$THEME/ui.xml" ]] || { echo "OrangeFox portrait_hdpi theme missing: $THEME" >&2; exit 1; }
[[ -f "$THEME/splash.xml" ]] || { echo "OrangeFox splash.xml missing: $THEME/splash.xml" >&2; exit 1; }

mkdir -p "$THEME/images/Splash" "$THEME/images/Default/About" "$THEME/themes/styles"

# The device tree's existing 0002 patch selects styles/Dark.xml. Different
# fox_12.1 theme snapshots ship Dark.xml or Night.xml; normalize the filename.
if [[ -f "$THEME/themes/styles/Dark.xml" ]]; then
  BASE_STYLE="$THEME/themes/styles/Dark.xml"
elif [[ -f "$THEME/themes/styles/Night.xml" ]]; then
  BASE_STYLE="$THEME/themes/styles/Night.xml"
elif [[ -f "$THEME/themes/styles/Black.xml" ]]; then
  BASE_STYLE="$THEME/themes/styles/Black.xml"
else
  echo "No Dark/Night/Black style found under $THEME/themes/styles" >&2
  exit 1
fi
if [[ "$BASE_STYLE" != "$THEME/themes/styles/Dark.xml" ]]; then
  cp -f "$BASE_STYLE" "$THEME/themes/styles/Dark.xml"
fi

cp -f "$DEVICE_TREE/recovery/root/twres/themes/accent.xml" "$THEME/themes/accent.xml"
cp -f "$DEVICE_TREE/recovery/root/twres/images/Splash/original.png" "$THEME/images/Splash/original.png"
cp -f "$DEVICE_TREE/recovery/root/twres/images/Splash/original.png" "$THEME/images/Splash/user.png"
cp -f "$DEVICE_TREE/recovery/root/twres/images/Default/About/maintainer.png" "$THEME/images/Default/About/maintainer.png"

# Recolor the existing Dark style rather than replacing its widget/resource
# definitions. This keeps all OrangeFox controls intact while changing palette.
python3 - "$THEME/themes/styles/Dark.xml" "$THEME/splash.xml" <<'PY'
from pathlib import Path
import re
import sys

style_path = Path(sys.argv[1])
splash_path = Path(sys.argv[2])
style = style_path.read_text(encoding="utf-8")
replacements = [
    ("#100E0D", "#100C18"), ("#000000BB", "#080610BB"),
    ("#12121444", "#A58ACB33"), ("#1B1C1F", "#251C31"),
    ("#1f1811", "#20172C"), ("#FFF8F2", "#291E39"),
    ("#F9F1E7", "#291E39"), ("#ffe2bd", "#F4EAF8"),
    ("#413327", "#D9C8E6"), ("#D7DEE6", "#D7C6E8"),
    ("#c4a68b", "#C4A8CF"), ("#957a63", "#917C9F"),
    ("#5a4a38", "#5C496B"), ("#3c3125", "#3E304B"),
    ("#807463", "#AC98BC"), ("#5F636844", "#A78AB844"),
    ("#ed7002", "#B48AE8"), ("#ed6f02", "#B48AE8"),
    ("#ED6F02", "#B48AE8"), ("#D86100", "#D99ACC"),
    ("#FFA244", "#E1A7D5"), ("#FF6600", "#E2A26F"),
    ("#80868B", "#A596B4"),
]
for old, new in replacements:
    style = style.replace(old, new)
style = style.replace('name="theme_style" value="Dark"', 'name="theme_style" value="Dark"')
style_path.write_text(style, encoding="utf-8")

splash = splash_path.read_text(encoding="utf-8")
# Place the brand mark and label in the open sky above Nadeko's portrait.
splash, n_logo = re.subn(
    r'(<image resource="splash_logo(?:_w)?"\s*/>\s*<placement x="540" y=")[^"]+(" placement="4"/>)',
    r'\g<1>570\g<2>', splash, count=1
)
# Both common fox_12.1 splash variants use these variable names.
splash = re.sub(r'(<variable name="of" value=")[^"]+("/>)', r'\g<1>720\g<2>', splash, count=1)
splash = re.sub(r'(<variable name="rec" value=")[^"]+("/>)', r'\g<1>800\g<2>', splash, count=1)
splash = re.sub(r'(<variable name="header_color" value=")[^"]+("/>)', r'\g<1>#100C18\g<2>', splash, count=1)
splash = re.sub(r'(<variable name="background_color" value=")[^"]+("/>)', r'\g<1>#100C18\g<2>', splash, count=1)
splash = splash.replace('<text>Recovery</text>', '<text>Nadeko Edition</text>')
if n_logo == 0:
    # Fallback for theme variants that use an image name other than splash_logo_w.
    splash = re.sub(
        r'(<image resource="splash_logo"\s*/>\s*<placement x="540" y=")[^"]+(" placement="4"/>)',
        r'\g<1>570\g<2>', splash, count=1
    )
splash_path.write_text(splash, encoding="utf-8")

max_bytes = 130 * 1024
for path in (THEME_IMAGE := splash_path.parent / "images" / "Splash" / "original.png",):
    if path.exists() and path.stat().st_size > max_bytes:
        raise SystemExit(f"Splash artwork is over OF_SPLASH_MAX_SIZE=130 KB: {path.stat().st_size} bytes")
print(f"Applied Nadeko theme. Splash logo placement updated: {bool(n_logo)}")
PY

echo "Nadeko artwork and palette installed in $THEME"
