# Build and Signing Notes

1. `project.yml` is the XcodeGen source of truth. Do not commit generated `YoujinMahjongAI.xcodeproj` unless you deliberately choose to maintain it; Codemagic regenerates it on every build.
2. App target: `YoujinMahjongAI`. Extension target: `YoujinBroadcastExtension`. Unit-test scheme: `YoujinMahjongAITests`.
3. The extension is embedded in the app target. Both targets include the same App Group identifier in their entitlements.
4. Simulator validation uses `CODE_SIGNING_ALLOWED=NO`; it cannot be installed on a physical iPhone.
5. Development IPA workflow expects Apple Development signing files and provisioning profiles for both the app and `.broadcast` extension. The App Group must be enabled in both App IDs and both profiles.
6. Do not distribute a development-signed IPA to devices that are not registered in the provisioning profile.
