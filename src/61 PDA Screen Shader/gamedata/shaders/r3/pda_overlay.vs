// PDA Screen Shader - vertex shader of the 3D PDA screen, also used by the Fatal Error screens (pda_overlay_0..5.s).
// That of Screen Space Shaders plus data for the sun reflection. No TAA jitter, as in Screen Space Shaders: the pixel
// shader masks the screen out of TAA, so jitter would make it shake.

#include "common.h"
#include "skin.h"

#include "screenspace_mvectors.h"

struct vf
{
	float2 tc0		: TEXCOORD0;	// base
	float3 RDrops	: TEXCOORD1;	// normal, world space
	float4 vel_curr : TEXCOORD2;
	float4 vel_prev : TEXCOORD3;
	float4 Pw		: TEXCOORD4;	// xyz = position, world space | w = sun on the model (0..1)
	float  hemi		: TEXCOORD5;	// sky light along the normal (0..1)
	nointerpolation float corner : TEXCOORD6;	// place in the model, metres: tells models with one shader apart
	float4 c0		: COLOR0;		// color
	float4 hpos		: SV_Position;
};

vf 	_main (v_model v, float corner)
{
	vf 		o;

	o.hpos 	= mul(m_WVP, v.P); 	// xform, input in world coords
	o.tc0	= v.tc.xy;			// copy tc
	o.corner = corner;

	// calculate fade
	float3  dir_v 	= normalize (mul(m_WV,v.P));
	float3 	norm_v 	= normalize (mul(m_WV,v.N));
	float 	fade 	= abs		(dot(dir_v,norm_v));
	o.c0			= fade;

	// Values to calc motion vectors
	o.vel_curr = o.hpos;
	o.vel_prev = mul(m_wvp_prev, v.P);

	// HUD Rain drops - SSS Update 17
	o.RDrops.xyz = mul(m_W,v.N); // Normal [ World Space ]

	// Sun reflection
	// L_material = (hemi, sun, 0, emissive); the engine sends 0.75 * ROS value
	o.Pw.xyz = mul(m_W, v.P);
	o.Pw.w   = saturate(L_material.y / 0.75);

	float3 Nw = normalize(mul((float3x3)m_W, (float3)v.N));
	float3 hc = (Nw < 0) ? (float3)hemi_cube_neg_faces : (float3)hemi_cube_pos_faces;
	o.hemi   = saturate(dot(hc, abs(Nw)));

	return o;
}

/////////////////////////////////////////////////////////////////////////
#ifdef 	SKIN_NONE
vf	main(v_model v) 		{ return _main(v, v.P.x); 	}
#endif

#ifdef 	SKIN_0
vf	main(v_model_skinned_0 v) 	{ return _main(skinning_0(v), v.P.x); }
#endif

#ifdef	SKIN_1
vf	main(v_model_skinned_1 v) 	{ return _main(skinning_1(v), v.P.x); }
#endif

#ifdef	SKIN_2
vf	main(v_model_skinned_2 v) 	{ return _main(skinning_2(v), v.P.x); }
#endif

#ifdef	SKIN_3
vf	main(v_model_skinned_3 v) 	{ return _main(skinning_3(v), v.P.x); }
#endif

#ifdef	SKIN_4
vf	main(v_model_skinned_4 v) 	{ return _main(skinning_4(v), v.P.x); }
#endif
