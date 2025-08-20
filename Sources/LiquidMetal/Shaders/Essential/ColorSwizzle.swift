//
//  ColorSwizzle.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/23.
//

import Foundation

// Convert BGRA to RGBA.
public class ColorSwizzle: MetalShader {
    public init() {
        super.init(internalFragmentFunctionName: "colorSwizzleFragment", numberOfInputs: 1)
    }
}
