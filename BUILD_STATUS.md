# 构建状态与已知限制

## 本 ZIP 已完成的工程整理

- 主 APP、ReplayKit Broadcast Upload Extension 和单元测试 Target 均保留在 `project.yml`。
- 主 APP 与 ReplayKit 扩展都显式使用仓库内的 Info.plist（`INFOPLIST_FILE` + `GENERATE_INFOPLIST_FILE=NO`），不再使用会生成并覆写 plist 的 XcodeGen `info.path`。预检脚本检查主 APP 包类型及扩展 `NSExtension`、`CFBundleExecutable` 配置。
- 两个 Target 共用同一 App Group 标识；`BroadcastControl` 的 preferred extension 与扩展 Bundle ID 匹配。
- 帧共享元数据包含 `sessionID` 和序号，避免广播重新启动后因为序号重置而把新画面误判为旧画面。
- 屏幕帧写入按时间间隔节流；开始和结束广播时清理旧帧文件。
- 增加 iOS App Icon asset，并在主 APP Target 中设置 `ASSETCATALOG_COMPILER_APPICON_NAME=AppIcon`。
- 更新中文构建指引，修复了缺失的 README 文档引用，并修正 XcodeGen 预检脚本对缺失 plist 的错误信息处理。
- 新增 `scripts/package_source.sh`，在可用开发环境中先执行预检，再重新生成源码 ZIP。

## 本环境已执行的检查

- `python3 scripts/validate_project.py`
- `ruby scripts/validate_xcodegen_spec.rb`
- `ruby -e` 解析 `project.yml` 和 `codemagic.yaml`
- `swiftc -frontend -parse` 检查工程 Swift 源码语法
- App Icon PNG、Asset Catalog JSON、Info.plist XML 结构检查
- ZIP 完整性检查

## 尚未执行 / 不能声称已通过

- 当前执行环境是 Linux，没有 `xcodebuild`、XcodeGen 或 iOS Simulator。
- 没有在 Apple Xcode 环境中生成 `.xcodeproj` 并完成 iOS 编译。
- 没有运行 iOS Simulator 单元测试、真机 ReplayKit 广播或 App Group 端到端测试。
- 没有 Apple Development 证书、provisioning profiles 和实际 App Group，故没有生成已签名 `.ipa`。
- 没有训练完成的 `MahjongTileClassifier.mlmodel`，自动识牌功能尚未就绪。

## 交付结论

交付的是可交给 XcodeGen/Codemagic 继续构建的 iOS APP 工程 ZIP，而不是可直接安装的 IPA。正式安装前必须完成真实 Apple 构建、签名、设备安装和广播验证。
