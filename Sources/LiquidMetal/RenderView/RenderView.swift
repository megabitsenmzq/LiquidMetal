import Foundation
import MetalKit

public class RenderView: UIView {
    
    private var metalLayer: CAMetalLayer!
    private let device = MetalRenderingDevice.shared.device
    
    public override class var layerClass: AnyClass {
        return CAMetalLayer.self
    }
    
    init() {
        super.init(frame: .zero)
        setupMetalLayer()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    func setupMetalLayer() {
        metalLayer = self.layer as? CAMetalLayer
        metalLayer.device = device
        metalLayer.pixelFormat = .bgra8Unorm
        metalLayer.framebufferOnly = false
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        metalLayer.frame = self.bounds
    }
    
    func displayTexture(_ texture: MTLTexture) {
        metalLayer.drawableSize = CGSize(
            width: texture.width,
            height: texture.height
        )
        guard let drawable = metalLayer.nextDrawable() else { return }
        
        let commandQueue = device.makeCommandQueue()!
        let commandBuffer = commandQueue.makeCommandBuffer()!
        
        let blitEncoder = commandBuffer.makeBlitCommandEncoder()!
        blitEncoder.copy(
            from: texture,
            sourceSlice: 0,
            sourceLevel: 0,
            sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
            sourceSize: MTLSize(width: texture.width, height: texture.height, depth: 1),
            to: drawable.texture,
            destinationSlice: 0,
            destinationLevel: 0,
            destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0)
        )
        blitEncoder.endEncoding()
        
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
