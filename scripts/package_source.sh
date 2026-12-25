#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT="${1:-"$ROOT/../YoujinMahjongAI_iOS_ProjectSource.zip"}"

cd "$ROOT"
python3 scripts/validate_project.py
ruby scripts/validate_xcodegen_spec.rb
ruby -e 'require "yaml"; YAML.load_file("project.yml"); YAML.load_file("codemagic.yaml"); puts "YAML syntax OK"'
swiftc -frontend -parse $(find App Shared BroadcastExtension V6 V7 V8 -name '*.swift' -print)
python3 - <<'PY'
import json, plistlib
from pathlib import Path
root = Path('.')
for path in [
    root / 'App/Info.plist',
    root / 'BroadcastExtension/Info.plist',
    root / 'App/YoujinMahjongAI.entitlements',
    root / 'BroadcastExtension/YoujinBroadcastExtension.entitlements',
]:
    with path.open('rb') as stream:
        plistlib.load(stream)
for path in [
    root / 'App/Assets.xcassets/Contents.json',
    root / 'App/Assets.xcassets/AppIcon.appiconset/Contents.json',
]:
    json.loads(path.read_text(encoding='utf-8'))
print('Property lists and asset catalog JSON OK')
PY

mkdir -p "$(dirname "$OUTPUT")"
rm -f "$OUTPUT"
zip -qr "$OUTPUT" . \
  -x '.git/*' 'DerivedData/*' 'build/*' '*.xcuserstate' '*.ipa' '*.dSYM.zip'
unzip -t "$OUTPUT"
echo "Source project ZIP created: $OUTPUT"
