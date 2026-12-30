shader_type spatial;
// What hangs in the air of เหมันต์ปะทะอัคคี (combat/chatur_ult/_ice_fire.gd): cold mist, steam,
// snowflakes and embers, each a card facing the camera, moved here. The instance's X axis is
// its size, its Z axis its drift (m/s); INSTANCE_CUSTOM: born, how long it lives, its seed,
// what it is (0 mist, 1 steam, 2 snowflake, 3 ember, 4 the blow's flare).
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float now = 0.0;
uniform float show = 1.0;
uniform vec4 blue : source_color = vec4(0.58, 0.74, 0.90, 1.0);
uniform vec4 pale : source_color = vec4(0.93, 0.98, 1.0, 1.0);
uniform vec4 ember : source_color = vec4(0.92, 0.20, 0.02, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.60, 0.14, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.93, 0.62, 1.0);
varying float age;
varying flat float seed;
varying flat float kind;

void vertex() {
	kind = floor(INSTANCE_CUSTOM.w + 0.5);
	seed = INSTANCE_CUSTOM.z;
	float t = now - INSTANCE_CUSTOM.x;
	age = clamp(t / max(INSTANCE_CUSTOM.y, 0.01), 0.0, 1.0);
	vec3 drift = MODEL_MATRIX[2].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 at = MODEL_MATRIX[3].xyz;
	float slow = (1.0 - exp(-max(t, 0.0) * 2.2)) / 2.2;
	if (kind < 0.5) {
		at += drift * t;
		size *= 0.75 + 0.5 * age;
	} else if (kind > 3.5) {
		size *= 0.55 + 0.45 * sqrt(age);
	} else if (kind < 1.5) {
		at += drift * slow + vec3(0.0, 0.9, 0.0) * t * t * 0.35;
		size *= 0.35 + 1.0 * sqrt(age);
	} else {
		float sway = seed * 40.0;
		at += drift * slow + vec3(sin(now * 1.7 + sway), 0.0, cos(now * 1.3 + sway)) * 0.25 * age;
		at.y += (kind < 2.5 ? -0.42 : 0.75) * t;
		size *= smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(0.65, 1.0, age));
	}
	if (t <= 0.0 || age >= 1.0) {
		size = 0.0;
	}
	float a = kind > 3.5 ? 0.0 : seed * 6.28 + (kind < 1.5 ? t * (seed - 0.5) * 0.7 : t * (seed - 0.5) * 5.0);
	vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy;
	vec3 wp = at + (INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y) * size;
	VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	// A cloud's card is drawn as if it stood nearer: the ground never cuts it with a line.
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	if (kind < 1.5) {
		vec4 nearer = PROJECTION_MATRIX * vec4(VERTEX + vec3(0.0, 0.0, size), 1.0);
		POSITION.z = nearer.z / nearer.w * POSITION.w;
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	vec3 col;
	float a;
	if (kind < 1.5) {
		float n = texture(grain, UV * 0.42 + seed * 3.7 + vec2(0.0, now * 0.05)).g;
		float m = texture(grain, UV * 0.9 + seed * 1.9).g;
		float lump = n * 0.65 + m * 0.35;
		float edge = 1.0 - smoothstep(0.35, 0.98, r + (0.5 - lump) * 0.9);
		if (kind < 0.5) {
			col = mix(blue.rgb, pale.rgb, 0.45 + lump * 0.6);
			a = edge * 0.30 * smoothstep(0.0, 0.25, age) * (1.0 - smoothstep(0.55, 1.0, age));
		} else {
			// Steam: still lit by the fire when it is young, then white over a blue shade.
			float young = 1.0 - smoothstep(0.10, 0.55, age);
			vec3 cold = mix(blue.rgb, pale.rgb, smoothstep(0.3, 0.7, lump));
			vec3 warm = mix(ember.rgb, mix(hot.rgb, core.rgb, 0.45), smoothstep(0.3, 0.7, lump));
			col = mix(cold, warm, young * step(0.35, fract(seed * 5.0)) * 0.85);
			a = edge * 0.74 * (1.0 - smoothstep(0.12 + 0.5 * lump, 0.95, age)) * smoothstep(0.0, 0.05, age);
		}
	} else if (kind < 2.5) {
		// Six arms.
		float ang = atan(p.y, p.x);
		float fold = abs(fract(ang / (TAU / 6.0)) - 0.5) * (TAU / 6.0);
		float arm = r * sin(TAU / 12.0 - fold);
		float star = (1.0 - smoothstep(0.05, 0.13, arm)) * (1.0 - smoothstep(0.75, 1.0, r));
		star = max(star, (1.0 - smoothstep(0.04, 0.12, abs(r - 0.5 - 0.25 * sin(fold * 6.0)))) * 0.7);
		col = mix(pale.rgb, vec3(1.0), 0.5);
		a = clamp(star + (1.0 - smoothstep(0.0, 0.3, r)), 0.0, 1.0);
	} else if (kind > 3.5) {
		// The blow: a hot heart and long spikes, fire to one side, ice to the other.
		float ang = atan(p.y, p.x);
		float spikes = pow(abs(sin(ang * 4.0 + 0.4)), 9.0) * 0.55 + pow(abs(sin(ang * 6.5 + 1.3)), 14.0) * 0.4;
		float lance = max(0.0, 1.0 - r / (0.22 + spikes * 0.8));
		float heart = 1.0 - smoothstep(0.12, 0.42, r);
		vec3 side = mix(vec3(0.10, 0.50, 1.0), hot.rgb, smoothstep(0.25, -0.25, p.x - p.y * 0.4));
		col = mix(side, mix(core.rgb, vec3(1.0), 0.4), clamp(heart + lance * 0.5, 0.0, 1.0));
		a = clamp(heart + lance * 1.6, 0.0, 1.0) * (1.0 - age * age);
	} else {
		float glow = 1.0 - smoothstep(0.1, 1.0, r);
		col = mix(ember.rgb, mix(hot.rgb, core.rgb, smoothstep(0.5, 0.95, glow)), smoothstep(0.1, 0.5, glow));
		a = smoothstep(0.0, 0.55, glow) * (0.75 + 0.25 * sin(now * 20.0 + seed * 60.0));
	}
	ALBEDO = col;
	ALPHA = a * show;
}
