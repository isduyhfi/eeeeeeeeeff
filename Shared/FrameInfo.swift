import Foundation

struct FrameInfo: Codable {
    /// Distinguishes a new broadcast session from a previous session whose
    /// sequence counter may also have started at 1.
    let sessionID: UUID
    let sequence: UInt64
    let capturedAt: Date
    let width: Int
    let height: Int
}
