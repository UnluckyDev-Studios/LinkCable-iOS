import SwiftUI
import UniformTypeIdentifiers

private enum AppTab: Hashable {
    case library, link, settings
}

struct RootView: View {
    @EnvironmentObject private var library: GameLibraryStore
    @State private var tab: AppTab = .library

    var body: some View {
        TabView(selection: $tab) {
            LibraryView()
                .tag(AppTab.library)
                .tabItem {
                    Label("Spiele", systemImage: "square.grid.2x2.fill")
                }

            LinkHubView()
                .tag(AppTab.link)
                .tabItem {
                    Label("Link", systemImage: "point.3.connected.trianglepath.dotted")
                }

            SettingsScreen()
                .tag(AppTab.settings)
                .tabItem {
                    Label("Einstellungen", systemImage: "gearshape.fill")
                }
        }
        .tint(Color.cyan)
    }
}

// MARK: - Library

private struct LibraryView: View {
    @EnvironmentObject private var store: GameLibraryStore
    @State private var showingImporter = false
    @State private var gameToDelete: Game?
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.045, blue: 0.065)
                    .ignoresSafeArea()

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
                    Button {
                        showingImporter = true
                    } label: {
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
                case .success(let urls):
                    store.importFiles(from: urls)
                case .failure(let error):
                    store.lastImportMessage = "Dateiauswahl fehlgeschlagen: \(error.localizedDescription)"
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
            .confirmationDialog(
                "Spiel löschen?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Löschen", role: .destructive) {
                    if let game = gameToDelete {
                        store.delete(game)
                    }
                    gameToDelete = nil
                }
                Button("Abbrechen", role: .cancel) {
                    gameToDelete = nil
                }
            } message: {
                if let game = gameToDelete {
                    Text("„\(game.title)“ wird unwiderruflich gelöscht.")
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "square.stack.3d.up.slash")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)

            Text("Noch keine Spiele")
                .font(.title2.bold())

            Text("Tippe auf + und wähle deine .nds-, .gba-, .gbc- oder .gb-Dateien.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button {
                showingImporter = true
            } label: {
                Label("Spiele importieren", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.cyan.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
    }

    private var gameList: some View {
        List {
            ForEach(store.games) { game in
                GameRow(game: game)
                    .listRowBackground(Color(red: 0.06, green: 0.08, blue: 0.11))
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            gameToDelete = game
                            showDeleteConfirm = true
                        } label: {
                            Label("Löschen", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}

private struct GameRow: View {
    let game: Game

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.cyan.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: game.system.iconName)
                    .font(.title3)
                    .foregroundStyle(.cyan)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(game.title)
                    .font(.headline)
                    .lineLimit(1)
                Text(game.system.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(game.system.shortName)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.cyan.opacity(0.2))
                .clipShape(Capsule())
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Link Hub

private struct LinkHubView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.045, blue: 0.065)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    Image(systemName: "point.3.connected.trianglepath.dotted")
                        .font(.system(size: 52))
                        .foregroundStyle(.cyan)

                    Text("Link & Multiplayer")
                        .font(.title2.bold())

                    Text("Hier werden später Räume, Freunde und Link-Cable-Sitzungen erscheinen.\n\nAktuell: Die native Emulator- und Protokoll-Anbindung ist noch in Arbeit. Bis dahin kannst du die offizielle Website nutzen.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)

                    Link(destination: URL(string: "https://linkcable.app")!) {
                        Label("linkcable.app öffnen", systemImage: "safari")
                            .font(.headline)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.cyan.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Link")
        }
    }
}

// MARK: - Settings

private struct SettingsScreen: View {
    @EnvironmentObject private var library: GameLibraryStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.045, blue: 0.065)
                    .ignoresSafeArea()

                List {
                    Section {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("0.2.0")
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Text("Spiele in Bibliothek")
                            Spacer()
                            Text("\(library.games.count)")
                                .foregroundStyle(.secondary)
                        }
                    } header: {
                        Text("App")
                    }

                    Section {
                        Text("ROMs und Spielstände bleiben lokal auf dem Gerät. Es werden keine ROM-Dateien hochgeladen.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } header: {
                        Text("Datenschutz")
                    }

                    Section {
                        Text("DS- und GBA-Emulator-Kerne sowie das LinkCable-Protokoll sind noch nicht integriert. Die aktuelle Version bietet die native Hülle und die lokale Spielebibliothek.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } header: {
                        Text("Status")
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Einstellungen")
        }
    }
}
