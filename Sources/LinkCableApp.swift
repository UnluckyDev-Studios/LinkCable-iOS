import SwiftUI
@preconcurrency import MelonDSDeltaCore

@main
struct LinkCableApp: App {
    @StateObject private var library = GameLibraryStore()

    init() {
        // Register DS core as early as possible
        DSEmulator.registerCore()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
        }
    }
}
