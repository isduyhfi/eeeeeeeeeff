import Foundation
import Combine
import UIKit

@MainActor
final class SharedFrameStore: ObservableObject {
    @Published private(set) var latestImage: UIImage?
    private var timer: Timer?
    private var lastFrameIdentifier: String?

    func startPolling() {
        guard timer == nil else { return }
        loadLatestFrame()
        timer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.loadLatestFrame() }
        }
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    private func loadLatestFrame() {
        guard let infoURL = AppGroupConfig.frameInfoURL,
              let imageURL = AppGroupConfig.latestFrameURL,
              let data = try? Data(contentsOf: infoURL),
              let info = try? JSONDecoder().decode(FrameInfo.self, from: data) else {
            latestImage = nil
            lastFrameIdentifier = nil
            return
        }

        let frameIdentifier = "\(info.sessionID.uuidString):\(info.sequence)"
        guard frameIdentifier != lastFrameIdentifier else { return }
        guard let imageData = try? Data(contentsOf: imageURL),
              let image = UIImage(data: imageData) else { return }

        lastFrameIdentifier = frameIdentifier
        latestImage = image
    }
}
