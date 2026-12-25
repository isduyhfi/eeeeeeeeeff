# XcodeGen Info.plist source-of-truth fix

The main app and ReplayKit upload extension both use checked-in Info.plist files. Do not define an XcodeGen target-level `info.path` for these targets: XcodeGen generates and writes a plist at that path on each generation rather than treating the existing file as a read-only template.

Both targets therefore use the following build-setting pattern:

```yaml
settings:
  base:
    GENERATE_INFOPLIST_FILE: "NO"
    INFOPLIST_FILE: "$(SRCROOT)/App/Info.plist"
```

The extension uses `$(SRCROOT)/BroadcastExtension/Info.plist` instead. The corresponding files are the source of truth for bundle metadata, the ReplayKit `NSExtension` declaration, and app orientation settings.

Run `ruby scripts/validate_xcodegen_spec.rb` before generating the project. It rejects a target-level `info.path`, checks both exact plist paths, and verifies the key properties required for the app and extension.

If Codemagic reports an Info.plist setting mismatch, confirm that the workflow checked out the latest commit and inspect the effective `INFOPLIST_FILE` and `GENERATE_INFOPLIST_FILE` values printed by the build workflow.
