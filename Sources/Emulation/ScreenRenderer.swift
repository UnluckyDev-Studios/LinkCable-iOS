import Metal
import MetalKit
import CoreGraphics

/// Uploads melonDS BGRA frames (256×384, dual screen) and draws one half per view.
final class ScreenRenderer: NSObject {
    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    let pipeline: MTLRenderPipelineState
    let sampler: MTLSamplerState
    private(set) var frame: MTLTexture

    override init() {
        guard let device = MTLCreateSystemDefaultDevice(),
              let commandQueue = device.makeCommandQueue()
        else { fatalError("Metal is required for DS rendering") }
        self.device = device
        self.commandQueue = commandQueue

        let library = try! device.makeLibrary(source: Self.shaderSource, options: nil)
        let desc = MTLRenderPipelineDescriptor()
        desc.vertexFunction = library.makeFunction(name: "screenVertex")
        desc.fragmentFunction = library.makeFunction(name: "screenFragment")
        desc.colorAttachments[0].pixelFormat = .bgra8Unorm
        pipeline = try! device.makeRenderPipelineState(descriptor: desc)

        let samplerDesc = MTLSamplerDescriptor()
        samplerDesc.minFilter = .nearest
        samplerDesc.magFilter = .nearest
        sampler = device.makeSamplerState(descriptor: samplerDesc)!

        let texDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm, width: 256, height: 384, mipmapped: false
        )
        texDesc.usage = [.shaderRead]
        frame = device.makeTexture(descriptor: texDesc)!
        super.init()
    }

    func upload(_ pixels: UnsafeRawPointer) {
        frame.replace(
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
    let renderer: ScreenRenderer
    var screenIndex: Float

    init(renderer: ScreenRenderer, screenIndex: Float) {
        self.renderer = renderer
        self.screenIndex = screenIndex
        super.init(frame: .zero, device: renderer.device)
        framebufferOnly = true
        colorPixelFormat = .bgra8Unorm
        clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        preferredFramesPerSecond = 60
        delegate = self
    }

    required init(coder: NSCoder) { fatalError("init(coder:) not supported") }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let passDescriptor = currentRenderPassDescriptor,
              let drawable = currentDrawable,
              let commandBuffer = renderer.commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor)
        else { return }
        encoder.setRenderPipelineState(renderer.pipeline)
        encoder.setVertexBytes(&screenIndex, length: MemoryLayout<Float>.size, index: 0)
        encoder.setFragmentTexture(renderer.frame, index: 0)
        encoder.setFragmentSamplerState(renderer.sampler, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
