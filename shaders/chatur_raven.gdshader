shader_type spatial;
// The giant raven (combat/chatur_ult/_giant_raven.gd): black feathers in layers, each a blade
// with a lit edge and a quill, a blue-violet sheen that slides over them as it turns, horn,
// gold and gems. shade 1: the raven's shadow (part of the lord's form), a black shape eaten by
// smoke with only its edges alight. gone 0..1: how much of it has burnt away to black fire.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "chatur_raven.gdshaderinc"
uniform vec4 c_black : source_color = vec4(0.05, 0.035, 0.08, 1.0);
uniform vec4 c_sheen : source_color = vec4(0.29, 0.21, 0.63, 1.0);
uniform vec4 c_edge : source_color = vec4(0.6, 0.4, 0.94, 1.0);
uniform vec4 c_tip : source_color = vec4(0.95, 0.77, 0.35, 1.0);
uniform vec4 c_covert : source_color = vec4(0.35, 0.25, 0.72, 1.0);
uniform vec4 c_second : source_color = vec4(0.27, 0.2, 0.6, 1.0);
uniform vec4 c_eye : source_color = vec4(1.0, 0.19, 0.31, 1.0);
uniform vec4 c_gold : source_color = vec4(0.95, 0.77, 0.35, 1.0);
uniform vec4 c_fire : source_color = vec4(0.62, 0.3, 1.0, 1.0);
uniform float glow = 1.0;
uniform float gone = 0.0;
uniform float shade = 0.0;
varying vec3 v_n;
varying vec3 v_rest;
varying float v_part;
varying vec3 v_up;

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	v_rest = p;
	v_part = COLOR.a * 255.0;
	carry(p, n, COLOR, CUSTOM0, UV.y, UV2.x, UV2.y);
	VERTEX = p;
	NORMAL = n;
	v_n = normalize((MODEL_MATRIX * vec4(n, 0.0)).xyz);
}

void fragment() {
	float part = floor(v_part + 0.5);
	vec3 view = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 n = normalize(v_n);
	if (dot(n, view) < 0.0) {
		n = -n;
	}
	vec3 sun = normalize(vec3(-0.45, 0.8, 0.35));
	vec3 half_ = normalize(sun + view);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.32, 0.46, lit) * 0.5 + smoothstep(0.66, 0.8, lit) * 0.5;
	float gleam = pow(max(dot(n, half_), 0.0), 18.0);
	float rim = pow(1.0 - max(dot(n, view), 0.0), 2.6);
	vec3 col;
	float light = 0.0;
	float across = abs(UV.x - 0.5) * 2.0;
	if (part < 1.5) {
		float big = clamp(UV2.y, 0.0, 1.0);
		vec3 deep = c_black.rgb;
		vec3 tint = mix(c_covert.rgb, c_second.rgb, big);
		if (part < 0.5) {
			// The skin under the feathers.
			col = deep * (0.7 + 0.5 * band) + c_sheen.rgb * rim * 0.35;
		} else {
			float along = UV.y;
			// Barbs run out from the quill towards the tip.
			float barb = 0.5 + 0.5 * sin((along * 1.6 - across * 0.35) * mix(46.0, 120.0, big) + UV2.x * 30.0);
			float shaft = 1.0 - smoothstep(0.03, 0.1, across);
			float soot = mix(0.35, 1.0, smoothstep(0.02, 0.5, along));
			col = deep * (0.7 + 0.9 * band);
			// The sheen: blue-violet, sliding along the vane with the light.
			float slide = pow(max(dot(normalize(n + vec3(0.0, 0.0, UV.x - 0.5) * 0.5), half_), 0.0), 7.0);
			col += mix(tint, c_sheen.rgb, 0.5) * (slide * 0.95 + pow(slide, 5.0) * 0.6) * (0.7 + 0.3 * barb);
			col += tint * (0.03 + 0.11 * band) * (0.75 + 0.25 * barb);
			col *= soot;
			col += c_edge.rgb * shaft * 0.16 * (0.4 + band) * soot;
			// The blade's edge: a thin bright line, widest near the tip.
			float tip_ = smoothstep(0.62, 1.0, along);
			float line = smoothstep(0.8 - 0.1 * tip_, 0.97, across) * smoothstep(0.12, 0.55, along);
			float end_ = smoothstep(0.9, 0.99, along);
			float edge = max(line, end_);
			vec3 hem = mix(c_edge.rgb, c_tip.rgb, tip_ * tip_ * mix(0.35, 0.8, big));
			light = edge * (0.4 + 0.55 * tip_) * (0.6 + 0.4 * band);
			col = mix(col, hem, light);
			col += c_edge.rgb * tip_ * tip_ * 0.08 * big;
		}
		col += c_sheen.rgb * rim * 0.16;
	} else if (part < 2.5) {
		// Horn: the beak and the claws, a long gleam down them.
		col = mix(c_black.rgb * 0.8, c_sheen.rgb * 0.22 + 0.07, band * 0.8);
		col += vec3(0.75, 0.72, 0.9) * gleam * 0.75 + c_edge.rgb * rim * 0.4;
		col = mix(col, c_edge.rgb, smoothstep(0.8, 1.0, UV.y) * 0.4);
	} else if (part < 3.5) {
		// The eye: a slit in a burning ball.
		col = mix(c_eye.rgb, vec3(1.0, 0.93, 0.85), pow(max(dot(n, view), 0.0), 3.0) * 0.55) * (0.9 + 0.35 * glow);
		light = 1.0;
	} else if (part < 4.5) {
		col = c_gold.rgb * (0.3 + 0.62 * band) * vec3(1.0, 0.94, 0.86) + vec3(1.0, 0.95, 0.75) * gleam * 1.1 + c_gold.rgb * rim * 0.5;
	} else if (part < 5.5) {
		col = mix(c_eye.rgb * (0.3 + 0.35 * band), vec3(1.0), gleam * 0.7) + c_eye.rgb * rim * 0.8 * (0.5 + 0.5 * glow);
		light = 0.7;
	} else {
		col = c_black.rgb * (1.4 + band) + c_sheen.rgb * rim * 0.5 + vec3(0.5, 0.45, 0.6) * gleam * 0.25;
	}
	// Its shadow: nothing but black and lit edges, the back of every feather gone to smoke.
	float eat = fbm2(v_rest.xz * 1.9 + vec2(0.0, now.w * 1.6) + v_rest.y);
	if (shade > 0.001) {
		vec3 dark = c_black.rgb * 0.45 + c_fire.rgb * (light * 0.85 + rim * 0.35);
		if (part > 2.5 && part < 3.5) {
			dark = col;
		}
		col = mix(col, dark, shade);
	}
	float burn = gone * 1.25;
	if (burn > 0.001) {
		float d = eat * 0.8 + 0.2 * (UV.y) - (burn - 0.12);
		if (d < 0.0) {
			discard;
		}
		float hot = 1.0 - smoothstep(0.0, 0.13, d);
		col = mix(col, mix(c_fire.rgb, vec3(0.93, 0.85, 1.0), hot * hot * 0.6), hot * step(0.01, gone));
	}
	ALBEDO = col;
}
