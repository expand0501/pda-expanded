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
	nointerpolation float corner : TEXCOORD6;	// place in the model, metres
	float4 c0		: COLOR0;
	float4 hpos		: SV_Position;	// screen pixel; last, as in pda_overlay.vs
};

struct _out
{
	float4 render	: SV_Target;
	float4 velocity	: SV_Target2;
};

Texture2D s_pdascreen;
float4 pda_params;		// x = alpha, y = glitch strength, z = brightness

// The picture of the 2D PDA's case begins below this line and showed as a thin bright strip at the lower edge
#define SCREEN_BOTTOM	0.9577

float3 screen_tex(float2 uv)
{
	return s_pdascreen.Sample(smp_base, min(uv, float2(1.0, SCREEN_BOTTOM))).rgb;
}

#ifdef PDAX_FE_SCREEN

// ---- Fatal Error's own glitches (by Ncenka), different for each PDA ----
#define FE_LINE_SPEED		0.20
#define FE_LINE_WIDTH		0.0025
#define FE_LINE_DISTORT		0.02

Texture2D s_noise_colored;

// moving line that bends the picture, MCM "Fatal Error: running line"
float2 screen_distort(float2 uv)
{
	if (pss_fe_line_on() && pda_params.y > FE_LINE_THRESHOLD)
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

// ---- pixels, color fringing and flicker of the display ----
#define PIX_GAP			0.67	// darkness of the gaps between the pixels at full pixel grid
#define PIX_STRIPE		0.19	// strength of the red, green and blue stripes
#define PIX_LINE		0.72	// lit part of a pixel, height
#define PIX_COLUMN		0.82	// lit part of a pixel, width
#define FRINGE_MAX		0.01	// shift of red and blue in the corners at full fringing, share of the screen
#define FRINGE_STEPS	5

// saturate: the shifted colors must not read the opposite edge of the screen
float3 screen_tex0(float2 uv)
{
	return s_pdascreen.SampleLevel(smp_base, clamp(uv, 0.0, float2(1.0, SCREEN_BOTTOM)), 0).rgb;
}

// Share of the screen pixel that the stripe from..to of every cell covers, exact. x = position in cells,
// fw = size of the screen pixel in cells
float pix_cover(float x, float fw, float from, float to)
{
	float2 e = x + float2(0.5, -0.5) * fw;
	float2 f = floor(e) * (to - from) + clamp(frac(e) - from, 0.0, to - from);
	return (f.x - f.y) / fw;
}

// The grid is locked to the pixels of the monitor: a cell is a whole number of them. A grid that follows the PDA is
// about as fine as the monitor's own pixels; the two beat, and the bands ripple over the screen when the hands move.
struct pix_lock
{
	float2 px;		// screen pixel
	float2 n;		// cell size in screen pixels, at least 2
	float2 next;	// 0..1: on the way to a cell of n + 1
	float2 fade;	// 0 where a cell would be smaller than a screen pixel
};

// size = size of a cell in screen pixels, not rounded
pix_lock pix_lock_get(float2 px, float2 size)
{
	pix_lock k;
	k.px = floor(px);
	k.n = max(floor(size), 2.0);
	k.next = smoothstep(0.4, 0.6, size - k.n);
	k.fade = smoothstep(1.0, 1.9, size) * lerp((k.n < 2.5) ? 0.9 : 1.0, 1.0, k.next);	// cells of two pixels have full contrast everywhere
	return k;
}

float pix_lock_cover(float px, float n, float next, float fade, float from, float to)
{
	float c = lerp(pix_cover((px + 0.5) / n, 1.0 / n, from, to), pix_cover((px + 0.5) / (n + 1.0), 1.0 / (n + 1.0), from, to), next);
	return lerp(to - from, c, fade);
}

// Picture made of pixels. at = middle of the pixel; thin bright strokes (text, icons) stay sharper
float3 pix_picture(float2 uv, float2 at, float2 cells, float grid)
{
	float3 fine = screen_tex0(uv);
	float2 d = 0.25 / cells;
	float3 cell = (screen_tex0(at + d) + screen_tex0(at - d)
	             + screen_tex0(at + float2(d.x, -d.y)) + screen_tex0(at + float2(-d.x, d.y))) * 0.25;
	float stroke = smoothstep(0.05, 0.22, pss_lum(fine) - pss_lum(cell));
	return lerp(fine, cell, grid * (1.0 - 0.75 * stroke));
}

// The same with the colors drifting apart like in a lens: nothing in the middle, most in the corners
float3 pix_fringed(float2 uv, float2 at, float2 cells, pss_cfg c, float fade)
{
	float2 from_mid = uv - 0.5;
	float2 shift = from_mid * dot(from_mid, from_mid) * 2.0 * c.fringe * FRINGE_MAX;
	float3 sum = 0.0, weight = 0.0;
	[unroll] for (int i = 0; i < FRINGE_STEPS; i++)
	{
		float t = i * 2.0 / (FRINGE_STEPS - 1) - 1.0;
		float3 w = saturate(1.0 - abs(t - float3(0.8, 0.0, -0.8)) / 0.9);
		sum += pix_picture(uv + shift * t, at + shift * t, cells, c.grid * fade) * w;
		weight += w;
	}
	return sum / weight;
}

// Gaps and color stripes. Bright pixels shine over their gaps: white stays white
float3 pix_grid(pix_lock k, float3 col, float grid)
{
	float dark = 1.0 - 0.55 * saturate(pss_lum(col));
	float2 gap = float2(0.6, 1.0) * PIX_GAP * grid;
	float2 open = float2(pix_lock_cover(k.px.x, k.n.x, k.next.x, k.fade.x, 0.0, PIX_COLUMN),
	                     pix_lock_cover(k.px.y, k.n.y, k.next.y, k.fade.y, 0.0, PIX_LINE));
	float2 m = 1.0 - gap * dark * (1.0 - open);
	float2 lost = 1.0 - gap * float2(1.0 - PIX_COLUMN, 1.0 - PIX_LINE) * 0.75;
	float3 rgb = 3.0 * float3(pix_lock_cover(k.px.x, k.n.x, k.next.x, k.fade.x, 0.0, 1.0 / 3.0),
	                          pix_lock_cover(k.px.x, k.n.x, k.next.x, k.fade.x, 1.0 / 3.0, 2.0 / 3.0),
	                          pix_lock_cover(k.px.x, k.n.x, k.next.x, k.fade.x, 2.0 / 3.0, 1.0));
	return m.x * m.y / (lost.x * lost.y) * (1.0 + (rgb - 1.0) * PIX_STRIPE * grid * dark);
}

// ---- flicker ----
// brightness: the backlight breathes, the whole screen at once
float screen_flicker(float amount)
{
	float t = timers.x;
	return 1.0 + 0.012 * (sin(t * 1.7) + sin(t * 2.9 + 1.0)) * amount;
}

// ---- the screen in its case ----
// The same rectangle of the UI picture on every PDA model of Fatal Error (read from the models)
#define SCREEN_MIN		float2(0.1113, 0.0473)
#define SCREEN_MAX		float2(0.8885, 0.9632)

#ifdef PDAX_FE_SCREEN
// The case covers more of the screen on one side than on the other, so the black frame in the picture came out uneven.
// It is left out, and an even one drawn along the edge of the opening.
#define PIC_MIN			float2(0.1207, 0.0625)	// the picture inside its frame, the same for all PDA pictures
#define PIC_MAX			float2(0.8795, 0.9480)
#define PIC_FRAME		float2(0.1152, 0.5)		// a place in the frame, for its color
#define FRAME_WIDTH		0.008					// all in heights of the screen, as FE_COVER and FE_ASPECT

struct pda_window
{
	float2 at;		// 0..1 in the opening of the case
	float2 uv;		// place in the UI picture
	float  inside;	// 0 on the frame
	float  aspect;
};

pda_window pda_window_get(float2 tc, float corner)
{
	float4 cover = FE_COVER;	// top, bottom, left, right
	float aspect = FE_ASPECT;
#ifdef FE_COVER_2
	if (corner > FE_CORNER_2.y || corner < FE_CORNER_2.x)
	{
		cover = FE_COVER_2;
		aspect = FE_ASPECT_2;
	}
#endif
	float2 unit = float2(aspect, 1.0);
	float2 p = (tc - SCREEN_MIN) / (SCREEN_MAX - SCREEN_MIN) * unit;
	float2 lo = cover.zx, size = unit - cover.wy - lo;
	pda_window w;
	w.at = (p - lo) / size;
	w.aspect = size.x / size.y;
	float2 in_frame = (p - lo - FRAME_WIDTH) / (size - 2.0 * FRAME_WIDTH);
	w.uv = lerp(PIC_MIN, PIC_MAX, in_frame);
	float2 edge = saturate(min(in_frame, 1.0 - in_frame) / max(fwidth(in_frame), 1e-5) + 0.5);
	w.inside = edge.x * edge.y;
	return w;
}
#endif

// ---- glossy screen ----
#define GLOSS_TINT		float3(0.86, 0.94, 1.0)
#define GLOSS_MOVE		0.6		// farthest shift of the sheen when the PDA tilts
#define GLOSS_DARK		0.25	// what is left of it in the dark

// Soft diagonal shine, slides when the PDA tilts; with the edge also a thin bright rim. Nothing real is reflected.
// at = place on the visible screen, 0..1
float3 screen_gloss(pss_cfg c, float2 at, float aspect, float3 N, float sky_vis)
{
	float2 tilt = mul((float3x3)m_V, N).xy;
	float move = dot(tilt, float2(2.5, 1.5));
	float t = at.x * 1.45 + at.y * 0.8 + GLOSS_MOVE * move / sqrt(1.0 + move * move);
	float d = (t - 0.45) / 0.42;
	float shine = 0.13 * exp(-d * d) + 0.05 * smoothstep(1.0, 2.2, t);
	if (c.gloss > 1.5)
	{
		float2 near = max(min(at, 1.0 - at), 0.0) * float2(aspect, 1.0);
		float edge = min(near.x, near.y);
		shine = 0.8 * shine + 0.26 * exp(-edge / 0.012) * (0.45 + 0.55 * saturate(1.2 - t * 0.6)) + 0.07 * exp(-edge / 0.07);
	}
	float light = pss_lum(lerp(L_ambient.rgb, L_hemi_color.rgb, sky_vis));
	light = lerp(GLOSS_DARK, 1.0, smoothstep(0.02, 0.15, light));
	return GLOSS_TINT * shine * light * 2.0 * c.gloss_level * step(0.5, c.gloss);
}

_out main(v2p I)
{
	pss_cfg cfg = pss_get_cfg(PSS_DEVICE_PDA);

#ifdef PDAX_FE_SCREEN
	pda_window window = pda_window_get(I.tc0, I.corner);
	float2 tc = window.uv, at = window.at;
	float aspect = window.aspect;
#else
	float2 tc = I.tc0, at = (I.tc0 - SCREEN_MIN) / (SCREEN_MAX - SCREEN_MIN);
	float aspect = 1.5;
#endif

	// blur and glow are measured in virtual pixels, their grid follows the aspect of the UI texture
	float2 dims;
	s_pdascreen.GetDimensions(dims.x, dims.y);
	float2 grid = float2(cfg.lines * dims.x / max(dims.y, 1.0), cfg.lines);

	// pixels of the display; the derivatives stay outside any branch
	float2 cells = float2(round(cfg.rows * dims.x / max(dims.y, 1.0)), cfg.rows);
	float2 dx = ddx(tc), dy = ddy(tc);
	float2 size = 1.0 / max(float2(length(float2(dx.x, dy.x)), length(float2(dx.y, dy.y))) * cells, 0.001);
	pix_lock lock = pix_lock_get(I.hpos.xy, size);
	float2 cell = lock.n + step(0.5, lock.next);
	float2 step_px = (floor(lock.px / cell) + 0.5) * cell - (lock.px + 0.5);	// from here to the middle of the cell
	float2 middle = tc + dx * step_px.x + dy * step_px.y;

	// glass geometry, world space
	float3 V = normalize(eye_position - I.Pw.xyz);
	float3 N = normalize(I.RDrops);
	N = (dot(N, V) < 0.0) ? -N : N;
	float ndv = saturate(dot(N, V));

	// HUD Rain drops - SSS Update 17
	// https://www.moddb.com/mods/stalker-anomaly/addons/screen-space-shaders/
	float2 uv = tc;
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

	float3 col = pix_fringed(uv, middle + uv - tc, cells, cfg, min(lock.fade.x, lock.fade.y));

	// neighbours: glow and blur of the matte glass
	float frost_angle = pss_frost_angle(cfg, ndv);
	float2 g = (0.6 + GLASS_BLUR_TAPS * frost_angle) / grid;
	float3 nb = (screen_tex(uv + float2(g.x, 0)) + screen_tex(uv - float2(g.x, 0))
	           + screen_tex(uv + float2(0, g.y)) + screen_tex(uv - float2(0, g.y))) * 0.25;
	col += nb * cfg.glow;
	col = lerp(col, nb, frost_angle * 0.6);

	col += extra_col;
	col = screen_glitch(col, uv, I.tc0);
#ifdef PDAX_FE_SCREEN
	col = lerp(screen_tex0(PIC_FRAME), col, window.inside);
#endif

	col *= pix_grid(lock, col, cfg.grid);
	col *= pss_screen_mul(cfg, uv) * screen_flicker(cfg.flicker);

	// glass: sun, sky and matte haze
	float3 L = -normalize(L_sun_dir_w);
	float sun_vis = pss_sun_vis(cfg, I.Pw.w);
	float sky_vis = pss_sky_vis(cfg, I.hemi);
	float3 glass = pss_glass(cfg, N, V, L, sun_vis, sky_vis, 1.0) + screen_gloss(cfg, at, aspect, N, sky_vis);
	col = pss_apply_glass(col, glass);
	col = pss_debug(cfg, col, sun_vis, sky_vis, I.Pw.w, glass, ndv, saturate(dot(N, L)));

	_out O;
#ifdef PDAX_FE_SCREEN
	// The display takes 0.75 s to light up. It covers the case behind it at once: through a half lit screen the shiny
	// metal of the Kulon showed as a white flash.
	float opaque = saturate(pda_params.x * 12.0);
	O.render = float4(col * pda_params.z * pda_params.x / max(opaque, 0.001), opaque);
#else
	O.render = float4(col, pda_params.x) * pda_params.z;
#endif
	// w = 1: masked out of TAA
	O.velocity = ssfx_mv_calc(I.vel_curr, I.vel_prev, 1, 1);
	return O;
}
