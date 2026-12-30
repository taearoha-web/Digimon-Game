shader_type spatial;
// The light held in the fist of ฝ่ามือสวรรค์ (combat/chatur_ult/_heaven_palm.gd): blades of it
// between the fingers, motes drawn into it, its heart, and the blades of the burst. One mesh of
// cards in the hand's own space.
//   VERTEX the way a card points   UV x across (-1..1), y along (0..1)
//   UV2 x kind (0 leaking, 1 bursting, 2 a mote, 3 the heart), y a dice
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform vec4 heart = vec4(0.0, 0.72, -0.32, 0.7);
// x how far the light leaks out, y the motes' way in (0..1), z the heart's glow, w the burst (0..1).
uniform vec4 now = vec4(0.0);
uniform float age = 0.0;
uniform float fade = 1.0;
uniform vec4 gold : source_color = vec4(1.0, 0.62, 0.10, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.97, 0.82, 1.0);
varying float kind;
varying float power;
varying float pick;

void vertex() {
	kind = floor(UV2.x + 0.5);
	pick = UV2.y;
	vec3 hub = (MODELVIEW_MATRIX * vec4(heart.xyz, 1.0)).xyz;
	float unit = length(MODELVIEW_MATRIX[0].xyz);
	vec3 way = mat3(MODELVIEW_MATRIX) * VERTEX;
	vec3 at = hub;
	power = 0.0;
	if (kind < 1.5) {
		float far;
		float wide;
		float from;
		if (kind < 0.5) {
			float beat = 0.72 + 0.28 * sin(age * (17.0 + 9.0 * pick) + pick * 40.0);
			far = now.x * (1.35 + 1.35 * pick) * beat;
			from = 0.22;
			wide = 0.04 + 0.15 * now.x * (0.4 + 0.6 * pick);
			power = smoothstep(0.0, 0.2, now.x) * beat;
		} else {
			float p = clamp(now.w * 1.25 - pick * 0.25, 0.0, 1.0);
			far = 4.2 * (1.0 - pow(1.0 - p, 3.0)) * (0.55 + 0.6 * pick);
			from = far * smoothstep(0.45, 1.0, p) * 0.85;
			wide = 0.42 * (1.0 - p * 0.75) * (0.35 + 0.65 * pick);
			power = step(0.001, now.w) * (1.0 - smoothstep(0.45, 1.0, p));
		}
		vec3 a = hub + way * from;
		vec3 b = hub + way * max(far, from + 0.001);
		vec3 side = cross(b - a, a);
		side = length(side) > 0.0001 ? normalize(side) : vec3(1.0, 0.0, 0.0);
		at = mix(a, b, UV.y) + side * UV.x * wide * unit * mix(0.35, 1.0, UV.y);
	} else if (kind < 2.5) {
		// It falls in faster and faster, each in its own time.
		float p = clamp(now.y * 1.6 - pick * 0.6, 0.0, 1.0);
		float q = 1.0 - p * p;
		vec3 a = hub + way * (1.5 + 0.9 * pick) * q;
		vec3 b = hub + way * (1.5 + 0.9 * pick) * max(q - 0.10 - 0.16 * p, 0.0);
		vec3 side = normalize(cross(b - a + vec3(0.0001), a));
		at = mix(a, b, UV.y) + side * UV.x * 0.022 * unit;
		power = step(0.001, now.y) * step(now.y, 0.999) * smoothstep(0.0, 0.2, p) * step(p, 0.999);
	} else {
		float s = (0.7 + 0.35 * now.z + 2.6 * now.w) * unit;
		at = hub + vec3(UV.x, UV.y, 0.0) * s;
		// At the burst its glow flares wide and is gone.
		power = max(now.z, step(0.001, now.w) * (1.0 - smoothstep(0.05, 0.8, now.w)) * 1.3);
	}
	if (power <= 0.0) {
		at = vec3(0.0, 0.0, 1.0);
	}
	VERTEX = at;
}

void fragment() {
	float a;
	float core;
	if (kind < 1.5) {
		float x = abs(UV.x);
		float ends = kind < 0.5 ? 1.0 - smoothstep(0.25, 1.0, UV.y) : smoothstep(0.0, 0.25, UV.y) * (1.0 - smoothstep(0.7, 1.0, UV.y));
		a = (1.0 - smoothstep(0.25, 1.0, x)) * ends;
		core = (1.0 - smoothstep(0.0, 0.55, x)) * (1.0 - UV.y * 0.6);
	} else if (kind < 2.5) {
		a = (1.0 - abs(UV.x)) * smoothstep(0.0, 0.8, UV.y);
		core = a;
	} else {
		float r = length(UV);
		float ray = 0.5 + 0.5 * sin(atan(UV.y, UV.x) * 12.0 + age * 2.0);
		a = pow(max(1.0 - r, 0.0), 2.2) * (0.62 + 0.38 * ray);
		core = smoothstep(0.35, 0.8, 1.0 - r);
	}
	a = clamp(a * power, 0.0, 1.0) * fade;
	vec3 col = mix(gold.rgb, pale.rgb, clamp(core, 0.0, 1.0));
	ALBEDO = col * a;
	ALPHA = a * mix(0.85, 0.5, core);
}
