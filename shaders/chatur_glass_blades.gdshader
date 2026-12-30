shader_type spatial;
// The flower of glass blades that each foe's butterflies break into, and the great one in the
// middle (razors(), combat/chatur_ult/_glass_butterfly.gd), all in one draw: shot out, held a
// breath, flung apart. INSTANCE_CUSTOM: x its delay, y its dice.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform float fade = 1.0;
uniform float since = 0.0;
uniform float life = 0.6;
varying vec2 v_uv;
varying float v_k;
varying flat float v_a;

void vertex() {
	v_uv = UV;
	float t = max(since - INSTANCE_CUSTOM.x, 0.0);
	v_a = step(0.0001, since - INSTANCE_CUSTOM.x);
	vec3 dir = CUSTOM0.xyz;
	float grow = 1.0 - exp(-t * 26.0);
	float off = max(t - 0.12, 0.0);
	float flung = 1.0 - exp(-off * 6.0);
	float along = dot(VERTEX, dir);
	vec3 thin = VERTEX - dir * along;
	// It leaves by its point, and thins away as it flies.
	along = along * (0.12 + 0.98 * grow) + flung * (0.35 + 0.55 * fract(UV2.y + INSTANCE_CUSTOM.y));
	thin *= (0.4 + 0.6 * grow) * (1.0 - smoothstep(0.14, life, t));
	vec3 p = dir * along + thin;
	p.y -= 0.6 * off * off;
	v_k = clamp(t / life, 0.0, 1.0);
	VERTEX = (VIEW_MATRIX * (MODEL_MATRIX * vec4(p * v_a, 1.0))).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(mat3(MODEL_MATRIX) * NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 view = normalize(VIEW);
	vec3 sun = normalize((VIEW_MATRIX * vec4(-0.35, 0.72, 0.6, 0.0)).xyz);
	n *= sign(dot(n, view));
	float lit = clamp(dot(n, sun) * 0.6 + 0.4, 0.0, 1.0);
	// UV.x: 0 and 1 on the blade's two edges; UV.y: 0 the root, 1 the point.
	float edge = min(v_uv.x, 1.0 - v_uv.x);
	float w = max(fwidth(v_uv.x), 0.001);
	vec3 col = mix(COLOR.rgb * 0.8 + 0.01, COLOR.rgb * 1.7 + 0.08, lit);
	col = mix(col, mix(COLOR.rgb, vec3(1.0), 0.6), smoothstep(0.62, 0.9, lit) * 0.7);
	col = mix(col, vec3(0.9, 0.97, 1.0), (1.0 - smoothstep(w * 0.5, w * 1.8, edge)) * 0.85);
	// The light still burning at its root.
	col = mix(col, vec3(1.0, 0.95, 0.9), (1.0 - smoothstep(0.05, 0.34, v_uv.y)) * (1.0 - v_k) * 0.7);
	float a = 0.93 * (1.0 - smoothstep(0.72, 1.0, v_k)) * v_a * fade;
	if (a < 0.02) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
