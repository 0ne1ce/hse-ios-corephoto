import Foundation

struct ClassificationResult: Sendable {
    let label: String
    let confidence: Float
    let category: PhotoCategory
}
