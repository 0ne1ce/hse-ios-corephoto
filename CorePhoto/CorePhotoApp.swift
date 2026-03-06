import SwiftUI

@main
struct CorePhotoApp: App {
    @State private var libraryService = PhotoLibraryService()
    @State private var viewModel: MainViewModel

    init() {
        let library = PhotoLibraryService()
        let classifier = try? PhotoClassifierService()
        _libraryService = State(initialValue: library)
        _viewModel = State(initialValue: MainViewModel(libraryService: library, classifierService: classifier))
    }

    var body: some Scene {
        WindowGroup {
            MainView(viewModel: viewModel, libraryService: libraryService)
        }
    }
}
