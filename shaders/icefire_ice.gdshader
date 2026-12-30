shader_type spatial;
// The mountain of ice of เหมันต์ปะทะอัคคี (combat/chatur_ult/_ice_fire.gd): one MultiMesh of
// cut spires, drawn from the far side to the near one. Every facet is flat (its normal comes
// from the pixels), deep blue inside with lit edges; two layers of cracks slide behind the
// surface as the eye moves, bent by the facet they are seen through; the falling fire lights
// each facet by itself, and in the end burns in the cracks.
// INSTANCE_CUSTOM: born (seconds), how much it narrows upwards, its seed, -.
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
#include "see_hero.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float now = 0.0;
uniform float show = 1.0;
// The fire: where it is (world), how strong.
uniform vec4 fire = vec4(0.0, 30.0, 0.0, 0.0);
// How far the fire has run through its cracks.
uniform float split = 0.0;
uniform float burst = 99.0;
uniform vec4 deep : source_color = vec4(0.012, 0.12, 0.42, 1.0);
uniform vec4 blue : source_color = vec4(0.10, 0.46, 0.90, 1.0);
uniform vec4 pale : source_color = vec4(0.62, 0.90, 1.0, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.42, 0.06, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.86, 0.45, 1.0);
varying vec3 wp;
varying vec3 edges;
varying float tall;
varying flat float seed;

void vertex() {
	float age = now - INSTANCE_CUSTOM.x;
	float k = clamp(age / 0.2, 0.0, 1.0);
	float g = age <= 0.0 ? 0.0 : (1.0 - pow(1.0 - k, 3.0)) * (1.0 + 0.1 * sin(clamp(age / 0.34, 0.0, 1.0) * PI));
	g *= 1.0 - smoothstep(burst, burst + 0.1, now);
	vec3 p = VERTEX;
	tall = clamp(p.y, 0.0, 1.0);
	p.xz *= 1.0 - 0.6 * tall * INSTANCE_CUSTOM.y;
	p.xz *= 0.45 + 0.55 * g;
	p.y *= g;
	VERTEX = g <= 0.001 ? vec3(0.0) : p;
	seed = INSTANCE_CUSTOM.z;
	edges = vec3(UV, UV2.x);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (hides_hero(VERTEX, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	n *= sign(dot(n, VIEW) + 0.0001);
	mat3 back = mat3(INV_VIEW_MATRIX);
	vec3 wn = normalize(back * n);
	vec3 wv = normalize(back * VIEW);
	float rim = pow(1.0 - clamp(dot(wn, wv), 0.0, 1.0), 2.2);
	// The cut edges: a thin bright line and a soft bevel beside it.
	float lo = min(edges.x, min(edges.y, edges.z));
	vec3 px = max(fwidth(edges), vec3(0.0001));
	vec3 l3 = smoothstep(px * 0.5, px * 1.9, edges);
	float line = 1.0 - min(l3.x, min(l3.y, l3.z));
	// Small and far pieces keep their shape without a net of lines over them.
	line *= 1.0 - smoothstep(0.05, 0.22, min(px.x, min(px.y, px.z))) * 0.75;
	float bevel = 1.0 - smoothstep(0.0, 0.16, lo);
	// What lies inside, seen through this facet.
	vec3 side = normalize(cross(wn, vec3(0.31, 0.95, 0.02)));
	vec3 rise = cross(wn, side);
	vec3 bend = refract(-wv, wn, 0.72);
	vec3 p1 = wp + bend * 0.35 + seed * 3.1;
	vec3 p2 = wp + bend * 1.5 + seed * 7.7;
	vec3 t1 = texture(grain, vec2(dot(p1, side), dot(p1, rise)) * 0.21).rgb;
	vec3 t2 = texture(grain, vec2(dot(p2, side), dot(p2, rise)) * 0.13).rgb;
	float crack = 1.0 - smoothstep(0.02, 0.11, t1.r);
	float far_crack = 1.0 - smoothstep(0.02, 0.13, t2.r);
	// Daylight from the right of the picture (the fire comes from the left), facet by facet.
	vec3 sun = normalize(back * vec3(0.72, 0.52, 0.30));
	float lit = dot(wn, sun) * 0.5 + 0.5;
	vec3 mirror = reflect(-wv, wn);
	float sky = smoothstep(0.15, 0.95, mirror.y);
	vec3 col = mix(deep.rgb, blue.rgb, clamp(smoothstep(0.42, 0.86, lit) * 0.9 + t2.g * 0.3 - 0.12, 0.0, 1.0));
	col = mix(col, blue.rgb, far_crack * 0.45);
	col = mix(col, pale.rgb, sky * 0.25 + smoothstep(0.76, 0.98, lit) * 0.62);
	col = mix(col, mix(blue.rgb, pale.rgb, 0.25 + 0.75 * lit), crack * 0.5 + bevel * 0.28 + rim * 0.4);
	// Rime towards the tips, darkness at the heart of the foot.
	col = mix(col, pale.rgb, tall * tall * 0.42 * (0.35 + lit));
	col = mix(col, deep.rgb, (1.0 - tall) * (1.0 - lit) * 0.45);
	col = mix(col, mix(pale.rgb, vec3(1.0), smoothstep(0.45, 0.8, lit)), line * (0.22 + 0.6 * smoothstep(0.45, 0.85, lit)));
	col = mix(col, vec3(1.0), pow(max(dot(mirror, sun), 0.0), 34.0) * 0.8);
	// A slow glitter in the cold.
	float glit = smoothstep(0.93, 1.0, texture(grain, vec2(dot(wp, side), dot(wp, rise)) * 0.9 + seed).b * (0.6 + 0.4 * sin(now * 2.6 + t1.b * 40.0 + seed * 9.0)));
	col += vec3(0.8, 0.95, 1.0) * glit * 0.6;
	// The fire's light, each facet its own; the edges and the cracks catch it first.
	vec3 to = fire.xyz - wp;
	float d = length(to);
	to /= max(d, 0.01);
	float near = fire.w * 60.0 / (60.0 + d * d);
	float face = max(dot(wn, to), 0.0);
	float warm = near * (smoothstep(0.16, 0.72, face) * 1.05 + 0.01 + 0.3 * (line + crack) * step(0.02, near));
	warm += near * pow(max(dot(-wv, to), 0.0), 5.0) * 0.5;
	col = mix(col, hot.rgb * (0.8 + 0.5 * face), clamp(warm, 0.0, 0.92));
	col += core.rgb * near * pow(max(dot(mirror, to), 0.0), 14.0) * 1.1;
	// The break: fire runs in the cracks.
	float run = smoothstep(0.0, 1.0, split * 1.6 - t2.g * 0.6);
	float vein = max(1.0 - smoothstep(0.02, 0.06 + 0.16 * split, t1.r), (1.0 - smoothstep(0.02, 0.05 + 0.2 * split, t2.r)) * 0.8);
	col = mix(col, mix(hot.rgb, core.rgb, vein * vein), max(vein, line * 0.6) * run);
	ALBEDO = col;
	float a = mix(0.72, 0.98, clamp(max(rim, max(line, crack * 0.5)) + sky * 0.25 + tall * tall * 0.55, 0.0, 1.0));
	a = mix(a, 1.0, clamp(max(warm * 0.4, vein * run), 0.0, 1.0));
	ALPHA = a * show;
}
