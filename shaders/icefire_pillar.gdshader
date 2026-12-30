shader_type spatial;
// Fire and ice wound into one pillar (combat/chatur_ult/_ice_fire.gd): an open column whose
// two strands climb it as a spiral, one of flame, one of frost. UV.x round it, UV.y up it.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "see_hero.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float now = 0.0;
uniform float show = 1.0;
uniform float from = 99.0;
uniform float lasts = 1.5;
uniform vec4 deep : source_color = vec4(0.03, 0.25, 0.75, 1.0);
uniform vec4 blue : source_color = vec4(0.24, 0.70, 1.0, 1.0);
uniform vec4 pale : source_color = vec4(0.90, 0.99, 1.0, 1.0);
uniform vec4 ember : source_color = vec4(0.90, 0.13, 0.01, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.48, 0.04, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.92, 0.50, 1.0);

void vertex() {
	float t = max(now - from, 0.0);
	float up = 1.0 - pow(1.0 - clamp(t / 0.35, 0.0, 1.0), 3.0);
	float v = UV.y;
	// Thrown wide at first, then drawn together as it climbs, open at the foot and the crown.
	float slim = 0.55 + 0.75 * pow(v, 1.5) + 0.75 * pow(1.0 - v, 5.0);
	float flung = 1.0 + 1.5 * exp(-t * 7.0);
	VERTEX.xz *= slim * flung * (1.0 + 0.4 * smoothstep(0.35 * lasts, lasts, t)) * (1.0 + 0.09 * sin(v * 9.0 - now * 9.0 + sin(UV.x * TAU) * 1.5));
	VERTEX.y *= up;
	if (now <= from || now > from + lasts) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	if (hides_hero(VERTEX, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
	float t = max(now - from, 0.0);
	float v = UV.y;
	float turn = UV.x + v * 1.35 - now * 0.95;
	float wave = sin(turn * TAU);
	vec2 uv = vec2(turn * 2.0, v * 1.4 - now * 1.5);
	float n = texture(grain, uv * vec2(0.5, 0.5)).g * 0.6 + texture(grain, uv * vec2(1.5, 1.0)).g * 0.4;
	float cut = 1.0 - smoothstep(0.02, 0.12, texture(grain, vec2(turn * 1.1, v * 0.9 - now * 0.5)).r);
	float strand = abs(wave);
	float gate = 0.30 + 0.35 * smoothstep(0.35 * lasts, lasts, t) + 0.28 * smoothstep(0.55, 1.0, v);
	float body = smoothstep(gate, gate + 0.16, n * 0.75 + strand * 0.45 - 0.08);
	float heat = clamp((n - 0.28) * 1.6 + strand * 0.35, 0.0, 1.0);
	vec3 fire = mix(ember.rgb, mix(hot.rgb, core.rgb, smoothstep(0.62, 1.0, heat)), smoothstep(0.15, 0.5, heat));
	vec3 ice = mix(deep.rgb, mix(blue.rgb, pale.rgb, smoothstep(0.6, 1.0, heat)), smoothstep(0.12, 0.5, heat));
	ice = mix(ice, pale.rgb, cut * 0.8);
	ALBEDO = wave > 0.0 ? fire : ice;
	ALPHA = body * smoothstep(0.0, 0.22, strand) * 0.9 * (1.0 - smoothstep(0.8, 1.0, v)) * (1.0 - smoothstep(0.6 * lasts, lasts, t)) * show;
}
