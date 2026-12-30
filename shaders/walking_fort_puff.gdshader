shader_type spatial;
// Every puff of the walking fortress in one draw (_fort_fx.gd): cartoon bursts of fire, muzzle
// flashes, dust, steam and glints, crisp clouds of round lobes that shrink away.
// INSTANCE_CUSTOM = (born, kind, seed, life); `now` is the pool's clock.
// WebGL2 / Compatibility safe: no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
uniform float now = 0.0;
varying float v_age;
varying float v_kind;
varying float v_seed;
varying vec2 v_p;

void vertex() {
	float age = (now - INSTANCE_CUSTOM.x) / max(INSTANCE_CUSTOM.w, 0.01);
	float on = step(0.0, age) * step(age, 1.0);
	v_age = clamp(age, 0.0, 1.0);
	v_kind = INSTANCE_CUSTOM.y;
	v_seed = INSTANCE_CUSTOM.z;
	v_p = VERTEX.xy;
	float size = length(MODEL_MATRIX[0].xyz) * on;
	vec4 c = MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	float rise = v_kind > 2.5 && v_kind < 3.5 ? 1.5 : (v_kind > 1.5 && v_kind < 2.5 ? 0.35 : 0.3);
	c.y += rise * size * (1.0 - pow(1.0 - v_age, 2.0));
	vec4 v = VIEW_MATRIX * c;
	vec2 q = VERTEX.xy;
	if (v_kind > 1.5 && v_kind < 2.5) q.y *= 0.72;
	v.xy += q * size;
	v.z += size * 0.35;
	POSITION = PROJECTION_MATRIX * v;
}

float hash(float k) {
	return fract(sin(k * 12.9898 + v_seed * 78.233) * 43758.5453);
}

void fragment() {
	vec2 p = v_p;
	float r = length(p);
	float ang = atan(p.y, p.x) + v_seed * 6.28;
	vec3 col = vec3(1.0);
	float a = 0.0;
	if (v_kind > 0.5 && v_kind < 1.5) {
		// A muzzle flash: a star of tongues, gone in a blink.
		float tongue = pow(abs(cos(ang * 3.5)), 5.0) * 0.6 + pow(abs(cos(ang * 2.0 + 1.0)), 9.0) * 0.4;
		float reach = mix(0.95, 0.35, v_age) * (0.36 + 0.64 * tongue);
		float k = r / max(reach, 0.01);
		a = (1.0 - smoothstep(0.92, 1.0, k)) * (1.0 - smoothstep(0.6, 1.0, v_age));
		col = k < 0.42 ? vec3(1.0, 0.98, 0.86) : (k < 0.7 ? vec3(1.0, 0.83, 0.32) : vec3(1.0, 0.5, 0.1));
	} else if (v_kind > 3.5) {
		// A glint: four thin rays.
		float ray = 0.05 / (abs(p.x * p.y) * 24.0 + 0.05) * (1.0 - r);
		a = smoothstep(0.32, 0.45, ray * (1.0 - v_age));
		col = mix(vec3(1.0, 0.8, 0.3), vec3(1.0, 0.98, 0.88), smoothstep(0.5, 0.8, ray));
	} else {
		// A cloud of round lobes, each a little ball in the light: it swells, then the lobes
		// shrink away one after another.
		bool fire = v_kind < 0.5;
		float grow = 1.0 - pow(1.0 - v_age, 5.0);
		float best = -1.0;
		float rim = 0.0;
		float heat = 0.0;
		vec3 n = vec3(0.0, 0.0, 1.0);
		for (int i = 0; i < 8; i++) {
			float k = float(i);
			float h = hash(k + 1.0);
			float w = v_seed * 6.28 + k * 2.4 + h;
			float out_ = i == 0 ? 0.0 : (0.3 + 0.24 * hash(k + 9.0)) * (0.35 + 0.65 * grow);
			vec2 c = vec2(cos(w), sin(w) * 0.85) * out_;
			c.y += v_age * 0.12 * h;
			float die = (i == 0 ? 0.72 : 0.42 + 0.38 * hash(k + 5.0)) - (fire ? 0.16 : 0.0);
			float size = (i == 0 ? 0.46 : 0.24 + 0.16 * h) * (0.3 + 0.7 * grow) * (1.0 - smoothstep(die, min(die + 0.3, 1.0), v_age));
			float d = length(p - c);
			if (d < size) {
				float z = sqrt(size * size - d * d) + 0.12 * h;
				if (z > best) {
					best = z;
					n = vec3((p - c) / size, sqrt(max(1.0 - d * d / (size * size), 0.0)));
					rim = d / size;
					heat = 1.2 - v_age * 2.1 + 0.35 * (hash(k + 3.0) - 0.5) - out_ * 0.45 + 0.25 * n.z;
				}
			}
		}
		a = best > -1.0 ? 1.0 - smoothstep(0.96, 1.0, rim) * 0.6 : 0.0;
		float lit = smoothstep(-0.05, 0.05, dot(n, normalize(vec3(-0.45, 0.8, 0.25))));
		if (fire) {
			vec3 hot = heat > 0.8 ? vec3(1.0, 0.97, 0.76) : (heat > 0.42 ? vec3(1.0, 0.77, 0.22) : (heat > 0.05 ? vec3(1.0, 0.45, 0.09) : vec3(0.74, 0.65, 0.6)));
			vec3 low = heat > 0.8 ? vec3(1.0, 0.85, 0.4) : (heat > 0.42 ? vec3(1.0, 0.55, 0.12) : (heat > 0.05 ? vec3(0.82, 0.24, 0.06) : vec3(0.52, 0.43, 0.42)));
			col = mix(low, hot, lit);
			// Streaks shot out by the burst.
			float s = abs(fract(ang * 9.0 / 6.2832) - 0.5);
			float from = mix(0.2, 0.9, clamp(v_age * 3.2, 0.0, 1.0));
			if (a < 0.5 && v_age < 0.32 && s < 0.09 * (1.0 - r) + 0.02 && r > from - 0.35 && r < from + 0.08) {
				a = 1.0;
				col = vec3(1.0, 0.82, 0.3);
			}
		} else if (v_kind < 2.5) {
			col = mix(vec3(0.7, 0.57, 0.42), vec3(0.93, 0.84, 0.67), lit);
			a *= 0.94;
		} else {
			col = mix(vec3(0.72, 0.8, 0.88), vec3(0.98, 0.99, 1.0), lit);
			a *= 0.88 - 0.3 * v_age;
		}
	}
	if (a < 0.03) discard;
	ALBEDO = col;
	ALPHA = a;
}
