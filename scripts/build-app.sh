#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG="${CONFIG:-release}"
swift build -c "$CONFIG"

APP="dist/NimbusTerm.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp ".build/$CONFIG/NimbusTerm" "$APP/Contents/MacOS/NimbusTerm"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/Credits.rtf "$APP/Contents/Resources/Credits.rtf"
for lproj in Resources/*.lproj; do
  [ -d "$lproj" ] && cp -R "$lproj" "$APP/Contents/Resources/"
done

# Adaptive icon (default / dark / tinted) from an Icon Composer document.
# Without Xcode (or its licence) fall back to the static icns.
ICON_DOC="build/AppIcon.icon"
ICON_PLIST="build/AppIcon-partial.plist"
rm -rf "$ICON_DOC" "$ICON_PLIST"
swift scripts/make-app-icon.swift >/dev/null
if [ -x /Applications/Xcode.app/Contents/Developer/usr/bin/actool ]; then
  DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
    xcrun actool "$ICON_DOC" --compile "$APP/Contents/Resources" \
    --platform macosx --minimum-deployment-target 14.0 \
    --app-icon AppIcon --output-partial-info-plist "$ICON_PLIST" >/dev/null 2>&1 || true
fi
if [ -f "$APP/Contents/Resources/Assets.car" ]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile AppIcon" "$APP/Contents/Info.plist" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "$APP/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleIconName AppIcon" "$APP/Contents/Info.plist" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Add :CFBundleIconName string AppIcon" "$APP/Contents/Info.plist"
else
  cp Resources/NimbusTerm.icns "$APP/Contents/Resources/NimbusTerm.icns"
fi
chmod +x "$APP/Contents/MacOS/NimbusTerm"

# Ad-hoc signature: enough for local use. Gatekeeper still asks on first launch.
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

rm -f dist/NimbusTerm.zip
ditto -c -k --keepParent "$APP" "dist/NimbusTerm.zip"
echo "Built $APP and dist/NimbusTerm.zip"
