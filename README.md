# 游金麻将 AI V8.1 — iOS 工程源码

本仓库目标是 iPhone 上的麻将牌局辅助分析与复盘。工程采用 SwiftUI + ReplayKit Broadcast Upload Extension + App Group + Vision/Core ML 接入点，并使用 XcodeGen 在 Codemagic 云端生成 Xcode 工程。

## 当前已集成

- iOS 主 App 与 Broadcast Upload Extension 双 Target 配置（`project.yml`）。
- ReplayKit 用户主动开始/停止的屏幕广播入口。
- App Group 最新屏幕帧 JPEG 和元数据共享。
- 34 类基础麻将牌编码、赖子面配置（所选赖子同牌面全部视为赖子）。
- 标准四面子一雀头胡牌检查及赖子通配。
- 13 张结构听口检查、14 张逐张弃牌后结构听口候选。
- 手动牌面录入、赖子选择、手牌数量限制和规则结果提示。
- V6/V7/V8 的牌局状态、验证、安全门、帧节流、可见牌统计模块。
- Codemagic 模拟器验证工作流和签名 IPA 工作流。

## 尚未完成 / 不应误认为已实现

- 没有训练完成的 `MahjongTileClassifier.mlmodel`；当前没有充分的目标游戏真实牌面标注集。
- 没有已验证的整屏牌框定位与自动牌面识别。因此收到屏幕帧不等于已自动识别所有牌。
- 没有完整游金地方规则、七对/特殊胡型、杠补规则、番型、计分和策略风险模型。
- 没有在 Apple Xcode / iOS Simulator 中构建，也没有真机广播测试或已签名 IPA。
- iOS 不允许普通 App 无限制覆盖其他 App，也不能绕过目标游戏对录屏的限制。

## 开发与构建

> 本 ZIP 是可由 XcodeGen 生成 Xcode 工程的 iOS 源码包，不是已签名 IPA。要安装到 iPhone，仍需在 macOS/Xcode 或 Codemagic 上完成构建，并使用你自己的 Apple Developer 签名与 App Group 配置。

**上传时请将 ZIP 解压后的所有文件和文件夹直接放在 GitHub 仓库根目录**，确保 `project.yml`、`codemagic.yaml`、`App/`、`BroadcastExtension/` 在同一层级；不要只上传 ZIP 文件，也不要多套一层总文件夹。

1. 先阅读本包根目录的 `START_HERE_CN.md`，再将本包解压后的全部内容上传到 GitHub 仓库根目录。
2. 在 Codemagic 先运行 `ios-simulator-validation` 工作流。
3. 要生成可安装 IPA，需先注册自己的 App Bundle ID、Broadcast Extension Bundle ID 和 App Group，并配置 Apple Development 证书与两个 provisioning profiles，然后运行 `ios-development-ipa`。

所有标识默认以 `com.example...` 开头，仅为示例，不能直接用于你的 Apple 开发者团队签名。

## 运行方式

用户需在 App 内点击系统 Broadcast Picker，手动选择广播扩展并确认开始。若游戏或系统拒绝广播，本程序不能规避。App 仅作辅助分析，不自动点击或自动出牌。


## 本次构建配置修订（2026-12-25）

- `project.yml` 已统一为标准缩进；每个 target 的每条 `sources` 都显式使用 `{ path: ... }`。
- 主 App 与 ReplayKit 扩展均显式使用仓库内的 Info.plist，避免 XcodeGen 生成文件覆盖手工配置。
- 新增 `scripts/validate_xcodegen_spec.rb`：在 XcodeGen 运行前解析 YAML，并逐个检查每个 target 的 `sources[*].path` 是否存在；缺少 path 时会打印 target 和数组位置。
- Codemagic 的步骤 6 已明确切换到仓库根目录，使用标准命令 `xcodegen generate --spec "$PWD/project.yml" --project "$PWD"`。
- 构建日志会打印 XcodeGen 版本和实际读取的 `project.yml` 绝对路径，便于确认没有读到旧文件。

请将 ZIP 解压后的**全部内容**直接上传到 GitHub 仓库根目录，不要把整个外层文件夹再套一层。然后在 Codemagic 选择 `ios-simulator-validation` 工作流先验证。

注意：本包尚未在 macOS/Xcode 环境执行真实 XcodeGen、模拟器或真机编译；签名 IPA 工作流还需要你自己的 Apple Developer 签名证书、描述文件及正确的 App Group。
