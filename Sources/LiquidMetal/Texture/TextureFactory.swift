//
//  TextureFactory.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/23.
//

import MetalKit
import CoreGraphics

public struct TextureFactory {
    static var videoTextureCache: CVMetalTextureCache?
    public static func createTexture(width: Int, height: Int, fillColor: RawColor? = nil) throws -> MTLTexture {
        let textureDescriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: width,
            height: height,
            mipmapped: false
        )
        textureDescriptor.usage = [.renderTarget, .shaderRead]

        guard let newTexture = MetalRenderingDevice.shared.device.makeTexture(descriptor: textureDescriptor) else {
            throw RenderingError.emptyTextureCreationFailed
        }
        if let fillColor {
            try MetalRendering.fill(emptyTexture: newTexture, with: fillColor)
        }
        return newTexture
    }
    
    public static func createTexture(from cgImage: CGImage) throws -> MTLTexture {
        let device = MetalRenderingDevice.shared
        
        let textureLoader = MTKTextureLoader(device: device.device)
        do {
            let texture = try textureLoader.newTexture(cgImage: cgImage, options: [.SRGB: false])
            let textureDescriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: texture.pixelFormat,
                width: texture.width,
                height: texture.height,
                mipmapped: false
            )
            textureDescriptor.usage = [.shaderRead]
            return texture
        } catch {
            throw CGImageConversionError.textureFromCGImageCreationFailed
        }
    }
    
    public static func createTexture(from pixelBuffer: CVPixelBuffer) throws -> MTLTexture {
        // Buffer should use format kCVPixelFormatType_32BGRA
        let colorFormat: MTLPixelFormat = .bgra8Unorm
        let width = CVPixelBufferGetWidthOfPlane( pixelBuffer, 0)
        let height = CVPixelBufferGetHeightOfPlane( pixelBuffer, 0)
        var textureCache: CVMetalTextureCache!
        CVMetalTextureCacheCreate( nil, nil, MetalRenderingDevice.shared.device, nil, &textureCache)
        
        var textureRef: CVMetalTexture? = nil
        let status = CVMetalTextureCacheCreateTextureFromImage(
                          nil,
                          textureCache,
                          pixelBuffer,
                          nil,
                          colorFormat,
                          width,
                          height,
                          0,
                          &textureRef)
                          
                          
         if status != kCVReturnSuccess {
             
         }
        
        return CVMetalTextureGetTexture(textureRef!)!
    }
}
