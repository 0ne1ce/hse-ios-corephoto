import Foundation
import SwiftUI
import Photos
import Observation

enum AuthStatus {
    case notDetermined
    case authorized
    case denied
}

@Observable
final class MainViewModel {
    var categorizedPhotos: [PhotoCategory: [ClassifiedPhoto]] = [:]
    var isScanning = false
    var progress: Double = 0
    var totalPhotos = 0
    var processedPhotos = 0
    var authStatus: AuthStatus = .notDetermined
    var errorMessage: String?

    private let libraryService: PhotoLibraryService
    private let classifierService: PhotoClassifierService?

    init(libraryService: PhotoLibraryService, classifierService: PhotoClassifierService?) {
        self.libraryService = libraryService
        self.classifierService = classifierService
    }

    var sortedCategories: [PhotoCategory] {
        PhotoCategory.allCases.filter { categorizedPhotos[$0]?.isEmpty == false }
    }

    var totalClassifiedCount: Int {
        categorizedPhotos.values.reduce(0) { $0 + $1.count }
    }

    func requestAccess() async {
        let status = await libraryService.requestAuthorization()
        switch status {
        case .authorized, .limited:
            authStatus = .authorized
        default:
            authStatus = .denied
        }
    }

    func scanPhotos() async {
        guard let classifierService else {
            errorMessage = "Модель классификации не загружена"
            return
        }

        isScanning = true
        progress = 0
        processedPhotos = 0
        categorizedPhotos = [:]
        errorMessage = nil

        let assets = await libraryService.fetchAllImageAssets(limit: 50)
        totalPhotos = assets.count

        if assets.isEmpty {
            errorMessage = "Фотографии не найдены"
            isScanning = false
            return
        }

        let classificationSize = CGSize(width: 224, height: 224)

        for (index, asset) in assets.enumerated() {
            guard let image = await libraryService.loadImage(for: asset, targetSize: classificationSize),
                  let cgImage = image.cgImage else {
                processedPhotos = index + 1
                progress = Double(processedPhotos) / Double(totalPhotos)
                continue
            }

            let result = await classifierService.classify(image: cgImage)

            let photo = ClassifiedPhoto(
                id: asset.localIdentifier,
                asset: asset,
                category: result.category,
                label: result.label,
                confidence: result.confidence
            )

            categorizedPhotos[result.category, default: []].append(photo)
            processedPhotos = index + 1
            progress = Double(processedPhotos) / Double(totalPhotos)
        }

        isScanning = false
    }

    func photosForCategory(_ category: PhotoCategory) -> [ClassifiedPhoto] {
        categorizedPhotos[category] ?? []
    }
}
