import SwiftUI
import UniformTypeIdentifiers

private enum AppTab: Hashable { case library, link, settings }

struct RootView: View {
    @State private var tab: AppTab = .library
    @StateObject private var library = GameLibraryStore()

    var body: some View {
        TabView(selection: $tab) {
            LibraryView(store: library).tag(AppTab.library)
                .tabItem { Label("Spiele", systemImage: "square.grid.2x2.fill") }
            LinkHubView().tag(AppTab.link)
                .tabItem { Label("Link", systemImage: "point.3.connected.trianglepath.dotted") }
            SettingsScreen(gameCount: library.games.count).tag(AppTab.settings)
                .tabItem { Label("Einstellungen", systemImage: "gearshape.fill") }
        }
        .tint(Color.cyan)
    }
}

private struct LibraryView: View {
    @ObservedObject var store: GameLibraryStore
    @State private var showingImporter = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.045, blue: 0.065).ignoresSafeArea()
                Group {
                    if store.games.isEmpty {
                        emptyState
                    } else {
                        gameList
                    }
                }
            }
            .navigationTitle("LinkCable")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingImporter = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .accessibilityLabel("Spiele importieren")
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.ndsROM, .gbaROM, .gbcROM, .gbROM],
                allowsMultipleSelection: true
            ) { result in
                switch result {
                case .success(let urls): store.importFiles(from: urls)
                case .failure(let error): store.lastImportMessage = "Dateiauswahl fehlgeschlagen: \(error.localizedDescription)"
                }
            }
            .alert("Spielebibliothek", isPresented: Binding(
                get: { store.lastImportMessage != nil },
                set: { if !$0 { store.lastImportMessage = nil } }
            )) {
                Button("OK", role: .cancel) { store.lastImportMessage = nil }
            } message: {
                Text(store.lastImportMessage ?? "")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 54, weight: .medium))
                .foregroundStyle(.cyan)
            Text("Deine Spiele")
                .font(.largeTitle.bold())
            Text("Importiere deine eigenen Nintendo-DS- oder Game-Boy-Spieldateien über das Plus oben rechts.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button { showingImporter = true } label: {
                Label("Spiele importieren", systemImage: "tray.and.arrow.down.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(15)
                    .background(.cyan.opacity(0.18), in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
        }
        .padding(24)
    }

    private var gameList: some View {
        List {
            Section("Deine Spiele · \(store.games.count)") {
                ForEach(store.games) { game in
                    HStack(spacing: 14) {
                        Image(systemName: game.system == .nds ? "rectangle.on.rectangle" : "gamecontroller")
                            .font(.title2)
                            .foregroundStyle(.cyan)
                            .frame(width: 42, height: 42)
                            .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(game.title).font(.headline)
                            Text(game.system.rawValue).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                    }
                    .listRowBackground(Color.white.opacity(0.045))
                    .swipeActions {
                        Button("Löschen", role: .destructive) { store.delete(game) }
                    }
                }
            }
            Section {
                Text("Die Spiele sind importiert und lokal gespeichert. Abspielen ist noch nicht verfügbar, da die Emulator-Cores noch integriert werden müssen.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
    }
}

private struct LinkHubView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("LinkCable") {
                    Label("Freunde", systemImage: "person.2")
                    Label("Tausch", systemImage: "arrow.left.arrow.right")
                    Label("Multiplayer", systemImage: "wifi")
                }
                Section {
                    Text("Verbindungen sind noch nicht implementiert. Dafür müssen zuerst das originale Netzwerkprotokoll und die benötigten Server-Schnittstellen nachvollzogen werden.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Link")
        }
    }
}

private struct SettingsScreen: View {
    let gameCount: Int

    var body: some View {
        NavigationStack {
            List {
                Section("Emulatoren") {
                    LabeledContent("Nintendo DS", value: "Noch nicht integriert")
                    LabeledContent("Game Boy Advance", value: "Noch nicht integriert")
                }
                Section("Bibliothek") {
                    LabeledContent("Importierte Spiele", value: "\(gameCount)")
                    LabeledContent("Speicherort", value: "Lokal auf diesem iPhone")
                }
                Section("App") {
                    LabeledContent("Version", value: "0.2.0")
                    LabeledContent("Plattform", value: "iOS")
                }
            }
            .navigationTitle("Einstellungen")
        }
    }
}
