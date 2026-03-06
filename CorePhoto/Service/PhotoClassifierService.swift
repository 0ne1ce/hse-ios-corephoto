import Vision
import CoreML
import UIKit

final actor PhotoClassifierService {
    private let model: VNCoreMLModel

    init() throws {
        let config = MLModelConfiguration()
        config.computeUnits = .cpuAndNeuralEngine
        let mlModel = try MobileNetV2(configuration: config).model
        self.model = try VNCoreMLModel(for: mlModel)
    }

    func classify(image: CGImage) async -> ClassificationResult {
        var topLabel = "unknown"
        var topConfidence: Float = 0

        let request = VNCoreMLRequest(model: model) { request, _ in
            guard let observations = request.results as? [VNClassificationObservation],
                  let best = observations.first else { return }
            topLabel = best.identifier
            topConfidence = best.confidence
        }
        request.imageCropAndScaleOption = .centerCrop

        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        try? handler.perform([request])

        let category = await PhotoCategory.from(label: topLabel)
        return ClassificationResult(label: topLabel, confidence: topConfidence, category: category)
    }
}
