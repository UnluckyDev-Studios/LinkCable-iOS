import Metal
import MetalKit

/// Uploads melonDS BGRA frames (256×384) and draws one half per view.
final class ScreenRenderer: NSObject {
    let device: MTLDevice?
    let commandQueue: MTLCommandQueue?
    let pipeline: MTLRenderPipelineState?
    let sampler: MTLSamplerState?
    let frameTexture: MTLTexture?
    private let lock = NSLock()

    static func placeholder() -> ScreenRenderer {
        ScreenRenderer(allowMetal: false)
    }

    convenience override init() {
        self.init(allowMetal: true)
    }

    init(allowMetal: Bool) {
        if !allowMetal {
            device = nil
            commandQueue = nil
            pipeline = nil
            sampler = nil
            frameTexture = nil
            super.init()
            return
        }

        guard let device = MTLCreateSystemDefaultDevice(),
              let commandQueue = device.makeCommandQueue()
        else {
            self.device = nil
            self.commandQueue = nil
            self.pipeline = nil
            self.sampler = nil
            self.frameTexture = nil
            super.init()
            return
        }

        self.device = device
        self.commandQueue = commandQueue

        var pipelineState: MTLRenderPipelineState?
        var samplerState: MTLSamplerState?
        var texture: MTLTexture?

        do {
            let library = try device.makeLibrary(source: Self.shaderSource, options: nil)
            let desc = MTLRenderPipelineDescriptor()
            desc.vertexFunction = library.makeFunction(name: "screenVertex")
            desc.fragmentFunction = library.makeFunction(name: "screenFragment")
            desc.colorAttachments[0].pixelFormat = .bgra8Unorm
            pipelineState = try device.makeRenderPipelineState(descriptor: desc)

            let samplerDesc = MTLSamplerDescriptor()
            samplerDesc.minFilter = .nearest
            samplerDesc.magFilter = .nearest
            samplerState = device.makeSamplerState(descriptor: samplerDesc)

            let texDesc = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: .bgra8Unorm, width: 256, height: 384, mipmapped: false
            )
            texDesc.usage = [.shaderRead]
            texDesc.storageMode = .shared
            texture = device.makeTexture(descriptor: texDesc)
        } catch {
            NSLog("ScreenRenderer: \(error)")
        }

        self.pipeline = pipelineState
        self.sampler = samplerState
        self.frameTexture = texture
        super.init()
    }

    var isReady: Bool { device != nil && pipeline != nil && frameTexture != nil }

    /// Safe to call from the emulation thread.
    func upload(_ pixels: UnsafeMutablePointer<UInt8>) {
        lock.lock()
        defer { lock.unlock() }
        guard let frameTexture else { return }
        frameTexture.replace(
            region: MTLRegionMake2D(0, 0, 256, 384),
            mipmapLevel: 0,
            withBytes: pixels,
            bytesPerRow: 256 * 4
        )
    }

    static let shaderSource = """
    #include <metal_stdlib>
    using namespace metal;
    struct ScreenVertex { float4 position [[position]]; float2 textureCoordinate; };
    vertex ScreenVertex screenVertex(uint vertexID [[vertex_id]], constant float &screenIndex [[buffer(0)]]) {
        const float2 corners[4] = { {0,0}, {1,0}, {0,1}, {1,1} };
        float2 corner = corners[vertexID];
        ScreenVertex out;
        out.position = float4(corner.x * 2 - 1, 1 - corner.y * 2, 0, 1);
        out.textureCoordinate = float2(corner.x, (corner.y + screenIndex) * 0.5);
        return out;
    }
    fragment float4 screenFragment(ScreenVertex in [[stage_in]], texture2d<float> frame [[texture(0)]], sampler frameSampler [[sampler(0)]]) {
        return float4(frame.sample(frameSampler, in.textureCoordinate).rgb, 1);
    }
    """
}

final class ScreenMTKView: MTKView, MTKViewDelegate {
    private let renderer: ScreenRenderer
    var screenIndex: Float
    private var screenIndexStorage: Float = 0

    init(renderer: ScreenRenderer, screenIndex: Float) {
        self.renderer = renderer
        self.screenIndex = screenIndex
        self.screenIndexStorage = screenIndex
        super.init(frame: .zero, device: renderer.device)
        framebufferOnly = true
        colorPixelFormat = .bgra8Unorm
        clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        preferredFramesPerSecond = 60
        isPaused = false
        enableSetNeedsDisplay = false
        delegate = self
    }

    required init(coder: NSCoder) { fatalError("init(coder:) not supported") }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let pipeline = renderer.pipeline,
              let commandQueue = renderer.commandQueue,
              let passDescriptor = currentRenderPassDescriptor,
              let drawable = currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor)
        else { return }

        screenIndexStorage = screenIndex
        encoder.setRenderPipelineState(pipeline)
        encoder.setVertexBytes(&screenIndexStorage, length: MemoryLayout<Float>.size, index: 0)
        if let frame = renderer.frameTexture, let sampler = renderer.sampler {
            encoder.setFragmentTexture(frame, index: 0)
            encoder.setFragmentSamplerState(sampler, index: 0)
            encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        }
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
