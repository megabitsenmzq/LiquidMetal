//
//  YUVToRGB.swift
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/23.
//

//  Convert YUV to RGB.
public class YUVToRGB: MetalShader {
    static let colorConversionMatrix601FullRangeDefault = Matrix3x3(rowMajorValues: [
        1.0, 1.0, 1.0,
        0.0, -0.343, 1.765,
        1.4, -0.711, 0.0,
    ])
    
    public var colorConversionMatrix: Matrix3x3 = colorConversionMatrix601FullRangeDefault {
        didSet { uniformSettings.set(value: colorConversionMatrix, for: "colorConversionMatrix") }
    }
    
    public init() {
        super.init(internalFragmentFunctionName: "yuvConversionFullRangeFragment", numberOfInputs: 2)
        ({ colorConversionMatrix = Self.colorConversionMatrix601FullRangeDefault })()
    }
}
