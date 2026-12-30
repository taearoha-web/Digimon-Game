shader_type spatial;
// The gold leaf the hand of ฝ่ามือสวรรค์ crumbles into (combat/chatur_ult/_heaven_palm.gd): cards
// that sit on its skin, bent with it, and come off just where the skin burns away.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "heaven_palm.gdshaderinc"
// Seconds since it began to crumble, and how long that takes.
uniform float since = 0.0;
uniform float spell = 0.8;
uniform vec4 heart = vec4(0.0, 0.72, -0.32, 0.7);
uniform vec4 gold : source_color = vec4(1.0, 0.74, 0.24, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.98, 0.86, 1.0);
uniform vec4 amber : source_color = vec4(0.80, 0.40, 0.06, 1.0);
uniform float fade = 1.0;
varying float shine;
varying float left;

void vertex() {
	float a = UV2.x;
	float b = UV2.y;
	// The skin's own rule (heaven_palm.gdshader: gone), turned round.
	float free = clamp((1.24 - (VERTEX.y + 0.9) / 3.4 * 0.62 - a * 0.5) / 1.35, 0.0, 1.0) * spell;
	float t = since - free;
	float life = 0.9 + 0.9 * b;
	vec3 n = NORMAL;
	vec3 at = hold(VERTEX, n, COLOR);
	vec3 w = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
	vec3 hub = (MODEL_MATRIX * vec4(heart.xyz, 1.0)).xyz;
	vec3 go = normalize(w - hub + vec3(0.0, 0.8, 0.0)) * (3.5 + 6.0 * a) + vec3(0.0, 2.2 + 2.0 * b, 0.0);
	float ht = max(t, 0.0);
	w += go * (1.0 - exp(-2.2 * ht)) / 2.2;
	w += vec3(sin(ht * 3.1 + a * 40.0), 0.0, cos(ht * 2.7 + b * 40.0)) * 0.5 * ht;
	w.y -= 1.5 * ht * ht;
	float q = clamp(ht / life, 0.0, 1.0);
	float size = (0.13 + 0.25 * b * b) * step(0.0, t) * smoothstep(0.0, 0.08, ht) * (1.0 - q * q);
	float r = a * 60.0 + ht * (5.0 + 7.0 * b);
	float f = ht * (6.0 + 8.0 * a) + b * 9.0;
	vec2 c = vec2(UV.x * cos(f), UV.y * 1.5);
	c = vec2(c.x * cos(r) - c.y * sin(r), c.x * sin(r) + c.y * cos(r));
	shine = abs(sin(f));
	left = 1.0 - q;
	vec3 v = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	VERTEX = v + vec3(c, 0.0) * size;
}

void fragment() {
	float d = abs(UV.x) + abs(UV.y);
	if (d > 1.0) {
		discard;
	}
	vec3 col = mix(amber.rgb, gold.rgb, smoothstep(0.1, 0.55, shine));
	col = mix(col, pale.rgb, max(smoothstep(0.7, 0.98, shine), smoothstep(0.7, 0.9, left) * 0.8));
	ALBEDO = col;
	ALPHA = fade * smoothstep(0.0, 0.25, left);
}
