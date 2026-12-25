# 游金麻将 AI — iOS APP 工程包说明

## 先说明交付物是什么

这是一个 **可继续构建的 iOS APP 源码工程 ZIP**，使用 SwiftUI、ReplayKit、App Group 和 XcodeGen。它不是 `.ipa` 安装包，也不是已经经过 Apple 签名的成品。生成并安装 iPhone APP 需要 macOS/Xcode 或 Codemagic，以及你自己的 Apple Developer 签名配置。

## 当前已经接入的功能

- iPhone 主界面和 APP 图标。
- 用户主动启动的 ReplayKit 屏幕广播扩展。
- 通过 App Group 在主 APP 与广播扩展之间共享最近一帧屏幕画面。
- 屏幕帧按约每秒两帧节流，并用广播会话 ID 避免新会话沿用旧帧序号。
- 34 种麻将牌手动录入、赖子牌面设置。
- 标准“四面子一雀头”结构胡牌检查，所选赖子作为万能牌。
- 13 张手牌结构听口检查，以及 14 张手牌逐张弃牌后的结构听口对比。
- XcodeGen 工程定义、单元测试源文件，以及 Codemagic 模拟器验证和开发版 IPA 工作流。

## 仍未完成的部分

- 没有可用的 `MahjongTileClassifier.mlmodel` 训练成品，因此当前不能自动识别游戏截图中的所有牌。
- 没有完成整屏牌框定位、34 类牌面分类及真实牌局数据验证。
- 尚未完整实现游金地方规则、七对、杠补、番型、计分与策略模型。
- 本交付环境没有 macOS/Xcode；源码静态检查不等于 iOS 编译、模拟器运行或真机测试。
- 未生成已签名 IPA；签名需要你自己的 App ID、App Group、证书和描述文件。

## 方案 A：使用 Codemagic 构建

1. 将本 ZIP 解压，把里面的**全部文件和文件夹**直接放到 GitHub 仓库根目录。仓库根目录应直接看到 `project.yml`、`codemagic.yaml`、`App/`、`BroadcastExtension/`、`Shared/`。
2. 在 Apple Developer 中注册主 APP 的 Bundle ID、广播扩展的 Bundle ID（主 ID 后缀 `.broadcast`），并创建一个 App Group。主 APP 和广播扩展都必须启用同一个 App Group。
3. 在 `codemagic.yaml` 的两个 workflow 中，把 `APP_BUNDLE_ID`、`APP_GROUP_ID` 和 IPA workflow 的 `ios_signing.bundle_identifier` 改成你自己的标识。
4. 在 Codemagic 配置 Apple Development 证书及主 APP、广播扩展各自匹配的 provisioning profile。两份 profile 都必须包含同一个 App Group entitlement。
5. 先运行 `ios-simulator-validation`。模拟器构建和单元测试通过后，再运行 `ios-development-ipa`。
6. 构建成功后，从 Codemagic 的 artifacts 下载 `.ipa`。Development IPA 只能安装到对应开发描述文件允许的设备。

## 方案 B：在 Mac 上用 Xcode 构建

先安装 Xcode、Xcode Command Line Tools 和 XcodeGen，然后在工程根目录运行：

```bash
brew install xcodegen
xcodegen generate --spec "$PWD/project.yml" --project "$PWD"
open YoujinMahjongAI.xcodeproj
```

在 Xcode 的主 APP 和 `YoujinBroadcastExtension` 两个 Target 中分别选择你的开发 Team，并确认 Bundle ID、App Group entitlement 与 Apple Developer 后台一致。之后选择 iPhone 模拟器运行；真机安装则需要可用的开发证书和 provisioning profile。

## 更换 Bundle ID / App Group

工程内置的是 `com.example...` 示例标识，不能直接作为你的正式签名配置。可以在仓库根目录运行：

```bash
python3 scripts/configure_ids.py \
  com.yourname.youjinmahjongai \
  group.com.yourname.youjinmahjongai
```

然后还要把 `codemagic.yaml` 中对应的默认变量和 `ios_signing.bundle_identifier` 改成同一套真实标识。

## 屏幕广播与隐私边界

用户必须在 iPhone 系统广播面板中主动选择扩展并确认开始。iOS 不允许普通 APP 无限制覆盖其他 APP，也不能绕过目标游戏对屏幕录制的限制。工程默认只在本机 App Group 内共享最近一帧，不包含上传屏幕画面的网络服务。

## 构建前快速检查

在 Python、Ruby 和 Swift 可用的环境中，工程根目录可运行：

```bash
python3 scripts/validate_project.py
ruby scripts/validate_xcodegen_spec.rb
swiftc -frontend -parse $(find App Shared BroadcastExtension V6 V7 V8 -name '*.swift' -print)
```

这些命令只检查工程结构、配置和 Swift 语法；最终是否能在 iOS 上编译、签名、安装和正常广播，仍以 Xcode/Codemagic 的真实构建及真机测试为准。

## 重新打包源码 ZIP

在已安装 Python、Ruby 和 Swift 的 Mac/Linux 开发环境中，可从工程根目录运行：

```bash
scripts/package_source.sh /path/to/YoujinMahjongAI_iOS_ProjectSource.zip
```

脚本会先执行工程预检与 Swift 语法检查，再生成 ZIP。它不会生成已签名 IPA。
