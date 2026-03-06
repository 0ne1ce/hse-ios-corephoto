import Foundation
import SwiftUI

struct MainView: View {
    @Bindable var viewModel: MainViewModel
    let libraryService: PhotoLibraryService

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.authStatus {
                case .notDetermined:
                    requestAccessView
                case .denied:
                    deniedView
                case .authorized:
                    authorizedView
                }
            }
            .navigationTitle("CorePhoto")
        }
        .task {
            await viewModel.requestAccess()
        }
    }

    private var requestAccessView: some View {
        VStack(spacing: 20) {
            ProgressView()
            Text("Запрашиваем доступ к фото...")
                .foregroundStyle(.secondary)
        }
    }

    private var deniedView: some View {
        ContentUnavailableView(
            "Нет доступа к фото",
            systemImage: "photo.badge.exclamationmark",
            description: Text("Откройте Настройки и разрешите доступ к фотобиблиотеке")
        )
    }

    @ViewBuilder
    private var authorizedView: some View {
        if viewModel.isScanning {
            scanningView
        } else if viewModel.sortedCategories.isEmpty {
            emptyStateView
        } else {
            categoriesGrid
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "wand.and.stars")
                .font(.system(size: 64))
                .foregroundStyle(.tint)

            Text("Умная сортировка фото")
                .font(.title2.bold())

            Text("Приложение отсканирует вашу фотобиблиотеку и автоматически распределит фото по альбомам: питомцы, еда, природа")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Button {
                Task { await viewModel.scanPhotos() }
            } label: {
                Label("Сканировать фото", systemImage: "magnifyingglass")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 48)
        }
    }

    private var scanningView: some View {
        VStack(spacing: 20) {
            ProgressView(value: viewModel.progress) {
                Text("Классификация фотографий...")
                    .font(.headline)
            } currentValueLabel: {
                Text("\(viewModel.processedPhotos) из \(viewModel.totalPhotos)")
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 40)

            Text("\(Int(viewModel.progress * 100))%")
                .font(.largeTitle.bold().monospacedDigit())
                .foregroundStyle(.tint)
                .contentTransition(.numericText())
                .animation(.default, value: viewModel.processedPhotos)
        }
    }

    private var categoriesGrid: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Найдено \(viewModel.totalClassifiedCount) фото")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        Task { await viewModel.scanPhotos() }
                    } label: {
                        Label("Обновить", systemImage: "arrow.clockwise")
                            .font(.subheadline)
                    }
                }
                .padding(.horizontal)

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(viewModel.sortedCategories) { category in
                        NavigationLink(value: category) {
                            CategoryCard(
                                category: category,
                                count: viewModel.photosForCategory(category).count
                            )
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationDestination(for: PhotoCategory.self) { category in
            CategoryDetailView(
                category: category,
                photos: viewModel.photosForCategory(category),
                viewModel: CategoryViewModel(libraryService: libraryService)
            )
        }
    }
}

private struct CategoryCard: View {
    let category: PhotoCategory
    let count: Int

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: category.icon)
                .font(.system(size: 36))
                .foregroundStyle(.white)
                .frame(width: 72, height: 72)
                .background(gradient(for: category))
                .clipShape(RoundedRectangle(cornerRadius: 16))

            VStack(spacing: 4) {
                Text(category.title)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text("\(count) фото")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func gradient(for category: PhotoCategory) -> LinearGradient {
        switch category {
        case .pets:
            LinearGradient(colors: [.orange, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .food:
            LinearGradient(colors: [.red, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .nature:
            LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .other:
            LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}
