import Foundation
import Observation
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

@Observable
final class DSEmulator {
    enum Status: Equatable {
        case stopped
        case running
        case paused
        case missingROM
        case failed(String)
    }

    private(set) var status: Status = .stopped
    let screenRenderer = ScreenRenderer()

    @ObservationIgnored private var core: EmulatorCore?
    @ObservationIgnored private let bridge = MelonDS.core.emulatorBridge

    init() {
        Delta.register(MelonDS.core)
    }

    func start(fileURL: URL) {
        stop()
        guard let game = LibraryGame(fileURL: fileURL, system: .nds) else {
            status = .missingROM
            return
        }
        guard let core = EmulatorCore(game: game, options: [.metal: true]) else {
            status = .failed("DS-Core ist nicht registriert.")
            return
        }
        core.updateHandler = Self.frameHandler(uploadingTo: screenRenderer)
        core.audioManager.respectsSilentMode = false
        core.start()
        self.core = core
        status = .running
    }

    func pause() {
        guard let core, core.pause() else { return }
        bridge.resetInputs()
        status = .paused
    }

    func resume() {
        guard let core, core.resume() else { return }
        status = .running
    }

    func stop() {
        if let core {
            core.stop()
            bridge.resetInputs()
            self.core = nil
        }
        status = .stopped
    }

    func press(_ button: DSButton) {
        bridge.activateInput(button.input.rawValue, value: 1, playerIndex: 0)
    }

    func release(_ button: DSButton) {
        bridge.deactivateInput(button.input.rawValue, playerIndex: 0)
    }

    func touch(at point: CGPoint) {
        bridge.activateInput(MelonDSGameInput.touchScreenX.rawValue, value: min(max(point.x, 0), 1), playerIndex: 0)
        bridge.activateInput(MelonDSGameInput.touchScreenY.rawValue, value: min(max(point.y, 0), 1), playerIndex: 0)
    }

    func releaseTouch() {
        bridge.deactivateInput(MelonDSGameInput.touchScreenX.rawValue, playerIndex: 0)
        bridge.deactivateInput(MelonDSGameInput.touchScreenY.rawValue, playerIndex: 0)
    }

    private nonisolated static func frameHandler(uploadingTo renderer: ScreenRenderer) -> (EmulatorCore) -> Void {
        { core in
            guard let pixels = core.videoManager.videoBuffer else { return }
            renderer.upload(pixels)
        }
    }
}
