shader_type spatial;
// Two lights of the summoned nine-tailed fox (FoxSummonFx), each one card that faces the camera:
//   mode 0  its little blood moon: a full crimson disc with dark seas, a burning rim and a
//           still halo; it rises over the fox, whitens as it strikes and tears apart
//   mode 1  the light standing in its gate: foxfire turning inwards
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
uniform int mode = 0;
// Seconds it takes to rise, the second it strikes (it is gone `leave` later).
uniform float rise = 1.0;
uniform float land = 1.6;
uniform float leave = 0.7;
varying vec2 v_uv;

void vertex() {
	v_uv = UV * 2.0 - 1.0;
	if (mode == 0) {
		float k = clamp(age / rise, 0.0, 1.0);
		float grow = 1.0 + 1.9 * pow(k - 1.0, 3.0) + 0.9 * pow(k - 1.0, 2.0);
		float gone = clamp((age - land) / leave, 0.0, 1.0);
		float size = length(MODEL_MATRIX[0].xyz) * grow * (1.0 + 0.35 * gone);
		vec3 c = MODEL_MATRIX[3].xyz - vec3(0.0, (1.0 - k) * (1.0 - k) * size * 1.6, 0.0);
		vec3 w = c + (INV_VIEW_MATRIX[0].xyz * v_uv.x + INV_VIEW_MATRIX[1].xyz * v_uv.y) * size;
		VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	}
}

void fragment() {
	vec2 uv = v_uv;
	float r = length(uv);
	vec3 col = vec3(1.0);
	float a = 0.0;
	if (mode == 0) {
		float gone = clamp((age - land) / leave, 0.0, 1.0);
		float hot = smoothstep(land - 0.35, land, age);
		float d = r / 0.66;
		float n = texture(grain, uv * 0.42 + vec2(0.37, 0.12)).r;
		float n2 = texture(grain, uv * 0.95 + vec2(0.1, 0.62)).b;
		// The disc: wine at its limb, crimson, an ember glow where the light falls.
		float ball = sqrt(max(1.0 - d * d, 0.0));
		float lit = clamp(0.24 + 0.62 * ball + 0.26 * dot(uv, normalize(vec2(-0.5, 0.8))), 0.0, 1.0);
		col = mix(vec3(0.36, 0.0, 0.07), vec3(0.88, 0.06, 0.10), smoothstep(0.12, 0.62, lit));
		col = mix(col, vec3(1.0, 0.36, 0.20), smoothstep(0.66, 1.0, lit));
		float sea = smoothstep(0.50, 0.60, n) * 0.62 + smoothstep(0.55, 0.62, n2) * 0.2;
		col = mix(col, vec3(0.42, 0.0, 0.08), sea * ball);
		col = mix(col, vec3(1.0, 0.86, 0.66), smoothstep(0.90, 0.965, d));
		col = mix(col, vec3(1.0, 0.93, 0.82), hot * (0.35 + 0.5 * ball));
		float disc = 1.0 - smoothstep(0.985, 1.0, d);
		// It tears from its middle as it strikes.
		disc *= 1.0 - smoothstep(0.0, 0.12, gone * 1.35 - n * 0.9 - d * 0.25);
		float ang = atan(uv.y, uv.x);
		float ray = 0.55 + 0.45 * sin(ang * 13.0 + sin(ang * 5.0) * 1.3);
		float halo = pow(clamp(1.0 - (r - 0.66) / 0.34, 0.0, 1.0), 2.2) * (0.34 + 0.22 * ray + 0.3 * hot) * step(0.985, d);
		halo *= 1.0 - gone;
		vec3 glow = mix(vec3(0.92, 0.10, 0.16), vec3(1.0, 0.45, 0.25), hot);
		a = max(disc, halo);
		col = mix(glow, col, disc);
		a *= smoothstep(0.0, 0.12, age);
	} else {
		float grow = smoothstep(0.0, rise, age);
		float gone = smoothstep(land, land + leave, age);
		// Taller than wide, its edge licking like a flame.
		float ang = atan(uv.y, uv.x);
		float n = texture(grain, vec2(ang / FULL * 2.0 + r * 0.5 - age * 0.32, r * 0.55 + age * 0.75)).r;
		float n2 = texture(grain, vec2(ang / FULL * 5.0 + r * 1.1 - age * 0.6, r * 0.8 + age * 1.2)).b;
		float d = grow * (1.0 - gone) * 1.04 - r - (n - 0.42) * 0.26;
		float swirl = n * 0.7 + n2 * 0.5;
		col = fox_ramp(1.0, clamp(0.10 + (1.0 - r) * 0.42 + (swirl - 0.45) * 1.05, 0.0, 1.0));
		col = mix(col, fox_ramp(0.0, 0.62), (1.0 - smoothstep(0.02, 0.12, d)) * 0.9);
		a = smoothstep(0.0, 0.05, d) * 0.94;
	}
	if (a < 0.004) discard;
	ALBEDO = col * a;
	ALPHA = a;
}
