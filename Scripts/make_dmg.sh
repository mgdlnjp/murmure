#!/bin/bash
# Crée dist/Murmure-<version>.dmg (glisser-déposer vers Applications).
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${VERSION:-1.0.0}"
APP="dist/Murmure.app"
DMG="dist/Murmure-$VERSION.dmg"

[ -d "$APP" ] || VERSION="$VERSION" ./Scripts/build.sh

STAGING="$(mktemp -d)"
cp -R "$APP" "$STAGING/"
ln -s /Applications "$STAGING/Applications"

rm -f "$DMG"
hdiutil create -volname "Murmure" -srcfolder "$STAGING" -ov -format UDZO "$DMG" >/dev/null
rm -rf "$STAGING"

echo "✓ $DMG ($(du -h "$DMG" | cut -f1))"
