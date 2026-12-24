shader_type spatial;
// The power round an enhanced hero (EnhanceFx.body_glow, from +7, the armour's step): one card
// behind the body burning in the outfit's colour. White-hot against the outline, solid colour
// outside it, tongues streaming upwards; a close steady light at +7, a tall blaze at +15.
// The body and all it wears stand before it. Made to be read from the play camera in full
// daylight. Animated from TIME, one draw, no script runs per frame.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"
#include "res://shaders/enhance_hot.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0, 0.8, 0.3, 1.0);
// 0 at +7 .. 1 at +15.
uniform float level = 0.5;
// 0: the crowd's cheap dress (one noise less).
uniform float rich = 1.0;

varying vec2 v_p;

void vertex() {
	vec2 off = (UV - 0.5) * UV2;
	v_p = off + vec2(0.0, VERTEX.y);
	vec3 v = g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.0, true);
	// Behind the hero, the more so the higher up (the ground keeps clear of its foot): only
	// the depth moves, never the picture.
	float s = length(MODEL_MATRIX[1].xyz);
	float behind = 0.5 * v_p.y * s;
	vec4 c = PROJECTION_MATRIX * vec4(v, 1.0);
	vec4 b = PROJECTION_MATRIX * vec4(v * (1.0 + behind / length(v)), 1.0);
	c.z = b.z / b.w * c.w;
	POSITION = c;
}

void fragment() {
	vec2 p = v_p;
	// The whole blaze sways, more so higher up.
	p.x += 0.07 * sin(p.y * 2.6 - TIME * 3.0) * smoothstep(0.6, 2.8, p.y);
	float d = max(g_body(p * vec2(0.84, 0.95)), 0.0);
	// A drop of light: close at the sides, drawn out to a point over the head.
	vec2 from = p - vec2(0.0, 1.05);
	float up = smoothstep(-0.1, 1.0, from.y / (length(from) + 0.05));
	float reach = mix(0.25, 0.62, level) * mix(0.8, 1.45 + 1.05 * level, up * up);
	// Eaten into tongues by a flow running up through it.
	float n = g_noise(vec2(p.x * 2.6 + 7.0, p.y * 1.5 - TIME * 2.1));
	if (rich > 0.5) {
		n = n * 0.62 + g_noise(vec2(p.x * 5.6 + n * 1.4, p.y * 3.0 - TIME * 3.6)) * 0.38;
	}
	float heat = 1.0 - d / reach;
	float eaten = (1.0 - n) * smoothstep(0.02, 0.35, d) * mix(0.35, 1.0, level);
	heat = heat * 1.25 - eaten * 0.8;
	float body = smoothstep(0.0, 0.34, heat);
	// The light it throws round itself.
	float air = exp(-d * mix(4.6, 2.5, level)) * mix(0.3, 0.42, level);
	vec2 edge = smoothstep(vec2(0.5), vec2(0.4), abs(UV - 0.5));
	float a = (max(body * mix(0.7, 0.92, level), air)) * edge.x * edge.y * smoothstep(-0.12, 0.25, p.y);
	a *= 0.94 + 0.06 * sin(TIME * 1.6);
	if (a <= 0.004) {
		discard;
	}
	float core = smoothstep(0.5, 1.15, heat);
	vec3 col = e_hot(color.rgb, 0.1 * body + 0.5 * core);
	ALBEDO = col * a;
	ALPHA = a * 0.86;
}
