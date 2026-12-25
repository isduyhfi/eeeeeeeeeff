#!/usr/bin/env python3
"""Replace the example app and App Group identifiers before generating Xcode."""
import re
import sys
from pathlib import Path

if len(sys.argv) != 3:
    raise SystemExit("Usage: configure_ids.py <APP_BUNDLE_ID> <APP_GROUP_ID>")

app_id, group_id = sys.argv[1:]
pattern = re.compile(r"^[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$")
if not pattern.fullmatch(app_id):
    raise SystemExit("APP_BUNDLE_ID must be a reverse-DNS identifier, e.g. com.yourname.youjinmahjong")
if not pattern.fullmatch(group_id):
    raise SystemExit("APP_GROUP_ID must be a reverse-DNS identifier, e.g. group.com.yourname.youjinmahjong")

root = Path(__file__).resolve().parents[1]
old_app = "com.example.youjinmahjongai"
old_group = "group.com.example.youjinmahjongai"
files = [
    root / "project.yml",
    root / "App" / "BroadcastControl.swift",
    root / "Shared" / "AppGroupConfig.swift",
    root / "App" / "YoujinMahjongAI.entitlements",
    root / "BroadcastExtension" / "YoujinBroadcastExtension.entitlements",
]
for path in files:
    if not path.exists():
        raise SystemExit(f"Missing configuration file: {path.relative_to(root)}")
    text = path.read_text(encoding="utf-8")
    text = text.replace(old_group, group_id)
    text = text.replace(old_app, app_id)
    path.write_text(text, encoding="utf-8")

print(f"Configured app: {app_id}")
print(f"Configured extension: {app_id}.broadcast")
print(f"Configured App Group: {group_id}")
