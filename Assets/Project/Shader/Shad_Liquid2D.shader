Shader "UI/Custom/Shad_Liquid2D"
{
    Properties
    {
        [PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
        _Color ("Tint", Color) = (1,1,1,1)
        
        [Header(Liquid Properties)]
        _LiquidFillAmount ("Fill Amount", Range(0, 1)) = 0.5
        _WobbleScale ("Wobble Scale", Range(0, 0.1)) = 0.04
        _WobbleSpeed ("Wobble Speed", Float) = 5.0
        
        [Gradient]
        _LiquidColorTop ("Liquid Color (Top)", Color) = (0, 0.8, 1, 1)
        _LiquidColorBottom ("Liquid Color (Bottom)", Color) = (0, 0.3, 0.8, 1)
        
        [Header(Soft Foam)]
        _FoamColor ("Foam Color", Color) = (1, 1, 1, 1)
        _FoamThickness ("Foam Thickness", Range(0.001, 0.08)) = 0.02

        [HideInInspector] _LiquidGravityDir ("Gravity Direction", Vector) = (0, 1, 0, 0)
        [HideInInspector] _StencilComp ("Stencil Comparison", Float) = 8
        [HideInInspector] _Stencil ("Stencil ID", Float) = 0
        [HideInInspector] _StencilOp ("Stencil Operation", Float) = 0
        [HideInInspector] _StencilWriteMask ("Stencil Write Mask", Float) = 255
        [HideInInspector] _StencilReadMask ("Stencil Read Mask", Float) = 255
        [HideInInspector] _ColorMask ("Color Mask", Float) = 15
        [Toggle(UNITY_UI_ALPHACLIP)] _UseUIAlphaClip ("Use Alpha Clip", Float) = 0
    }

    SubShader
    {
        Tags
        {
            "Queue"="Transparent"
            "IgnoreProjector"="True"
            "RenderType"="Transparent"
            "PreviewType"="Plane"
            "CanUseSpriteAtlas"="True"
        }

        Stencil
        {
            Ref [_Stencil]
            Comp [_StencilComp]
            Pass [_StencilOp]
            ReadMask [_StencilReadMask]
            WriteMask [_StencilWriteMask]
        }

        Cull Off
        Lighting Off
        ZWrite Off
        ZTest [unity_GUIZTestMode] 
        Blend SrcAlpha OneMinusSrcAlpha
        ColorMask [_ColorMask]

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 2.0

            #pragma multi_compile_local _ UNITY_UI_CLIP_RECT
            #pragma multi_compile_local _ UNITY_UI_ALPHACLIP

            #include "UnityCG.cginc"
            #include "UnityUI.cginc"

            struct appdata_t
            {
                float4 vertex   : POSITION;
                float4 color    : COLOR;
                float2 texcoord : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex   : SV_POSITION;
                fixed4 color    : COLOR;
                float2 texcoord : TEXCOORD0;
                float4 worldPosition : TEXCOORD1; 
            };

            sampler2D _MainTex;
            fixed4 _Color;
            float4 _ClipRect;

            half _LiquidFillAmount;
            half _WobbleScale;
            half _WobbleSpeed;
            half4 _LiquidColorTop;
            half4 _LiquidColorBottom;
            
            half4 _FoamColor;
            half _FoamThickness;
            half4 _LiquidGravityDir;

            v2f vert(appdata_t v)
            {
                v2f o;
                o.worldPosition = v.vertex;
                o.vertex = UnityObjectToClipPos(o.worldPosition);
                o.texcoord = v.texcoord;
                o.color = v.color * _Color;
                return o;
            }

            half4 frag(v2f i) : SV_Target
            {
                half4 spriteAlpha = tex2D(_MainTex, i.texcoord);
                half2 customUV = (half2)i.texcoord;

                // Calculo para o vetor do liquido
                half2 centeredUV = customUV - 0.5;
                half projectDown = centeredUV.x * _LiquidGravityDir.x + centeredUV.y * _LiquidGravityDir.y;

                half timeSec = (half)_Time.y;
                half edgeFactor = sin(_LiquidFillAmount * 3.1416);
                half currentWobbleScale = _WobbleScale * edgeFactor;
                
                half wave1 = sin(customUV.x * 6.2831 + timeSec * _WobbleSpeed) * currentWobbleScale;
                half wave2 = cos(customUV.x * 12.5663 - timeSec * (_WobbleSpeed * 1.3)) * (currentWobbleScale * 0.4);

                half liquidLevel = (_LiquidFillAmount - 0.5) + wave1 + wave2;
                half isLiquid = step(projectDown, liquidLevel);
                
                half distanceToSurface = liquidLevel - projectDown;
                half foamFade = smoothstep(_FoamThickness, 0.0, distanceToSurface) * isLiquid;

                // Gradiente
                half gradientFactor = saturate(customUV.y / max(_LiquidFillAmount, 0.001));
                half4 liquidGradientColor = lerp(_LiquidColorBottom, _LiquidColorTop, gradientFactor);

                // 
                half4 finalColor = (half4)0;
                finalColor = lerp(finalColor, liquidGradientColor, isLiquid);

                finalColor.rgb = lerp(finalColor.rgb, _FoamColor.rgb, foamFade * _FoamColor.a);
                finalColor.a = max(finalColor.a, foamFade * _FoamColor.a);

                finalColor.a *= spriteAlpha.a;
                finalColor *= i.color;

                #ifdef UNITY_UI_CLIP_RECT
                finalColor.a *= UnityGet2DClipping(i.worldPosition.xy, _ClipRect);
                #endif

                #ifdef UNITY_UI_ALPHACLIP
                clip (finalColor.a - 0.001);
                #endif

                return finalColor;
            }
            ENDCG
        }
    }
}