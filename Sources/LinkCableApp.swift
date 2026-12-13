import SwiftUI

@main
struct LinkCableApp: App {
    @StateObject private var library = GameLibraryStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
        }
    }
}
