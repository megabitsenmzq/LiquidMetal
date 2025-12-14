import Foundation
import Metal

@RenderActor
public class MetalShader {
    public let requiredInputs: UInt
    
    public var uniformSettings: ShaderUniformSettings // Parameters for the shader.
    public var useMetalPerformanceShaders: Bool = false {
        didSet {
            if !MetalRenderingDevice.shared.metalPerformanceShadersAreSupported {
                print("Warning: Metal Performance Shaders are not supported on this device")
                useMetalPerformanceShaders = false
            }
        }
    }
    
    static var cachedRenderPipelineState = [String:MTLRenderPipelineState]()
    static var cachedLookupTable = [String:[String : (Int, MTLStructMember)]]()
    static var cachedBufferSize = [String:Int]()
    
    let renderPipelineState: MTLRenderPipelineState // Compiled pipeline state of the shader.
    var useNormalizedTextureCoordinates = true
    // Optional alternate rendering function using Metal Performance Shaders.
    var metalPerformanceShaderPathway: ((MTLCommandBuffer, [MTLTexture], MTLTexture) -> Void)?
    
    public init(internalVertexFunctionName: String? = nil, internalFragmentFunctionName: String, numberOfInputs: UInt = 1) {
        var vertexFunction: MTLFunction? = nil
        if let internalVertexFunctionName {
            vertexFunction = Self.loadInternalFunction(functionName: internalVertexFunctionName)
        }
        let fragmentFunction = Self.loadInternalFunction(functionName: internalFragmentFunctionName)
        
        let key = "\(vertexFunction?.name ?? "none") \(fragmentFunction.name)"
        if let state = Self.cachedRenderPipelineState[key], let lookupTable = Self.cachedLookupTable[key], let bufferSize = Self.cachedBufferSize[key] {
            self.renderPipelineState = state
            self.uniformSettings = ShaderUniformSettings(uniformLookupTable: lookupTable, bufferSize: bufferSize)
        } else {
            // Use default vertex function if not provided.
            let concreteVertexFunction = vertexFunction ?? Self.defaultVertexFunctionForInputs(numberOfInputs)
            
            let (pipelineState, lookupTable, bufferSize) = Self.generateRenderPipelineState(
                device: MetalRenderingDevice.shared,
                vertexFunction: concreteVertexFunction,
                fragmentFunction: fragmentFunction
            )
            Self.cachedRenderPipelineState[key] = pipelineState
            Self.cachedLookupTable[key] = lookupTable
            Self.cachedBufferSize[key] = bufferSize
            self.renderPipelineState = pipelineState
            self.uniformSettings = ShaderUniformSettings(uniformLookupTable: lookupTable, bufferSize: bufferSize)
        }
        
        self.requiredInputs = numberOfInputs
    }
    
    public init(
        vertexFunction: MTLFunction? = nil, fragmentFunction: MTLFunction, numberOfInputs: UInt = 1
    ) {
        let key = "\(vertexFunction?.name ?? "none") \(fragmentFunction.name)"
        if let state = Self.cachedRenderPipelineState[key], let lookupTable = Self.cachedLookupTable[key], let bufferSize = Self.cachedBufferSize[key] {
            self.renderPipelineState = state
            self.uniformSettings = ShaderUniformSettings(uniformLookupTable: lookupTable, bufferSize: bufferSize)
        } else {
            
            // Use default vertex function if not provided.
            let concreteVertexFunction = vertexFunction ?? Self.defaultVertexFunctionForInputs(numberOfInputs)
            
            let (pipelineState, lookupTable, bufferSize) = Self.generateRenderPipelineState(
                device: MetalRenderingDevice.shared,
                vertexFunction: concreteVertexFunction,
                fragmentFunction: fragmentFunction
            )
            Self.cachedRenderPipelineState[key] = pipelineState
            Self.cachedLookupTable[key] = lookupTable
            Self.cachedBufferSize[key] = bufferSize
            self.renderPipelineState = pipelineState
            self.uniformSettings = ShaderUniformSettings(uniformLookupTable: lookupTable, bufferSize: bufferSize)
        }
        
        self.requiredInputs = numberOfInputs
    }
    
    static func loadInternalFunction(functionName: String) -> MTLFunction {
        guard let function = MetalRenderingDevice.shared.shaderLibrary.makeFunction(name: functionName) else {
            fatalError("Could not compile internal function \(functionName)")
        }
        return function
    }
    
    static func defaultVertexFunctionForInputs(_ inputCount: UInt) -> MTLFunction {
        switch inputCount {
        case 1:
            MetalShader.loadInternalFunction(functionName: "oneInputVertex")
        case 2:
            MetalShader.loadInternalFunction(functionName: "twoInputVertex")
        default:
            MetalShader.loadInternalFunction(functionName: "oneInputVertex")
        }
    }
    
    static func generateRenderPipelineState(
        device: MetalRenderingDevice,
        vertexFunction: MTLFunction,
        fragmentFunction: MTLFunction
    ) -> (MTLRenderPipelineState, [String: (Int, MTLStructMember)], Int) {

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.colorAttachments[0].pixelFormat = MTLPixelFormat.bgra8Unorm // Use BGRA format.
        descriptor.rasterSampleCount = 1 // No multisampling.
        descriptor.vertexFunction = vertexFunction
        descriptor.fragmentFunction = fragmentFunction

        do {
            var reflection: MTLAutoreleasedRenderPipelineReflection?
            let pipelineState = try device.device.makeRenderPipelineState(
                descriptor: descriptor,
                options: [.bufferTypeInfo, .bindingInfo],
                reflection: &reflection
            )

            var uniformLookupTable: [String: (Int, MTLStructMember)] = [:]
            var bufferSize: Int = 0
            
            // Reflect shader parameter struct into uniformLookupTable.
            if let fragmentBindings = reflection?.fragmentBindings {
                for fragmentBinding in fragmentBindings where fragmentBinding.type == .buffer {
                    guard let bufferBinding = fragmentBinding as? MTLBufferBinding else { continue}
                    if bufferBinding.bufferDataType == .struct, let members = bufferBinding.bufferStructType?.members {
                        bufferSize = bufferBinding.bufferDataSize
                        for (index, uniform) in members.enumerated() {
                            uniformLookupTable[uniform.name] = (index, uniform)
                        }
                    }
                }
            }

            return (pipelineState, uniformLookupTable, bufferSize)
        } catch {
            fatalError(
                "Could not create render pipeline state for vertex:\(vertexFunction.name), fragment:\(fragmentFunction.name), error:\(error)"
            )
        }
    }
}
