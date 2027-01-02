shader_type spatial;
// The chibi heroes' body: their own texture, with the outfit recoloured by the
// worn armour tier. Vertex colour R marks where recolouring is allowed (not the
// head, hair or hands) and skin-coloured texels are always left alone.
render_mode diffuse_lambert_wrap, specular_schlick_ggx;

#include "res://shaders/enhance_hot.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec4 outfit_color : source_color = vec4(1.0);
uniform float outfit_amount : hint_range(0.0, 1.0) = 0.0;
uniform float sheen : hint_range(0.0, 1.0) = 0.0;
uniform vec4 glow_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
// Opt-in channel masks keep every existing Lv1-100 appearance identical.
// The new drop collection can recolour the original outfit's parts separately.
uniform bool part_masks_enabled = false;
uniform vec4 gloves_color : source_color = vec4(1.0);
uniform vec4 pants_color : source_color = vec4(1.0);
uniform vec4 boots_color : source_color = vec4(1.0);
uniform float gloves_amount : hint_range(0.0, 1.0) = 0.0;
uniform float pants_amount : hint_range(0.0, 1.0) = 0.0;
uniform float boots_amount : hint_range(0.0, 1.0) = 0.0;
// The enhanced armour's glow (EnhanceFx, from +7): a soft rim of the armour's own colour
// over the dyed outfit only, breathing slowly. 0 = off.
uniform vec4 enhance_color : source_color = vec4(1.0);
uniform float enhance_glow : hint_range(0.0, 1.0) = 0.0;

// Hero looks (ChibiLook): skin tone anywhere, hair colour and eye colour inside
// the baked mask (R hair area, G eye area). Off unless a look sets them.
uniform bool look_enabled = false;
uniform sampler2D look_mask : filter_linear_mipmap;
uniform vec4 skin_color : source_color = vec4(1.0);
uniform vec4 hair_color : source_color = vec4(1.0);
uniform vec4 eye_color : source_color = vec4(1.0);
uniform float skin_amount : hint_range(0.0, 1.0) = 0.0;
uniform float hair_amount : hint_range(0.0, 1.0) = 0.0;
uniform float eye_amount : hint_range(0.0, 1.0) = 0.0;
// The texture's own skin, which a chosen tone replaces by ratio (keeps shading).
const vec3 SKIN_REF = vec3(0.96, 0.76, 0.64);

// A suit painted for the body (ClassSuit, tools/suits): laid on by the body's pattern (UV2,
// tools/suit_uv.py) in place of the dye. Its alpha says what the paint is: 0 the hero's own
// skin, 0.4 cloth, 0.7 metal, 1 light.
uniform bool suit_on = false;
uniform vec2 suit_worn = vec2(1.0);  // the suit's coat and trousers, and its boots (each with its own piece)
uniform sampler2D suit_tex : source_color, filter_linear_mipmap;
uniform vec4 suit_skin : source_color = vec4(0.96, 0.76, 0.64, 1.0);
uniform vec4 suit_glow : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float suit_edge : hint_range(0.0, 0.8) = 0.42;
uniform float suit_top = 0.0;  // (rows of the pattern over the collar that are this body's hair)
uniform bool suit_hair = false;  // (look_mask's B tells this body's hair)

varying float outfit_area;
varying vec3 part_areas;

void vertex() {
	outfit_area = COLOR.r;
	part_areas = COLOR.gba;
}

float skin_likeness(vec3 c) {
	float mx = max(c.r, max(c.g, c.b));
	float mn = min(c.r, min(c.g, c.b));
	float sat = mx > 0.0 ? (mx - mn) / mx : 0.0;
	// Warm, light and moderately saturated, red above green above blue.
	float warm = step(c.b, c.g) * step(c.g, c.r);
	float light = smoothstep(0.52, 0.68, mx);
	float soft = 1.0 - smoothstep(0.42, 0.6, sat);
	float some = smoothstep(0.08, 0.16, sat);
	return warm * light * soft * some;
}

