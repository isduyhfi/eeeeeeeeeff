import Foundation
import CreateML

// Run on macOS with a labeled folder dataset.
// Each subfolder name is a class label (e.g. wan1, tong5, zhong).
let datasetURL = URL(fileURLWithPath: "/ABSOLUTE/PATH/TO/TileDataset")
let outputURL = URL(fileURLWithPath: "/ABSOLUTE/PATH/TO/MahjongTileClassifier.mlmodel")

do {
    let training = try MLImageClassifier.DataSource.labeledDirectories(at: datasetURL)
    let parameters = MLImageClassifier.ModelParameters(
        validation: .split(strategy: .automatic),
        maxIterations: 80,
        augmentation: [.crop, .blur, .exposure]
    )
    let model = try MLImageClassifier(trainingData: training, parameters: parameters)
    let evaluation = model.trainingMetrics
    print("Training metrics: \(evaluation)")
    try model.write(to: outputURL)
    print("Saved model to \(outputURL.path)")
} catch {
    fputs("Training failed: \(error)\n", stderr)
    exit(1)
}
