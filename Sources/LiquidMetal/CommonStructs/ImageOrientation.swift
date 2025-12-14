import Foundation

public enum ImageOrientation: Int, CaseIterable, Sendable {
    // Basic rotation states (lower 2 bits: 0-3).
    case portrait = 0
    case landscapeRight = 1
    case portraitUpsideDown = 2
    case landscapeLeft = 3
    
    // Horizontal flip + rotation states (bit 4 set to 1).
    case portraitFlippedH = 4       // 0 + 4
    case landscapeRightFlippedH = 5 // 1 + 4
    case portraitUpsideDownFlippedH = 6 // 2 + 4
    case landscapeLeftFlippedH = 7  // 3 + 4
    
    // Vertical flip + rotation states (bit 3 set to 1).
    case portraitFlippedV = 8       // 0 + 8
    case landscapeRightFlippedV = 9 // 1 + 8
    case portraitUpsideDownFlippedV = 10 // 2 + 8
    case landscapeLeftFlippedV = 11 // 3 + 8
    
    // Both directions flip + rotation states (bit 3 and bit 4 both set to 1).
    case portraitFlippedBoth = 12       // 0 + 12
    case landscapeRightFlippedBoth = 13 // 1 + 12
    case portraitUpsideDownFlippedBoth = 14 // 2 + 12
    case landscapeLeftFlippedBoth = 15  // 3 + 12
    
    // Extract rotation part (lower 2 bits).
    var baseRotation: Int {
        return rawValue & 0b11
    }
    
    // Extract flip part (higher 2 bits).
    var flip: ImageFlip {
        return ImageFlip(rawValue: (rawValue >> 2) & 0b11) ?? .none
    }
    
    // Check if horizontally flipped.
    var isHorizontallyFlipped: Bool {
        return (rawValue & 0b100) != 0
    }
    
    // Check if vertically flipped.
    var isVerticallyFlipped: Bool {
        return (rawValue & 0b1000) != 0
    }
    
    // Calculate transformation needed to target orientation.
    func transformationNeeded(to target: ImageOrientation) -> Rotation {
        let rotationSteps = (target.baseRotation - self.baseRotation + 4) % 4
        let flipDiff = ImageFlip(rawValue: self.flip.rawValue ^ target.flip.rawValue) ?? .none
        
        switch (rotationSteps, flipDiff) {
        // No rotation cases.
        case (0, .none): return .noRotation
        case (0, .horizontal): return .flipHorizontally
        case (0, .vertical): return .flipVertically
        case (0, .both): return .flipBoth
        
        // Clockwise 90 degree rotation cases.
        case (1, .none): return .rotateClockwise
        case (1, .horizontal): return .rotateClockwiseAndFlipHorizontally
        case (1, .vertical): return .rotateClockwiseAndFlipVertically
        case (1, .both): return .rotateClockwiseAndFlipBoth
        
        // 180 degree rotation cases.
        case (2, .none): return .rotate180
        case (2, .horizontal): return .rotate180AndFlipHorizontally
        case (2, .vertical): return .rotate180AndFlipVertically
        case (2, .both): return .rotate180AndFlipBoth
        
        // Counterclockwise 90 degree rotation cases.
        case (3, .none): return .rotateCounterclockwise
        case (3, .horizontal): return .rotateCounterclockwiseAndFlipHorizontally
        case (3, .vertical): return .rotateCounterclockwiseAndFlipVertically
        case (3, .both): return .rotateCounterclockwiseAndFlipBoth
        
        default: return .noRotation
        }
    }
    
    static func orientation(rotation: Int, flip: ImageFlip) -> ImageOrientation {
        let combinedValue = (rotation & 0b11) | ((flip.rawValue & 0b11) << 2)
        return ImageOrientation(rawValue: combinedValue) ?? .portrait
    }
    
