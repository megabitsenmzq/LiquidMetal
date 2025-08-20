//
//  Passthrough.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/22.
//

import Foundation

// Just pass the input texture to output texture.
public class Passthrough: MetalShader {
    public init() {
        super.init(internalFragmentFunctionName: "passthroughFragment", numberOfInputs: 1)
    }
}
