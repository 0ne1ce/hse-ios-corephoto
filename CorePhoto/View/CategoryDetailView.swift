import Foundation
import SwiftUI

struct CategoryDetailView: View {
    let category: PhotoCategory
    let photos: [ClassifiedPhoto]
    @Bindable var viewModel: CategoryViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2)
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(photos) { photo in
                    NavigationLink(value: photo) {
                        ThumbnailView(
                            image: viewModel.thumbnails[photo.id],
                            label: photo.label
                        )
                    }
                }
            }
        }
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(for: ClassifiedPhoto.self) { photo in
            PhotoDetailView(photo: photo, viewModel: viewModel)
        }
        .task {
            await viewModel.loadThumbnails(for: photos)
        }
    }
}

private struct ThumbnailView: View {
    let image: UIImage?
    let label: String

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(1, contentMode: .fill)
                    .clipped()
            } else {
                Rectangle()
                    .fill(.quaternary)
                    .aspectRatio(1, contentMode: .fill)
                    .overlay {
                        ProgressView()
                    }
            }
        }
    }
}
