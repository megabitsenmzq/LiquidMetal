import Foundation
import MetalKit
import Metal

extension MTLTexture {
    public func textureCoordinates(from: ImageOrientation, to: ImageOrientation, normalized: Bool) -> [Float] {
        let inputRotation = to.transformationNeeded(to: from)

        let xLimit: Float
        let yLimit: Float
        if normalized {
            xLimit = 1.0
            yLimit = 1.0
        } else {
            xLimit = Float(self.width)
            yLimit = Float(self.height)
        }

        switch inputRotation {
        
        // Rotation only cases.
        case .noRotation:
            return [0.0, 0.0, xLimit, 0.0, 0.0, yLimit, xLimit, yLimit]
        case .rotateCounterclockwise:
            return [0.0, yLimit, 0.0, 0.0, xLimit, yLimit, xLimit, 0.0]
        case .rotateClockwise:
            return [xLimit, 0.0, xLimit, yLimit, 0.0, 0.0, 0.0, yLimit]
        case .rotate180:
            return [xLimit, yLimit, 0.0, yLimit, xLimit, 0.0, 0.0, 0.0]
            
        // Flip only cases.
        case .flipHorizontally:
            return [xLimit, 0.0, 0.0, 0.0, xLimit, yLimit, 0.0, yLimit]
        case .flipVertically:
            return [0.0, yLimit, xLimit, yLimit, 0.0, 0.0, xLimit, 0.0]
        case .flipBoth:
            return [xLimit, yLimit, 0.0, yLimit, xLimit, 0.0, 0.0, 0.0]
            
        // Rotation Counterclockwise and flip.
        case .rotateCounterclockwiseAndFlipHorizontally:
            return [0.0, 0.0, 0.0, yLimit, xLimit, 0.0, xLimit, yLimit]
        case .rotateCounterclockwiseAndFlipVertically:
            return [xLimit, yLimit, xLimit, 0.0, 0.0, yLimit, 0.0, 0.0]
        case .rotateCounterclockwiseAndFlipBoth:
            return [xLimit, 0.0, xLimit, yLimit, 0.0, 0.0, 0.0, yLimit]
            
        // Rotation Clockwise and flip.
        case .rotateClockwiseAndFlipHorizontally:
            return [xLimit, yLimit, xLimit, 0.0, 0.0, yLimit, 0.0, 0.0]
        case .rotateClockwiseAndFlipVertically:
            return [0.0, 0.0, 0.0, yLimit, xLimit, 0.0, xLimit, yLimit]
        case .rotateClockwiseAndFlipBoth:
            return [0.0, yLimit, 0.0, 0.0, xLimit, yLimit, xLimit, 0.0]
            
        // Rotation 180 and flip.
        case .rotate180AndFlipHorizontally:
            return [0.0, yLimit, xLimit, yLimit, 0.0, 0.0, xLimit, 0.0]
        case .rotate180AndFlipVertically:
            return [xLimit, 0.0, 0.0, 0.0, xLimit, yLimit, 0.0, yLimit]
        case .rotate180AndFlipBoth:
            return [0.0, 0.0, xLimit, 0.0, 0.0, yLimit, xLimit, yLimit]
        }
    }
}
