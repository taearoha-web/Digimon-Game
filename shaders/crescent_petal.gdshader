shader_type spatial;
// The petals of light the last moon bursts into (combat/chatur_ult/_crescent_dance.gd), one
// draw. VERTEX: a card (-1..1); UV2: x its seed, y which of the many; UV 0..1.
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "crescent_dance.gdshaderinc"
uniform float burst = 8.35;
uniform float life = 1.7;
uniform vec4 silver : source_color = vec4(0.94, 0.97, 1.0, 1.0);
uniform vec4 moonlight : source_color = vec4(0.5, 0.83, 1.0, 1.0);
uniform vec4 blush : source_color = vec4(0.8, 0.78, 1.0, 1.0);
varying float on;
varying flat float tone;

void vertex() {
	float seed = UV2.x;
	float t = max(clock - burst, 0.0);
	float k = clamp(t / (life * (0.75 + 0.25 * fract(seed * 7.3))), 0.0, 1.0);
	float a = UV2.y * 2.39996;
	float r = sqrt(fract(seed * 13.7)) * DISC;
	vec3 e1 = normalize(cross(vec3(0.0, 1.0, 0.0), eye));
	vec3 e2 = cross(eye, e1);
	vec3 d = e1 * cos(a) + e2 * sin(a);
	// Loosed outwards, then down, turning about the head like a slow skirt.
	float far = 1.0 - exp(-t * 3.2);
	vec3 p = vec3(0.0, HEAD_UP, 0.0) + d * (r * (0.6 + 0.4 * far) + far * (0.9 + 1.5 * fract(seed * 3.1)));
	p.y -= 1.25 * t * t * (0.55 + 0.45 * fract(seed * 5.9));
	float turn = 0.9 * k * (0.6 + fract(seed * 11.3));
	p.xz = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p.xz;
	p += (e1 * sin(t * 4.0 + seed * 40.0) + e2 * cos(t * 3.1 + seed * 30.0)) * 0.12 * k;
	float spin = seed * 40.0 + t * (2.0 + 3.0 * fract(seed * 17.0));
	float flip = 0.35 + 0.65 * abs(cos(spin * 1.3));
	float size = 0.26 + 0.16 * fract(seed * 23.0);
	vec2 q = vec2(VERTEX.x * 0.75 * flip, VERTEX.y) * size;
	q = vec2(q.x * cos(spin) - q.y * sin(spin), q.x * sin(spin) + q.y * cos(spin));
	VERTEX = p + e1 * q.x + e2 * q.y;
	on = step(0.0001, t) * (1.0 - smoothstep(0.6, 1.0, k)) * fade;
	tone = fract(seed * 29.0);
}

void fragment() {
	float y = 1.0 - UV.y;
	float half_ = 1.75 * sqrt(max(y, 0.0)) * pow(max(1.0 - y, 0.0), 0.65);
	float d = half_ - abs(UV.x * 2.0 - 1.0);
	float w = max(fwidth(d), 0.01);
	float a = smoothstep(0.0, w * 1.5, d) * on;
	if (a < 0.004) discard;
	vec3 col = mix(mix(moonlight.rgb, blush.rgb, tone), silver.rgb, smoothstep(0.1, 0.7, d));
	// A blue hem, so it reads against a bright sky, and a white heart line.
	col = mix(col, vec3(0.22, 0.42, 0.95), 1.0 - smoothstep(0.02, 0.14 + w, d));
	col = mix(col, vec3(1.0), (1.0 - smoothstep(0.03, 0.05 + w, abs(UV.x * 2.0 - 1.0))) * 0.8);
	ALBEDO = col * a * 1.2;
	ALPHA = a * 0.95;
}
