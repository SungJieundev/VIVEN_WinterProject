Shader "Custom/URP_Dissolve"
{
    Properties
    {
        // 기본 텍스처
        [MainTexture] _BaseMap ("Base Map (Albedo)", 2D) = "white" {}
        [MainColor] _BaseColor ("Base Color", Color) = (1, 1, 1, 1)

        // 메탈릭/스무스니스
        _Metallic ("Metallic", Range(0, 1)) = 0.0
        _Smoothness ("Smoothness", Range(0, 1)) = 0.5

        // 노말 맵
        [Normal] _BumpMap ("Normal Map", 2D) = "bump" {}
        _BumpScale ("Normal Scale", Float) = 1.0

        // Dissolve 설정
        [Header(Dissolve Settings)]
        _DissolveAmount ("Dissolve Amount", Range(0, 1)) = 0.0
        _NoiseMap ("Noise Map", 2D) = "white" {}
        _NoiseScale ("Noise Scale", Float) = 1.0

        // Dissolve Edge Glow 설정
        [Header(Dissolve Edge)]
        _EdgeWidth ("Edge Width", Range(0, 0.2)) = 0.05
        [HDR] _EdgeColor ("Edge Color (HDR)", Color) = (2, 1.6, 0.4, 1)

        // Golden Glow 설정 (Fresnel/Rim)
        [Header(Golden Glow Effect)]
        [Toggle(_GOLDEN_GLOW)] _EnableGoldenGlow ("Enable Golden Glow", Float) = 1
        [HDR] _GlowColor ("Glow Color (HDR)", Color) = (3, 2.4, 0.3, 1)
        _FresnelPower ("Fresnel Power", Range(0.1, 10)) = 3.0
        _GlowIntensity ("Glow Intensity", Range(0, 5)) = 1.0

        // Pulsing Animation
        [Header(Pulsing Animation)]
        [Toggle(_ENABLE_PULSE)] _EnablePulse ("Enable Pulse", Float) = 1
        _PulseSpeed ("Pulse Speed", Range(0.1, 10)) = 2.0
        _PulseMin ("Pulse Min", Range(0, 1)) = 0.3
        _PulseMax ("Pulse Max", Range(0, 2)) = 1.0

        // Glow 유지 옵션
        [Header(Glow Persistence)]
        [Toggle(_KEEP_GLOW)] _KeepGlow ("Keep Glow After Appear", Float) = 1
        _FinalGlowIntensity ("Final Glow Intensity", Range(0, 1)) = 0.5

        // Shine Sweep 효과 (동전 빤짝)
        [Header(Shine Sweep Effect)]
        [Toggle(_SHINE_SWEEP)] _EnableShineSweep ("Enable Shine Sweep", Float) = 1
        [HDR] _ShineSweepColor ("Shine Color (HDR)", Color) = (2, 2, 2, 1)
        _ShineSweepSpeed ("Sweep Speed", Range(0.1, 5)) = 1.0
        _ShineSweepWidth ("Sweep Width", Range(0.01, 0.5)) = 0.1
        _ShineSweepAngle ("Sweep Angle", Range(-1, 1)) = 0.5
        _ShineSweepInterval ("Sweep Interval", Range(1, 10)) = 3.0

        // Alpha Cutoff (Unity 표준 이름)
        _Cutoff ("Alpha Cutoff", Range(0, 1)) = 0.5
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Opaque"
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "AlphaTest"
        }

        // 공통 HLSL 코드
        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

        // SRP Batcher 호환 CBUFFER
        CBUFFER_START(UnityPerMaterial)
            float4 _BaseMap_ST;
            float4 _BaseColor;
            float _Metallic;
            float _Smoothness;
            float _BumpScale;
            float _DissolveAmount;
            float4 _NoiseMap_ST;
            float _NoiseScale;
            float _EdgeWidth;
            float4 _EdgeColor;
            float4 _GlowColor;
            float _FresnelPower;
            float _GlowIntensity;
            float _PulseSpeed;
            float _PulseMin;
            float _PulseMax;
            float _FinalGlowIntensity;
            float4 _ShineSweepColor;
            float _ShineSweepSpeed;
            float _ShineSweepWidth;
            float _ShineSweepAngle;
            float _ShineSweepInterval;
            float _Cutoff;
        CBUFFER_END

        TEXTURE2D(_BaseMap);
        SAMPLER(sampler_BaseMap);
        TEXTURE2D(_BumpMap);
        SAMPLER(sampler_BumpMap);
        TEXTURE2D(_NoiseMap);
        SAMPLER(sampler_NoiseMap);

        // 절차적 노이즈 함수
        float hash(float3 p)
        {
            p = frac(p * 0.3183099 + 0.1);
            p *= 17.0;
            return frac(p.x * p.y * p.z * (p.x + p.y + p.z));
        }

        float proceduralNoise(float3 p)
        {
            float3 i = floor(p);
            float3 f = frac(p);
            f = f * f * (3.0 - 2.0 * f);

            return lerp(
                lerp(lerp(hash(i + float3(0, 0, 0)), hash(i + float3(1, 0, 0)), f.x),
                     lerp(hash(i + float3(0, 1, 0)), hash(i + float3(1, 1, 0)), f.x), f.y),
                lerp(lerp(hash(i + float3(0, 0, 1)), hash(i + float3(1, 0, 1)), f.x),
                     lerp(hash(i + float3(0, 1, 1)), hash(i + float3(1, 1, 1)), f.x), f.y), f.z);
        }

        // Dissolve 노이즈 계산 (공통 함수)
        float GetDissolveNoise(float2 uv, float3 positionOS)
        {
            float2 noiseUV = uv * _NoiseScale;
            float textureNoise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, noiseUV).r;
            float procNoise = proceduralNoise(positionOS * _NoiseScale * 5.0);

            // 텍스처가 순백(1.0)이면 절차적 노이즈 사용
            return lerp(procNoise, textureNoise, step(0.01, abs(textureNoise - 1.0)));
        }

        // Dissolve 클리핑 (공통 함수)
        void ApplyDissolveClip(float noiseValue)
        {
            float clipValue = noiseValue - _DissolveAmount;
            clip(clipValue);
        }

        // Fresnel 효과 계산 (Unity 공식 구현)
        // Reference: https://docs.unity3d.com/Packages/com.unity.shadergraph@6.9/manual/Fresnel-Effect-Node.html
        float FresnelEffect(float3 normalWS, float3 viewDirWS, float power)
        {
            return pow(1.0 - saturate(dot(normalize(normalWS), normalize(viewDirWS))), power);
        }

        // Pulsing 계산 (시간 기반 사인파)
        // Reference: https://gist.github.com/thallippoli/10549185
        float GetPulseMultiplier(float speed, float minVal, float maxVal)
        {
            float sinWave = 0.5 * sin(_Time.y * speed) + 0.5; // 0 ~ 1 범위
            return lerp(minVal, maxVal, sinWave);
        }

        // Shine Sweep 계산 (동전 빤짝 효과)
        // Reference: https://www.gamedev.net/forums/topic/627269-specular-animation-shader-hlslglsl/
        // Reference: https://thebookofshaders.com/05/
        float GetShineSweep(float2 uv, float time, float speed, float width, float angle, float interval)
        {
            // 대각선 위치 계산 (angle로 방향 조절)
            float diagonalPos = uv.x + uv.y * angle;

            // 시간 기반 sweep 위치 (frac으로 반복)
            // interval로 sweep 간격 조절 (interval 초마다 한 번)
            float sweepTime = frac(time * speed / interval);

            // sweep 위치를 -0.5 ~ 1.5 범위로 확장 (화면 밖에서 시작해서 밖으로 나감)
            float sweepPos = lerp(-0.5, 1.5, sweepTime);

            // 거리 계산 및 부드러운 밴드 생성
            float dist = abs(diagonalPos - sweepPos);

            // smoothstep으로 부드러운 가장자리
            float shine = 1.0 - smoothstep(0.0, width, dist);

            return shine;
        }
        ENDHLSL

        // ============================================
        // Forward Lit Pass
        // ============================================
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            Cull Back
            ZWrite On
            ZTest LEqual

            HLSLPROGRAM
            #pragma vertex LitPassVertex
            #pragma fragment LitPassFragment

            #pragma shader_feature_local _GOLDEN_GLOW
            #pragma shader_feature_local _ENABLE_PULSE
            #pragma shader_feature_local _KEEP_GLOW
            #pragma shader_feature_local _SHINE_SWEEP

            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _ADDITIONAL_LIGHT_SHADOWS
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile_fog
            #pragma multi_compile_instancing

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 positionWS : TEXCOORD1;
                float3 normalWS : TEXCOORD2;
                float3 tangentWS : TEXCOORD3;
                float3 bitangentWS : TEXCOORD4;
                float fogFactor : TEXCOORD5;
                float3 positionOS : TEXCOORD6;
                float3 viewDirWS : TEXCOORD7;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            Varyings LitPassVertex(Attributes input)
            {
                Varyings output = (Varyings)0;

                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);

                VertexPositionInputs posInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normInputs = GetVertexNormalInputs(input.normalOS, input.tangentOS);

                output.positionCS = posInputs.positionCS;
                output.positionWS = posInputs.positionWS;
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap);
                output.normalWS = normInputs.normalWS;
                output.tangentWS = normInputs.tangentWS;
                output.bitangentWS = normInputs.bitangentWS;
                output.fogFactor = ComputeFogFactor(posInputs.positionCS.z);
                output.positionOS = input.positionOS.xyz;
                output.viewDirWS = GetWorldSpaceNormalizeViewDir(posInputs.positionWS);

                return output;
            }

            half4 LitPassFragment(Varyings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);

                // Dissolve 노이즈 계산 및 클리핑
                float noiseValue = GetDissolveNoise(input.uv, input.positionOS);
                ApplyDissolveClip(noiseValue);

                // Edge 계산 (Dissolve 경계)
                float clipValue = noiseValue - _DissolveAmount;
                float dissolveEdge = 1.0 - smoothstep(0.0, _EdgeWidth, clipValue);

                // 베이스 컬러
                half4 baseColor = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv) * _BaseColor;

                // 노말 맵
                half3 normalTS = UnpackNormalScale(SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, input.uv), _BumpScale);
                float3x3 tangentToWorld = float3x3(input.tangentWS, input.bitangentWS, input.normalWS);
                half3 normalWS = normalize(mul(normalTS, tangentToWorld));

                // InputData 설정
                InputData inputData = (InputData)0;
                inputData.positionWS = input.positionWS;
                inputData.normalWS = normalWS;
                inputData.viewDirectionWS = input.viewDirWS;
                inputData.shadowCoord = TransformWorldToShadowCoord(input.positionWS);
                inputData.fogCoord = input.fogFactor;
                inputData.bakedGI = SampleSH(normalWS);
                inputData.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);

                // SurfaceData 설정
                SurfaceData surfaceData = (SurfaceData)0;
                surfaceData.albedo = baseColor.rgb;
                surfaceData.metallic = _Metallic;
                surfaceData.smoothness = _Smoothness;
                surfaceData.normalTS = normalTS;
                surfaceData.occlusion = 1.0;
                surfaceData.alpha = 1.0;

                // ========================================
                // Emission 계산
                // ========================================
                half3 emission = half3(0, 0, 0);

                // 1. Dissolve Edge Emission
                emission += dissolveEdge * _EdgeColor.rgb;

                // 2. Golden Glow (Fresnel/Rim)
                #ifdef _GOLDEN_GLOW
                {
                    // Fresnel 계산
                    float fresnel = FresnelEffect(normalWS, input.viewDirWS, _FresnelPower);

                    // Pulse 효과
                    float pulseMultiplier = 1.0;
                    #ifdef _ENABLE_PULSE
                        pulseMultiplier = GetPulseMultiplier(_PulseSpeed, _PulseMin, _PulseMax);
                    #endif

                    // Golden Glow 기본값
                    half3 goldenGlow = fresnel * _GlowColor.rgb * _GlowIntensity * pulseMultiplier;

                    // Glow 강도 계산
                    float glowStrength = 1.0;

                    #ifdef _KEEP_GLOW
                        // Keep Glow 모드: 완전히 나타난 후에도 glow 유지
                        // Dissolve 진행 중 = 풀 강도, 완료 후 = FinalGlowIntensity
                        float isDissolving = smoothstep(0.0, 0.05, _DissolveAmount);
                        glowStrength = lerp(_FinalGlowIntensity, 1.0, isDissolving);
                    #else
                        // 기본 모드: Dissolve 진행 중에만 glow
                        float glowActivation = smoothstep(0.0, 0.1, _DissolveAmount) * smoothstep(1.0, 0.9, _DissolveAmount);
                        float appearGlow = 1.0 - smoothstep(0.0, 0.3, 1.0 - _DissolveAmount);
                        glowStrength = max(glowActivation, appearGlow * 0.5);
                    #endif

                    emission += goldenGlow * glowStrength;
                }
                #endif

                // 3. Shine Sweep (동전 빤짝 효과)
                #ifdef _SHINE_SWEEP
                {
                    float shineSweep = GetShineSweep(
                        input.uv,
                        _Time.y,
                        _ShineSweepSpeed,
                        _ShineSweepWidth,
                        _ShineSweepAngle,
                        _ShineSweepInterval
                    );

                    // Fresnel과 결합하여 가장자리에서 더 강하게
                    float fresnel = FresnelEffect(normalWS, input.viewDirWS, 2.0);
                    float sweepWithFresnel = shineSweep * (0.5 + fresnel * 0.5);

                    emission += sweepWithFresnel * _ShineSweepColor.rgb;
                }
                #endif

                surfaceData.emission = emission;

                // PBR 라이팅
                half4 color = UniversalFragmentPBR(inputData, surfaceData);

                // 포그
                color.rgb = MixFog(color.rgb, input.fogFactor);

                return color;
            }
            ENDHLSL
        }

        // ============================================
        // Shadow Caster Pass
        // ============================================
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }

            ZWrite On
            ZTest LEqual
            ColorMask 0
            Cull Back

            HLSLPROGRAM
            #pragma vertex ShadowVertex
            #pragma fragment ShadowFragment

            #pragma multi_compile_instancing

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 positionOS : TEXCOORD1;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            float3 _LightDirection;

            float4 GetShadowPositionHClip(float3 positionOS, float3 normalOS)
            {
                float3 positionWS = TransformObjectToWorld(positionOS);
                float3 normalWS = TransformObjectToWorldNormal(normalOS);

                float4 positionCS = TransformWorldToHClip(positionWS);

                #if UNITY_REVERSED_Z
                    positionCS.z = min(positionCS.z, UNITY_NEAR_CLIP_VALUE);
                #else
                    positionCS.z = max(positionCS.z, UNITY_NEAR_CLIP_VALUE);
                #endif

                return positionCS;
            }

            Varyings ShadowVertex(Attributes input)
            {
                Varyings output = (Varyings)0;

                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);

                output.positionCS = GetShadowPositionHClip(input.positionOS.xyz, input.normalOS);
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap);
                output.positionOS = input.positionOS.xyz;

                return output;
            }

            half4 ShadowFragment(Varyings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);

                float noiseValue = GetDissolveNoise(input.uv, input.positionOS);
                ApplyDissolveClip(noiseValue);

                return 0;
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
            #pragma vertex DepthVertex
            #pragma fragment DepthFragment

            #pragma multi_compile_instancing

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 positionOS : TEXCOORD1;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            Varyings DepthVertex(Attributes input)
            {
                Varyings output = (Varyings)0;

                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);

                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap);
                output.positionOS = input.positionOS.xyz;

                return output;
            }

            half4 DepthFragment(Varyings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);

                float noiseValue = GetDissolveNoise(input.uv, input.positionOS);
                ApplyDissolveClip(noiseValue);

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
            #pragma vertex DepthNormalsVertex
            #pragma fragment DepthNormalsFragment

            #pragma multi_compile_instancing

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 normalWS : TEXCOORD1;
                float3 positionOS : TEXCOORD2;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            Varyings DepthNormalsVertex(Attributes input)
            {
                Varyings output = (Varyings)0;

                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);

                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap);
                output.normalWS = TransformObjectToWorldNormal(input.normalOS);
                output.positionOS = input.positionOS.xyz;

                return output;
            }

            half4 DepthNormalsFragment(Varyings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);

                float noiseValue = GetDissolveNoise(input.uv, input.positionOS);
                ApplyDissolveClip(noiseValue);

                return half4(normalize(input.normalWS), 0);
            }
            ENDHLSL
        }
    }

    FallBack "Universal Render Pipeline/Lit"
}
