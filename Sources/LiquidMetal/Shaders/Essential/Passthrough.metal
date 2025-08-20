#include <metal_stdlib>
#include "../Headers/OperationShaderTypes.h"

using namespace metal;

fragment half4 passthroughFragment(SingleInputVertexIO fragmentInput [[stage_in]],
                                   texture2d<half> inputTexture [[texture(0)]],
                                   sampler mySampler [[sampler(1)]]) {
    half4 color = inputTexture.sample(mySampler, fragmentInput.textureCoordinate);
    
    return color;
}
