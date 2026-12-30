// The fire of หงส์เพลิงหมื่นดาบ as every piece of it is painted: the phoenix (fire_phoenix), its
// sword feathers (phoenix_sword), its flames on the field (phoenix_fire) and the cut (phoenix_cut).
uniform vec4 night : source_color = vec4(0.2, 0.012, 0.04, 1.0);
uniform vec4 crimson : source_color = vec4(0.58, 0.02, 0.07, 1.0);
uniform vec4 scarlet : source_color = vec4(0.9, 0.13, 0.06, 1.0);
uniform vec4 flame : source_color = vec4(1.0, 0.5, 0.08, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.96, 0.76, 1.0);

// Deep crimson at 0, through scarlet and flame, gold at 1.
vec3 heat(float t) {
	vec3 c = mix(night.rgb, crimson.rgb, smoothstep(0.0, 0.3, t));
	c = mix(c, scarlet.rgb, smoothstep(0.32, 0.6, t));
	c = mix(c, flame.rgb, smoothstep(0.58, 0.82, t));
	return mix(c, gold.rgb, smoothstep(0.8, 1.0, t));
}

// Smooth noise, 0..1.
float dust(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1137));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.y);
}

float grain(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dust(i), dust(i + vec2(1.0, 0.0)), f.x), mix(dust(i + vec2(0.0, 1.0)), dust(i + vec2(1.0, 1.0)), f.x), f.y);
}
