shader_type spatial;
// Painted strokes of the arcane classes' regular skills (combat/skill_art/_arcana.gd):
// slashes, beams, ribbons and trails on a strip whose UV.x runs along it (0..1) and UV.y
// across it. Solid cartoon bands (a dark ink edge, a body, a bright core) with dry-brush
// streaks at the tail, swept on (draw) and wiped off after it (hold, wipe).
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
#include "god_arcane.gdshaderinc"
uniform vec4 c_core : source_color = vec4(1.0);
uniform vec4 c_body : source_color = vec4(0.6, 0.4, 1.0, 1.0);
uniform vec4 c_edge : source_color = vec4(0.1, 0.0, 0.2, 1.0);
// 0 a blade's stroke (bright towards UV.y 1, brushed out towards 0), 1 a beam (bright in the middle).
uniform float beam = 0.0;
uniform float core = 0.3;
uniform float ink = 0.12;
uniform float brush = 0.5;
uniform float draw = 0.1;
uniform float hold = 0.12;
uniform float wipe = 0.25;
uniform float run = 6.0;
uniform vec2 streaks = vec2(3.0, 9.0);
varying vec3 kol;

float ink_hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ink_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(ink_hash(i), ink_hash(i + vec2(1.0, 0.0)), u.x), mix(ink_hash(i + vec2(0.0, 1.0)), ink_hash(i + vec2(1.0)), u.x), u.y);
}

void vertex() {
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	god_move(v, n, vec4(COLOR.rgb, 0.0), UV2, vec4(0.0), vec4(0.0));
	VERTEX = v;
	kol = COLOR.rgb;
}

void fragment() {
	float lt = max(0.0, age - t0 - COLOR.a);
	float front = lt / max(draw, 0.001);
	float back = (lt - hold) / max(wipe, 0.001);
	float x = UV.x;
	float y = UV.y;
	float n = ink_noise(vec2(x * streaks.x - age * run * 0.3, y * streaks.y));
	float on = step(x, front) * step(back + (n - 0.5) * 0.5 * step(0.001, back), x);
	float d;
	float a;
	if (beam > 0.5) {
		float across = abs(y - 0.5) * 2.0;
		float ragged = (ink_noise(vec2(x * streaks.x * 2.0 - age * run, y * 2.0)) - 0.5) * brush * 0.3;
		d = 1.0 - across + ragged;
		a = smoothstep(0.0, 0.03, d);
		vec3 col = mix(c_edge.rgb, c_body.rgb * kol, smoothstep(ink, ink + 0.05, d));
		col = mix(col, c_core.rgb, smoothstep(1.0 - core, 1.0 - core + 0.08, d));
		ALBEDO = col;
	} else {
		float lead = 1.0 - y;
		// The trailing side breaks into bristles.
		float cut = smoothstep(0.0, 0.04, y - n * brush * (0.35 + 0.65 * (1.0 - x)));
		a = cut;
		vec3 col = mix(c_edge.rgb, c_body.rgb * kol, smoothstep(ink, ink + 0.04, y - n * brush * 0.7));
		col = mix(col, c_core.rgb, smoothstep(1.0 - core - 0.05, 1.0 - core, y));
		col = mix(col, c_edge.rgb, smoothstep(1.0 - ink * 0.5 - 0.02, 1.0 - ink * 0.5, y));
		ALBEDO = col;
	}
	a *= on * mix(c_edge.a, c_body.a, smoothstep(0.0, 0.3, y)) * fade;
	if (a < 0.02) discard;
	ALPHA = a;
}
