//
//  CompositeIgnoreAlpha.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/22.
//

import Foundation

// Composite two textures, the second texture is overlayed on the first texture.
@RenderActor
public class CompositeIgnoreAlpha: MetalShader {
    public var overlayPosition: RawPosition = RawPosition(0, 0) {
        didSet { uniformSettings.set(value: overlayPosition, for: "overlayPosition") }
    }

    public var overlayScale: CGFloat = 1 {
        didSet { uniformSettings.set(value: overlayScale, for: "overlayScale") }
    }

    public var cropPosition: RawPosition = RawPosition(0, 0) {
        didSet { uniformSettings.set(value: cropPosition, for: "cropPosition") }
    }

    public var cropSize: RawSize = RawSize(width: 10000000, height: 10000000) {
        didSet { uniformSettings.set(value: cropSize, for: "cropSize") }
    }

    public init() {
        super.init(internalFragmentFunctionName: "compositeIgnoreAlphaFragment", numberOfInputs: 2)
        
        // Write default value.
        ({ overlayPosition = RawPosition(0, 0) })()
        ({ overlayScale = 1 })()
        ({ cropPosition = RawPosition(0, 0) })()
        ({ cropSize = RawSize(width: 10000000, height: 10000000) })()
        
        ({ useNormalizedTextureCoordinates = false })()
    }
}
