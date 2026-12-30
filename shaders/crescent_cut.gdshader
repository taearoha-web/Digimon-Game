shader_type spatial;
// Where a crescent blade passes a foe (combat/chatur_ult/_crescent_dance.gd): one clean cut, a
// four-pointed spark, a few chips of light along it. A MultiMesh of cards, one draw.
// INSTANCE_CUSTOM: x the clock it lands at, y its slant (radians on the screen), z half its
// length (m), w 1 for the last cut (a second one crosses it).
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_premul_alpha, shadows_disabled, fog_disabled;
uniform float clock = 0.0;
uniform float fade = 1.0;
uniform vec4 moonlight : source_color = vec4(0.42, 0.76, 1.0, 1.0);
uniform vec4 deep : source_color = vec4(0.12, 0.24, 0.75, 1.0);
varying flat vec4 v_c;

void vertex() {
	float t = clock - INSTANCE_CUSTOM.x;
	v_c = vec4(t, INSTANCE_CUSTOM.y, INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.w);
	float on = step(0.0, t) * step(t, 0.55);
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 w = at + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * INSTANCE_CUSTOM.z * 1.25 * on;
	MODELVIEW_MATRIX = VIEW_MATRIX;
	VERTEX = w;
}

// One cut along x: a lens that is drawn from one end to the other, then parts and thins.
vec2 cut(vec2 p, float t, float px) {
	float head = -1.0 + 2.2 * clamp(t / 0.09, 0.0, 1.0);
	float body = 0.085 * (1.0 - p.x * p.x) * (1.0 - smoothstep(0.1, 0.42, t));
	float d = abs(p.y + 0.05 * p.x * p.x - 0.02);
	float on = step(p.x, head) * step(abs(p.x), 1.0);
	float core = (1.0 - smoothstep(body * 0.45 - px, body * 0.45 + px, d)) * on * step(0.004, body);
	float hem = (1.0 - smoothstep(body, body + 0.05 + px, d)) * on * smoothstep(0.0, 0.03, body);
	return vec2(core, hem);
}

void fragment() {
	float t = v_c.x;
	vec2 p = (UV * 2.0 - 1.0) * 1.25;
	p.y = -p.y;
	float c = cos(v_c.y);
	float s = sin(v_c.y);
	vec2 q = vec2(p.x * c + p.y * s, -p.x * s + p.y * c);
	float px = max(fwidth(p.x), 0.002);
	vec2 one = cut(q, t, px);
	if (v_c.w > 0.5) {
		vec2 two = cut(vec2(q.x * 0.34 - q.y * 0.94, q.x * 0.94 + q.y * 0.34), t - 0.07, px) * step(0.07, t);
		one = max(one, two);
	}
	// The spark in the middle.
	float k = clamp(t / 0.26, 0.0, 1.0);
	float size = 0.5 * sin(sqrt(k) * 3.1416);
	vec2 g = abs(p) / max(size, 0.001);
	float star = 1.0 - smoothstep(0.0, 1.0, pow(g.x, 0.5) + pow(g.y, 0.5));
	star *= step(k, 0.999);
	// Chips thrown along the cut.
	float chips = 0.0;
	float f = 1.0 - exp(-t * 7.0);
	for (int i = 0; i < 5; i++) {
		float e = float(i);
		vec2 to = vec2(0.35 + 0.75 * fract(e * 0.618 + v_c.y), (fract(e * 0.37 + v_c.y * 3.0) - 0.5) * 1.1 - 0.35 * t);
		vec2 o = abs(q - to * f);
		chips = max(chips, 1.0 - smoothstep(0.028, 0.028 + px, (o.x + o.y) / max(1.0 - t / 0.5, 0.05)));
	}
	float white = max(one.x, max(smoothstep(0.35, 0.7, star), chips));
	float blue = max(one.y, star);
	float a = clamp(max(white, blue * 0.8), 0.0, 1.0) * fade;
	if (a < 0.004) discard;
	// The last cut is the great moon's: night blue with a gold heart.
	vec3 heart = mix(vec3(1.0), vec3(1.0, 0.72, 0.28), v_c.w);
	ALBEDO = mix(mix(deep.rgb, moonlight.rgb, blue * (1.0 - 0.75 * v_c.w)), heart, white) * a;
	ALPHA = a * 0.9;
}
