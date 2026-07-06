#!/usr/bin/env bash
# Guardian Vault — APK Build Script
#
# This script handles all the quirks discovered during the sandbox build
# attempt so you can build the APK cleanly on your local machine.
#
# Requirements:
#   - Flutter 3.22+ (https://flutter.dev/docs/get-started/install)
#   - Android SDK (install via Android Studio or command-line tools)
#   - Java 17+ (Flutter bundles its own)
#   - 6GB+ free disk, 4GB+ free RAM
#
# Usage:
#   cd guardian_vault
#   bash scripts/build_apk.sh            # debug APK (faster)
#   bash scripts/build_apk.sh release    # release APK (signed with debug key)
#   bash scripts/build_apk.sh release --split-per-abi  # separate APKs per ABI

set -euo pipefail

cd "$(dirname "$0")/.."

MODE="${1:-debug}"
EXTRA_FLAGS="${2:-}"

echo "============================================================"
echo " Guardian Vault — APK Build ($MODE)"
echo "============================================================"
echo ""

# Step 1: Verify Flutter is installed
if ! command -v flutter &> /dev/null; then
  echo "❌ Flutter is not installed. Install from https://flutter.dev"
  exit 1
fi

# Step 2: Verify .env exists
if [[ ! -f .env ]]; then
  echo "❌ .env file missing. Copy .env.example to .env and fill in Supabase credentials."
  exit 1
fi

# Step 3: flutter doctor (warn only)
echo "=== Flutter doctor ==="
flutter doctor --android-licenses 2>/dev/null || true
flutter doctor 2>&1 | tail -10 || true
echo ""

# Step 4: pub get
echo "=== flutter pub get ==="
flutter pub get
echo ""

# Step 5: Patch plugins for AGP 8.x compatibility (namespace fix)
echo "=== Patching plugins for AGP 8.x ==="
PATCHED=0
for plugin in ~/.pub-cache/hosted/pub.dev/*/android; do
  if [[ -d "$plugin" ]] && [[ -f "$plugin/src/main/AndroidManifest.xml" ]]; then
    if grep -q 'package=' "$plugin/src/main/AndroidManifest.xml" 2>/dev/null; then
      pkg=$(grep -oE 'package="[^"]+"' "$plugin/src/main/AndroidManifest.xml" | sed 's/package="//;s/"//')
      if [[ -n "$pkg" ]]; then
        if [[ -f "$plugin/build.gradle" ]] && ! grep -q "namespace" "$plugin/build.gradle" 2>/dev/null; then
          sed -i.bak "s|android {|android {\n    namespace '$pkg'|" "$plugin/build.gradle"
          sed -i.bak "s| package=\"$pkg\"||" "$plugin/src/main/AndroidManifest.xml"
          PATCHED=$((PATCHED+1))
        elif [[ -f "$plugin/build.gradle.kts" ]] && ! grep -q "namespace" "$plugin/build.gradle.kts" 2>/dev/null; then
          sed -i.bak "s|android {|android {\n    namespace = \"$pkg\"|" "$plugin/build.gradle.kts"
          sed -i.bak "s| package=\"$pkg\"||" "$plugin/src/main/AndroidManifest.xml"
          PATCHED=$((PATCHED+1))
        fi
      fi
    fi
  fi
done
echo "  Patched $PATCHED plugins"

# Special patch for call_log (uses very old AGP classpath)
CALLLOG_DIR=~/.pub-cache/hosted/pub.dev/call_log-4.0.0/android
if [[ -d "$CALLLOG_DIR" ]] && grep -q "gradle:3\." "$CALLLOG_DIR/build.gradle" 2>/dev/null; then
  sed -i.bak "s|com.android.tools.build:gradle:3\.[0-9.]*|com.android.tools.build:gradle:8.6.0|g" "$CALLLOG_DIR/build.gradle"
  echo "  Patched call_log AGP classpath"
fi

# Bump AGP classpath in plugins using AGP 7.x
for plugin in ~/.pub-cache/hosted/pub.dev/*/android/build.gradle; do
  if grep -q "com.android.tools.build:gradle:7" "$plugin" 2>/dev/null; then
    sed -i.bak "s|com.android.tools.build:gradle:7\.[0-9.]*|com.android.tools.build:gradle:8.6.0|g" "$plugin"
    name=$(basename $(dirname $(dirname $plugin)))
    echo "  Bumped AGP classpath in: $name"
  fi
done
echo ""

# Step 6: Generate Isar .g.dart files
echo "=== Generating Isar code ==="
flutter pub run build_runner build --delete-conflicting-outputs
echo ""

# Step 7: Build APK
echo "=== Building APK ==="
case "$MODE" in
  debug)
    flutter build apk --debug --target-platform android-arm64 $EXTRA_FLAGS
    ;;
  release)
    flutter build apk --release --target-platform android-arm64 $EXTRA_FLAGS
    ;;
  *)
    echo "Unknown mode: $MODE (use 'debug' or 'release')"
    exit 1
    ;;
esac

APK_PATH="build/app/outputs/flutter-apk/"
echo ""
echo "============================================================"
echo " ✅ Build complete!"
echo "============================================================"
echo ""
echo "APK location: $APK_PATH"
ls -lh $APK_PATH
echo ""
echo "To install on a connected device:"
echo "  flutter install"
echo ""
echo "To share the APK:"
echo "  cp $APK_PATH/app-${MODE}.apk ~/Desktop/guardian-vault.apk"
