import SwiftUI
import UniformTypeIdentifiers
import WebKit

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
        .onReceive(NotificationCenter.default.publisher(for: .switchToLinkTab)) { _ in
            tab = .link
        }
    }
}

// MARK: - Library

private struct LibraryView: View {
    @EnvironmentObject private var store: GameLibraryStore
    @State private var showingImporter = false
    @State private var gameToDelete: Game?
    @State private var showDeleteConfirm = false
    @State private var selectedGame: Game?
    @State private var playGame: Game?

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
            .sheet(item: $selectedGame) { game in
                GameDetailSheet(game: game, onPlay: {
                    selectedGame = nil
                    playGame = game
                })
                .environmentObject(store)
            }
            .fullScreenCover(item: $playGame) { game in
                NavigationStack {
                    EmulatorView(fileURL: store.fileURL(for: game), title: game.title)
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
                Button {
                    selectedGame = game
                } label: {
                    GameRow(game: game)
                }
                .buttonStyle(.plain)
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
                    .foregroundStyle(.primary)
                Text(game.system.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(game.system.shortName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.cyan)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.cyan.opacity(0.2))
                .clipShape(Capsule())
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

private struct GameDetailSheet: View {
    let game: Game
    var onPlay: (() -> Void)? = nil
    @EnvironmentObject private var store: GameLibraryStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.045, blue: 0.065)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.cyan.opacity(0.15))
                            .frame(width: 88, height: 88)
                        Image(systemName: game.system.iconName)
                            .font(.system(size: 36))
                            .foregroundStyle(.cyan)
                    }
                    .padding(.top, 12)

                    VStack(spacing: 6) {
                        Text(game.title)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                        Text(game.system.rawValue)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        infoRow("Datei", game.fileName)
                        infoRow("Importiert", game.importedAt.formatted(date: .abbreviated, time: .shortened))
                        if let last = game.lastPlayedAt {
                            infoRow("Zuletzt gespielt", last.formatted(date: .abbreviated, time: .shortened))
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 0.06, green: 0.08, blue: 0.11))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)

                    VStack(spacing: 12) {
                        if game.system == .nds {
                            Button {
                                dismiss()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                    onPlay?()
                                }
                            } label: {
                                Label("Native starten (DS)", systemImage: "play.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.cyan.opacity(0.35))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }

                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                NotificationCenter.default.post(name: .switchToLinkTab, object: nil)
                            }
                        } label: {
                            Label("Link-Tab (Website)", systemImage: "point.3.connected.trianglepath.dotted")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.cyan.opacity(0.2))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)

                        Text(game.system == .nds
                              ? "DS läuft über MelonDSDeltaCore (AGPL). Multiplayer weiter über den Link-Tab."
                              : "GBA/GB: nativer Core folgt. Bis dahin Link-Tab oder externe Emulatoren.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 28)

                    Spacer()
                }
            }
            .navigationTitle("Spiel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .lineLimit(1)
        }
        .font(.subheadline)
    }
}

// MARK: - Link Hub (WebView)

private struct LinkHubView: View {
    @State private var isLoading = true
    @State private var pageTitle = "LinkCable"
    @State private var canGoBack = false
    @State private var reloadToken = 0

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.045, blue: 0.065)
                    .ignoresSafeArea()

                LinkWebView(
                    url: URL(string: "https://linkcable.app")!,
                    isLoading: $isLoading,
                    pageTitle: $pageTitle,
                    canGoBack: $canGoBack,
                    reloadToken: reloadToken
                )
                .ignoresSafeArea(edges: .bottom)

                if isLoading {
                    ProgressView()
                        .scaleEffect(1.2)
                        .tint(.cyan)
                }
            }
            .navigationTitle(pageTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        NotificationCenter.default.post(name: .linkWebGoBack, object: nil)
                    } label: {
                        Image(systemName: "chevron.backward")
                    }
                    .disabled(!canGoBack)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        reloadToken += 1
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
    }
}

extension Notification.Name {
    static let linkWebGoBack = Notification.Name("linkWebGoBack")
    static let switchToLinkTab = Notification.Name("switchToLinkTab")
}

private struct LinkWebView: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    @Binding var pageTitle: String
    @Binding var canGoBack: Bool
    var reloadToken: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.035, green: 0.045, blue: 0.065, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor

        context.coordinator.webView = webView

        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.handleGoBack),
            name: .linkWebGoBack,
            object: nil
        )

        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if context.coordinator.lastReloadToken != reloadToken {
            context.coordinator.lastReloadToken = reloadToken
            webView.reload()
        }
    }

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        NotificationCenter.default.removeObserver(coordinator)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: LinkWebView
        weak var webView: WKWebView?
        var lastReloadToken: Int = 0

        init(_ parent: LinkWebView) {
            self.parent = parent
        }

        @objc func handleGoBack() {
            webView?.goBack()
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
            parent.pageTitle = webView.title?.isEmpty == false ? (webView.title ?? "LinkCable") : "LinkCable"
            parent.canGoBack = webView.canGoBack
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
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
                            Text("0.3.0")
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
                        Text("ROMs und Spielstände bleiben lokal auf dem Gerät. Die Website im Link-Tab läuft in einer isolierten WebView.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } header: {
                        Text("Datenschutz")
                    }

                    Section {
                        Text("Native DS- und GBA-Emulatoren sind noch nicht integriert. Der Link-Tab öffnet die offizielle LinkCable-Website, damit Räume und Multiplayer schon jetzt nutzbar sind.")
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
