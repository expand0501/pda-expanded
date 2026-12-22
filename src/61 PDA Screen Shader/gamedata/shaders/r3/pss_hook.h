// =====================================================================
//  PDA Screen Shader - hook for other mods (API version 1)
//
//  Lets another mod (e.g. Wearable Devices) put the PDA Screen Shader
//  CRT and glass look on its own screens, driven by the PDA Screen
//  Shader MCM, without either mod overriding the other's files.
//
//  HOW TO USE (in the other mod):
//  1. Ship a stub "pss_hook.h" in your gamedata/shaders/r3 containing
//     only:
//          #ifndef PSS_HOOK_H
//          #define PSS_HOOK_H
//          #define PSS_HOOK 0
//          #endif
//     When PDA Screen Shader is installed with higher priority, this
//     file replaces your stub and PSS_HOOK becomes >= 1.
//  2. #include "pss_hook.h" and wrap the calls in #if PSS_HOOK. Pick the
//     device slot with pss_hook_on(), and keep your own look when it
//     returns false (device switched off in the MCM, or old exe).
//
//          float2 crt_grid = ...;               // your own stuff
//          float3 mine = your_crt( rgb );
//       #if PSS_HOOK
//          float3 pss  = pss_hook_crt( PSS_DEVICE_VEKTOR, rgb, I.metric, norm );
//          rgb = pss_hook_on( PSS_DEVICE_VEKTOR ) ? pss : mine;
//       #else
//          rgb = mine;
//       #endif
//
//  Notes:
//  - pss_hook_crt uses fwidth(): call it outside dynamic branches
//    (compute it, then select), as in the example.
//  - Everything is in metres / view space, so it works for any 3D UI
//    quad drawn with m_WV and whose panel lies in the object XY plane.
//  - Sun and sky visibility come from the engine bus lanes
//    (engine_sun_los, engine_sky_open); settings from the
//    "pda_screen_shader" bus lane. Without Shader Bus the defaults in
//    pss_common.h are used.
//  - Device slots: PSS_DEVICE_VEKTOR (1), PSS_DEVICE_PROMIN (2). On the
//    Lua side call pda_screen_shader.register_device("vektor") /
//    ("promin") once (e.g. in on_game_start) so the MCM shows an
//    "Apply to ..." toggle for it.
//  - Higher API versions will only add functions; these keep working.
// =====================================================================
#ifndef PSS_HOOK_H
#define PSS_HOOK_H

#define PSS_HOOK 1

#include "pss_common.h"

// Line pitch, in metres, at the default density (340 lines in the MCM).
// The MCM "Pixel density" slider scales it.
#ifndef PSS_HOOK_LINE_PITCH
#define PSS_HOOK_LINE_PITCH 0.00026
#endif

// true when the effect is on for this device in the MCM
bool pss_hook_on ( int device )
{
	return pss_get_cfg( device ).on > 0.5;
}

// Scanlines + RGB mask + vignette, refresh bar and flicker.
// metric: position on the panel in metres (any origin)
// norm:   position on the screen, 0..1 (for the vignette and refresh bar)
// Returns rgb unchanged when the device is off.
float3 pss_hook_crt ( int device, float3 rgb, float2 metric, float2 norm )
{
	pss_cfg c	= pss_get_cfg( device );
	float2 grid	= metric / (PSS_HOOK_LINE_PITCH * PSS_DEF_LINES / c.lines);
	float2 fw	= fwidth( grid );
	rgb		*= pss_crt_mul( c, grid, fw, pss_lum( rgb ) );
	rgb		*= pss_screen_mul( c, norm );
	return rgb;
}

// Glass (sun specular, matte haze) in any space: N, V, L normalised,
// V = surface to camera, L = surface to sun.
// with_sky = 0 when your own glass layer already reflects the sky.
float3 pss_hook_glass ( int device, float3 rgb, float3 N, float3 V, float3 L, float with_sky )
{
	pss_cfg c	= pss_get_cfg( device );
	N		= dot( N, V ) < 0.0 ? -N : N;
	float3 g	= pss_glass( c, N, V, L, pss_sun_vis( c, 1.0 ), pss_sky_vis( c, 1.0 ), with_sky );
	rgb		= pss_apply_glass( rgb, g );
	return pss_debug( c, rgb, pss_sun_vis( c, 1.0 ), pss_sky_vis( c, 1.0 ), 1.0, g,
	                  saturate( dot( N, V ) ), saturate( dot( N, L ) ) );
}

// Same, for a 3D UI quad: panel = object-space XY of the pixel (z = 0),
// using m_WV and the engine sun direction.
float3 pss_hook_glass_panel ( int device, float3 rgb, float2 panel, float with_sky )
{
	float3 P	= mul( m_WV, float4( panel, 0.0, 1.0 ) );
	float3 V	= -normalize( P );
	float3 N	= normalize( cross( mul( m_WV, float4( 1.0, 0.0, 0.0, 0.0 ) ), mul( m_WV, float4( 0.0, 1.0, 0.0, 0.0 ) ) ) );
	float3 L	= -normalize( L_sun_dir_e );
	return pss_hook_glass( device, rgb, N, V, L, with_sky );
}

#endif
