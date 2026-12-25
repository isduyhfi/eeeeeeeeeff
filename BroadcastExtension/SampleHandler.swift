import Foundation
import ReplayKit
import CoreMedia
import CoreVideo
import CoreImage
import ImageIO
import UniformTypeIdentifiers

final class SampleHandler: RPBroadcastSampleHandler {
    private var sequence: UInt64 = 0
    private var sessionID = UUID()
    private var lastProcessedAt: Date?
    private let ciContext = CIContext()

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        sequence = 0
        sessionID = UUID()
        lastProcessedAt = nil
        removeStoredFrame()
    }

    override func broadcastPaused() {}
    override func broadcastResumed() {}

    override func broadcastFinished() {
        removeStoredFrame()
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer,
                                      with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer),
              let groupURL = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: AppGroupConfig.appGroupIdentifier
              ) else { return }

        let now = Date()
        // Process no more than about two frames per second, independent of
        // the device's actual ReplayKit callback frequency.
        if let lastProcessedAt, now.timeIntervalSince(lastProcessedAt) < 0.5 { return }

        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        let imageURL = groupURL.appendingPathComponent(AppGroupConfig.latestFrameName)
        let infoURL = groupURL.appendingPathComponent(AppGroupConfig.frameInfoName)

        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            data, UTType.jpeg.identifier as CFString, 1, nil
        ) else { return }
        CGImageDestinationAddImage(
            destination, cgImage,
            [kCGImageDestinationLossyCompressionQuality: 0.55] as CFDictionary
        )
        guard CGImageDestinationFinalize(destination) else { return }

        let nextSequence = sequence + 1
        do {
            try (data as Data).write(to: imageURL, options: .atomic)
            let info = FrameInfo(
                sessionID: sessionID, sequence: nextSequence, capturedAt: now,
                width: width, height: height
            )
            let infoData = try JSONEncoder().encode(info)
            try infoData.write(to: infoURL, options: .atomic)
            sequence = nextSequence
            lastProcessedAt = now
        } catch {
            // Avoid terminating the broadcast for a transient shared-container write failure.
        }
    }

    private func removeStoredFrame() {
        guard let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: AppGroupConfig.appGroupIdentifier
        ) else { return }
        let files = [AppGroupConfig.latestFrameName, AppGroupConfig.frameInfoName]
        for name in files {
            try? FileManager.default.removeItem(at: groupURL.appendingPathComponent(name))
        }
    }
}
