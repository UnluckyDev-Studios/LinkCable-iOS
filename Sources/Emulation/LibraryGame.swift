import Foundation
@preconcurrency import DeltaCore
@preconcurrency import MelonDSDeltaCore

/// Adapts a library ROM file to DeltaCore's GameProtocol.
struct LibraryGame: GameProtocol {
    let fileURL: URL
    let gameSaveURL: URL
    let type: GameType

    init?(fileURL: URL, system: Game.System) {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        self.fileURL = fileURL
        let savesDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Saves", isDirectory: true)
        try? FileManager.default.createDirectory(at: savesDir, withIntermediateDirectories: true)
        self.gameSaveURL = savesDir.appendingPathComponent(fileURL.deletingPathExtension().lastPathComponent)
            .appendingPathExtension("dsv")
        switch system {
        case .nds:
            self.type = GameType.ds
        case .gba, .gb:
            // Native DS core only for now; GBA via MelonDS dual-slot is separate.
            return nil
        }
    }
}
