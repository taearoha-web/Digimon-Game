shader_type spatial;
// The splinters the last moon breaks into (combat/chatur_ult/_crescent_dance.gd): little
// crescents of night and silver, edged with gold, thrown up and out, that fall back to the
// ground and go out. One draw. VERTEX: a card (-1..1); UV2: x its seed, y which of the many.
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "crescent_dance.gdshaderinc"
#include "crescent_face.gdshaderinc"
uniform float life = 1.5;
varying float on;
varying flat float tone;

void vertex() {
	float seed = UV2.x;
	float t = max(clock - fall.y, 0.0);
	float mine = life * (0.65 + 0.35 * fract(seed * 7.3));
	float k = clamp(t / mine, 0.0, 1.0);
	float a = UV2.y * 2.39996;
	vec3 e1 = normalize(cross(vec3(0.0, 1.0, 0.0), eye));
	vec3 e2 = cross(eye, e1);
	// Up and out, and down again: where it comes to earth it stays.
	float rise = 3.5 + 5.5 * fract(seed * 5.9);
	float lands = rise / 8.0;
	float air = min(t, lands);
	float far = great * (0.35 + 0.65 * sqrt(fract(seed * 13.7))) + (3.0 + 5.5 * fract(seed * 3.1)) * (1.0 - exp(-air * 2.6)) * 1.35;
	vec3 p = vec3(cos(a) * far, 0.2 + rise * air - 8.0 * air * air, sin(a) * far);
	float spin = seed * 40.0 + air * (5.0 + 9.0 * fract(seed * 17.0)) * (fract(seed * 31.0) > 0.5 ? 1.0 : -1.0);
	float flip = 0.3 + 0.7 * abs(cos(spin * 0.8));
	float size = (0.2 + 0.34 * fract(seed * 23.0) * fract(seed * 41.0)) * (1.0 - 0.5 * smoothstep(0.6, 1.0, k));
	vec2 q = vec2(VERTEX.x * flip, VERTEX.y) * size;
	q = vec2(q.x * cos(spin) - q.y * sin(spin), q.x * sin(spin) + q.y * cos(spin));
	VERTEX = p + e1 * q.x + e2 * q.y;
	on = step(0.0001, t) * (1.0 - smoothstep(0.65, 1.0, k)) * fade;
	tone = fract(seed * 29.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	// A crescent: within one circle, out of another.
	float d = min(0.94 - length(p), length(p - vec2(0.42, 0.0)) - 0.72);
	float w = max(fwidth(d), 0.01);
	float a = smoothstep(0.0, w * 1.5, d) * on;
	if (a < 0.004) discard;
	vec3 col = mix(vec3(0.1, 0.22, 0.75), SEA_SILVER, step(0.45, tone));
	col = mix(col, vec3(0.9, 0.95, 1.0), smoothstep(0.12, 0.2, d) * 0.5);
	col = mix(col, MOON_GOLD, smoothstep(0.0, w, 0.1 - (length(p - vec2(0.42, 0.0)) - 0.72)));
	col = mix(col, NIGHT_DEEP, 1.0 - smoothstep(0.03, 0.05 + w, d));
	ALBEDO = col * a;
	ALPHA = a;
}
