import Foundation
import Vision
import CoreML
import UIKit

struct TilePrediction {
    let tileCode: String
    let confidence: Float
}

final class TileRecognizer {
    enum RecognitionError: Error {
        case modelNotInstalled
        case invalidImage
    }

    private let model: VNCoreMLModel?

    var isModelAvailable: Bool { model != nil }

    init() {
        if let url = Bundle.main.url(forResource: "MahjongTileClassifier", withExtension: "mlmodelc"),
           let ml = try? MLModel(contentsOf: url),
           let visionModel = try? VNCoreMLModel(for: ml) {
            model = visionModel
        } else {
            model = nil
        }
    }

    func recognize(_ image: UIImage, minimumConfidence: Float = 0.80) throws -> [TilePrediction] {
        guard let cgImage = image.cgImage else { throw RecognitionError.invalidImage }
        guard let model else { throw RecognitionError.modelNotInstalled }

        let request = VNCoreMLRequest(model: model)
        request.imageCropAndScaleOption = .centerCrop
        try VNImageRequestHandler(cgImage: cgImage).perform([request])

        let observations = (request.results as? [VNClassificationObservation]) ?? []
        return observations.compactMap { item in
            guard item.confidence >= minimumConfidence else { return nil }
            return TilePrediction(tileCode: item.identifier, confidence: item.confidence)
        }
    }
}
