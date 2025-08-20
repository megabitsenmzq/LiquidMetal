//
//  Composite.metal
//  LiquidMetal
//
//  Created by Jinyu Meng on 2025/08/22.
//

#include <metal_stdlib>
#include "../Headers/OperationShaderTypes.h"
using namespace metal;

typedef struct {
    float2 overlayPosition;
    float overlayScale;
    float2 cropPosition; // Top-left corner of crop area in overlay texture coordinates
    float2 cropSize; // Size of crop area in overlay texture coordinates
} CorrectedOverlayUniform;

fragment half4 compositeFragment(TwoInputVertexIO fragmentInput [[stage_in]],
                                 texture2d<half> baseTexture [[texture(0)]],
                                 texture2d<half> overlayTexture [[texture(1)]],
                                 constant CorrectedOverlayUniform& uniform [[ buffer(1) ]],
                                 sampler mySampler [[sampler(1)]]) {

    float2 basePixel = fragmentInput.textureCoordinate;
    float2 baseSize = float2(baseTexture.get_width(), baseTexture.get_height());
    float2 originalOverlaySize = float2(overlayTexture.get_width(), overlayTexture.get_height());

    // Use cropped size for all calculations
    float2 overlaySize = uniform.cropSize;

    half4 baseColor = baseTexture.sample(mySampler, basePixel / baseSize);

    // Use direct scale for overlay mode
    float finalScale = uniform.overlayScale;

    // Calculate overlay bounds in pixels
    float2 overlayDisplaySize = overlaySize * finalScale;
    float2 overlayTopLeft = uniform.overlayPosition;
    float2 overlayBottomRight = overlayTopLeft + overlayDisplaySize;

    // Determine visible bounds (clamp to base texture bounds)
    float2 visibleTopLeft = max(overlayTopLeft, float2(0.0));
    float2 visibleBottomRight = min(overlayBottomRight, baseSize);

    // Check if current pixel is outside visible overlay area
    if (basePixel.x < visibleTopLeft.x || basePixel.x > visibleBottomRight.x ||
        basePixel.y < visibleTopLeft.y || basePixel.y > visibleBottomRight.y) {
        return baseColor;
    }

    // Sample overlay texture from cropped area
    float2 overlayCoord = (basePixel - overlayTopLeft) / overlayDisplaySize;
    overlayCoord = clamp(overlayCoord, 0.0, 1.0);

    // Map to cropped region in original texture
    float2 croppedCoord = uniform.cropPosition / originalOverlaySize + overlayCoord * (uniform.cropSize / originalOverlaySize);

    // Check if the cropped coordinates are within valid texture bounds
    if (croppedCoord.x < 0.0 || croppedCoord.x > 1.0 || croppedCoord.y < 0.0 || croppedCoord.y > 1.0) {
        return baseColor; // Show base layer for out-of-bounds areas
    }

    half4 overlayColor = overlayTexture.sample(mySampler, croppedCoord);

    // Alpha blend
    half3 blended = overlayColor.rgb * overlayColor.a + baseColor.rgb * (1.0h - overlayColor.a);
    half finalAlpha = overlayColor.a + baseColor.a * (1.0h - overlayColor.a);
    return half4(blended, finalAlpha);
}
