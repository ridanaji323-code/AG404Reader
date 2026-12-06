import SwiftUI

@main
struct RAG404ReaderApp: App {
    @StateObject private var library = ReaderLibrary()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
                .tint(.red)
        }
    }
}
