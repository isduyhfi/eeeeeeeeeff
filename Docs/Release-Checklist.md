# V8.1 真机与发布验收清单

- [ ] 将示例 App Bundle ID 换成自己的开发者团队 ID。
- [ ] 将 App Group 换成自己的标识，并在 Apple Developer 为主 App 与 Extension 启用。
- [ ] 主 App 与 Broadcast Extension 各自配置匹配的签名和 Provisioning Profile。
- [ ] Codemagic `ios-simulator-validation` 工作流通过。
- [ ] Codemagic `ios-development-ipa` 工作流生成 `.ipa`。
- [ ] 将目标 iPhone UDID 注册进 Development Profile。
- [ ] iPhone 安装后可以开始/停止 ReplayKit 广播。
- [ ] 验证目标麻将 App 允许屏幕广播；被限制时显示清晰提示。
- [ ] 测试 App Group 帧共享、生命周期、内存、节流与异常恢复。
- [ ] 收集并标注目标游戏的 34 类牌面和未知类数据，按牌局隔离训练/验证/测试集。
- [ ] 完成整屏牌框定位 + 单牌分类，校准每类置信度与拒识门槛。
- [ ] 按真实游金规则测试赖子、七对、杠补、特殊胡型、番型和计分。
- [ ] 完成多设备、多分辨率的真机端到端测试与隐私披露。

本开发容器没有 Xcode，未执行 Apple 构建、签名或真机测试。
