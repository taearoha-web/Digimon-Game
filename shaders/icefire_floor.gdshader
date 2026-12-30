shader_type spatial;
// The ground of เหมันต์ปะทะอัคคี (combat/chatur_ult/_ice_fire.gd), one quad: the frost that
// spreads, the fire's glow over it, the two shock rings (blue ahead, orange behind) and the
// scorch they leave. "gather" > 0: the wind-up's ground, split into a blue and an orange half.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float now = 0.0;
uniform float show = 1.0;
uniform float burst = 99.0;
uniform float span = 15.0;
uniform float reach = 5.0;
uniform float gather = 0.0;
uniform vec4 fire = vec4(0.0, 30.0, 0.0, 0.0);
uniform vec4 deep : source_color = vec4(0.03, 0.22, 0.62, 1.0);
uniform vec4 blue : source_color = vec4(0.20, 0.62, 0.98, 1.0);
uniform vec4 pale : source_color = vec4(0.88, 0.98, 1.0, 1.0);
uniform vec4 soot : source_color = vec4(0.07, 0.03, 0.03, 1.0);
uniform vec4 ember : source_color = vec4(0.90, 0.16, 0.01, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.48, 0.05, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.90, 0.50, 1.0);
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec4 lay(vec4 under, vec3 c, float a) {
	a = clamp(a, 0.0, 1.0);
	float o = a + under.a * (1.0 - a);
	return vec4((c * a + under.rgb * under.a * (1.0 - a)) / max(o, 0.001), o);
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * span;
	float r = length(p);
	vec3 g = texture(grain, wp.xz * 0.085).rgb;
	vec3 f = texture(grain, wp.xz * 0.21 + 0.3).rgb;
	float vein = 1.0 - smoothstep(0.02, 0.10, f.r);
	float wide = 1.0 - smoothstep(0.02, 0.15, g.r);
	float ragged = r + (g.g - 0.5) * 2.6 + (f.g - 0.5) * 0.9;
	vec4 o = vec4(0.0);
	if (gather > 0.0) {
		// Blue to the left of the seam, orange to the right.
		float seam = p.x + (texture(grain, vec2(0.5, p.y * 0.12)).g - 0.5) * 0.9 + (f.g - 0.5) * 0.25;
		float disc = 1.0 - smoothstep(reach * gather * 0.72, reach * gather, ragged);
		float cold = smoothstep(0.03, -0.03, seam);
		vec3 ice = mix(mix(deep.rgb, blue.rgb, g.g * 1.2), pale.rgb, max(vein * 0.85, wide));
		float pulse = 0.6 + 0.4 * sin(now * 9.0 + g.g * 8.0);
		vec3 lava = mix(mix(soot.rgb, ember.rgb, smoothstep(0.35, 0.75, g.g)), mix(hot.rgb, core.rgb, wide * pulse), max(wide, vein * 0.7));
		o = vec4(mix(lava, ice, cold), disc * (0.78 + 0.2 * max(vein, wide)));
		float cut = 1.0 - smoothstep(0.03, 0.11, abs(seam));
		o = lay(o, vec3(1.0, 0.98, 0.9), cut * disc);
		float rim = smoothstep(reach * gather * 0.68, reach * gather * 0.78, ragged) * disc;
		o.rgb = mix(o.rgb, mix(core.rgb, pale.rgb, cold), rim * 0.7);
	} else {
		float t = now - burst;
		// Frost, then the fire's light on it.
		float grown = reach * 1.25 * (1.0 - pow(1.0 - clamp((now - 0.2) / 1.2, 0.0, 1.0), 2.0));
		float frost = 1.0 - smoothstep(grown * 0.62, grown, ragged);
		frost *= 1.0 - smoothstep(0.0, 0.25, t) * 0.75;
		frost *= 1.0 - smoothstep(0.9, 2.0, t);
		vec3 ice = mix(mix(deep.rgb, blue.rgb, 0.35 + g.g * 0.9), pale.rgb, max(vein * 0.8, wide * 0.6));
		o = vec4(ice, frost * (0.5 + 0.45 * max(vein, wide)));
		float d = length(fire.xyz - wp);
		float glow = fire.w * smoothstep(12.0, 1.0, d) * (1.0 - smoothstep(0.55, 0.95, r / span));
		o = lay(o, mix(hot.rgb, core.rgb, 0.35), glow * 0.5 * step(t, 0.0));
		if (t > 0.0) {
			// Scorched earth: glowing cracks that cool.
			float burnt = 1.0 - smoothstep(reach * 0.85, reach * 1.2, ragged);
			float cool = exp(-t * 0.8);
			o = lay(o, soot.rgb, burnt * 0.72 * (1.0 - smoothstep(1.2, 2.3, t)));
			o = lay(o, mix(ember.rgb, core.rgb, wide * cool), burnt * max(wide, vein * 0.6 * cool) * cool * 1.15);
			// Two rings race out: the cold one ahead, the fire after it.
			float a = 1.0 - exp(-t * 3.4);
			float b = 1.0 - exp(-max(t - 0.07, 0.0) * 2.9);
			float r1 = span * 0.95 * a;
			float r2 = span * 0.86 * b;
			float q = r + (f.g - 0.5) * 0.7;
			float back2 = smoothstep(r2 - 0.4 - 1.7 * (1.0 - b), r2, q) * (1.0 - smoothstep(r2, r2 + 0.25, q));
			float back1 = smoothstep(r1 - 0.35 - 1.6 * (1.0 - a), r1, q) * (1.0 - smoothstep(r1, r1 + 0.2, q));
			float gone = 1.0 - smoothstep(0.35, 0.95, t);
			o = lay(o, mix(hot.rgb, core.rgb, back2 * back2), smoothstep(0.12, 0.45, back2) * gone * 0.95);
			o = lay(o, mix(blue.rgb, pale.rgb, back1 * back1), back1 * gone * 0.95);
		}
	}
	ALBEDO = o.rgb;
	ALPHA = o.a * show;
}
