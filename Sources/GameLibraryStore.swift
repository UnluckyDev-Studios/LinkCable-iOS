import Foundation
import UniformTypeIdentifiers
import Combine

struct Game: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var fileName: String
    var system: System
    var importedAt: Date
    var lastPlayedAt: Date?

    enum System: String, Codable, CaseIterable {
        case nds = "Nintendo DS"
        case gba = "Game Boy Advance"
        case gb = "Game Boy / Color"

        var shortName: String {
            switch self {
            case .nds: return "NDS"
            case .gba: return "GBA"
            case .gb: return "GB"
            }
        }

        var iconName: String {
            switch self {
            case .nds: return "rectangle.split.2x1"
            case .gba: return "gamecontroller"
            case .gb: return "rectangle.portrait"
            }
        }
    }
}

@MainActor
final class GameLibraryStore: ObservableObject {
    @Published private(set) var games: [Game] = []
    @Published var lastImportMessage: String?
    @Published var isImporting = false

    private let fileManager = FileManager.default
    private let metadataName = "library.json"

    private var romDirectory: URL {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("ROMs", isDirectory: true)
    }

    init() {
        loadLibrary()
    }

    func importFiles(from urls: [URL]) {
        isImporting = true
        defer { isImporting = false }

        var importedCount = 0
        var skipped: [String] = []

        do {
            try fileManager.createDirectory(at: romDirectory, withIntermediateDirectories: true)

            for url in urls {
                let accessing = url.startAccessingSecurityScopedResource()
                defer { if accessing { url.stopAccessingSecurityScopedResource() } }

                let ext = url.pathExtension.lowercased()
                guard let system = system(for: ext) else {
                    skipped.append(url.lastPathComponent)
                    continue
                }

                let dest = uniqueDestination(for: url.lastPathComponent)
                try fileManager.copyItem(at: url, to: dest)

                let title = dest.deletingPathExtension().lastPathComponent
                let game = Game(
                    id: UUID(),
                    title: title,
                    fileName: dest.lastPathComponent,
                    system: system,
                    importedAt: Date(),
                    lastPlayedAt: nil
                )
                games.append(game)
                importedCount += 1
            }

            try saveLibrary()

            if skipped.isEmpty {
                lastImportMessage = importedCount == 1
                    ? "1 Spiel importiert."
                    : "\(importedCount) Spiele importiert."
            } else {
                lastImportMessage = "\(importedCount) Spiel(e) importiert. Übersprungen: \(skipped.joined(separator: ", "))"
            }
        } catch {
            lastImportMessage = "Import fehlgeschlagen: \(error.localizedDescription)"
        }
    }

    func delete(_ game: Game) {
        let fileURL = romDirectory.appendingPathComponent(game.fileName)
        try? fileManager.removeItem(at: fileURL)
        games.removeAll { $0.id == game.id }
        try? saveLibrary()
    }

    func markPlayed(_ game: Game) {
        guard let idx = games.firstIndex(where: { $0.id == game.id }) else { return }
        games[idx].lastPlayedAt = Date()
        try? saveLibrary()
    }

    func fileURL(for game: Game) -> URL {
        romDirectory.appendingPathComponent(game.fileName)
    }

    private func system(for ext: String) -> Game.System? {
        switch ext {
        case "nds": return .nds
        case "gba": return .gba
        case "gbc", "gb": return .gb
        default: return nil
        }
    }

    private func uniqueDestination(for originalName: String) -> URL {
        let base = URL(fileURLWithPath: originalName).deletingPathExtension().lastPathComponent
        let ext = URL(fileURLWithPath: originalName).pathExtension
        var candidate = romDirectory.appendingPathComponent(originalName)
        var index = 2
        while fileManager.fileExists(atPath: candidate.path) {
            candidate = romDirectory.appendingPathComponent("\(base)-\(index).\(ext)")
            index += 1
        }
        return candidate
    }

    private func metadataURL() -> URL {
        romDirectory.appendingPathComponent(metadataName)
    }

    private func loadLibrary() {
        do {
            try fileManager.createDirectory(at: romDirectory, withIntermediateDirectories: true)
            let url = metadataURL()
            guard fileManager.fileExists(atPath: url.path) else { return }
            let decoded = try JSONDecoder().decode([Game].self, from: Data(contentsOf: url))
            games = decoded.filter {
                fileManager.fileExists(atPath: romDirectory.appendingPathComponent($0.fileName).path)
            }
        } catch {
            games = []
            lastImportMessage = "Die lokale Spieleliste konnte nicht gelesen werden."
        }
    }

    private func saveLibrary() throws {
        let data = try JSONEncoder().encode(games)
        try data.write(to: metadataURL(), options: .atomic)
    }
}

extension UTType {
    static let ndsROM = UTType(filenameExtension: "nds") ?? .data
    static let gbaROM = UTType(filenameExtension: "gba") ?? .data
    static let gbcROM = UTType(filenameExtension: "gbc") ?? .data
    static let gbROM = UTType(filenameExtension: "gb") ?? .data
}
