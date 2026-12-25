import Foundation
import UIKit

struct ScreenFrame {
    let image: UIImage
    let sequence: UInt64
    let capturedAt: Date
}

struct DetectedTile {
    let rect: CGRect
    let code: String
    let confidence: Float
}

struct RecognitionSnapshot {
    let frameSequence: UInt64
    let tiles: [DetectedTile]
    let needsHumanReview: Bool
    let warnings: [String]
}

protocol TileDetectionModel {
    func detectTiles(in image: UIImage) async throws -> [DetectedTile]
}

struct RecognitionPipeline {
    let detector: TileDetectionModel
    let minimumConfidence: Float

    func process(_ frame: ScreenFrame) async throws -> RecognitionSnapshot {
        let raw = try await detector.detectTiles(in: frame.image)
        let accepted = raw.filter { $0.confidence >= minimumConfidence }
        let rejectedCount = raw.count - accepted.count
        var warnings: [String] = []
        if rejectedCount > 0 {
            warnings.append("\(rejectedCount) 张牌低于置信度阈值，需人工确认")
        }
        if accepted.isEmpty {
            warnings.append("未检测到可信牌面；请等待静止画面或手动校正")
        }
        return RecognitionSnapshot(
            frameSequence: frame.sequence,
            tiles: accepted,
            needsHumanReview: rejectedCount > 0 || accepted.isEmpty,
            warnings: warnings
        )
    }
}
