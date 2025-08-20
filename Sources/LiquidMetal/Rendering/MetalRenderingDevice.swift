import Foundation
import Metal
import MetalPerformanceShaders

public final class MetalRenderingDevice: Sendable {
    static let shared = MetalRenderingDevice()
    
    public let device: MTLDevice
    let commandQueue: MTLCommandQueue
    let shaderLibrary: MTLLibrary
    let metalPerformanceShadersAreSupported: Bool

    private init() {
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("Could not create Metal Device.")
        }
        self.device = device

        guard let queue = self.device.makeCommandQueue() else {
            fatalError("Could not create command queue.")
        }
        commandQueue = queue

        metalPerformanceShadersAreSupported = MPSSupportsMTLDevice(device)

        guard let defaultLibrary = try? device.makeDefaultLibrary(bundle: Bundle.module) else {
            fatalError("Could not load internal library.")
        }

        shaderLibrary = defaultLibrary
    }
    
    func makeCommandBuffer() throws -> MTLCommandBuffer {
        guard let commandBuffer = MetalRenderingDevice.shared.commandQueue.makeCommandBuffer() else {
            throw RenderingError.commandBufferCreationFailed
        }
        return commandBuffer
    }
}
