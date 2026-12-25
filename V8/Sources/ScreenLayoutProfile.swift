import Foundation
import CoreGraphics

/// Normalized 0...1 screen regions. Initial values are rough anchors
/// based on the supplied 1536x706 landscape screenshot.
struct ScreenLayoutProfile: Codable {
    var handRegion = CGRect(x: 0.075, y: 0.785, width: 0.78, height: 0.205)
    var laiziIndicatorRegion = CGRect(x: 0.092, y: 0.005, width: 0.052, height: 0.14)
    var centerTableRegion = CGRect(x: 0.30, y: 0.20, width: 0.40, height: 0.52)
    var leftPlayerRegion = CGRect(x: 0.04, y: 0.22, width: 0.18, height: 0.55)
    var rightPlayerRegion = CGRect(x: 0.78, y: 0.22, width: 0.18, height: 0.55)

    func pixelRect(for normalized: CGRect, imageWidth: CGFloat, imageHeight: CGFloat) -> CGRect {
        CGRect(x: normalized.minX * imageWidth,
               y: normalized.minY * imageHeight,
               width: normalized.width * imageWidth,
               height: normalized.height * imageHeight)
    }
}
