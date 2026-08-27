Shader "Custom/URP_Water"
{
    Properties
    {
        // ============================================
        // SURFACE SETTINGS
        // ============================================
        [Header(Surface Settings)]
        [MainColor] _BaseColor ("Shallow Water Color", Color) = (0.3, 0.7, 0.9, 0.8)
        _DeepColor ("Deep Water Color", Color) = (0.05, 0.2, 0.4, 1.0)
        _DepthMaxDistance ("Depth Max Distance", Range(0.1, 100)) = 10.0
        _DepthPower ("Depth Power", Range(0.1, 5)) = 1.0
        _Smoothness ("Smoothness", Range(0, 1)) = 0.95

        // ============================================
        // WAVE MODE
        // ============================================
        [Header(Wave Mode)]
        [KeywordEnum(Full, NormalOnly, Off)] _WaveMode ("Wave Mode", Float) = 0
        // Full = Tessellation + Gerstner + Normal
        // NormalOnly = Normal map animation only (no vertex displacement)
        // Off = Static water

        // ============================================
        // TESSELLATION
        // ============================================
        [Header(Tessellation)]
        _TessellationFactor ("Tessellation Factor", Range(1, 64)) = 16
        _TessellationMinDistance ("Min Distance", Range(0, 100)) = 5
        _TessellationMaxDistance ("Max Distance", Range(0, 500)) = 50
        _TessellationFadeRange ("Fade Range", Range(1, 50)) = 10

        // ============================================
        // GERSTNER WAVES (8 waves for natural look)
        // ============================================
        [Header(Gerstner Waves)]
        _WaveHeightScale ("Wave Height Scale", Range(0, 2)) = 0.5
        _WaveNoiseScale ("Wave Noise Scale", Range(0, 1)) = 0.3
        _WaveNoiseSpeed ("Wave Noise Speed", Range(0, 2)) = 0.5

        // Wave Set A (Large swells)
        [Header(Wave Set A Large Swells)]
        _WaveA1 ("Wave A1 (DirX DirZ Steep Length)", Vector) = (1, 0, 0.3, 15)
        _WaveA2 ("Wave A2 (DirX DirZ Steep Length)", Vector) = (0.7, 0.7, 0.2, 10)
        _WaveSpeedA ("Speed A", Range(0, 5)) = 1.0

        // Wave Set B (Medium waves)
        [Header(Wave Set B Medium Waves)]
        _WaveB1 ("Wave B1 (DirX DirZ Steep Length)", Vector) = (-0.5, 0.8, 0.25, 6)
        _WaveB2 ("Wave B2 (DirX DirZ Steep Length)", Vector) = (0.3, -0.9, 0.2, 4)
        _WaveSpeedB ("Speed B", Range(0, 5)) = 1.5

        // Wave Set C (Small ripples)
        [Header(Wave Set C Small Ripples)]
        _WaveC1 ("Wave C1 (DirX DirZ Steep Length)", Vector) = (0.8, 0.3, 0.15, 2)
        _WaveC2 ("Wave C2 (DirX DirZ Steep Length)", Vector) = (-0.4, 0.6, 0.1, 1.5)
        _WaveSpeedC ("Speed C", Range(0, 5)) = 2.0

        // Wave Set D (Micro detail)
        [Header(Wave Set D Micro Detail)]
        _WaveD1 ("Wave D1 (DirX DirZ Steep Length)", Vector) = (0.5, -0.5, 0.08, 0.8)
        _WaveD2 ("Wave D2 (DirX DirZ Steep Length)", Vector) = (-0.7, -0.3, 0.05, 0.5)
        _WaveSpeedD ("Speed D", Range(0, 5)) = 2.5

        // ============================================
        // NORMAL MAPS (Flow animation)
        // ============================================
        [Header(Normal Maps)]
        [Normal] _NormalMap ("Normal Map", 2D) = "bump" {}
        _NormalStrength ("Normal Strength", Range(0, 2)) = 1.0

        // Layer 1 (Large flow)
        _NormalTiling1 ("Tiling 1", Float) = 0.5
        _NormalSpeed1 ("Speed 1 (X, Y)", Vector) = (0.02, 0.015, 0, 0)

        // Layer 2 (Medium detail)
        _NormalTiling2 ("Tiling 2", Float) = 1.0
        _NormalSpeed2 ("Speed 2 (X, Y)", Vector) = (-0.015, 0.02, 0, 0)

        // Layer 3 (Fine detail)
        _NormalTiling3 ("Tiling 3", Float) = 2.0
        _NormalSpeed3 ("Speed 3 (X, Y)", Vector) = (0.025, -0.01, 0, 0)

        // ============================================
        // REFRACTION
        // ============================================
        [Header(Refraction)]
        [Toggle(_REFRACTION)] _EnableRefraction ("Enable Refraction", Float) = 1
        _RefractionStrength ("Refraction Strength", Range(0, 1)) = 0.3
        _RefractionDistortion ("Refraction Distortion", Range(0, 0.5)) = 0.1

        // ============================================
        // FOAM
        // ============================================
        [Header(Foam)]
        [Toggle(_FOAM)] _EnableFoam ("Enable Foam", Float) = 1
        _FoamColor ("Foam Color", Color) = (1, 1, 1, 1)
        _FoamTexture ("Foam Texture", 2D) = "white" {}
        _FoamTiling ("Foam Tiling", Float) = 10.0
        _FoamCutoff ("Foam Cutoff", Range(0, 1)) = 0.5
        _IntersectionFoamDistance ("Intersection Foam Distance", Range(0, 5)) = 1.0
        _IntersectionFoamStrength ("Intersection Foam Strength", Range(0, 2)) = 1.0

        [Toggle(_CREST_FOAM)] _EnableCrestFoam ("Enable Crest Foam", Float) = 1
        _CrestFoamThreshold ("Crest Foam Threshold", Range(0, 1)) = 0.6
        _CrestFoamStrength ("Crest Foam Strength", Range(0, 2)) = 0.5

        // ============================================
        // FRESNEL / REFLECTION
        // ============================================
        [Header(Fresnel Reflection)]
        [Toggle(_FRESNEL)] _EnableFresnel ("Enable Fresnel", Float) = 1
        _FresnelPower ("Fresnel Power", Range(0.1, 10)) = 5.0
        _FresnelStrength ("Fresnel Strength", Range(0, 1)) = 0.8
        [HDR] _ReflectionColor ("Reflection Color (HDR)", Color) = (0.7, 0.85, 1.0, 1.0)

        [Toggle(_ENV_REFLECTION)] _EnableEnvReflection ("Enable Environment Reflection", Float) = 0
        _ReflectionCubemap ("Reflection Cubemap", CUBE) = "" {}
        _ReflectionBlur ("Reflection Blur", Range(0, 8)) = 1.0

        // ============================================
        // EDGE FADE
        // ============================================
        [Header(Edge Fade)]
        _EdgeFadeDistance ("Edge Fade Distance", Range(0, 10)) = 1.0
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Transparent"
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Transparent"
            "IgnoreProjector" = "True"
        }

        // ============================================
        // HLSL INCLUDE - Common code
        // ============================================
        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

        // SRP Batcher compatible CBUFFER
        CBUFFER_START(UnityPerMaterial)
            // Surface
            float4 _BaseColor;
            float4 _DeepColor;
            float _DepthMaxDistance;
            float _DepthPower;
            float _Smoothness;

            // Tessellation
            float _TessellationFactor;
            float _TessellationMinDistance;
            float _TessellationMaxDistance;
            float _TessellationFadeRange;

            // Gerstner Waves
            float _WaveHeightScale;
            float _WaveNoiseScale;
            float _WaveNoiseSpeed;
            float4 _WaveA1;
            float4 _WaveA2;
            float _WaveSpeedA;
            float4 _WaveB1;
            float4 _WaveB2;
            float _WaveSpeedB;
            float4 _WaveC1;
            float4 _WaveC2;
            float _WaveSpeedC;
            float4 _WaveD1;
            float4 _WaveD2;
            float _WaveSpeedD;

            // Normal Maps
            float4 _NormalMap_ST;
            float _NormalStrength;
            float _NormalTiling1;
            float _NormalTiling2;
            float _NormalTiling3;
            float4 _NormalSpeed1;
            float4 _NormalSpeed2;
            float4 _NormalSpeed3;

            // Refraction
            float _RefractionStrength;
            float _RefractionDistortion;

            // Foam
            float4 _FoamColor;
            float4 _FoamTexture_ST;
            float _FoamTiling;
            float _FoamCutoff;
            float _IntersectionFoamDistance;
            float _IntersectionFoamStrength;
            float _CrestFoamThreshold;
            float _CrestFoamStrength;

            // Fresnel
            float _FresnelPower;
            float _FresnelStrength;
            float4 _ReflectionColor;
            float _ReflectionBlur;

            // Edge Fade
            float _EdgeFadeDistance;
        CBUFFER_END

        // Texture declarations
        TEXTURE2D(_NormalMap);
        SAMPLER(sampler_NormalMap);
        TEXTURE2D(_FoamTexture);
        SAMPLER(sampler_FoamTexture);
        TEXTURECUBE(_ReflectionCubemap);
        SAMPLER(sampler_ReflectionCubemap);

        // Constants
        #define PI 3.14159265359
        #define TAU 6.28318530718
        #define GRAVITY 9.8

        // ============================================
        // Noise Functions for Natural Variation
        // ============================================
        float Hash(float2 p)
        {
            float3 p3 = frac(float3(p.xyx) * 0.1031);
            p3 += dot(p3, p3.yzx + 33.33);
            return frac((p3.x + p3.y) * p3.z);
        }

        float ValueNoise(float2 p)
        {
            float2 i = floor(p);
            float2 f = frac(p);
            f = f * f * (3.0 - 2.0 * f); // Smoothstep

            float a = Hash(i);
            float b = Hash(i + float2(1.0, 0.0));
            float c = Hash(i + float2(0.0, 1.0));
            float d = Hash(i + float2(1.0, 1.0));

            return lerp(lerp(a, b, f.x), lerp(c, d, f.x), f.y);
        }

        float FBM(float2 p, int octaves)
        {
            float value = 0.0;
            float amplitude = 0.5;
            float frequency = 1.0;
            float totalAmplitude = 0.0;

            for (int i = 0; i < octaves; i++)
            {
                value += amplitude * ValueNoise(p * frequency);
                totalAmplitude += amplitude;
                amplitude *= 0.5;
                frequency *= 2.0;
            }

            return value / totalAmplitude;
        }

        // ============================================
        // Gerstner Wave Functions (Improved)
        // ============================================
        struct GerstnerWaveResult
        {
            float3 position;
            float3 tangent;
            float3 binormal;
            float waveHeight;
            float foamFactor;
        };

        // Single Gerstner wave with noise variation
        float3 GerstnerWaveNatural(
            float3 worldPos,
            float4 waveParams, // xy = direction, z = steepness, w = wavelength
            float speed,
            float time,
            float noiseValue,
            inout float3 tangent,
            inout float3 binormal,
            inout float foamFactor)
        {
            float2 direction = normalize(waveParams.xy);
            float steepness = waveParams.z;
            float wavelength = waveParams.w;

            // Add noise-based variation to steepness and wavelength
            float steepnessVar = steepness * (1.0 + (noiseValue - 0.5) * _WaveNoiseScale);
            float wavelengthVar = wavelength * (1.0 + (noiseValue - 0.5) * _WaveNoiseScale * 0.5);

            // Wave number
            float k = TAU / wavelengthVar;

            // Angular frequency (deep water dispersion)
            float w = sqrt(GRAVITY * k);

            // Phase with slight variation
            float phaseOffset = noiseValue * PI * 0.5;
            float phase = k * dot(direction, worldPos.xz) - w * time * speed + phaseOffset;

            // Amplitude
            float a = steepnessVar / k;

            // Wave calculations
            float s = sin(phase);
            float c = cos(phase);

            // Position offset
            float3 offset;
            offset.x = direction.x * a * c;
            offset.y = a * s;
            offset.z = direction.y * a * c;

            // Tangent and binormal for normal calculation
            float steepK = steepnessVar;
            tangent += float3(
                -direction.x * direction.x * steepK * s,
                direction.x * steepK * c,
                -direction.x * direction.y * steepK * s
            );

            binormal += float3(
                -direction.x * direction.y * steepK * s,
                direction.y * steepK * c,
                -direction.y * direction.y * steepK * s
            );

            // Foam at wave crests (where vertical velocity is high)
            foamFactor += saturate(s * steepnessVar * 2.0);

            return offset;
        }

        GerstnerWaveResult CalculateGerstnerWavesNatural(float3 worldPos, float time, float distanceFade)
        {
            GerstnerWaveResult result;
            result.tangent = float3(1, 0, 0);
            result.binormal = float3(0, 0, 1);
            result.waveHeight = 0;
            result.foamFactor = 0;

            // Sample noise for variation
            float2 noiseUV = worldPos.xz * 0.01 + time * _WaveNoiseSpeed * 0.1;
            float noise1 = FBM(noiseUV, 3);
            float noise2 = FBM(noiseUV + 100.0, 3);
            float noise3 = FBM(noiseUV + 200.0, 3);
            float noise4 = FBM(noiseUV + 300.0, 3);

            float3 totalOffset = float3(0, 0, 0);
            float totalFoam = 0;

            // Wave Set A (Large swells) - Always visible
            totalOffset += GerstnerWaveNatural(worldPos, _WaveA1, _WaveSpeedA, time, noise1,
                result.tangent, result.binormal, totalFoam);
            totalOffset += GerstnerWaveNatural(worldPos, _WaveA2, _WaveSpeedA * 0.9, time, noise2,
                result.tangent, result.binormal, totalFoam);

            // Wave Set B (Medium waves)
            totalOffset += GerstnerWaveNatural(worldPos, _WaveB1, _WaveSpeedB, time, noise3,
                result.tangent, result.binormal, totalFoam);
            totalOffset += GerstnerWaveNatural(worldPos, _WaveB2, _WaveSpeedB * 1.1, time, noise4,
                result.tangent, result.binormal, totalFoam);

            // Wave Set C (Small ripples) - Fade with distance
            float detailFade = saturate(distanceFade * 1.5);
            float3 tempTangent = float3(0,0,0);
            float3 tempBinormal = float3(0,0,0);
            float tempFoam = 0;

            float3 waveC = GerstnerWaveNatural(worldPos, _WaveC1, _WaveSpeedC, time, noise1 * 0.7 + 0.3,
                tempTangent, tempBinormal, tempFoam);
            waveC += GerstnerWaveNatural(worldPos, _WaveC2, _WaveSpeedC * 0.85, time, noise2 * 0.7 + 0.3,
                tempTangent, tempBinormal, tempFoam);

            totalOffset += waveC * detailFade;
            result.tangent += tempTangent * detailFade;
            result.binormal += tempBinormal * detailFade;
            totalFoam += tempFoam * detailFade;

            // Wave Set D (Micro detail) - Fade faster
            float microFade = saturate(distanceFade * 2.0 - 0.5);
            tempTangent = float3(0,0,0);
            tempBinormal = float3(0,0,0);
            tempFoam = 0;

            float3 waveD = GerstnerWaveNatural(worldPos, _WaveD1, _WaveSpeedD, time, noise3 * 0.5 + 0.5,
                tempTangent, tempBinormal, tempFoam);
            waveD += GerstnerWaveNatural(worldPos, _WaveD2, _WaveSpeedD * 1.2, time, noise4 * 0.5 + 0.5,
                tempTangent, tempBinormal, tempFoam);

            totalOffset += waveD * microFade;
            result.tangent += tempTangent * microFade;
            result.binormal += tempBinormal * microFade;
            totalFoam += tempFoam * microFade;

            // Apply height scale and distance fade
            totalOffset *= _WaveHeightScale * distanceFade;

            // Add subtle noise-based displacement for organic look
            float heightNoise = (FBM(worldPos.xz * 0.05 + time * 0.1, 4) - 0.5) * 0.2;
            totalOffset.y += heightNoise * _WaveHeightScale * distanceFade;

            result.position = worldPos + totalOffset;
            result.waveHeight = totalOffset.y;
            result.foamFactor = saturate(totalFoam * 0.25);

            return result;
        }

        float3 CalculateGerstnerNormal(float3 tangent, float3 binormal)
        {
            return normalize(cross(binormal, tangent));
        }

        // ============================================
        // Fresnel Effect
        // ============================================
        float FresnelEffect(float3 normalWS, float3 viewDirWS, float power)
        {
            return pow(1.0 - saturate(dot(normalize(normalWS), normalize(viewDirWS))), power);
        }

        // ============================================
        // Tessellation Helper Functions
        // ============================================
        float CalcDistanceTessFactor(float3 positionWS, float minDist, float maxDist, float tess)
        {
            float dist = distance(positionWS, _WorldSpaceCameraPos);
            float f = saturate(1.0 - (dist - minDist) / (maxDist - minDist));
            // Smooth falloff
            f = f * f * (3.0 - 2.0 * f);
            return max(f * tess, 1.0);
        }

        // Calculate wave fade based on distance (prevents tearing)
        float CalcWaveFade(float3 positionWS)
        {
            float dist = distance(positionWS, _WorldSpaceCameraPos);
            float fadeStart = _TessellationMaxDistance - _TessellationFadeRange;
            float f = saturate(1.0 - (dist - fadeStart) / _TessellationFadeRange);
            return f * f; // Quadratic falloff for smoother transition
        }

        ENDHLSL

        // ============================================
        // Forward Lit Pass
        // ============================================
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            Cull Back

            HLSLPROGRAM
            #pragma target 4.6

            #pragma vertex WaterVertex
            #pragma hull WaterHull
            #pragma domain WaterDomain
            #pragma fragment WaterFragment

            // Wave mode
            #pragma shader_feature_local _WAVEMODE_FULL _WAVEMODE_NORMALONLY _WAVEMODE_OFF

            // Other features
            #pragma shader_feature_local _REFRACTION
            #pragma shader_feature_local _FOAM
            #pragma shader_feature_local _CREST_FOAM
            #pragma shader_feature_local _FRESNEL
            #pragma shader_feature_local _ENV_REFLECTION

            // URP keywords
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile_fog
            #pragma multi_compile_instancing

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareOpaqueTexture.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct TessellationControlPoint
            {
                float4 positionOS : INTERNALTESSPOS;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
                float2 uv : TEXCOORD0;
                float3 positionWS : TEXCOORD1;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct TessellationFactors
            {
                float edge[3] : SV_TessFactor;
                float inside : SV_InsideTessFactor;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float4 positionNDC : TEXCOORD0;
                float3 positionWS : TEXCOORD1;
                float3 normalWS : TEXCOORD2;
                float3 tangentWS : TEXCOORD3;
                float3 bitangentWS : TEXCOORD4;
                float2 uv : TEXCOORD5;
                float fogFactor : TEXCOORD6;
                float2 waveData : TEXCOORD7; // x = height, y = foam
                float3 viewDirWS : TEXCOORD8;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            TessellationControlPoint WaterVertex(Attributes input)
            {
                TessellationControlPoint output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);

                output.positionOS = input.positionOS;
                output.normalOS = input.normalOS;
                output.tangentOS = input.tangentOS;
                output.uv = input.uv;
                output.positionWS = TransformObjectToWorld(input.positionOS.xyz);

                return output;
            }

            TessellationFactors PatchConstantFunction(InputPatch<TessellationControlPoint, 3> patch)
            {
                TessellationFactors factors;

                #if defined(_WAVEMODE_FULL)
                    float3 p0 = patch[0].positionWS;
                    float3 p1 = patch[1].positionWS;
                    float3 p2 = patch[2].positionWS;
                    float3 center = (p0 + p1 + p2) / 3.0;

                    // Calculate tessellation factor for each edge
                    float f0 = CalcDistanceTessFactor((p1 + p2) * 0.5, _TessellationMinDistance, _TessellationMaxDistance, _TessellationFactor);
                    float f1 = CalcDistanceTessFactor((p2 + p0) * 0.5, _TessellationMinDistance, _TessellationMaxDistance, _TessellationFactor);
                    float f2 = CalcDistanceTessFactor((p0 + p1) * 0.5, _TessellationMinDistance, _TessellationMaxDistance, _TessellationFactor);

                    factors.edge[0] = f0;
                    factors.edge[1] = f1;
                    factors.edge[2] = f2;
                    factors.inside = (f0 + f1 + f2) / 3.0;
                #else
                    factors.edge[0] = 1.0;
                    factors.edge[1] = 1.0;
                    factors.edge[2] = 1.0;
                    factors.inside = 1.0;
                #endif

                return factors;
            }

            [domain("tri")]
            [partitioning("fractional_odd")]
            [outputtopology("triangle_cw")]
            [outputcontrolpoints(3)]
            [patchconstantfunc("PatchConstantFunction")]
            [maxtessfactor(64.0)]
            TessellationControlPoint WaterHull(InputPatch<TessellationControlPoint, 3> patch, uint id : SV_OutputControlPointID)
            {
                return patch[id];
            }

            [domain("tri")]
            Varyings WaterDomain(
                TessellationFactors factors,
                OutputPatch<TessellationControlPoint, 3> patch,
                float3 bary : SV_DomainLocation)
            {
                Varyings output = (Varyings)0;

                UNITY_SETUP_INSTANCE_ID(patch[0]);
                UNITY_TRANSFER_INSTANCE_ID(patch[0], output);

                // Interpolate attributes
                float3 positionOS = patch[0].positionOS.xyz * bary.x +
                                   patch[1].positionOS.xyz * bary.y +
                                   patch[2].positionOS.xyz * bary.z;

                float3 normalOS = normalize(patch[0].normalOS * bary.x +
                                 patch[1].normalOS * bary.y +
                                 patch[2].normalOS * bary.z);

                float4 tangentOS = patch[0].tangentOS * bary.x +
                                  patch[1].tangentOS * bary.y +
                                  patch[2].tangentOS * bary.z;

                float2 uv = patch[0].uv * bary.x +
                           patch[1].uv * bary.y +
                           patch[2].uv * bary.z;

                float3 positionWS = TransformObjectToWorld(positionOS);

                // Calculate wave fade for smooth LOD transition
                float waveFade = CalcWaveFade(positionWS);

                #if defined(_WAVEMODE_FULL)
                    // Full Gerstner waves with tessellation
                    GerstnerWaveResult waveResult = CalculateGerstnerWavesNatural(positionWS, _Time.y, waveFade);
                    positionWS = waveResult.position;
                    output.waveData.x = waveResult.waveHeight;
                    output.waveData.y = waveResult.foamFactor;
                    output.normalWS = CalculateGerstnerNormal(waveResult.tangent, waveResult.binormal);
                #else
                    output.normalWS = TransformObjectToWorldNormal(normalOS);
                    output.waveData = float2(0, 0);
                #endif

                output.positionCS = TransformWorldToHClip(positionWS);
                output.positionWS = positionWS;
                output.positionNDC = ComputeScreenPos(output.positionCS);

                VertexNormalInputs normalInputs = GetVertexNormalInputs(normalOS, tangentOS);
                output.tangentWS = normalInputs.tangentWS;
                output.bitangentWS = normalInputs.bitangentWS;

                output.uv = uv;
                output.fogFactor = ComputeFogFactor(output.positionCS.z);
                output.viewDirWS = GetWorldSpaceNormalizeViewDir(positionWS);

                return output;
            }

            half4 WaterFragment(Varyings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);

                float2 screenUV = input.positionNDC.xy / input.positionNDC.w;

                // Depth
                float sceneDepth = SampleSceneDepth(screenUV);
                float sceneEyeDepth = LinearEyeDepth(sceneDepth, _ZBufferParams);
                float waterEyeDepth = input.positionNDC.w;
                float depthDifference = max(0, sceneEyeDepth - waterEyeDepth);
                float depthFactor = 1.0 - exp(-depthDifference / _DepthMaxDistance);
                depthFactor = pow(saturate(depthFactor), _DepthPower);

                // ========================================
                // Normal Mapping (Multi-layer flow)
                // ========================================
                half3 normalWS = normalize(input.normalWS);
                float time = _Time.y;

                // Three layers of scrolling normals for natural flow
                float2 normalUV1 = input.positionWS.xz * _NormalTiling1 + time * _NormalSpeed1.xy;
                float2 normalUV2 = input.positionWS.xz * _NormalTiling2 + time * _NormalSpeed2.xy;
                float2 normalUV3 = input.positionWS.xz * _NormalTiling3 + time * _NormalSpeed3.xy;

                half3 normalTS1 = UnpackNormalScale(SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, normalUV1), _NormalStrength);
                half3 normalTS2 = UnpackNormalScale(SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, normalUV2), _NormalStrength * 0.7);
                half3 normalTS3 = UnpackNormalScale(SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, normalUV3), _NormalStrength * 0.4);

                // Blend all normal layers
                half3 normalTS = normalize(half3(
                    normalTS1.xy + normalTS2.xy + normalTS3.xy,
                    normalTS1.z * normalTS2.z * normalTS3.z
                ));

                // Transform to world space
                float3x3 tangentToWorld = float3x3(input.tangentWS, input.bitangentWS, input.normalWS);
                normalWS = normalize(mul(normalTS, tangentToWorld));

                // For NormalOnly mode, add animated height variation to normal
                #if defined(_WAVEMODE_NORMALONLY)
                {
                    float heightAnim = sin(time + input.positionWS.x * 0.5) * cos(time * 0.7 + input.positionWS.z * 0.3);
                    normalWS.xz += heightAnim * 0.1;
                    normalWS = normalize(normalWS);
                }
                #endif

                // ========================================
                // Refraction
                // ========================================
                half3 refractionColor = half3(0, 0, 0);

                #ifdef _REFRACTION
                {
                    float2 distortion = normalWS.xz * _RefractionDistortion;
                    distortion *= saturate(depthDifference);
                    float2 refractedUV = clamp(screenUV + distortion * _RefractionStrength, 0.001, 0.999);

                    float refractedDepth = SampleSceneDepth(refractedUV);
                    float refractedEyeDepth = LinearEyeDepth(refractedDepth, _ZBufferParams);
                    if (refractedEyeDepth < waterEyeDepth)
                        refractedUV = screenUV;

                    refractionColor = SampleSceneColor(refractedUV);
                }
                #else
                {
                    refractionColor = SampleSceneColor(screenUV);
                }
                #endif

                // ========================================
                // Water Color
                // ========================================
                half3 waterColor = lerp(_BaseColor.rgb, _DeepColor.rgb, depthFactor);
                half3 finalColor = lerp(refractionColor, waterColor, depthFactor * 0.7);

                // ========================================
                // Foam
                // ========================================
                #ifdef _FOAM
                {
                    half foam = 0;
                    float intersectionMask = 1.0 - saturate(depthDifference / _IntersectionFoamDistance);

                    // Animated foam with noise
                    float2 foamUV = input.positionWS.xz * _FoamTiling;
                    float foamNoise = FBM(foamUV + time * 0.2, 3);
                    half4 foamSample = SAMPLE_TEXTURE2D(_FoamTexture, sampler_FoamTexture, foamUV + time * 0.05);

                    float foamEdge = sin(time * 1.5 + depthDifference * 4.0 + foamNoise * 2.0) * 0.5 + 0.5;
                    intersectionMask *= foamEdge;
                    foam = intersectionMask * foamSample.r * _IntersectionFoamStrength;

                    #ifdef _CREST_FOAM
                    {
                        float crestMask = smoothstep(_CrestFoamThreshold, 1.0, input.waveData.y);
                        float2 crestUV = input.positionWS.xz * _FoamTiling * 0.5;
                        half crestNoise = SAMPLE_TEXTURE2D(_FoamTexture, sampler_FoamTexture, crestUV - time * 0.03).g;
                        foam += crestMask * crestNoise * _CrestFoamStrength;
                    }
                    #endif

                    foam = smoothstep(_FoamCutoff - 0.1, _FoamCutoff + 0.1, foam);
                    finalColor = lerp(finalColor, _FoamColor.rgb, foam);
                }
                #endif

                // ========================================
                // Fresnel
                // ========================================
                #ifdef _FRESNEL
                {
                    float fresnel = FresnelEffect(normalWS, input.viewDirWS, _FresnelPower);
                    fresnel *= _FresnelStrength;

                    half3 reflectionColor = _ReflectionColor.rgb;

                    #ifdef _ENV_REFLECTION
                    {
                        float3 reflectDir = reflect(-input.viewDirWS, normalWS);
                        half4 envSample = SAMPLE_TEXTURECUBE_LOD(_ReflectionCubemap, sampler_ReflectionCubemap, reflectDir, _ReflectionBlur);
                        reflectionColor *= envSample.rgb;
                    }
                    #endif

                    finalColor = lerp(finalColor, reflectionColor, fresnel);
                }
                #endif

                // Alpha
                float alpha = lerp(_BaseColor.a, _DeepColor.a, depthFactor);
                alpha *= saturate(depthDifference / _EdgeFadeDistance);

                // Lighting
                Light mainLight = GetMainLight();
                float NdotL = saturate(dot(normalWS, mainLight.direction));
                finalColor *= mainLight.color * (NdotL * 0.3 + 0.7);

                finalColor = MixFog(finalColor, input.fogFactor);

                return half4(finalColor, alpha);
            }
            ENDHLSL
        }

        // ============================================
        // Depth Only Pass
        // ============================================
        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }

            ZWrite On
            ColorMask R
            Cull Back

            HLSLPROGRAM
            #pragma target 4.6

            #pragma vertex DepthVertex
            #pragma hull DepthHull
            #pragma domain DepthDomain
            #pragma fragment DepthFragment

            #pragma shader_feature_local _WAVEMODE_FULL _WAVEMODE_NORMALONLY _WAVEMODE_OFF
            #pragma multi_compile_instancing

            struct Attributes
            {
                float4 positionOS : POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct TessControlPoint
            {
                float4 positionOS : INTERNALTESSPOS;
                float3 positionWS : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct TessFactors
            {
                float edge[3] : SV_TessFactor;
                float inside : SV_InsideTessFactor;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            TessControlPoint DepthVertex(Attributes input)
            {
                TessControlPoint output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);
                output.positionOS = input.positionOS;
                output.positionWS = TransformObjectToWorld(input.positionOS.xyz);
                return output;
            }

            TessFactors DepthPatchConstant(InputPatch<TessControlPoint, 3> patch)
            {
                TessFactors factors;
                #if defined(_WAVEMODE_FULL)
                    float3 center = (patch[0].positionWS + patch[1].positionWS + patch[2].positionWS) / 3.0;
                    float f = CalcDistanceTessFactor(center, _TessellationMinDistance, _TessellationMaxDistance, _TessellationFactor);
                    factors.edge[0] = f;
                    factors.edge[1] = f;
                    factors.edge[2] = f;
                    factors.inside = f;
                #else
                    factors.edge[0] = 1.0;
                    factors.edge[1] = 1.0;
                    factors.edge[2] = 1.0;
                    factors.inside = 1.0;
                #endif
                return factors;
            }

            [domain("tri")]
            [partitioning("fractional_odd")]
            [outputtopology("triangle_cw")]
            [outputcontrolpoints(3)]
            [patchconstantfunc("DepthPatchConstant")]
            [maxtessfactor(64.0)]
            TessControlPoint DepthHull(InputPatch<TessControlPoint, 3> patch, uint id : SV_OutputControlPointID)
            {
                return patch[id];
            }

            [domain("tri")]
            Varyings DepthDomain(TessFactors factors, OutputPatch<TessControlPoint, 3> patch, float3 bary : SV_DomainLocation)
            {
                Varyings output = (Varyings)0;
                UNITY_SETUP_INSTANCE_ID(patch[0]);
                UNITY_TRANSFER_INSTANCE_ID(patch[0], output);

                float3 positionOS = patch[0].positionOS.xyz * bary.x +
                                   patch[1].positionOS.xyz * bary.y +
                                   patch[2].positionOS.xyz * bary.z;

                float3 positionWS = TransformObjectToWorld(positionOS);

                #if defined(_WAVEMODE_FULL)
                    float waveFade = CalcWaveFade(positionWS);
                    GerstnerWaveResult waveResult = CalculateGerstnerWavesNatural(positionWS, _Time.y, waveFade);
                    positionWS = waveResult.position;
                #endif

                output.positionCS = TransformWorldToHClip(positionWS);
                return output;
            }

            half4 DepthFragment(Varyings input) : SV_Target
            {
                return input.positionCS.z;
            }
            ENDHLSL
        }

        // ============================================
        // Depth Normals Pass
        // ============================================
        Pass
        {
            Name "DepthNormals"
            Tags { "LightMode" = "DepthNormals" }

            ZWrite On
            Cull Back

            HLSLPROGRAM
            #pragma target 4.6

            #pragma vertex DepthNormalsVertex
            #pragma hull DepthNormalsHull
            #pragma domain DepthNormalsDomain
            #pragma fragment DepthNormalsFragment

            #pragma shader_feature_local _WAVEMODE_FULL _WAVEMODE_NORMALONLY _WAVEMODE_OFF
            #pragma multi_compile_instancing

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct TessControlPoint
            {
                float4 positionOS : INTERNALTESSPOS;
                float3 normalOS : NORMAL;
                float3 positionWS : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct TessFactors
            {
                float edge[3] : SV_TessFactor;
                float inside : SV_InsideTessFactor;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 normalWS : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            TessControlPoint DepthNormalsVertex(Attributes input)
            {
                TessControlPoint output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);
                output.positionOS = input.positionOS;
                output.normalOS = input.normalOS;
                output.positionWS = TransformObjectToWorld(input.positionOS.xyz);
                return output;
            }

            TessFactors DepthNormalsPatchConstant(InputPatch<TessControlPoint, 3> patch)
            {
                TessFactors factors;
                #if defined(_WAVEMODE_FULL)
                    float3 center = (patch[0].positionWS + patch[1].positionWS + patch[2].positionWS) / 3.0;
                    float f = CalcDistanceTessFactor(center, _TessellationMinDistance, _TessellationMaxDistance, _TessellationFactor);
                    factors.edge[0] = f;
                    factors.edge[1] = f;
                    factors.edge[2] = f;
                    factors.inside = f;
                #else
                    factors.edge[0] = 1.0;
                    factors.edge[1] = 1.0;
                    factors.edge[2] = 1.0;
                    factors.inside = 1.0;
                #endif
                return factors;
            }

            [domain("tri")]
            [partitioning("fractional_odd")]
            [outputtopology("triangle_cw")]
            [outputcontrolpoints(3)]
            [patchconstantfunc("DepthNormalsPatchConstant")]
            [maxtessfactor(64.0)]
            TessControlPoint DepthNormalsHull(InputPatch<TessControlPoint, 3> patch, uint id : SV_OutputControlPointID)
            {
                return patch[id];
            }

            [domain("tri")]
            Varyings DepthNormalsDomain(TessFactors factors, OutputPatch<TessControlPoint, 3> patch, float3 bary : SV_DomainLocation)
            {
                Varyings output = (Varyings)0;
                UNITY_SETUP_INSTANCE_ID(patch[0]);
                UNITY_TRANSFER_INSTANCE_ID(patch[0], output);

                float3 positionOS = patch[0].positionOS.xyz * bary.x +
                                   patch[1].positionOS.xyz * bary.y +
                                   patch[2].positionOS.xyz * bary.z;

                float3 normalOS = normalize(patch[0].normalOS * bary.x +
                                 patch[1].normalOS * bary.y +
                                 patch[2].normalOS * bary.z);

                float3 positionWS = TransformObjectToWorld(positionOS);

                #if defined(_WAVEMODE_FULL)
                    float waveFade = CalcWaveFade(positionWS);
                    GerstnerWaveResult waveResult = CalculateGerstnerWavesNatural(positionWS, _Time.y, waveFade);
                    positionWS = waveResult.position;
                    output.normalWS = CalculateGerstnerNormal(waveResult.tangent, waveResult.binormal);
                #else
                    output.normalWS = TransformObjectToWorldNormal(normalOS);
                #endif

                output.positionCS = TransformWorldToHClip(positionWS);
                return output;
            }

            half4 DepthNormalsFragment(Varyings input) : SV_Target
            {
                return half4(normalize(input.normalWS), 0);
            }
            ENDHLSL
        }
    }

    FallBack "Universal Render Pipeline/Lit"
}
