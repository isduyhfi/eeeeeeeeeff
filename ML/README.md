# 麻将识别模型训练包

## 为什么没有伪造 .mlmodel
可靠的牌面识别必须使用目标麻将 App 的真实截图和逐张标注。当前没有足够的、经用户确认的训练样本，因此本包提供可执行的 Create ML 训练入口、标签表、数据集规范和 Core ML 推理代码，但不把随机权重或合成图片冒充成已训练模型。

## 数据集目录
准备至少数百张每类样本（越多越好），并按类别放入：
```
TileDataset/
  wan1/
  wan2/
  ...
  zhong/
  fa/
  bai/
  back_or_unknown/
```
每张图片应裁剪为单张牌，尽量覆盖不同缩放、亮度、动画、遮挡和背景。训练、验证、测试集按牌局/截图来源隔离，避免同一局的近似帧泄漏到测试集。

## 训练
1. 在 macOS 安装支持 Create ML 的 Xcode。
2. 将 `CreateMLTrain.swift` 中 `datasetURL` 改成数据集目录。
3. 在 Swift Playgrounds 或 macOS Swift Command Line target 运行脚本。
4. 评估每类 precision/recall、混淆矩阵和真实牌局端到端准确率。
5. 将生成的 `MahjongTileClassifier.mlmodel` 加入 iOS App target。
6. 在 `TileRecognizer.swift` 中使用 `VNCoreMLModel` 推理。

建议：识别“单张牌裁剪分类”和“整桌目标检测/牌框定位”分两阶段做。仅有分类模型并不能自动从整张游戏画面中定位所有牌。
