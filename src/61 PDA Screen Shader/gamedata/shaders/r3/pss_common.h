// =====================================================================
//  PDA Screen Shader - common part (3D PDA, Vektor and Promin)
//  Settings come through the Shader Bus (lane "pda_screen_shader", written by
//  pda_screen_shader.script); glass model (sun, sky, matte haze).
// =====================================================================
#ifndef PSS_COMMON_H
#define PSS_COMMON_H

// ---------------------------------------------------------------------
//  Bus lane (5 rows):
//  [0] = (detail, glow, vignette, debug)
//  [1] = (roughness, reflection, haze, shade detection)
//  [2] = (PDA on, Vektor on, Promin on, sunlight)
//  [3] = (dirt, pixel rows, pixel grid, color fringing)
//  [4] = (flicker, Fatal Error's running line on, glossy screen 0 off | 1 sheen | 2 sheen + edge, its strength)
//  Row [0].x == 0: the script has not run, the defaults below apply.
// ---------------------------------------------------------------------
#if defined(SHADER_BUS) && SHADER_BUS >= 7
	#define PSS_BUS 1
	uniform float4 bus_pda_screen_shader[5];
	uniform float4 bus_engine_sun_los;      // x = 1 when nothing blocks the camera from the sun
	uniform float4 bus_engine_sky_open;     // x = how open the sky is (0..1)
#endif

#define PSS_DEF_LINES       500.0
#define PSS_DEF_GLOW        0.5
#define PSS_DEF_VIGNETTE    0.5
#define PSS_DEF_ROUGHNESS   0.5
#define PSS_DEF_REFLECTION  1.5
#define PSS_DEF_FROST       1.0
#define PSS_DEF_SUN         0.5     // how much of the sunlight washes out the picture
#define PSS_DEF_DIRT        0.5     // dust on the glass of Fatal Error's PDAs, 1 = as Fatal Error has it
#define PSS_DEF_ROWS        500.0   // pixel look of the 3D PDA: look "1080p" of pda_screen_shader.script
#define PSS_DEF_GRID        0.5
#define PSS_DEF_FRINGE      0.5
#define PSS_DEF_FLICKER     0.5
#define PSS_DEF_GLOSS       1.0     // glossy screen of the 3D PDA: 0 off | 1 soft sheen | 2 soft sheen and glass edge
#define PSS_DEF_GLOSS_LEVEL 0.5
#define PSS_DEF_OCCLUSION   2.0     // 0 none | 1 engine (sun + sky) | 2 engine + model light

#define PSS_DEVICE_PDA      0
#define PSS_DEVICE_VEKTOR   1
#define PSS_DEVICE_PROMIN   2

#define PSS_GLASS_F0        0.04    // reflection of glass seen from the front (~4%)
#define PSS_GLASS_WASHOUT   0.6     // how much glare washes out the contrast

static const float PSS_PI  = 3.1415926;

float pss_sun_strength()
{
#ifdef PSS_BUS
	if (bus_pda_screen_shader[0].x > 0.5)
		return bus_pda_screen_shader[2].w;
#endif
	return PSS_DEF_SUN;
}

float pss_dirt_strength()
{
#ifdef PSS_BUS
	if (bus_pda_screen_shader[0].x > 0.5)
		return bus_pda_screen_shader[3].x;
#endif
	return PSS_DEF_DIRT;
}

// the thin line that runs down the screen of Fatal Error's PDAs
bool pss_fe_line_on()
{
#ifdef PSS_BUS
	if (bus_pda_screen_shader[0].x > 0.5)
		return bus_pda_screen_shader[4].y > 0.5;
#endif
	return false;
}

float pss_lum(float3 c) { return dot(c, float3(0.299, 0.587, 0.114)); }

struct pss_cfg
{
	float on;
	float lines, glow, vignette;
	float rough, refl, frost;
	float debug, occlusion;
	float rows, grid, fringe, flicker;
	float gloss, gloss_level;
};

pss_cfg pss_get_cfg(int device)
{
	pss_cfg c;
	c.on = 1.0;
	c.lines = PSS_DEF_LINES; c.glow = PSS_DEF_GLOW; c.vignette = PSS_DEF_VIGNETTE;
	c.rough = PSS_DEF_ROUGHNESS; c.refl = PSS_DEF_REFLECTION; c.frost = PSS_DEF_FROST;
	c.debug = 0.0; c.occlusion = PSS_DEF_OCCLUSION;
	c.rows = PSS_DEF_ROWS; c.grid = PSS_DEF_GRID; c.fringe = PSS_DEF_FRINGE; c.flicker = PSS_DEF_FLICKER;
	c.gloss = PSS_DEF_GLOSS; c.gloss_level = PSS_DEF_GLOSS_LEVEL;

#ifdef PSS_BUS
	float4 r0 = bus_pda_screen_shader[0];
	if (r0.x > 0.5)
	{
		float4 r1 = bus_pda_screen_shader[1];
		float4 r2 = bus_pda_screen_shader[2];
		c.lines = r0.x; c.glow = r0.y; c.vignette = r0.z; c.debug = r0.w;
		c.rough = r1.x; c.refl = r1.y; c.frost = r1.z; c.occlusion = r1.w;
		float4 r3 = bus_pda_screen_shader[3];
		c.rows = r3.y; c.grid = r3.z; c.fringe = r3.w; c.flicker = bus_pda_screen_shader[4].x;
		c.gloss = bus_pda_screen_shader[4].z; c.gloss_level = bus_pda_screen_shader[4].w;
		c.on = (device == PSS_DEVICE_PDA) ? r2.x : ((device == PSS_DEVICE_VEKTOR) ? r2.y : r2.z);
	}
#endif

	if (c.on < 0.5)
	{
		c.on = 0.0;
		c.glow = 0.0; c.vignette = 0.0;
		c.refl = 0.0; c.frost = 0.0; c.debug = 0.0;
		c.grid = 0.0; c.fringe = 0.0; c.flicker = 0.0;
		c.gloss = 0.0;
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

// vignette; norm = position on the screen (0..1)
float pss_screen_mul(pss_cfg c, float2 norm)
{
	float vig = 16.0 * norm.x * norm.y * (1.0 - norm.x) * (1.0 - norm.y);
	return lerp(1.0, pow(saturate(vig), 0.25), c.vignette);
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

	float3 glass = (sun_spec + sun_frost) * pss_sun_strength() + env_refl + env_frost;
	return (1.0 - exp(-glass)) * c.on;     // avoids clipping
}

float3 pss_apply_glass(float3 col, float3 glass)
{
	float wash = saturate(pss_lum(glass) * PSS_GLASS_WASHOUT * 2.0);
	return col * (1.0 - wash * 0.5) + glass;
}

#endif
