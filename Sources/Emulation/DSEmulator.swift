import Foundation
import UIKit
import AVFoundation
@preconcurrency import DeltaCore
@preconcurrency import MelonDSDeltaCore

enum DSButton: CaseIterable {
    case a, b, x, y, l, r, start, select, up, down, left, right

    fileprivate var input: MelonDSGameInput {
        switch self {
        case .a: .a
        case .b: .b
        case .x: .x
        case .y: .y
        case .l: .l
        case .r: .r
        case .start: .start
        case .select: .select
        case .up: .up
        case .down: .down
        case .left: .left
        case .right: .right
        }
    }
}

@MainActor
final class DSEmulator: ObservableObject {
    enum Status: Equatable {
        case idle
        case starting
        case running
        case paused
        case missingROM
        case failed(String)
    }

    @Published private(set) var status: Status = .idle
    let screenRenderer: ScreenRenderer

    private var core: EmulatorCore?
    private var bridge: EmulatorBridging { MelonDS.core.emulatorBridge }

    init() {
        self.screenRenderer = ScreenRenderer()
        Delta.register(MelonDS.core)
        MelonDSEmulatorBridge.shared.isJITEnabled = false
        MelonDSEmulatorBridge.shared.systemType = .ds
    }

    static func registerCore() {
        Delta.register(MelonDS.core)
        MelonDSEmulatorBridge.shared.isJITEnabled = false
    }

    func start(fileURL: URL) {
        stop()

        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            status = .missingROM
            return
        }

        // Audio session before MelonDS touches the mic/engine
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.mixWithOthers, .defaultToSpeaker])
            try session.setActive(true)
        } catch {
            NSLog("Audio session: \(error)")
        }

        let workURL: URL
        do {
            let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            let dir = caches.appendingPathComponent("Play", isDirectory: true)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let dest = dir.appendingPathComponent("current.nds")
            if FileManager.default.fileExists(atPath: dest.path) {
                try FileManager.default.removeItem(at: dest)
            }
            try FileManager.default.copyItem(at: fileURL, to: dest)
            workURL = dest
        } catch {
            status = .failed("ROM-Kopie fehlgeschlagen: \(error.localizedDescription)")
            return
        }

        guard let game = LibraryGame(fileURL: workURL, system: .nds) else {
            status = .missingROM
            return
        }

        status = .starting
        let renderer = screenRenderer

        // Start on a high-priority queue but after a short hop so UI can paint
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            Delta.register(MelonDS.core)
            MelonDSEmulatorBridge.shared.isJITEnabled = false

            guard let core = EmulatorCore(game: game, options: [.metal: true]) else {
                DispatchQueue.main.async { self?.status = .failed("DS-Core nicht registriert.") }
                return
            }

            core.updateHandler = { core in
                guard let pixels = core.videoManager.videoBuffer else { return }
                renderer.upload(pixels)
            }
            core.audioManager.respectsSilentMode = false

            // Protect against ObjC exceptions bubbling as process kills when possible
            let ok = core.start()

            DispatchQueue.main.async {
                guard let self else { return }
                if ok {
                    self.core = core
                    self.status = .running
                } else {
                    self.status = .failed("Emulator start() fehlgeschlagen.")
                }
            }
        }
    }

    func pause() {
        guard let core, core.state == .running else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            _ = core.pause()
            MelonDS.core.emulatorBridge.resetInputs()
            DispatchQueue.main.async { self.status = .paused }
        }
    }

    func resume() {
        guard let core, core.state == .paused else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            _ = core.resume()
            DispatchQueue.main.async { self.status = .running }
        }
    }

    func stop() {
        if let core {
            let c = core
            self.core = nil
            DispatchQueue.global(qos: .userInitiated).async {
                _ = c.stop()
                MelonDS.core.emulatorBridge.resetInputs()
            }
        }
        status = .idle
    }

    func press(_ button: DSButton) {
        bridge.activateInput(button.input.rawValue, value: 1, playerIndex: 0)
    }

    func release(_ button: DSButton) {
        bridge.deactivateInput(button.input.rawValue, playerIndex: 0)
    }

    func touch(at point: CGPoint) {
        let x = min(max(point.x, 0), 1)
        let y = min(max(point.y, 0), 1)
        bridge.activateInput(MelonDSGameInput.touchScreenX.rawValue, value: x, playerIndex: 0)
        bridge.activateInput(MelonDSGameInput.touchScreenY.rawValue, value: y, playerIndex: 0)
    }

    func releaseTouch() {
        bridge.deactivateInput(MelonDSGameInput.touchScreenX.rawValue, playerIndex: 0)
        bridge.deactivateInput(MelonDSGameInput.touchScreenY.rawValue, playerIndex: 0)
    }
}
