//
//  Texture+PixelBuffer.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/22.
//

import MetalKit
import CoreMedia

extension MTLTexture {
    @PixelBufferActor
    public func pixelBuffer() throws -> CVPixelBuffer {
        guard let pixelBuffer = TextureRenderPixelBufferPool.shared.createPixelBuffer(width: width, height: height) else {
            throw CVPixelBufferConversionError.emptyPixelBufferCreationFailed
        }

        CVPixelBufferLockBaseAddress(pixelBuffer, CVPixelBufferLockFlags(rawValue: 0))

        guard let bytesBaseAddress = CVPixelBufferGetBaseAddress(pixelBuffer) else {
            throw CVPixelBufferConversionError.bufferGetBytesFailed
        }
        let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
        let region = MTLRegionMake2D(0, 0, width, height)

        // Copy texture to pixel buffer.
        self.getBytes(bytesBaseAddress, bytesPerRow: bytesPerRow, from: region, mipmapLevel: 0)
        CVPixelBufferUnlockBaseAddress(pixelBuffer, CVPixelBufferLockFlags(rawValue: 0))

        return pixelBuffer
    }
    
}
