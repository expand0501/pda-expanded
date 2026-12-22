// PDA Expanded: pixel shader of the 3D PDA screen (PDA Screen Shader). Included by pda_overlay.ps and, with
// PDAX_FE_SCREEN and the FE_* values defined, by the Fatal Error screens pda_overlay_0..5.ps.
// Needs Screen Space Shaders (rain drops, motion vectors). The MCM settings come through pss_common.h.

#include "common.h"
#include "screenspace_hud_raindrops.h"
#include "screenspace_mvectors.h"
#include "pss_common.h"

#define GLASS_BLUR_TAPS 1.6		// blur radius of the matte glass, virtual pixels

struct v2p
{
	float2 tc0		: TEXCOORD0;
	float3 RDrops	: TEXCOORD1;	// normal, world space
	float4 vel_curr	: TEXCOORD2;
	float4 vel_prev	: TEXCOORD3;
	float4 Pw		: TEXCOORD4;	// xyz = position, world space | w = sun on the model
	float  hemi		: TEXCOORD5;	// sky light on the model
	float4 c0		: COLOR0;
};

struct _out
{
	float4 render	: SV_Target;
	float4 velocity	: SV_Target2;
};

Texture2D s_pdascreen;
float4 pda_params;		// x = alpha, y = glitch strength, z = brightness

float3 screen_tex(float2 uv)
{
	return s_pdascreen.Sample(smp_base, uv).rgb;
}

#ifdef PDAX_FE_SCREEN

// ---- Fatal Error's own glitches (by Ncenka), different for each PDA ----
#define FE_LINE_SPEED		0.20
#define FE_LINE_WIDTH		0.0025
#define FE_LINE_DISTORT		0.02

Texture2D s_noise_colored;

// moving line that bends the picture
float2 screen_distort(float2 uv)
{
	if (pda_params.y > FE_LINE_THRESHOLD)
	{
		float dist = abs(uv.y - frac(timers.x * FE_LINE_SPEED));
		if (dist < FE_LINE_WIDTH)
			uv.x += sin(uv.y * 100.0 + timers.x * 10.0) * (1.0 - dist / FE_LINE_WIDTH) * FE_LINE_DISTORT;
	}
	return uv;
}

float3 screen_glitch(float3 col, float2 uv, float2 tc)
{
#ifdef FE_FLASH_THRESHOLD
	// colour channels drift apart, rare black flashes
	float amount = rand(timers.x) * 20.0 * pda_params.y * sqrt(rand(uv.y)) * noise(uv) / 100.0;
	float3 img;
	img.r = s_pdascreen.Sample(smp_base, uv + float2(-1.0, 0.4) * amount).r;
	img.g = s_pdascreen.Sample(smp_base, uv + float2(1.0, 0.4) * amount).g;
	img.b = s_pdascreen.Sample(smp_base, uv + float2(0.0, -1.0) * amount).b;
	if (pda_params.y > FE_FLASH_THRESHOLD && rand(timers.x) > 0.99)
		img = 0;
	col = lerp(col, img, pda_params.y);
#endif
	return col + s_noise_colored.Sample(smp_base, tc * 10.0).rgb * FE_NOISE * pda_params.y;
}

#else

// ---- the game's own PDA glitch ----
#define SCREEN_FLICKERING float2(0.0255,42.0)
#define SCREEN_GLITCH_LIMIT float2(0.1, 0.40)
#define SCREEN_RGB_TCX float3(0.1,0.2,0.3)
#define SCREEN_RGB_TCY float3(0.4,0.3,0.2)
#define SCREEN_RGB_RAND float3(0.33,0.66,0.99)

float2 screen_distort(float2 uv)
{
	return uv;
}

float3 screen_glitch(float3 col, float2 uv, float2 tc)
{
	float3 screen = col;
	if ((uv.x - rand(timers.x) * noise(uv)) < clamp(SCREEN_GLITCH_LIMIT.x, sin(4. * noise(uv)), SCREEN_GLITCH_LIMIT.y))
	{
		screen.x *= s_pdascreen.Sample(smp_base, float2(uv.x - SCREEN_RGB_TCX.x, uv.y + SCREEN_RGB_TCY.x)).z * rand(sin(timers.x * SCREEN_RGB_RAND.x));
		screen.y *= s_pdascreen.Sample(smp_base, float2(uv.x - SCREEN_RGB_TCX.y, uv.y + SCREEN_RGB_TCY.y)).y * rand(sin(timers.x * SCREEN_RGB_RAND.y));
		screen.z *= s_pdascreen.Sample(smp_base, float2(uv.x - SCREEN_RGB_TCX.z, uv.y + SCREEN_RGB_TCY.z)).x * rand(sin(timers.x * SCREEN_RGB_RAND.z));
		screen += SCREEN_FLICKERING.x * sin(timers.x * SCREEN_FLICKERING.y);
	}
	return lerp(col, screen, pda_params.y);
}