vec3 apply_look(vec3 base, float skin_texel, vec2 uv) {
	vec3 mask = texture(look_mask, uv).rgb;
	vec2 area = mask.rg;
	float lum = dot(base, vec3(0.299, 0.587, 0.114));
	float mx = max(base.r, max(base.g, base.b));
	float mn = min(base.r, min(base.g, base.b));
	float sat = mx > 0.0 ? (mx - mn) / mx : 0.0;
	// R: 1 = hair and brows for sure, 0.5 = the rest of the head (scalp or face).
	float pure_hair = smoothstep(0.7, 0.85, area.r);
	float head = max(smoothstep(0.25, 0.4, area.r), smoothstep(0.25, 0.4, area.g));
	// On the head the texture is dark hair, dark eyes or light skin: a light, warm
	// texel there is skin even in shadow or blush, where skin_likeness() is strict.
	float warm = step(base.b, base.g + 0.03) * step(base.g, base.r + 0.03);
	// Near-white texels (the eye whites, highlights) are never skin.
	float face_skin = head * warm * smoothstep(0.42, 0.56, lum) * (1.0 - smoothstep(0.55, 0.7, sat)) * smoothstep(0.07, 0.13, sat);
	// Bang and brow geometry also covers some forehead and brow edges: only light
	// skin counts there (hair highlights stay below lum 0.6).
	float light_skin = face_skin * smoothstep(0.56, 0.64, lum);
	float skin = mix(max(skin_texel, face_skin), max(skin_texel, light_skin), pure_hair);
	skin *= 1.0 - smoothstep(0.25, 0.4, area.g) * (1.0 - smoothstep(0.08, 0.14, sat));
	vec3 c = base;
	// Hair: hair and brow geometry, and the dark texels of the scalp. Its shading
	// keeps the strands: light colours lift the dark source, highlights stay.
	float hair = smoothstep(0.25, 0.4, area.r) * (1.0 - skin) * (1.0 - smoothstep(0.25, 0.4, area.g)) * hair_amount;
	c = mix(c, hair_color.rgb * clamp(0.38 + lum * 2.3, 0.0, 1.35), hair);
	// Iris: the coloured part of the eyeball, dark at the top and lighter below
	// (that lower glow is warm and light like skin, but amber rather than pink).
	// The white, the highlights, the lashes, the liner and the lids stay.
	float dark_iris = (1.0 - smoothstep(0.32, 0.5, lum)) * (1.0 - skin);
	// Measured on both bodies: eye-area skin is light (lum 0.6+) with blue at 60-70%
	// of red; the iris glow is darker (lum 0.4-0.55) with blue at 40-60% of red.
	float blue_ratio = base.b / max(base.r, 0.01);
	float glow_iris = (1.0 - smoothstep(0.58, 0.64, blue_ratio)) * smoothstep(0.2, 0.3, sat) * (1.0 - smoothstep(0.56, 0.63, lum));
	// G: 1 = the iris core, 0.5 = the rest of the eye (lids, lashes, liner). Only
	// the eyeball's iris takes the eye colour; everything around it keeps its own.
	float core = smoothstep(0.7, 0.85, area.g);
	float iris = core * max(dark_iris, glow_iris) * smoothstep(0.05, 0.12, lum) * eye_amount;
	glow_iris *= core;
	skin *= 1.0 - glow_iris;
	c = mix(c, eye_color.rgb * (0.3 + lum * 2.0), iris);
	// Bodies without hair bones (tools/chibi_hair_mask.py): B is the hair's own mean brightness,
	// so light and dark hair take a colour alike and keep their strands.
	float own_hair = smoothstep(0.04, 0.10, mask.b) * hair_amount;
	c = mix(c, hair_color.rgb * clamp(0.22 + 0.78 * lum / max(mask.b, 0.08), 0.3, 1.4), own_hair);
	skin *= 1.0 - own_hair;
	// Skin tone by ratio to the texture's own skin, keeping its shading.
	c = mix(c, min(base / SKIN_REF * skin_color.rgb, vec3(1.0)), skin * skin_amount);
	return c;
}

