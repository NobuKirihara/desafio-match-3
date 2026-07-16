Shader "Custom/Shad_SpriteFakeFresnel"
{
    Properties
    {
        _MainTex ("Sprite Texture", 2D) = "white" {}
        _Color ("Color", Color) = (1,1,1,1)
        [HDR] _FresnelColor ("Fresnel Color", Color) = (0, 1, 1, 1)
        _PulseSpeed ("Pulse", Float) = 3.0
        _EdgeWidth ("Glow Spread", Range(0.001, 0.05)) = 0.015
        _SmoothStepMin ("Cutoff", Range(0.0, 1.0)) = 0.1
        _SmoothStepMax ("Feather", Range(0.0, 1.0)) = 0.8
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

        Cull Off
        Lighting Off
        ZWrite Off
        Blend SrcAlpha OneMinusSrcAlpha 

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata_t
            {
                float4 vertex   : POSITION;
                half4 color     : COLOR;
                float2 texcoord : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex   : SV_POSITION;
                half4 color     : COLOR;
                float2 texcoord : TEXCOORD0;
            };

            sampler2D _MainTex;
            half4 _Color;
            half4 _FresnelColor;
            half _PulseSpeed;
            half _EdgeWidth;
            half _SmoothStepMin;
            half _SmoothStepMax;

            v2f vert(appdata_t IN)
            {
                v2f OUT;
                OUT.vertex = UnityObjectToClipPos(IN.vertex);
                OUT.texcoord = IN.texcoord;
                OUT.color = IN.color * _Color;
                return OUT;
            }

            half4 frag(v2f IN) : SV_Target
            {
                half4 c = tex2D(_MainTex, IN.texcoord) * IN.color;
                half originalAlpha = c.a;

                float2 uv = IN.texcoord;
                half tx = _EdgeWidth;
                half diag = 0.7071 * tx; 

                half a1 = tex2D(_MainTex, uv + float2(tx, 0)).a;
                half a2 = tex2D(_MainTex, uv + float2(-tx, 0)).a;
                half a3 = tex2D(_MainTex, uv + float2(0, tx)).a;
                half a4 = tex2D(_MainTex, uv + float2(0, -tx)).a;
                half a5 = tex2D(_MainTex, uv + float2(diag, diag)).a;
                half a6 = tex2D(_MainTex, uv + float2(-diag, diag)).a;
                half a7 = tex2D(_MainTex, uv + float2(-diag, -diag)).a;
                half a8 = tex2D(_MainTex, uv + float2(diag, -diag)).a;

                half blurredAlpha = (a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8) * 0.125;

                half innerGlow = 1.0 - blurredAlpha;
                half smoothGlow = smoothstep(_SmoothStepMin, _SmoothStepMax, innerGlow) * ceil(originalAlpha);
                
                half pulse = (half)(sin(_Time.y * _PulseSpeed) * 0.5 + 0.5);

                c.rgb += _FresnelColor.rgb * smoothGlow * pulse;

                return c;
            }
            ENDCG
        }
    }
}