#!/bin/bash
# Compile Murmure et assemble dist/Murmure.app (signature ad hoc ou SIGN_IDENTITY).
#   ./Scripts/build.sh                 → dist/Murmure.app
#   VERSION=1.1.0 ./Scripts/build.sh
#   SIGN_IDENTITY="Developer ID Application: …" ./Scripts/build.sh
set -euo pipefail
cd "$(dirname "$0")/.."

APP_NAME="Murmure"
BUNDLE_ID="${BUNDLE_ID:-com.mgdlnjp.murmure}"
VERSION="${VERSION:-1.0.0}"
BUILD="${BUILD:-$(date +%Y%m%d%H%M)}"
# Par défaut : le certificat local stable s'il existe (Scripts/make_signing_cert.sh),
# sinon signature ad hoc (les autorisations macOS sont alors perdues à chaque build).
if [ -z "${SIGN_IDENTITY:-}" ]; then
    if security find-certificate -c "Murmure Local Signing" >/dev/null 2>&1; then
        SIGN_IDENTITY="Murmure Local Signing"
    else
        SIGN_IDENTITY="-"
    fi
fi
ARCH="${ARCH:-arm64}"

echo "▸ Compilation (release, $ARCH)…"
swift build -c release --arch "$ARCH"
BIN_DIR="$(swift build -c release --arch "$ARCH" --show-bin-path)"

APP="dist/$APP_NAME.app"
echo "▸ Assemblage de $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/$APP_NAME" "$APP/Contents/MacOS/$APP_NAME"

# Bundles de ressources SwiftPM (tokenizers, etc.)
for bundle in "$BIN_DIR"/*.bundle; do
    [ -e "$bundle" ] && cp -R "$bundle" "$APP/Contents/Resources/"
done

# Icône
if [ ! -f Resources/AppIcon.icns ]; then
    echo "▸ Génération de l'icône"
    ICONSET="$(mktemp -d)/AppIcon.iconset"
    mkdir -p "$ICONSET"
    swift Scripts/make_icon.swift "$ICONSET/icon_1024.png" >/dev/null
    for s in 16 32 128 256 512; do
        sips -z $s $s "$ICONSET/icon_1024.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
        sips -z $((s*2)) $((s*2)) "$ICONSET/icon_1024.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
    done
    rm "$ICONSET/icon_1024.png"
    iconutil -c icns "$ICONSET" -o Resources/AppIcon.icns
fi
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
# Localized Info.plist strings (microphone permission prompt in French / English)
for lproj in Resources/*.lproj; do
    [ -d "$lproj" ] && cp -R "$lproj" "$APP/Contents/Resources/"
done

sed -e "s/__VERSION__/$VERSION/g" -e "s/__BUILD__/$BUILD/g" -e "s/__BUNDLE_ID__/$BUNDLE_ID/g" \
    Resources/Info.plist > "$APP/Contents/Info.plist"
printf "APPL????" > "$APP/Contents/PkgInfo"

echo "▸ Signature ($([ "$SIGN_IDENTITY" = "-" ] && echo "ad hoc" || echo "$SIGN_IDENTITY"))"
codesign --force --deep --sign "$SIGN_IDENTITY" "$APP"
codesign --verify --deep --strict "$APP"

echo "✓ $APP prêt ($(du -sh "$APP" | cut -f1))"
