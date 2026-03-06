import Foundation
import SwiftUI
import Photos

@Observable
final class CategoryViewModel {
    var thumbnails: [String: UIImage] = [:]

    private let libraryService: PhotoLibraryService
    private let thumbnailSize = CGSize(width: 200, height: 200)

    init(libraryService: PhotoLibraryService) {
        self.libraryService = libraryService
    }

    func loadThumbnails(for photos: [ClassifiedPhoto]) async {
        for photo in photos where thumbnails[photo.id] == nil {
            let image = await libraryService.loadThumbnail(
                for: photo.asset,
                size: thumbnailSize
            )
            if let image {
                thumbnails[photo.id] = image
            }
        }
    }

    func loadFullImage(for photo: ClassifiedPhoto) async -> UIImage? {
        await libraryService.loadFullImage(for: photo.asset)
    }
}