    public func applying(rotation: Rotation) -> ImageOrientation {
        switch rotation {
        case .noRotation:
            return self
            
        // Rotation only cases.
        case .rotateClockwise:
            return ImageOrientation.orientation(rotation: (baseRotation + 1) % 4, flip: flip)
        case .rotateCounterclockwise:
            return ImageOrientation.orientation(rotation: (baseRotation + 3) % 4, flip: flip)
        case .rotate180:
            return ImageOrientation.orientation(rotation: (baseRotation + 2) % 4, flip: flip)
            
        // Flip only cases.
        case .flipHorizontally:
            let newFlip = ImageFlip(rawValue: flip.rawValue ^ ImageFlip.horizontal.rawValue) ?? .none
            return ImageOrientation.orientation(rotation: baseRotation, flip: newFlip)
        case .flipVertically:
            let newFlip = ImageFlip(rawValue: flip.rawValue ^ ImageFlip.vertical.rawValue) ?? .none
            return ImageOrientation.orientation(rotation: baseRotation, flip: newFlip)
        case .flipBoth:
            let newFlip = ImageFlip(rawValue: flip.rawValue ^ ImageFlip.both.rawValue) ?? .none
            return ImageOrientation.orientation(rotation: baseRotation, flip: newFlip)
            
        // Clockwise 90 degree rotation cases.
        case .rotateClockwiseAndFlipHorizontally:
            return applying(rotation: .rotateClockwise).applying(rotation: .flipHorizontally)
        case .rotateClockwiseAndFlipVertically:
            return applying(rotation: .rotateClockwise).applying(rotation: .flipVertically)
        case .rotateClockwiseAndFlipBoth:
            return applying(rotation: .rotateClockwise).applying(rotation: .flipBoth)
            
        // Counterclockwise 90 degree rotation cases.
        case .rotateCounterclockwiseAndFlipHorizontally:
            return applying(rotation: .rotateCounterclockwise).applying(rotation: .flipHorizontally)
        case .rotateCounterclockwiseAndFlipVertically:
            return applying(rotation: .rotateCounterclockwise).applying(rotation: .flipVertically)
        case .rotateCounterclockwiseAndFlipBoth:
            return applying(rotation: .rotateCounterclockwise).applying(rotation: .flipBoth)
            
        // 180 degree rotation cases.
        case .rotate180AndFlipHorizontally:
            return applying(rotation: .rotate180).applying(rotation: .flipHorizontally)
        case .rotate180AndFlipVertically:
            return applying(rotation: .rotate180).applying(rotation: .flipVertically)
        case .rotate180AndFlipBoth:
            return applying(rotation: .rotate180).applying(rotation: .flipBoth)
        }
    }
}

public enum ImageFlip: Int {
    case none = 0
    case horizontal = 1
    case vertical = 2
    case both = 3
}

public enum Rotation {
    // Rotation only cases.
    case noRotation
    case rotateCounterclockwise
    case rotateClockwise
    case rotate180
    
    // Flip only cases.
    case flipHorizontally
    case flipVertically
    case flipBoth
    
    // Rotation Counterclockwise and flip.
    case rotateCounterclockwiseAndFlipHorizontally
    case rotateCounterclockwiseAndFlipVertically
    case rotateCounterclockwiseAndFlipBoth
    
    // Rotation Clockwise and flip.
    case rotateClockwiseAndFlipHorizontally
    case rotateClockwiseAndFlipVertically
    case rotateClockwiseAndFlipBoth
    
    // Rotation 180 and flip.
    case rotate180AndFlipHorizontally
    case rotate180AndFlipVertically
    case rotate180AndFlipBoth

    func flipsDimensions() -> Bool {
        switch self {
        case .noRotation, .rotate180, .flipHorizontally, .flipVertically, .flipBoth,
             .rotate180AndFlipHorizontally, .rotate180AndFlipVertically, .rotate180AndFlipBoth:
            return false
        default: return true
        }
    }
}
