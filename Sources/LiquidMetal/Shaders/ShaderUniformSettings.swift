import Foundation
import Metal

public struct ShaderUniformSettings {
    let uniformLookupTable: [String: Int] // Offsets for each parameter in the uniformValues array.
    private var uniformValues: [Float] // Long float array containing all values combined.

    public init(uniformLookupTable: [String: (Int, MTLStructMember)], bufferSize: Int) {
        var convertedLookupTable: [String: Int] = [:]

        for (key, uniform) in uniformLookupTable {
            let (_, structMember) = uniform
            convertedLookupTable[key] = structMember.offset / 4
        }

        self.uniformLookupTable = convertedLookupTable
        self.uniformValues = [Float](repeating: 0.0, count: bufferSize / 4)
    }

    // MARK: - Set Values
    
    public mutating func set(value: UniformConvertible, for key: String) {
        let floatArray = value.toFloatArray()
        guard let index = self.uniformLookupTable[key] else {
            fatalError(
                "Tried to access value of missing uniform: \(key), make sure this is present and used in your shader."
            )
        }
        var currentIndex = index
        for floatValue in floatArray {
            self.uniformValues[currentIndex] = floatValue
            currentIndex += 1
        }
    }

    public func applyShaderSettings(to renderEncoder: MTLRenderCommandEncoder) {
        guard uniformValues.count > 0 else { return }

        let uniformBuffer = MetalRenderingDevice.shared.device.makeBuffer(
            bytes: uniformValues,
            length: uniformValues.count * MemoryLayout<Float>.size,
            options: [])!
        renderEncoder.setFragmentBuffer(uniformBuffer, offset: 0, index: 1)
    }
}

public protocol UniformConvertible {
    func toFloatArray() -> [Float]
}

extension CGFloat: UniformConvertible {
    public func toFloatArray() -> [Float] {
        return [self].map({ Float($0) })
    }
}

extension Double: UniformConvertible {
    public func toFloatArray() -> [Float] {
        return [Float(self)]
    }
}

extension RawColor: UniformConvertible {
    public func toFloatArray() -> [Float] {
        return [redComponent, greenComponent, blueComponent, alphaComponent].map({ Float($0) })
    }
}

extension RawPosition: UniformConvertible {
    public func toFloatArray() -> [Float] {
        if let z {
            return [x, y, z, 0.0].map({ Float($0) })
        } else {
            return [x, y].map({ Float($0) })
        }
    }
}

extension Matrix3x3: UniformConvertible {
    public func toFloatArray() -> [Float] {
        // Row major, with zero-padding
        return [m11, m12, m13, 0.0, m21, m22, m23, 0.0, m31, m32, m33, 0.0].map({ Float($0) })
    }
}

extension Matrix4x4: UniformConvertible {
    public func toFloatArray() -> [Float] {
        // Row major
        return [m11, m12, m13, m14, m21, m22, m23, m24, m31, m32, m33, m34, m41, m42, m43, m44].map({ Float($0) })
    }
}

extension RawSize: UniformConvertible {
    public func toFloatArray() -> [Float] {
        return [self.width, self.height].map({ Float($0) })
    }
}
