//
//  LiquidMetal.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/22.
//

import Foundation

@globalActor public actor PixelBufferActor: GlobalActor {
    public static let shared = PixelBufferActor()
}

@globalActor public actor RenderActor: GlobalActor {
    public static let shared = RenderActor()
}

public enum RenderingError: LocalizedError {
    case commandBufferCreationFailed
    case commandEncoderCreationFailed
    case textureCountMismatch
    case emptyTextureCreationFailed
    
    public var errorDescription: String? {
        switch self {
        case .commandBufferCreationFailed:
            return NSLocalizedString("CommandQueue has maxed out!", comment: "")
        case .commandEncoderCreationFailed:
            return NSLocalizedString("Could not create encoder for render pass.", comment: "")
        case .textureCountMismatch:
            return NSLocalizedString("Does not have enough textures.", comment: "")
        case .emptyTextureCreationFailed:
            return NSLocalizedString("Could not create empty texture.", comment: "")
        }
    }
}

public enum CGImageConversionError: Error {
    case cgDataProviderCreationFailed
    case cgImageCreationFailed
    case textureFromCGImageCreationFailed
}

public enum CVPixelBufferConversionError: Error {
    case emptyPixelBufferCreationFailed
    case textureFromCVPixelBufferCreationFailed
    case bufferGetBytesFailed
}
