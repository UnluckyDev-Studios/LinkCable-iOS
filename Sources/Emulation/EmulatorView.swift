import SwiftUI
import MetalKit

struct EmulatorView: View {
    let fileURL: URL
    let title: String
    @State private var emulator = DSEmulator()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 8) {
                ScreenView(renderer: emulator.screenRenderer, screenIndex: 0)
                    .aspectRatio(256 / 192, contentMode: .fit)
                    .frame(maxWidth: .infinity)

                ScreenView(renderer: emulator.screenRenderer, screenIndex: 1)
                    .aspectRatio(256 / 192, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                let size = CGSize(width: 256, height: 192)
                                // Approximate; GeometryReader would be better in a full skin
                                let p = value.location
                                emulator.touch(at: CGPoint(
                                    x: min(max(p.x / max(UIScreen.main.bounds.width * 0.9, 1), 0), 1),
                                    y: min(max(p.y / 200, 0), 1)
                                ))
                            }
                            .onEnded { _ in emulator.releaseTouch() }
                    )

                controls
            }
            .padding(.vertical, 8)

            if case .failed(let msg) = emulator.status {
                Text(msg).foregroundStyle(.red).padding()
            }
            if emulator.status == .missingROM {
                Text("ROM nicht gefunden").foregroundStyle(.red)
            }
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
            }
        }
        .onAppear { emulator.start(fileURL: fileURL) }
        .onDisappear { emulator.stop() }
        .statusBarHidden(true)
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

private struct ScreenView: UIViewRepresentable {
    let renderer: ScreenRenderer
    let screenIndex: Float

    func makeUIView(context: Context) -> ScreenMTKView {
        ScreenMTKView(renderer: renderer, screenIndex: screenIndex)
    }

    func updateUIView(_ uiView: ScreenMTKView, context: Context) {
        uiView.screenIndex = screenIndex
    }
}
