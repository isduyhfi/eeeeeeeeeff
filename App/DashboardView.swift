import SwiftUI

struct DashboardView: View {
    @StateObject private var frameStore = SharedFrameStore()
    @State private var tileToAdd: MahjongTile = .wan1
    @State private var laiziSelection: MahjongTile? = nil
    @State private var hand: [MahjongTile] = []
    @State private var modelAvailable = false
    @State private var showTileLimitWarning = false

    private let solver = MahjongSolver()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    statusCard
                    BroadcastControl()
                    frameCard
                    manualEntryCard
                    analysisCard
                    capabilityCard
                    privacyCard
                }
                .padding()
            }
            .navigationTitle("游金麻将 AI")
            .onAppear {
                frameStore.startPolling()
                modelAvailable = TileRecognizer().isModelAvailable
            }
            .onDisappear { frameStore.stopPolling() }
            .alert("手牌最多录入 14 张", isPresented: $showTileLimitWarning) {
                Button("知道了", role: .cancel) { }
            }
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("屏幕广播状态", systemImage: "dot.radiowaves.left.and.right")
                .font(.headline)
            HStack(spacing: 8) {
                Circle().fill(frameStore.latestImage == nil ? .gray : .green).frame(width: 8, height: 8)
                Text(frameStore.latestImage == nil ? "等待系统广播帧" : "已接收到屏幕画面")
                    .font(.subheadline)
            }
            Text("必须由你在 iPhone 系统广播面板主动开始；游戏本身可能限制录屏。")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private var frameCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("最新屏幕画面").font(.headline)
            if let image = frameStore.latestImage {
                Image(uiImage: image).resizable().scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                ContentUnavailableView("尚无广播画面", systemImage: "display",
                                       description: Text("启动系统屏幕广播后，这里显示收到的最近一帧。"))
                    .frame(height: 150)
            }
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private var manualEntryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("手动校牌 / 赖子设置").font(.headline)
            Text("自动牌面模型尚未训练完成。先用手动录入验证牌型分析，避免把未识别的牌误当成准确结果。")
                .font(.caption).foregroundStyle(.secondary)

            Picker("赖子牌面", selection: $laiziSelection) {
                Text("未设置").tag(MahjongTile?.none)
                ForEach(MahjongTile.allCases, id: \.self) { tile in
                    Text(tile.displayName).tag(Optional(tile))
                }
            }
            .pickerStyle(.menu)
            Text("按本局规则，红中补牌后翻出的牌面就是赖子；同一牌面全部视为赖子。请在这里选出实际翻出的牌。")
                .font(.caption).foregroundStyle(.secondary)

            HStack {
                Picker("选择要录入的牌", selection: $tileToAdd) {
                    ForEach(MahjongTile.allCases, id: \.self) { tile in
                        Text(tile.displayName).tag(tile)
                    }
                }
                .pickerStyle(.menu)
                Spacer()
                Button {
                    guard hand.count < 14 else { showTileLimitWarning = true; return }
                    hand.append(tileToAdd)
                } label: {
                    Label("加入手牌", systemImage: "plus.circle.fill")
                }
                .buttonStyle(.borderedProminent)
            }

            if hand.isEmpty {
                Text("尚未录入手牌").font(.subheadline).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 44)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 58), spacing: 8)], spacing: 8) {
                    ForEach(Array(hand.enumerated()), id: \.offset) { index, tile in
                        Button {
                            guard hand.indices.contains(index) else { return }
                            hand.remove(at: index)
                        } label: {
                            VStack(spacing: 2) {
                                Text(tile.displayName).font(.headline)
                                if tile == laiziSelection {
                                    Text("赖子").font(.caption2).foregroundStyle(.orange)
                                } else {
                                    Text("移除").font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .background(tile == laiziSelection ? Color.orange.opacity(0.14) : Color.secondary.opacity(0.10),
                                        in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack {
                Text("当前手牌：\(hand.count) 张").font(.subheadline.weight(.semibold))
                Spacer()
                Button("清空") { hand.removeAll() }
                    .disabled(hand.isEmpty)
            }
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private var analysisCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("牌型结构分析").font(.headline)
            if laiziSelection == nil {
                Text("请先设置本局实际翻出的赖子牌面，再进行分析。")
                    .font(.subheadline).foregroundStyle(.secondary)
            } else if hand.count == 13 {
                let waits = solver.waitingTiles(for: hand, laizi: laiziSelection)
                Text("13 张手牌的结构听牌检查")
                    .font(.subheadline)
                if waits.isEmpty {
                    Text("目前没有找到标准牌型听口，或录入牌数/赖子设置需要复核。")
                        .font(.caption).foregroundStyle(.secondary)
                } else {
                    Text("结构上可等待：" + waits.map(\.displayName).joined(separator: "、"))
                        .font(.subheadline.weight(.semibold))
                    Text("仅检查标准四面子一雀头，并把所选赖子当作万能牌。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            } else if hand.count == 14 {
                let options = solver.discardAnalyses(for: hand, laizi: laiziSelection)
                Text("14 张手牌的弃牌后听口候选（按听口种类数排序）")
                    .font(.subheadline)
                if options.allSatisfy({ $0.waitingTiles.isEmpty }) {
                    Text("尚未找到标准结构听口候选；请检查录入和规则。")
                        .font(.caption).foregroundStyle(.secondary)
                } else {
                    ForEach(options) { option in
                        HStack(alignment: .top) {
                            Text("打 \(option.discardedTile.displayName)").font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(option.waitingTiles.isEmpty ? "未听牌" : option.waitingTiles.map(\.displayName).joined(separator: "、"))
                                .font(.caption).multilineTextAlignment(.trailing)
                        }
                        .padding(.vertical, 3)
                    }
                    Text("这只是牌型结构比较，不代表最优策略；未评估对手弃牌、场上剩余牌和游金番型。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            } else {
                Text("录入 13 张可检查听口；录入 14 张可比较各弃一张后的结构听口。")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private var capabilityCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("功能状态").font(.headline)
            Label(modelAvailable ? "检测到 MahjongTileClassifier 模型" : "自动识牌模型未安装",
                  systemImage: modelAvailable ? "checkmark.circle.fill" : "exclamationmark.triangle")
            Label("ReplayKit 屏幕帧接收模块已接入", systemImage: "rectangle.inset.filled")
            Label("标准胡牌 + 赖子通配结构检查已实现", systemImage: "function")
            Label("完整游金番型 / 七对 / 杠补计分尚未实现", systemImage: "info.circle")
            Text("模型文件缺失时不会自动猜牌，也不会自动点击或替玩家出牌。")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private var privacyCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("权限与隐私").font(.headline)
            Text("只在你主动启动系统屏幕广播后接收画面。不申请通讯录、定位、摄像头或麦克风权限；默认不上传屏幕帧。")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}
