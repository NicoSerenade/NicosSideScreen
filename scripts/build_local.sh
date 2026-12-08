#!/bin/bash
# NicosSideScreen — build and install our fork of Side Screen.
#
#   ./scripts/build_local.sh
#
# Builds the Mac app for this Mac only, signs it with the local certificate
# from setup_signing.sh (ad-hoc if it does not exist), installs it to
# /Applications and opens it. Differences from the official build:
#   - its own name and bundle ID, so it never clashes with the official app
#   - lives in the menu bar (LSUIElement); Dock icon only while a window is open
#   - no Sparkle auto-update (an update would replace our build with the official one)
set -euo pipefail

APP_NAME="NicosSideScreen"
BUNDLE_ID="com.nicoserenade.nicossidescreen"
CERT_NAME="NicosSideScreen Local Signing"
INSTALL_DIR="/Applications"

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
VERSION=$(tr -d '[:space:]' < "$ROOT_DIR/VERSION")
# Build products go to Caches, not the project folder: they are big, can be
# regenerated any time, and shouldn't be synced to iCloud or pushed to GitHub.
BUILD_DIR="$HOME/Library/Caches/$APP_NAME"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
INSTALLED="$INSTALL_DIR/$APP_NAME.app"
ENTITLEMENTS="$ROOT_DIR/MacHost/SideScreen.entitlements"

echo "▶ Building $APP_NAME (based on Side Screen $VERSION)..."
cd "$ROOT_DIR/MacHost"
swift build -c release --scratch-path "$BUILD_DIR/swiftpm"
BIN_DIR=$(swift build -c release --scratch-path "$BUILD_DIR/swiftpm" --show-bin-path)

echo "▶ Creating the app bundle..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources" "$APP_DIR/Contents/Frameworks"
cp "$BIN_DIR/SideScreen" "$APP_DIR/Contents/MacOS/"
# The binary still links Sparkle, so the framework has to be inside the app.
cp -R "$BIN_DIR/Sparkle.framework" "$APP_DIR/Contents/Frameworks/"
if [ -f "$ROOT_DIR/MacHost/Resources/AppIcon.icns" ]; then
    cp "$ROOT_DIR/MacHost/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/"
fi

# No SUFeedURL → AppUpdater never starts Sparkle (see AppUpdater.swift).
cat > "$APP_DIR/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>SideScreen</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSScreenCaptureUsageDescription</key>
    <string>$APP_NAME needs screen recording access to capture the virtual display and stream it to your tablet.</string>
    <key>NSLocalNetworkUsageDescription</key>
    <string>$APP_NAME needs Local Network access so your tablet can connect over WiFi (wireless mode).</string>
    <key>NSBonjourServices</key>
    <array>
        <string>_sidescreen._tcp</string>
    </array>
</dict>
</plist>
EOF

if security find-certificate -c "$CERT_NAME" >/dev/null 2>&1; then
    IDENTITY="$CERT_NAME"
    echo "▶ Signing with \"$CERT_NAME\" (permissions will survive rebuilds)..."
else
    IDENTITY="-"
    echo "▶ Ad-hoc signing (run ./scripts/setup_signing.sh once to keep permissions between builds)..."
fi

# Inside-out order: Sparkle's helpers, then the framework, then the app.
FLAGS=(--force --options runtime --sign "$IDENTITY")
SPARKLE="$APP_DIR/Contents/Frameworks/Sparkle.framework"
codesign "${FLAGS[@]}" "$SPARKLE/Versions/B/XPCServices/Installer.xpc"
codesign "${FLAGS[@]}" --preserve-metadata=entitlements "$SPARKLE/Versions/B/XPCServices/Downloader.xpc"
codesign "${FLAGS[@]}" "$SPARKLE/Versions/B/Autoupdate"
codesign "${FLAGS[@]}" "$SPARKLE/Versions/B/Updater.app"
codesign "${FLAGS[@]}" "$SPARKLE"
codesign "${FLAGS[@]}" --entitlements "$ENTITLEMENTS" "$APP_DIR"
codesign --verify --strict "$APP_DIR"

echo "▶ Installing to $INSTALLED..."
pkill -f "$INSTALLED/Contents/MacOS/SideScreen" 2>/dev/null || true
sleep 0.5
mkdir -p "$INSTALL_DIR"
rm -rf "$INSTALLED"
ditto "$APP_DIR" "$INSTALLED"
# A fresh modification date tells macOS's icon caches the app changed, so
# Finder, the Dock and the screen-recording indicator pick up a new icon.
touch "$INSTALLED"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$INSTALLED"

echo ""
echo "✓ $APP_NAME is installed. Opening it..."
open "$INSTALLED"
