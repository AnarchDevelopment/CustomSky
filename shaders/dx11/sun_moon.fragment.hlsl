#include "ShaderConstants.fxh"

struct PS_Input
{
    float4 position : SV_Position;
    float2 uv       : TEXCOORD_0_FB_MSAA;
};

struct PS_Output
{
    float4 color : SV_Target;
};

float2 faceUV(float3 d)
{
    const float TEX_INSET = 0.5 / 128.0;
    float3 a = abs(d);
    float ma = max(max(a.x, a.y), a.z);
    float2 uv;

    if (a.x >= a.y && a.x >= a.z) {
        if (d.x > 0.0) {
            uv = float2(-d.z, d.y) / ma;
            uv = uv * 0.5 + 0.5;
            uv = clamp(uv, 0.0, 1.0);
            uv = lerp(float2(TEX_INSET, TEX_INSET), float2(1.0 - TEX_INSET, 1.0 - TEX_INSET), uv);
            uv.x = 2.0 / 4.0 + uv.x / 4.0;
            uv.y = 1.0 / 3.0 + (1.0 - uv.y) / 3.0;
        } else {
            uv = float2(d.z, d.y) / ma;
            uv = uv * 0.5 + 0.5;
            uv = clamp(uv, 0.0, 1.0);
            uv = lerp(float2(TEX_INSET, TEX_INSET), float2(1.0 - TEX_INSET, 1.0 - TEX_INSET), uv);
            uv.x = 0.0 / 4.0 + uv.x / 4.0;
            uv.y = 1.0 / 3.0 + (1.0 - uv.y) / 3.0;
        }
    } else if (a.y >= a.x && a.y >= a.z) {
        if (d.y > 0.0) {
            uv = float2(d.x, -d.z) / ma;
            uv = uv * 0.5 + 0.5;
            uv = clamp(uv, 0.0, 1.0);
            uv = lerp(float2(TEX_INSET, TEX_INSET), float2(1.0 - TEX_INSET, 1.0 - TEX_INSET), uv);
            uv.x = 1.0 / 4.0 + uv.x / 4.0;
            uv.y = 0.0 / 3.0 + (1.0 - uv.y) / 3.0;
        } else {
            uv = float2(d.x, d.z) / ma;
            uv = uv * 0.5 + 0.5;
            uv = clamp(uv, 0.0, 1.0);
            uv = lerp(float2(TEX_INSET, TEX_INSET), float2(1.0 - TEX_INSET, 1.0 - TEX_INSET), uv);
            uv.x = 1.0 / 4.0 + uv.x / 4.0;
            uv.y = 2.0 / 3.0 + (1.0 - uv.y) / 3.0;
        }
    } else {
        if (d.z > 0.0) {
            uv = float2(d.x, d.y) / ma;
            uv = uv * 0.5 + 0.5;
            uv = clamp(uv, 0.0, 1.0);
            uv = lerp(float2(TEX_INSET, TEX_INSET), float2(1.0 - TEX_INSET, 1.0 - TEX_INSET), uv);
            uv.x = 1.0 / 4.0 + uv.x / 4.0;
            uv.y = 1.0 / 3.0 + (1.0 - uv.y) / 3.0;
        } else {
            uv = float2(-d.x, d.y) / ma;
            uv = uv * 0.5 + 0.5;
            uv = clamp(uv, 0.0, 1.0);
            uv = lerp(float2(TEX_INSET, TEX_INSET), float2(1.0 - TEX_INSET, 1.0 - TEX_INSET), uv);
            uv.x = 3.0 / 4.0 + uv.x / 4.0;
            uv.y = 1.0 / 3.0 + (1.0 - uv.y) / 3.0;
        }
    }
    return uv;
}

void main(in PS_Input PSInput, out PS_Output PSOutput)
{
    float2 ndc = PSInput.uv;

    float3 viewDir = normalize(float3(
        ndc.x / PROJ[0][0],
        ndc.y / PROJ[1][1],
        -1.0));

    // Inverse rotation (Transpose of WORLDVIEW): View-space to World-space
    // Using columns instead of rows reverses the opposite motion to match player Yaw/Pitch exactly
    float3 worldDir = normalize(float3(
        WORLDVIEW[0][0] * viewDir.x + WORLDVIEW[1][0] * viewDir.y + WORLDVIEW[2][0] * viewDir.z,
        WORLDVIEW[0][1] * viewDir.x + WORLDVIEW[1][1] * viewDir.y + WORLDVIEW[2][1] * viewDir.z,
        WORLDVIEW[0][2] * viewDir.x + WORLDVIEW[1][2] * viewDir.y + WORLDVIEW[2][2] * viewDir.z));

    float2 cubemapUV = faceUV(worldDir);

    PSOutput.color = TEXTURE_0.Sample(TextureSampler0, cubemapUV);
}
