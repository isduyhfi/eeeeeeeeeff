#!/usr/bin/env python3
"""Fast preflight checks before XcodeGen runs; uses only Python's standard library."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
required = [
    'project.yml', 'codemagic.yaml',
    'App/YoujinMahjongAIApp.swift', 'App/YoujinMahjongAI.entitlements',
    'BroadcastExtension/SampleHandler.swift',
    'BroadcastExtension/YoujinBroadcastExtension.entitlements',
    'Shared/AppGroupConfig.swift', 'Shared/FrameInfo.swift',
    'App/Assets.xcassets/AppIcon.appiconset/AppIcon.png',
    'scripts/configure_ids.py',
    'scripts/validate_xcodegen_spec.rb', 'scripts/package_source.sh',
]
missing = [p for p in required if not (ROOT / p).exists()]
if missing:
    print('ERROR: required project files are missing:')
    print('\n'.join(f'  - {p}' for p in missing))
    sys.exit(1)

spec = (ROOT / 'project.yml').read_text(encoding='utf-8')
# XcodeGen source entries must be mappings with a required `path` key.
source_paths = re.findall(r'^\s+-\s+path:\s*[\"\']?([^\s\"\']+)', spec, re.M)
if not source_paths:
    print('ERROR: no XcodeGen source entries with required `path` keys found in project.yml')
    sys.exit(1)
missing_dirs = sorted({p for p in source_paths if not (ROOT / p).is_dir()})
if missing_dirs:
    print('ERROR: source directories referenced by project.yml do not exist:')
    print('\n'.join(f'  - {p}' for p in missing_dirs))
    sys.exit(1)

app_id = re.search(r'PRODUCT_BUNDLE_IDENTIFIER:\s*([^\s#]+)', spec)
group_id = re.search(r'APP_GROUP_IDENTIFIER:\s*([^\s#]+)', spec)
if not app_id or not group_id:
    print('ERROR: app bundle ID or App Group ID is missing from project.yml')
    sys.exit(1)
app_bundle = app_id.group(1)
app_group = group_id.group(1)

for path in [ROOT / 'App/YoujinMahjongAI.entitlements', ROOT / 'BroadcastExtension/YoujinBroadcastExtension.entitlements']:
    content = path.read_text(encoding='utf-8')
    if app_group not in content:
        print(f'ERROR: App Group ID mismatch in {path.relative_to(ROOT)}')
        sys.exit(1)

shared_config = (ROOT / 'Shared/AppGroupConfig.swift').read_text(encoding='utf-8')
if app_group not in shared_config:
    print('ERROR: App Group ID mismatch in Shared/AppGroupConfig.swift')
    sys.exit(1)

picker = (ROOT / 'App/BroadcastControl.swift').read_text(encoding='utf-8')
if f'{app_bundle}.broadcast' not in picker:
    print('ERROR: ReplayKit preferredExtension does not match app bundle ID + .broadcast')
    sys.exit(1)

print(f'Preflight OK: {len(set(source_paths))} source directories exist.')
print(f'App bundle ID: {app_bundle}; App Group: {app_group}')
print('Next step: XcodeGen will validate the complete project specification.')
