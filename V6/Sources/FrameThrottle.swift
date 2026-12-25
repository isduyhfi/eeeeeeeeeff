import Foundation

/// Simple time-based frame gate. Call from a serial processing queue.
struct FrameThrottle {
    let minimumInterval: TimeInterval
    private(set) var lastAcceptedAt: Date?

    mutating func shouldAccept(_ timestamp: Date) -> Bool {
        guard let lastAcceptedAt else {
            self.lastAcceptedAt = timestamp
            return true
        }
        guard timestamp.timeIntervalSince(lastAcceptedAt) >= minimumInterval else {
            return false
        }
        self.lastAcceptedAt = timestamp
        return true
    }
}
