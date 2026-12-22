// =====================================================================
//  PDA Screen Shader - common part (3D PDA, Vektor and Promin)
//  Settings come through the Shader Bus (lane "pda_screen_shader", written by
//  pda_screen_shader.script); glass model (sun, sky, matte haze).
// =====================================================================
#ifndef PSS_COMMON_H
#define PSS_COMMON_H

// ---------------------------------------------------------------------
//  Bus lane (4 rows):
//  [0] = (lines, scanlines, RGB mask, chromatic aberration)
//  [1] = (phosphor glow, vignette, refresh bar, flicker)
//  [2] = (roughness, reflection, haze, debug)
//  [3] = (PDA on, Vektor on, Promin on, shade detection)
//  Row [0].x == 0: the script has not run, the defaults below apply.
// ---------------------------------------------------------------------
#if defined(SHADER_BUS) && SHADER_BUS >= 7
	#define PSS_BUS 1
	uniform float4 bus_pda_screen_shader[4];
	uniform float4 bus_engine_sun_los;      // x = 1 when nothing blocks the camera from the sun
	uniform float4 bus_engine_sky_open;     // x = how open the sky is (0..1)
#endif

#define PSS_DEF_LINES       340.0
#define PSS_DEF_SCAN        0.32
#define PSS_DEF_MASK        0.16
#define PSS_DEF_CHROMA      0.35
#define PSS_DEF_GLOW        0.12
#define PSS_DEF_VIGNETTE    0.25
#define PSS_DEF_ROLL        0.04
#define PSS_DEF_FLICKER     0.012
#define PSS_DEF_ROUGHNESS   0.35
#define PSS_DEF_REFLECTION  3.0
#define PSS_DEF_FROST       0.5
#define PSS_DEF_OCCLUSION   1.0     // 0 none | 1 engine (sun + sky) | 2 engine + model light

#define PSS_DEVICE_PDA      0
#define PSS_DEVICE_VEKTOR   1
#define PSS_DEVICE_PROMIN   2

#define PSS_GLASS_F0        0.04    // reflection of glass seen from the front (~4%)
#define PSS_GLASS_WASHOUT   0.6     // how much glare washes out the contrast
#define PSS_AA_START        0.40    // anti-moire
#define PSS_AA_END          0.70
#define PSS_BRIGHT_COMP     0.85
#define PSS_ROLL_SPEED      0.12

static const float PSS_TAU = 6.2831853;
static const float PSS_PI  = 3.1415926;

float pss_lum(float3 c) { return dot(c, float3(0.299, 0.587, 0.114)); }

struct pss_cfg
{
	float on;
	float lines, scan, mask, chroma;
	float glow, vignette, roll, flicker;
	float rough, refl, frost;
	float debug, occlusion;
};

pss_cfg pss_get_cfg(int device)
{
	pss_cfg c;
	c.on = 1.0;
	c.lines = PSS_DEF_LINES; c.scan = PSS_DEF_SCAN; c.mask = PSS_DEF_MASK; c.chroma = PSS_DEF_CHROMA;
	c.glow = PSS_DEF_GLOW; c.vignette = PSS_DEF_VIGNETTE; c.roll = PSS_DEF_ROLL; c.flicker = PSS_DEF_FLICKER;
	c.rough = PSS_DEF_ROUGHNESS; c.refl = PSS_DEF_REFLECTION; c.frost = PSS_DEF_FROST;
	c.debug = 0.0; c.occlusion = PSS_DEF_OCCLUSION;

#ifdef PSS_BUS
	float4 r0 = bus_pda_screen_shader[0];
	if (r0.x > 0.5)
	{
		float4 r1 = bus_pda_screen_shader[1];
		float4 r2 = bus_pda_screen_shader[2];
		float4 r3 = bus_pda_screen_shader[3];
		c.lines = r0.x; c.scan = r0.y; c.mask = r0.z; c.chroma = r0.w;
		c.glow = r1.x; c.vignette = r1.y; c.roll = r1.z; c.flicker = r1.w;
		c.rough = r2.x; c.refl = r2.y; c.frost = r2.z; c.debug = r2.w;
		c.occlusion = r3.w;
		c.on = (device == PSS_DEVICE_PDA) ? r3.x : ((device == PSS_DEVICE_VEKTOR) ? r3.y : r3.z);
	}
#endif

	if (c.on < 0.5)
	{
		c.on = 0.0;
		c.scan = 0.0; c.mask = 0.0; c.chroma = 0.0;
		c.glow = 0.0; c.vignette = 0.0; c.roll = 0.0; c.flicker = 0.0;
		c.refl = 0.0; c.frost = 0.0; c.debug = 0.0;
	}

	c.lines = max(c.lines, 16.0);
	c.rough = clamp(c.rough, 0.04, 1.0);
	return c;
}

// Test colours (MCM > Debug view)
// 1: R = sun (engine ray), G = open sky, B = model light
// 2: glass only, boosted
// 3: R = view angle, G = sun on the screen, B = sun strength
float3 pss_debug(pss_cfg c, float3 col, float sun_vis, float sky_vis, float model_light,
                 float3 glass, float ndv, float ndl)
{
	if (c.debug > 0.5 && c.debug < 1.5)
		return float3(sun_vis, sky_vis, model_light);
	if (c.debug > 1.5 && c.debug < 2.5)
		return glass * 4.0;
	if (c.debug > 2.5)
		return float3(ndv, ndl, saturate(pss_lum(L_sun_color)));
	return col;
}

