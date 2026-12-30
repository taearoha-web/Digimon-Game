shader_type spatial;
// Black fire along the hem of the giant raven's wings and tail (and of the lord's own wings in
// its form): a near-black heart, a violet lip where the flame tears, streaming with the wind.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "chatur_raven.gdshaderinc"
uniform vec4 c_black : source_color = vec4(0.05, 0.02, 0.09, 1.0);
uniform vec4 c_fire : source_color = vec4(0.62, 0.3, 1.0, 1.0);
uniform vec4 c_pale : source_color = vec4(0.93, 0.82, 1.0, 1.0);
uniform vec4 c_eye : source_color = vec4(1.0, 0.19, 0.31, 1.0);
uniform float strength = 1.0;
varying float v_seed;
varying float v_part;
varying vec2 v_uv;

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	float out_ = UV.y;
	// As far along its feather as the flame stands, so it bends with the blade under it.
	carry(p, n, COLOR, CUSTOM0, mix(0.78, 1.04, min(out_ * 2.5, 1.0)) + max(out_ - 0.4, 0.0) * 0.3, UV2.x, 0.9);
	float t = now.w;
	p += wind * out_ * out_ * UV2.y;
	p.y += (sin(t * 9.0 + UV.x * 23.0 - out_ * 5.0) * 0.16 + 0.12) * out_ * out_ * UV2.y;
	VERTEX = p;
	v_uv = UV;
	v_seed = UV2.x;
	v_part = COLOR.a * 255.0;
}

void fragment() {
	float out_ = v_uv.y;
	float t = now.w;
	if (v_part > 0.5) {
		// The eye's light drawn out behind it.
		float w = 1.0 - smoothstep(0.0, 1.0, abs(v_uv.x - 0.5) * 2.0);
		ALBEDO = mix(c_eye.rgb, vec3(1.0, 0.9, 0.9), w * (1.0 - out_) * 0.6);
		ALPHA = w * (1.0 - out_) * 0.85 * strength;
	} else {
		vec2 q = vec2(v_uv.x * 15.0 + v_seed * 7.0, out_ * 1.7 - t * 2.6);
		float f = fbm2(q) * 0.75 + noise2(vec2(v_uv.x * 38.0, out_ * 3.0 - t * 4.4)) * 0.35;
		float cut = mix(0.12, 0.98, pow(out_, 0.75)) + (1.0 - strength) * 0.7;
		float body = f - cut * 0.92;
		float a = smoothstep(0.0, 0.07, body);
		float lip = 1.0 - smoothstep(0.02, 0.17, body);
		vec3 col = mix(c_black.rgb, c_fire.rgb, lip);
		col = mix(col, c_pale.rgb, pow(lip, 4.0) * 0.45 * (1.0 - out_ * 0.6));
		ALBEDO = col;
		ALPHA = a * smoothstep(0.0, 0.1, out_) * mix(0.9, 1.0, lip) * min(strength * 1.5, 1.0);
	}
	if (ALPHA < 0.01) {
		discard;
	}
}
