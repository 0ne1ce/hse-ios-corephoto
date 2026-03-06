import Foundation
import Photos

struct ClassifiedPhoto: Identifiable, Hashable, Sendable {
    let id: String
    let asset: PHAsset
    let category: PhotoCategory
    let label: String
    let confidence: Float
}