// ---- sun and sky visibility ----
// model_sun / model_sky: light of the model itself (ROS), 1 without it
float pss_sun_vis(pss_cfg c, float model_sun)
{
	if (c.occlusion < 0.5) return 1.0;
	float v = 1.0;
#ifdef PSS_BUS
	v = bus_engine_sun_los.x;
#else
	v = model_sun;
#endif
	if (c.occlusion > 1.5) v *= model_sun;
	return v;
}

float pss_sky_vis(pss_cfg c, float model_sky)
{
	if (c.occlusion < 0.5) return 1.0;
	float v = 1.0;
#ifdef PSS_BUS
	v = bus_engine_sky_open.x;
#else
	v = model_sky;
#endif
	if (c.occlusion > 1.5) v *= model_sky;
	return v;
}

// ---- CRT ----
// grid: coordinates in virtual pixels (1 unit = 1 line / 1 column)
// fw: fwidth(grid), computed by the caller outside branches
float3 pss_crt_mul(pss_cfg c, float2 grid, float2 fw, float luma)
{
	float scan_fade = 1.0 - smoothstep(PSS_AA_START, PSS_AA_END, fw.y);
	float mask_fade = 1.0 - smoothstep(PSS_AA_START, PSS_AA_END, fw.x);

	float scan = 0.5 + 0.5 * cos(PSS_TAU * grid.y);
	scan = pow(scan, lerp(2.0, 0.7, saturate(luma)));
	float scan_str = c.scan * scan_fade;

	float3 phase = frac(grid.x) - float3(0.0, 1.0 / 3.0, 2.0 / 3.0);
	float3 mask = 0.5 + 0.5 * cos(PSS_TAU * phase);
	float mask_str = c.mask * mask_fade;

	float comp = 1.0 / max((1.0 - 0.5 * scan_str) * (1.0 - 0.5 * mask_str), 0.1);
	return lerp(1.0, scan, scan_str) * lerp(1.0, mask, mask_str) * lerp(1.0, comp, PSS_BRIGHT_COMP);
}

// vignette, refresh bar and flicker; norm = position on the screen (0..1)
float pss_screen_mul(pss_cfg c, float2 norm)
{
	float vig = 16.0 * norm.x * norm.y * (1.0 - norm.x) * (1.0 - norm.y);
	float m = lerp(1.0, pow(saturate(vig), 0.25), c.vignette);
	float roll = frac(norm.y - timers.x * PSS_ROLL_SPEED);
	m *= 1.0 + c.roll * smoothstep(0.85, 1.0, roll);
	m *= 1.0 + c.flicker * sin(timers.x * 113.0);
	return m;
}

// ---- glass ----
float pss_ggx(float ndh, float a)
{
	float a2 = a * a;
	float d = ndh * ndh * (a2 - 1.0) + 1.0;
	return a2 / (PSS_PI * d * d);
}

float pss_vis(float ndl, float ndv, float a)
{
	float k = a * 0.5;
	float gl = ndl * (1.0 - k) + k;
	float gv = ndv * (1.0 - k) + k;
	return 0.25 / max(gl * gv, 1e-4);
}

float pss_fresnel(float ndv, float rough)
{
	float f90 = max(1.0 - rough, PSS_GLASS_F0);
	return PSS_GLASS_F0 + (f90 - PSS_GLASS_F0) * pow(1.0 - ndv, 5.0);
}

// how much the matte glass blurs and washes out the picture at this angle
float pss_frost_angle(pss_cfg c, float ndv)
{
	return saturate(c.rough * (0.35 + 0.65 * (1.0 - ndv)) * c.frost);
}

// Light reflected by the glass (add it to the picture with pss_apply_glass).
// N, V and L in the same space (world or view), V = from surface to camera,
// L = from surface to sun. with_sky = 0 when another layer already reflects the sky.
float3 pss_glass(pss_cfg c, float3 N, float3 V, float3 L, float sun_vis, float sky_vis, float with_sky)
{
	float3 H = normalize(V + L);
	float ndv = saturate(dot(N, V));
	float ndl = saturate(dot(N, L));
	float ndh = saturate(dot(N, H));
	float a = c.rough * c.rough;

	float3 sun_col = L_sun_color;

	float F  = pss_fresnel(ndv, c.rough);
	float Fh = PSS_GLASS_F0 + (1.0 - PSS_GLASS_F0) * pow(1.0 - saturate(dot(V, H)), 5.0);

	// sun specular (GGX lobe: high roughness = wide, weak spot)
	float spec = pss_ggx(ndh, a) * pss_vis(ndl, ndv, a) * Fh * ndl;
	float3 sun_spec = sun_col * spec * c.refl * sun_vis;

	// light scattered in the matte layer while the sun hits the screen
	float3 sun_frost = sun_col * ndl * c.rough * c.frost * 0.12 * sun_vis;

	// sky / ambient, stronger at grazing angles
	float3 env = lerp(L_ambient.rgb, L_hemi_color.rgb, sky_vis);
	float3 env_refl  = env * F * c.refl * 0.4 * with_sky;
	float3 env_frost = env * c.frost * c.rough * (0.04 + 0.30 * pow(1.0 - ndv, 3.0));

	float3 glass = sun_spec + sun_frost + env_refl + env_frost;
	return (1.0 - exp(-glass)) * c.on;     // avoids clipping
}

float3 pss_apply_glass(float3 col, float3 glass)
{
	float wash = saturate(pss_lum(glass) * PSS_GLASS_WASHOUT * 2.0);
	return col * (1.0 - wash * 0.5) + glass;
}

#endif
