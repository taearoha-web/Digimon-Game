shader_type spatial;
render_mode diffuse_toon, specular_disabled, cull_disabled;

// The cartoon monsters (ToonMonsterVisual): opaque, one mesh, one draw. The vertex colour
// paints; its alpha picks the finish: 1 lit under a soft rim, 0.5 a steady flat paint
// (eyes, mouths), 0 a glowing piece with a slow pulse. UV.x is the polish of the spot.
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform float rim_amount = 0.35;
varying float seed;

void vertex() {
	seed = dot(MODEL_MATRIX[3].xz, vec2(0.37, 0.61));
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
}

void fragment() {
	float lit = step(0.75, COLOR.a);
	float glow = 1.0 - step(0.25, COLOR.a);
	vec3 col = COLOR.rgb * mix(vec3(1.0), tint.rgb, lit);
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - facing, 3.0) * rim_amount;
	// A sheen fixed to the viewer's upper left, as painted highlights are.
	float h = dot(n, normalize(vec3(-0.38, 0.62, 0.68)));
	float sheen = (smoothstep(0.93, 0.965, h) * 0.75 + smoothstep(0.55, 1.0, h) * 0.22) * UV.x;
	ALBEDO = col * lit;
	ROUGHNESS = 1.0;
	EMISSION = lit * (col * 0.1 + mix(col, rim_color.rgb, 0.6) * rim + mix(col, vec3(1.0), 0.7) * sheen)
		+ (1.0 - lit) * col * mix(1.0, 1.25 + 0.25 * sin(TIME * 2.4 + seed * 3.0), glow);
}
