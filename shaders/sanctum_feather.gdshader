shader_type spatial;
// The white feathers of วิหารศักดิ์สิทธิ์ (combat/star_art/_sanctum_kit.gd): one MultiMesh of
// cards, each drawn as a real feather (a gold quill, two vanes with splits, a dark hem). They
// ride round the ring at their own heights, some sink slowly to the grass; each healing
// breath lifts and swirls them, and at the end they are blown outward and fall.
// INSTANCE_CUSTOM: x seed, y distance from the middle (m / 16), z height (m / 8), w the angle (turns).
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 ink : source_color = vec4(0.62, 0.36, 0.12, 1.0);
uniform vec4 shade : source_color = vec4(0.98, 0.84, 0.72, 1.0);
uniform vec4 white : source_color = vec4(1.0, 0.99, 0.95, 1.0);
uniform vec4 gold : source_color = vec4(0.98, 0.70, 0.20, 1.0);
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
uniform float size = 0.62;
// The breath's lift (0..1), the turns it has added, when they are let go.
uniform float lift = 0.0;
uniform float turned = 0.0;
uniform float free_at = 99.0;
varying float v_seed;
varying float v_a;

void vertex() {
	float seed = INSTANCE_CUSTOM.x;
	float loose = age - free_at;
	v_seed = seed;
	float far = INSTANCE_CUSTOM.y * 16.0;
	float high = INSTANCE_CUSTOM.z * 8.0;
	float angle = (INSTANCE_CUSTOM.w + turned * (0.8 + 0.4 * seed)) * 6.2831853 + age * (0.16 + 0.07 * seed);
	v_a = smoothstep(0.0, 0.5, age - seed * 0.5);
	float sink = 0.0;
	if (seed > 0.62) {
		// One that sinks: down in its own time, then again from above.
		float t = fract(age * (0.10 + 0.05 * seed) + seed * 7.3);
		high = mix(5.2, 0.12, t);
		sink = 1.0;
		v_a *= smoothstep(0.0, 0.08, t) * (1.0 - smoothstep(0.93, 1.0, t));
	}
	float t2 = age * (0.9 + seed) + seed * 40.0;
	high += sin(t2) * 0.18 + lift * (0.55 + 0.5 * seed);
	far += cos(t2 * 0.7) * 0.25;
	float roll = seed * 6.28 + sin(t2 * 0.8) * (0.5 + 0.5 * sink) + turned * 5.0;
	float thin = mix(0.70, 1.0, 0.5 + 0.5 * cos(t2 * 1.3 + seed * 5.0));
	if (loose > 0.0) {
		float gone = 1.0 - exp(-loose * 3.2);
		far += (2.6 + 3.2 * seed) * gone;
		high += (1.8 + 1.4 * seed) * gone - 2.6 * loose * loose;
		high = max(high, 0.12);
		roll += loose * (3.0 + 5.0 * seed) * (seed > 0.5 ? 1.0 : -1.0);
	}
	vec3 at = (MODEL_MATRIX * vec4(sin(angle) * far, high, cos(angle) * far, 1.0)).xyz;
	vec3 right = normalize(INV_VIEW_MATRIX[0].xyz);
	vec3 up = normalize(INV_VIEW_MATRIX[1].xyz);
	float c = cos(roll);
	float s = sin(roll);
	vec2 k = vec2(VERTEX.x * 1.0 * thin, VERTEX.y) * size * (0.75 + 0.5 * fract(seed * 13.7));
	k = vec2(k.x * c - k.y * s, k.x * s + k.y * c);
	at += right * k.x + up * k.y;
	// (None hangs before the eye of a camera that has come close.)
	v_a *= smoothstep(4.0, 7.0, distance(at, INV_VIEW_MATRIX[3].xyz));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at, 1.0)).xyz;
}

void fragment() {
	// x across (-1..1), t from the quill's end to the tip.
	float t = 1.0 - UV.y;
	float x = (UV.x - 0.5) * 2.0;
	float bend = (0.75 + 0.5 * fract(v_seed * 31.0)) * (t - 0.30) * (t - 0.30) - 0.16;
	float d = x - bend;
	float u = clamp((t - 0.17) / 0.81, 0.0, 1.0);
	// Down at the root, full in the middle, drawn to a point.
	float hw = 0.86 * pow(u, 0.38) * pow(1.0 - u, 0.62) * (d > 0.0 ? 1.0 : 0.78);
	hw *= 1.0 + 0.12 * sin(u * 46.0) * (1.0 - smoothstep(0.15, 0.4, u));
	// Splits in the vanes, slanting to the quill.
	float slant = u - abs(d) * 0.42;
	float cut = d > 0.0 ? min(abs(slant - 0.24), abs(slant - 0.52)) : min(abs(slant - 0.38), abs(slant - 0.10));
	float split = (1.0 - smoothstep(0.016, 0.034, cut)) * smoothstep(0.30, 0.42, abs(d) / max(hw, 0.05));
	float w = max(fwidth(x), 0.001);
	float vane = (1.0 - smoothstep(hw - w, hw, abs(d))) * step(0.17, t) * (1.0 - split);
	float quill = (1.0 - smoothstep(max(0.045, w * 0.5), max(0.045, w * 0.5) + w, abs(d))) * step(0.02, t) * step(t, 0.93);
	float down = d > 0.0 ? 1.0 : 0.0;
	vec3 col = mix(shade.rgb, white.rgb, clamp(0.35 + 0.65 * down + 0.25 * u, 0.0, 1.0));
	col = mix(col, shade.rgb, smoothstep(0.55, 0.9, fract((u - abs(d) * 0.42) * 11.0)) * 0.45);
	float hem = smoothstep(hw - 0.05 - w * 1.4, hw - 0.03 - w * 0.4, abs(d));
	col = mix(col, ink.rgb, hem * 0.75);
	col = mix(col, gold.rgb, quill);
	float a = max(vane, quill) * v_a * fade;
	if (a < 0.02) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
