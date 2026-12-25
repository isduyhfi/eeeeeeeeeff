# V7 终极旗舰升级层

V7 在 V5/V6 的 ReplayKit、App Group、Core ML 训练入口和识别管线上，补充牌局状态模型、标准牌型校验、可见牌计数、规则配置边界和测试样例。

**准确能力边界：**
- `StandardWinChecker` 只判断标准 4 面子 + 1 雀头结构，不含赖子替代、七对、地方牌型或游金番型。
- `VisibleTileCounter` 只统计调用方已确认的可见牌；不能把未识别/遮挡牌当作已知牌。
- `DiscardAdvisor` 不给未经完整规则验证的“最佳出牌”结论，只提供可见牌剩余量等事实指标。
- 完整向听数、赖子最优组合、风险模型、游金计分必须在规则规格明确和测试集充分后实现。
- V7 仍是源码升级包，不是已编译 IPA；识别模型仍需用真实目标 App 数据训练。

## 集成
将 `Sources/` 加入主 App target，将 `Tests/` 加入 Unit Test target。V7 的 `MahjongTile` 类型引用 V5 `App/MahjongRules.swift`。
