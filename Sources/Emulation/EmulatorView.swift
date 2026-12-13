import SwiftUI
import MetalKit

struct EmulatorView: View {
    let fileURL: URL
    let title: String
    @StateObject private var emulator = DSEmulator()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 8) {
                ScreenRepresentable(renderer: emulator.screenRenderer, screenIndex: 0)
                    .aspectRatio(256 / 192, contentMode: .fit)
                    .frame(maxWidth: .infinity)

                GeometryReader { geo in
                    ScreenRepresentable(renderer: emulator.screenRenderer, screenIndex: 1)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let x = value.location.x / max(geo.size.width, 1)
                                    let y = value.location.y / max(geo.size.height, 1)
                                    emulator.touch(at: CGPoint(x: x, y: y))
                                }
                                .onEnded { _ in emulator.releaseTouch() }
                        )
                }
                .aspectRatio(256 / 192, contentMode: .fit)
                .frame(maxWidth: .infinity)

                controls
            }
            .padding(.vertical, 8)

            statusOverlay
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Schließen") {
                    emulator.stop()
                    dismiss()
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(emulator.status == .paused ? "Weiter" : "Pause") {
                    if emulator.status == .paused { emulator.resume() }
                    else if emulator.status == .running { emulator.pause() }
                }
                .disabled(emulator.status != .running && emulator.status != .paused)
            }
        }
        .onAppear {
            // Give the sheet a moment to finish presentation before blocking start()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                emulator.start(fileURL: fileURL)
            }
        }
        .onDisappear { emulator.stop() }
        .statusBarHidden(true)
    }

    @ViewBuilder
    private var statusOverlay: some View {
        switch emulator.status {
        case .starting, .idle:
            ProgressView("Starte Emulator…")
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        case .failed(let msg):
            VStack(spacing: 12) {
                Text("Start fehlgeschlagen")
                    .font(.headline)
                Text(msg)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                Button("Schließen") {
                    emulator.stop()
                    dismiss()
                }
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding()
        case .missingROM:
            Text("ROM-Datei nicht gefunden")
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        default:
            EmptyView()
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 40) {
                dpad
                abxy
            }
            HStack(spacing: 24) {
                holdButton("L", .l)
                holdButton("Select", .select)
                holdButton("Start", .start)
                holdButton("R", .r)
            }
        }
        .padding(.bottom, 12)
    }

    private var dpad: some View {
        VStack(spacing: 4) {
            holdButton("↑", .up)
            HStack(spacing: 4) {
                holdButton("←", .left)
                holdButton("↓", .down)
                holdButton("→", .right)
            }
        }
    }

    private var abxy: some View {
        VStack(spacing: 4) {
            holdButton("X", .x)
            HStack(spacing: 4) {
                holdButton("Y", .y)
                holdButton("A", .a)
            }
            holdButton("B", .b)
        }
    }

    private func holdButton(_ label: String, _ button: DSButton) -> some View {
        Text(label)
            .font(.headline)
            .frame(width: 44, height: 44)
            .background(Color.white.opacity(0.15))
            .clipShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in emulator.press(button) }
                    .onEnded { _ in emulator.release(button) }
            )
    }
}

private struct ScreenRepresentable: UIViewRepresentable {
    let renderer: ScreenRenderer
    let screenIndex: Float

    func makeUIView(context: Context) -> UIView {
        guard renderer.isReady else {
            let fallback = UIView()
            fallback.backgroundColor = .black
            return fallback
        }
        return ScreenMTKView(renderer: renderer, screenIndex: screenIndex)
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let view = uiView as? ScreenMTKView {
            view.screenIndex = screenIndex
        }
    }
}
