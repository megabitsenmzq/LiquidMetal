//
//  Texture+CGImage.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/22.
//

import CoreImage
import MetalKit

extension MTLTexture {
    public var size: CGSize {
        CGSize(width: width, height: height)
    }
    
    public func cgImage() async throws -> CGImage {
        let outputTexture = try await MetalRendering.renderResult(from: [self], use: ColorSwizzle())

        let imageByteSize = height * width * 4
        let outputBytes = UnsafeMutablePointer<UInt8>.allocate(capacity: imageByteSize)
        
        // Write texture to byte array.
        outputTexture.getBytes(
            outputBytes,
            bytesPerRow: MemoryLayout<UInt8>.size * width * 4,
            bytesPerImage: 0,
            from: MTLRegionMake2D(0, 0, width, height),
            mipmapLevel: 0,
            slice: 0
        )

        guard let dataProvider = CGDataProvider(
            dataInfo: nil,
            data: outputBytes,
            size: imageByteSize,
            releaseData: { context, data, size in
                data.deallocate()
            }
        ) else {
            throw CGImageConversionError.cgDataProviderCreationFailed
        }
        
        if let image = CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: 4 * width,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: dataProvider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        ) {
            return image
        } else {
            throw CGImageConversionError.cgImageCreationFailed
        }
    }
}
