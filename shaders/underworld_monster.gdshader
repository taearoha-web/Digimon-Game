shader_type spatial;
render_mode diffuse_toon, specular_disabled, cull_disabled;

// The monsters of ยมโลก (UnderworldModel / UnderworldVisual): opaque, one draw a part.
// The vertex colour paints the part; its alpha picks the finish: 1 = lit hide, cloth or
// armour under a rim of the kind's own light (so a dark body reads on the dark ground),
// 0 = a glowing piece (eyes, embers, soul-fire, molten seams), unlit and pulsing.
uniform vec4 rim_color : source_color = vec4(1.0, 0.45, 0.2, 1.0);
uniform float rim_power = 2.4;
uniform float rim_amount = 0.85;
uniform float pulse_speed = 2.2;
uniform float fade = 1.0;
varying float seed;

void vertex() {
	seed = dot(MODEL_MATRIX[3].xz, vec2(0.37, 0.61));
}

void fragment() {
	vec3 col = COLOR.rgb;
	float lit = step(0.5, COLOR.a);
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), rim_power);
	float pulse = 0.8 + 0.2 * sin(TIME * pulse_speed + seed * 3.0);
	ALBEDO = col * lit * fade;
	ROUGHNESS = 1.0;
	EMISSION = (mix(col * 1.55 * pulse, col * 0.16 + rim_color.rgb * rim * rim_amount, lit)) * fade;
}
