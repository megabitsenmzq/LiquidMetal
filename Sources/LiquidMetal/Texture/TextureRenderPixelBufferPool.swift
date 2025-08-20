//
//  TextureRenderPixelBufferPool.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/22.
//

import CoreMedia

@PixelBufferActor
public final class TextureRenderPixelBufferPool {
    static let shared = TextureRenderPixelBufferPool()
    
    var pixelBufferPool: CVPixelBufferPool?
    
    func createPixelBuffer(width: Int, height: Int) -> CVPixelBuffer? {
        if pixelBufferPool == nil || !isPoolCompatible(width: width, height: height) {
            pixelBufferPool = createPixelBufferPool(width: width, height: height)
        }
        
        var pixelBuffer: CVPixelBuffer?
        let result = CVPixelBufferPoolCreatePixelBuffer(
            kCFAllocatorDefault,
            pixelBufferPool!,
            &pixelBuffer
        )
        
        guard result == kCVReturnSuccess, let buffer = pixelBuffer else {
            print("Could not create pixel buffer from pool")
            return nil
        }
        
        return buffer
    }
    
    func isPoolCompatible(width: Int, height: Int) -> Bool {
        guard let pool = pixelBufferPool else { return false }
        
        let poolAttributes = CVPixelBufferPoolGetAttributes(pool)
        
        guard let attributes = poolAttributes as? [String: Any], let poolWidth = attributes[kCVPixelBufferWidthKey as String] as? Int, let poolHeight = attributes[kCVPixelBufferHeightKey as String] as? Int else {
            return false
        }
        
        return poolWidth == width && poolHeight == height
    }
    
    
    func createPixelBufferPool(width: Int, height: Int) -> CVPixelBufferPool? {
        let attributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferMetalCompatibilityKey as String: true,
            kCVPixelBufferIOSurfacePropertiesKey as String: [:]  // 启用 IOSurface 支持
        ]
        
        var pixelBufferPool: CVPixelBufferPool?
        let result = CVPixelBufferPoolCreate(
            kCFAllocatorDefault,
            nil,
            attributes as CFDictionary,
            &pixelBufferPool
        )
        
        guard result == kCVReturnSuccess, let pool = pixelBufferPool else {
            print("Cfould not create pixel buffer pool")
            return nil
        }
        
        return pool
    }
    
}
