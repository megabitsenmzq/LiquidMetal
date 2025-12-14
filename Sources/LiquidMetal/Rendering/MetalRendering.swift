//
//  MetalRendering.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/23.
//

import Foundation
import MetalKit

@RenderActor
public struct MetalRendering {
    public nonisolated static func fill(emptyTexture texture: MTLTexture, with color: RawColor) throws {
        let commandBuffer = try MetalRenderingDevice.shared.makeCommandBuffer()
        let renderPass = MTLRenderPassDescriptor()
        renderPass.colorAttachments[0].texture = texture
        renderPass.colorAttachments[0].clearColor = MTLClearColorMake(
            Double(color.redComponent),
            Double(color.greenComponent),
            Double(color.blueComponent),
            Double(color.alphaComponent)
        )
        renderPass.colorAttachments[0].storeAction = .store
        renderPass.colorAttachments[0].loadAction = .clear

        guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPass) else {
            throw RenderingError.commandEncoderCreationFailed
        }

        renderEncoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
    }
    
    public static func renderResult(
        from inputTextures: [MTLTexture],
        use shader: MetalShader,
        fromOrientation: ImageOrientation = .portrait,
        toOrientation: ImageOrientation = .portrait,
        flip: ImageFlip = .none
    ) async throws -> MTLTexture {
        guard inputTextures.count >= shader.requiredInputs else {
            throw RenderingError.textureCountMismatch
        }
        let outputWidth: Int!
        let outputHeight: Int!

        let firstInputTexture = inputTextures[0] // Use bottom as reference.
        if toOrientation.transformationNeeded(to: fromOrientation).flipsDimensions() {
            outputWidth = firstInputTexture.height
            outputHeight = firstInputTexture.width
        } else {
            outputWidth = firstInputTexture.width
            outputHeight = firstInputTexture.height
        }

        let outputTexture = try TextureFactory.createTexture(width: outputWidth, height: outputHeight)

        // Use Metal Performance Shaders if available.
        if let alternateRenderingFunction = shader.metalPerformanceShaderPathway, shader.useMetalPerformanceShaders {
            // Need to rotate input textures before pass to metal.
            var rotatedInputTextures: [MTLTexture]
            rotatedInputTextures = inputTextures
            
            if toOrientation.transformationNeeded(to: fromOrientation) != .noRotation, flip != .none {
                // Call self recursively with the Passthrough shader.
                let rotationOutputTexture = try await renderResult(from: [inputTextures[0]], use: Passthrough())
                rotatedInputTextures[0] = rotationOutputTexture
            }
            
            let commandBuffer = try MetalRenderingDevice.shared.makeCommandBuffer()
            alternateRenderingFunction(commandBuffer, rotatedInputTextures, outputTexture)
            commandBuffer.commit()
        } else {
            try await renderQuad(
                pipelineState: shader.renderPipelineState,
                uniformSettings: shader.uniformSettings,
                useNormalizedTextureCoordinates: shader.useNormalizedTextureCoordinates,
                
                inputTextures: inputTextures,
                inputOrientation: fromOrientation,
                outputTexture: outputTexture,
                outputOrientation: toOrientation
            )
        }
        return outputTexture
    }
    
    // MARK: - Internal Methods
    
    static let standardImageVertices: [Float] = [-1.0, 1.0, 1.0, 1.0, -1.0, -1.0, 1.0, -1.0]
    // 2 Faces with 4 Vertices.                    ↑    ↑    ↑    ↑     ↑     ↑    ↑     ↑
    //                                           v0.x v0.y v1.x v1.y  v2.x  v2.y v3.x  v3.y
    nonisolated(unsafe) static var cachedStandardVertexBuffer: MTLBuffer?
    
    nonisolated(unsafe) static var cachedSamplerState: MTLSamplerState?
    
    static func createMySamplerState() -> MTLSamplerState? {
        let samplerDescriptor = MTLSamplerDescriptor()
        samplerDescriptor.minFilter = .nearest
        samplerDescriptor.magFilter = .nearest
        samplerDescriptor.mipFilter = .notMipmapped
        samplerDescriptor.lodMinClamp = 0
        samplerDescriptor.lodMaxClamp = 0

        return MetalRenderingDevice.shared.device.makeSamplerState(descriptor: samplerDescriptor)
    }
    
    static func renderQuad(
        pipelineState: MTLRenderPipelineState, // Pipeline of the shader.
        uniformSettings: ShaderUniformSettings?, // Parameter for the shader.
        useNormalizedTextureCoordinates: Bool = true,
        
        inputTextures: [MTLTexture],
        inputOrientation: ImageOrientation = .portrait,
        outputTexture: MTLTexture,
        outputOrientation: ImageOrientation = .portrait,
        presentToDrawable: CAMetalDrawable? = nil // For use in MTKView.
    ) async throws {
        let commandBuffer = try MetalRenderingDevice.shared.makeCommandBuffer()

        // Set render pass to modify output texture.
        let renderPass = MTLRenderPassDescriptor()
        renderPass.colorAttachments[0].texture = outputTexture
        renderPass.colorAttachments[0].clearColor = MTLClearColorMake(1, 0, 0, 1)
        renderPass.colorAttachments[0].storeAction = .store // Save texture after render pass.
        renderPass.colorAttachments[0].loadAction = .dontCare // Don't care what's inside before.

        var vertexBuffer = cachedStandardVertexBuffer
        if vertexBuffer == nil {
            let newVertexBuffer = MetalRenderingDevice.shared.device.makeBuffer(
                bytes: standardImageVertices,
                length: standardImageVertices.count * MemoryLayout<Float>.size,
                options: [])!
            newVertexBuffer.label = "Vertices"
            cachedStandardVertexBuffer = newVertexBuffer
            vertexBuffer = newVertexBuffer
        }
        
        guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPass) else {
            throw RenderingError.commandEncoderCreationFailed
        }
        renderEncoder.setFrontFacing(MTLWinding.counterClockwise)
        renderEncoder.setRenderPipelineState(pipelineState) // Use the shader.
        // In VertexFunctions.metal, it use vertexBuffer[0] as rect for output.
        renderEncoder.setVertexBuffer(vertexBuffer, offset: 0, index: 0)

        for textureIndex in 0..<inputTextures.count {
            let currentTexture = inputTextures[textureIndex]

            // Rotate texture coordinates if needed.
            let inputTextureCoordinates = currentTexture.textureCoordinates(
                from: inputOrientation,
                to: outputOrientation,
                normalized: useNormalizedTextureCoordinates,
            )
            let textureBuffer = MetalRenderingDevice.shared.device.makeBuffer(
                bytes: inputTextureCoordinates,
                length: inputTextureCoordinates.count * MemoryLayout<Float>.size,
                options: [])!
            textureBuffer.label = "Texture Coordinates"

            // Set texture and texture coordinates to the shader.
            renderEncoder.setVertexBuffer(textureBuffer, offset: 0, index: 1 + textureIndex)
            renderEncoder.setFragmentTexture(currentTexture, index: textureIndex)
        }
        if cachedSamplerState != nil {
            renderEncoder.setFragmentSamplerState(cachedSamplerState!, index: 1)
        } else {
            cachedSamplerState = createMySamplerState()
            renderEncoder.setFragmentSamplerState(cachedSamplerState!, index: 1)
        }
        uniformSettings?.applyShaderSettings(to: renderEncoder)
        renderEncoder.drawPrimitives(type: MTLPrimitiveType.triangleStrip, vertexStart: 0, vertexCount: 4)
        renderEncoder.endEncoding()
//        commandBuffer.completed()
        if let presentToDrawable {
            commandBuffer.present(presentToDrawable)
        }
        commandBuffer.commit()
        await commandBuffer.completed()
    }
}
