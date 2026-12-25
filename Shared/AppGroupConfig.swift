import Foundation

enum AppGroupConfig {
    // Replace with the same App Group identifier configured for BOTH targets.
    static let appGroupIdentifier = "group.com.example.youjinmahjongai"
    static let latestFrameName = "latest-frame.jpg"
    static let frameInfoName = "frame-info.json"

    static var containerURL: URL? {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupIdentifier
        )
    }

    static var latestFrameURL: URL? {
        containerURL?.appendingPathComponent(latestFrameName)
    }

    static var frameInfoURL: URL? {
        containerURL?.appendingPathComponent(frameInfoName)
    }
}
