#!/usr/bin/env bash
set -euo pipefail
APP_PATH="$1"
EXT_DIR="$APP_PATH/PlugIns/YoujinBroadcastExtension.appex"
EXT_PLIST="$EXT_DIR/Info.plist"
if [ ! -f "$EXT_PLIST" ]; then
  echo "ERROR: built app is missing extension Info.plist: $EXT_PLIST"
  exit 1
fi
EXECUTABLE=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$EXT_PLIST" 2>/dev/null || true)
if [ -z "$EXECUTABLE" ] || [ ! -f "$EXT_DIR/$EXECUTABLE" ]; then
  echo "ERROR: built extension is missing CFBundleExecutable or its executable file."
  plutil -p "$EXT_PLIST" || true
  echo "Extension directory contents:"
  ls -la "$EXT_DIR" || true
  exit 1
fi
/usr/libexec/PlistBuddy -c 'Print :NSExtension' "$EXT_PLIST" >/tmp/youjin-extension-dictionary.txt || {
  echo "ERROR: built extension Info.plist has no valid NSExtension dictionary"
  plutil -p "$EXT_PLIST" || true
  exit 1
}
/usr/libexec/PlistBuddy -c 'Print :NSExtension:NSExtensionPointIdentifier' "$EXT_PLIST"
/usr/libexec/PlistBuddy -c 'Print :NSExtension:NSExtensionPrincipalClass' "$EXT_PLIST"
echo "Built ReplayKit extension Info.plist and executable validation OK: $EXECUTABLE"
