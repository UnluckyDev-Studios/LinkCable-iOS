import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct Game: Identifiable, Codable, Equatable {
    enum System: String, Codable {
        case nds = "Nintendo DS"
        case gba = "Game Boy Advance"
        case gb = "Game Boy"
    }

    let id: UUID
    let title: String
    let fileName: String
    let system: System
    let importedAt: Date

    init(id: UUID = UUID(), title: String, fileName: String, system: System, importedAt: Date = .now) {
        self.id = id
        self.title = title
        self.fileName = fileName
        self.system = system
        self.importedAt = importedAt
    }
}

@MainActor
final class GameLibraryStore: ObservableObject {
    @Published private(set) var games: [Game] = []
    @Published var lastImportMessage: String?

    private let fileManager = FileManager.default
    private let metadataName = "library.json"

    init() {
        loadLibrary()
    }

    var romDirectory: URL {
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appendingPathComponent("ROMs", isDirectory: true)
    }

    func importFiles(from urls: [URL]) {
        do {
            try fileManager.createDirectory(at: romDirectory, withIntermediateDirectories: true)
            var importedCount = 0
            var skipped: [String] = []

            for sourceURL in urls {
                let ext = sourceURL.pathExtension.lowercased()
                guard let system = system(for: ext) else {
                    skipped.append(sourceURL.lastPathComponent)
                    continue
                }

                let didAccess = sourceURL.startAccessingSecurityScopedResource()
                defer {
                    if didAccess { sourceURL.stopAccessingSecurityScopedResource() }
                }

                let destination = uniqueDestination(for: sourceURL.lastPathComponent)
                try fileManager.copyItem(at: sourceURL, to: destination)
                let game = Game(
                    title: sourceURL.deletingPathExtension().lastPathComponent,
                    fileName: destination.lastPathComponent,
                    system: system
                )
                games.append(game)
                importedCount += 1
            }

            try saveLibrary()
            if importedCount == 0 {
                lastImportMessage = "Keine unterstützten Spieldateien gefunden. ZIP-Dateien werden noch nicht entpackt."
            } else if skipped.isEmpty {
                lastImportMessage = "\(importedCount) Spiel(e) wurden importiert."
            } else {
                lastImportMessage = "\(importedCount) Spiel(e) importiert. Nicht unterstützt: \(skipped.joined(separator: ", "))"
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
            games = try JSONDecoder().decode([Game].self, from: Data(contentsOf: url))
                .filter { fileManager.fileExists(atPath: romDirectory.appendingPathComponent($0.fileName).path) }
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