#endif

_out main(v2p I)
{
	pss_cfg cfg = pss_get_cfg(PSS_DEVICE_PDA);

	// the virtual CRT grid follows the aspect of the UI texture
	float2 dims;
	s_pdascreen.GetDimensions(dims.x, dims.y);
	float2 grid = float2(cfg.lines * dims.x / max(dims.y, 1.0), cfg.lines);

	// derivatives outside any branch (against moire)
	float2 fw = fwidth(I.tc0 * grid);

	// glass geometry, world space
	float3 V = normalize(eye_position - I.Pw.xyz);
	float3 N = normalize(I.RDrops);
	N = (dot(N, V) < 0.0) ? -N : N;
	float ndv = saturate(dot(N, V));

	// HUD Rain drops - SSS Update 17
	// https://www.moddb.com/mods/stalker-anomaly/addons/screen-space-shaders/
	float2 uv = I.tc0;
	float extra_col = 0;
	if (ssfx_hud_drops_1.y > 0)
	{
		float4 Layer0 = s_hud_rain.Sample(smp_base, (I.tc0 + float2(0, -ssfx_hud_drops_1.x * 0.01f)) * float2(1.5f, 0.75f)); // Big drops
		float4 Layer1 = s_hud_rain.Sample(smp_base, I.tc0 * float2(5.0f, 3.0f)); // Small drops [ Static ]

		float3 result = ssfx_process_drops(Layer0, 0.1f, 0.2f) + ssfx_process_drops(Layer1, 0.2f, 1.0f);
		result.xy = clamp(result.xy, -1.0f, 1.0f);
		result.xyz *= saturate(I.RDrops.y);
		result.xyz *= ssfx_hud_drops_1.y;

		uv -= result.xy * 0.4f;
		extra_col = saturate(Layer0.x + Layer1.x) * result.z * 0.25f;
	}
	uv = screen_distort(uv);

	// picture with horizontal chromatic aberration
	float2 ca = float2(cfg.chroma / grid.x, 0.0);
	float3 col;
	col.r = s_pdascreen.Sample(smp_base, uv + ca).r;
	col.g = s_pdascreen.Sample(smp_base, uv).g;
	col.b = s_pdascreen.Sample(smp_base, uv - ca).b;

	// neighbours: phosphor glow and blur of the matte glass
	float frost_angle = pss_frost_angle(cfg, ndv);
	float2 g = (0.6 + GLASS_BLUR_TAPS * frost_angle) / grid;
	float3 nb = (screen_tex(uv + float2(g.x, 0)) + screen_tex(uv - float2(g.x, 0))
	           + screen_tex(uv + float2(0, g.y)) + screen_tex(uv - float2(0, g.y))) * 0.25;
	col += nb * cfg.glow;
	col = lerp(col, nb, frost_angle * 0.6);

	col += extra_col;
	col = screen_glitch(col, uv, I.tc0);

	// CRT: scanlines and RGB mask, vignette, refresh bar, flicker
	col *= pss_crt_mul(cfg, uv * grid, fw, pss_lum(col));
	col *= pss_screen_mul(cfg, uv);

	// glass: sun, sky and matte haze
	float3 L = -normalize(L_sun_dir_w);
	float sun_vis = pss_sun_vis(cfg, I.Pw.w);
	float sky_vis = pss_sky_vis(cfg, I.hemi);
	float3 glass = pss_glass(cfg, N, V, L, sun_vis, sky_vis, 1.0);
	col = pss_apply_glass(col, glass);
	col = pss_debug(cfg, col, sun_vis, sky_vis, I.Pw.w, glass, ndv, saturate(dot(N, L)));

	_out O;
#ifdef PDAX_FE_SCREEN
	O.render = float4(col * pda_params.z, pda_params.x);
#else
	O.render = float4(col, pda_params.x) * pda_params.z;
#endif
	// w = 1: masked out of TAA
	O.velocity = ssfx_mv_calc(I.vel_curr, I.vel_prev, 1, 1);
	return O;
}
