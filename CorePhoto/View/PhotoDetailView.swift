import Foundation
import SwiftUI

struct PhotoDetailView: View {
    let photo: ClassifiedPhoto
    @Bindable var viewModel: CategoryViewModel

    @State private var fullImage: UIImage?

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    ZStack {
                        if let fullImage {
                            Image(uiImage: fullImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: geometry.size.width)
                        } else if let thumbnail = viewModel.thumbnails[photo.id] {
                            Image(uiImage: thumbnail)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: geometry.size.width)
                                .overlay {
                                    ProgressView()
                                        .tint(.white)
                                }
                        } else {
                            Rectangle()
                                .fill(.quaternary)
                                .aspectRatio(4/3, contentMode: .fit)
                                .overlay { ProgressView() }
                        }
                    }

                    classificationInfo
                        .padding()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            fullImage = await viewModel.loadFullImage(for: photo)
        }
    }

    private var classificationInfo: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: photo.category.icon)
                    .foregroundStyle(.tint)
                Text(photo.category.title)
                    .font(.title3.bold())
            }

            HStack {
                Label("Класс:", systemImage: "tag.fill")
                    .foregroundStyle(.secondary)
                Text(photo.label)
                    .font(.subheadline.monospaced())
            }

            HStack {
                Label("Уверенность:", systemImage: "chart.bar.fill")
                    .foregroundStyle(.secondary)
                Text("\(Int(photo.confidence * 100))%")
                    .font(.subheadline.bold())
                    .foregroundStyle(confidenceColor)
            }

            ProgressView(value: Double(photo.confidence))
                .tint(confidenceColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var confidenceColor: Color {
        if photo.confidence > 0.7 { return .green }
        if photo.confidence > 0.4 { return .orange }
        return .red
    }
}
