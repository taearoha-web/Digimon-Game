shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;

// The shrine's foxfire and light (FoxShrineArt): one MultiMesh of quads.
//   INSTANCE_CUSTOM.x  0 a flame that wanders · 1 a flame on a pillar (blazes while the fox
//                      is awake) · 2 light lying on the ground · 3 shade lying on the ground
//                      · 4 a lantern's halo
//   INSTANCE_CUSTOM.y  its own beat    COLOR its colour while the fox sleeps
uniform float awake = 0.0;
varying vec4 tint;
varying float what;
varying float beat;

void vertex() {
	what = INSTANCE_CUSTOM.x;
	beat = INSTANCE_CUSTOM.y * 6.2831853;
	vec3 at = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	float tall = length(MODEL_MATRIX[1].xyz);
	vec3 rgb = pow(COLOR.rgb, vec3(2.2));
	vec3 hot = vec3(1.0, 0.30, 0.06);
	if (what > 1.5 && what < 3.5) {
		vec3 world = (MODEL_MATRIX * vec4(VERTEX.x, 0.0, VERTEX.y - 0.5, 1.0)).xyz;
		VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
		tint = vec4(what > 2.5 ? rgb : mix(rgb, mix(rgb, hot, 0.75) * 1.7, awake), COLOR.a);
	} else {
		if (what < 0.5) {
			at.x += sin(TIME * 0.31 + beat) * 1.6;
			at.z += cos(TIME * 0.27 + beat * 1.7) * 1.6;
			at.y += sin(TIME * 0.8 + beat * 2.3) * 0.45;
		} else if (what < 1.5) {
			size *= mix(1.0, 1.9, awake);
			tall *= mix(1.0, 2.3, awake);
		}
		vec3 eye = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
		vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		up = normalize(vec3(up.xy, 0.0) + vec3(0.0, 0.0001, 0.0));
		vec3 right = vec3(up.y, -up.x, 0.0);
		VERTEX = eye + right * VERTEX.x * size + up * (VERTEX.y - (what > 3.5 ? 0.5 : 0.0)) * tall;
		tint = vec4(what > 3.5 ? rgb : mix(rgb, hot, awake), COLOR.a);
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	vec3 rgb;
	float a;
	if (what < 1.5) {
		// A teardrop of fire leaning to and fro, white at its heart, in a soft light.
		float t = TIME * 4.6 + beat;
		float x = p.x + (0.20 * sin(t + p.y * 5.0) + 0.08 * sin(t * 1.9 + p.y * 11.0)) * p.y;
		float y = p.y * 1.25 - 0.08;
		float wide = 0.80 * pow(clamp(y, 0.0001, 1.0), 0.45) * pow(clamp(1.0 - y, 0.0, 1.0), 0.95);
		float body = 1.0 - smoothstep(wide * 0.62, wide + 0.02, abs(x));
		body *= step(0.0, y) * step(y, 1.0);
		float core = (1.0 - smoothstep(wide * 0.05, wide * 0.62, abs(x))) * (1.0 - smoothstep(0.25, 0.75, y)) * body;
		vec2 g = vec2(p.x, (p.y - 0.36) * 1.5);
		float halo = max(0.0, 1.0 - dot(g, g) * 1.15);
		halo *= halo;
		rgb = tint.rgb * (body * 1.15 + halo * 0.34) + vec3(1.0, 0.96, 0.9) * core * 0.75;
		a = body * 0.85;
	} else {
		vec2 g = p * vec2(1.0, 2.0) - vec2(0.0, 1.0);
		float fade = max(0.0, 1.0 - dot(g, g));
		fade *= fade;
		if (what > 2.5 && what < 3.5) {
			rgb = tint.rgb * fade * tint.a;
			a = fade * tint.a;
		} else {
			float flick = 0.92 + 0.08 * sin(TIME * 2.7 + beat);
			rgb = tint.rgb * fade * tint.a * flick;
			a = 0.0;
		}
	}
	ALBEDO = rgb;
	ALPHA = a;
}