void fragment() {
	vec3 base = texture(albedo_tex, UV).rgb;
	float skin_texel = skin_likeness(base);
	float cloth_texel = 1.0 - skin_texel;
	if (look_enabled) {
		base = apply_look(base, skin_texel, UV);
	}
	float mask = outfit_area * cloth_texel * outfit_amount;
	if (look_enabled) {
		mask *= 1.0 - smoothstep(0.04, 0.10, texture(look_mask, UV).b);
	}
	vec3 active_parts = vec3(0.0);
	vec3 parts = vec3(0.0);
	if (part_masks_enabled) {
		active_parts = part_areas * step(vec3(0.0001), vec3(gloves_amount, pants_amount, boots_amount));
		parts = part_areas * cloth_texel;
		// A separately equipped part owns its colour, so torso dye cannot
		// change the boots/gloves/trousers underneath that override.
		mask *= 1.0 - clamp(active_parts.r + active_parts.g + active_parts.b, 0.0, 1.0);
	}
	float lum = dot(base, vec3(0.299, 0.587, 0.114));
	// Keep the folds and seams: the new colour follows the old brightness.
	// (On white and pastel cloth the dark jacket under it would show through as grey: there
	// the folds are lighter.)
	float pale = smoothstep(0.42, 0.75, min(outfit_color.r, min(outfit_color.g, outfit_color.b)));
	vec3 dyed = outfit_color.rgb * (mix(0.35, 0.66, pale) + lum * mix(1.45, 0.8, pale));
	ALBEDO = mix(base, dyed, mask);
	if (part_masks_enabled) {
		float glove = parts.r * gloves_amount;
		float pants = parts.g * pants_amount * (1.0 - active_parts.b);
		float boots = parts.b * boots_amount;
		ALBEDO = mix(ALBEDO, gloves_color.rgb * (0.35 + lum * 1.45), glove);
		ALBEDO = mix(ALBEDO, pants_color.rgb * (0.35 + lum * 1.45), pants);
		ALBEDO = mix(ALBEDO, boots_color.rgb * (0.35 + lum * 1.45), boots);
		mask = max(mask, max(glove, max(pants, boots)));
	}
	float shine = sheen * mask;
	vec3 lit = glow_color.rgb * mask * lum;
	if (suit_on) {
		vec4 paint = texture(suit_tex, UV2);
		float bare = 1.0 - smoothstep(0.08, 0.28, paint.a);
		float metal = smoothstep(0.48, 0.6, paint.a) * (1.0 - smoothstep(0.78, 0.9, paint.a));
		float light = smoothstep(0.84, 0.96, paint.a);
		// The sculpt's own folds and seams, without what its old cloth was coloured.
		float fold = lum - dot(textureLod(albedo_tex, UV, 4.5).rgb, vec3(0.299, 0.587, 0.114));
		vec3 worn = mix(paint.rgb, suit_skin.rgb, bare) * clamp(1.0 + fold * mix(1.5, 0.7, bare), 0.62, 1.3);
		// (From the chin up the area only fades out, and a braid may lie on the coat.)
		mask = smoothstep(suit_edge, suit_edge + 0.2, outfit_area);
		float boot = step(0.3745, UV2.x) * step(0.766, UV2.y);
		mask *= mix(suit_worn.x, suit_worn.y, boot);
		if (suit_top > 0.0) {
			mask *= smoothstep(suit_top * 0.3, suit_top, UV2.y * 512.0);
		}
		if (suit_hair) {
			mask *= 1.0 - smoothstep(0.04, 0.10, texture(look_mask, UV).b);
		}
		ALBEDO = mix(base, worn, mask);
		shine = mix(shine, metal + 0.25 * (1.0 - bare), mask);
		lit = mix(lit, paint.rgb * light * 0.85 + suit_glow.rgb * (1.0 - bare) * 0.1, mask);
		// (The armour's glow keeps off bare skin.)
		mask *= 1.0 - bare;
	}
	ROUGHNESS = mix(0.8, 0.35, shine);
	METALLIC = 0.0;
	SPECULAR = mix(0.16, 0.55, shine);
	RIM = 0.18;
	RIM_TINT = 0.75;
	EMISSION = lit;
	if (enhance_glow > 0.0) {
		float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
		float rim = pow(1.0 - facing, 2.0);
		float g = enhance_glow * mask * (0.84 + 0.16 * sin(TIME * 1.6));
		// Waves of light running up the whole outfit, feet to head (two bands in flight);
		// never over the face, the hair or the skin.
		float h = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y - MODEL_MATRIX[3].y;
		float wave = pow(0.5 + 0.5 * sin(h * 3.6 - TIME * 3.2), 10.0);
		float w = enhance_glow * wave * mask * (0.35 + 0.65 * rim);
		// The cloth shines in its own dye, folds and seams kept; the light along its edges
		// and in the waves is the outfit's colour.
		// (White cloth is bright already: it takes the light on its edges only.)
		vec3 dye = ALBEDO;
		vec3 hot = e_hot(enhance_color.rgb, 0.35);
		// (White cloth has no room for more light: it takes the colour instead.)
		float dim = 1.0 - 0.8 * smoothstep(0.3, 0.75, min(dye.r, min(dye.g, dye.b)));
		ALBEDO = mix(dye, enhance_color.rgb, clamp(g * rim * 0.45 + w * (0.2 + 0.6 * (1.0 - dim)), 0.0, 0.5));
		EMISSION += dye * g * 0.62 * dim + hot * g * rim * 0.85 + mix(dye * 1.5, hot, 0.65) * w * 1.1 * (0.15 + 0.85 * dim);
	}
}
