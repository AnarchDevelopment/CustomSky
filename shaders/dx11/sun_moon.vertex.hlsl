#include "ShaderConstants.fxh"

struct VS_Input
{
    float3 position : POSITION;
    float2 uv       : TEXCOORD_0;
#ifdef INSTANCEDSTEREO
    uint instanceID : SV_InstanceID;
#endif
};

struct PS_Input
{
    float4 position : SV_Position;
    float2 uv       : TEXCOORD_0;
#ifdef INSTANCEDSTEREO
    uint instanceID : SV_InstanceID;
#endif
};

void main(in VS_Input VSInput, out PS_Input PSInput)
{
    // Expand the quad vertices so they cover the entire screen (-1 to 1 in NDC)
    float2 ndc = float2(
        (VSInput.uv.x > 0.5) ? 1.0 : -1.0,
        (VSInput.uv.y > 0.5) ? -1.0 : 1.0
    );

    // Place it right at the far plane (0.9999)
    PSInput.position = float4(ndc.x, ndc.y, 0.9999, 1.0);
    // Forward the NDC coordinate to the pixel shader through uv
    PSInput.uv = ndc;

#ifdef INSTANCEDSTEREO
    PSInput.instanceID = VSInput.instanceID;
#endif
}
