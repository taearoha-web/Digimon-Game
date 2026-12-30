shader_type spatial;
// The flat marks of หมัดพันพยัคฆ์ (combat/chatur_ult/_tiger_kit.gd), one quad each, painted fire
// with a dark burnt edge (mixed, not added: they must read on a sunlit meadow). kind:
//   0 slash  three claw cuts and the spark of a punch, facing the camera (INSTANCE_CUSTOM: x when,
//            y its turn, z how strong)
//   1 furrow three claws ploughing the ground from one end of the quad (UV.y 0) to the other
//            (x when, y a seed, z seconds on the way, w its metres)
//   2 crack  the ground torn open by four claws round the middle, UV.y 0 ahead
//   3 ring   a shock ring of flame tongues
//   4 ember  embers thrown up from the middle (UV2: a seed, a size)
//   5 inhale the air drawn in to the middle, over the ground
//   6 halo   the glow behind the head, facing the camera
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
uniform int kind = 0;
uniform float now = 0.0;
// Seconds it lasts, and how much of it shows.
uniform float life = 0.34;
uniform float fade = 1.0;
uniform vec4 burnt : source_color = vec4(0.17, 0.03, 0.01, 1.0);
uniform vec4 fire : source_color = vec4(0.98, 0.34, 0.03, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.72, 0.18, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.97, 0.82, 1.0);
varying flat vec4 mark;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.55);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	mark = INSTANCE_CUSTOM;
	POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (kind == 0 || kind == 6) {
		float c = cos(kind == 0 ? mark.y : 0.0);
		float s = sin(kind == 0 ? mark.y : 0.0);
		vec2 k = vec2(c * VERTEX.x - s * VERTEX.y, s * VERTEX.x + c * VERTEX.y);
		float size = length(MODEL_MATRIX[0].xyz);
		vec3 at = MODEL_MATRIX[3].xyz + (INV_VIEW_MATRIX[0].xyz * k.x + INV_VIEW_MATRIX[1].xyz * k.y) * size;
		// Drawn in front of the body it cuts.
		at += INV_VIEW_MATRIX[2].xyz * (kind == 0 ? 0.7 : -0.9);
		POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at, 1.0);
		if (kind == 0 && (now < mark.x || now > mark.x + life)) {
			POSITION = vec4(2.0, 2.0, 2.0, 1.0);
		}
	} else if (kind != 4) {
		// On the ground: as if a hand's breadth nearer, so that a stage or a bump of the
		// floor does not swallow it.
		vec4 near = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0) + vec4(0.0, 0.0, 0.4, 0.0));
		POSITION.z = near.z / near.w * POSITION.w;
	} else {
		float a = UV2.x * 6.2832;
		float speed = 0.45 + 0.55 * hash(vec2(UV2.x, 3.0));
		float t = clamp(now / life, 0.0, 1.0);
		vec3 at = vec3(sin(a), 0.0, cos(a)) * (0.5 + 3.4 * speed * (1.0 - pow(1.0 - t, 2.0)));
		at.y = 0.3 + 5.0 * speed * t - 3.6 * t * t + sin(now * 5.0 + a * 3.0) * 0.12;
		float size = 0.17 * length(MODEL_MATRIX[0].xyz) * UV2.y * smoothstep(0.0, 0.06, t) * (1.0 - t * t);
		vec4 far = MODEL_MATRIX * vec4(at, 1.0);
		POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(far.xyz + (INV_VIEW_MATRIX[0].xyz * VERTEX.x * 0.6 + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * size, 1.0);
	}
}

vec4 burn(float heat, float a) {
	// heat 0 the burnt edge .. 1 the white of the cut
	vec3 col = mix(burnt.rgb, fire.rgb, smoothstep(0.12, 0.34, heat));
	col = mix(col, gold.rgb, smoothstep(0.36, 0.62, heat));
	col = mix(col, pale.rgb, smoothstep(0.62, 0.86, heat));
	return vec4(col, a);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	vec4 c = vec4(0.0);
	if (kind == 0) {
		float t = clamp((now - mark.x) / life, 0.0, 1.0);
		float head = mix(-1.15, 1.35, smoothstep(0.0, 0.32, t));
		float left = 1.0 - smoothstep(0.45, 1.0, t);
		for (int i = 0; i < 3; i++) {
			float k = float(i) - 1.0;
			float reach = 1.0 - 0.2 * abs(k);
			float y = p.y / reach;
			float x = p.x - k * 0.4 - (1.0 - y * y) * 0.24 + 0.12;
			float w = 0.135 * pow(max(1.0 - y * y, 0.0), 0.8) * (0.45 + 0.55 * left);
			float d = abs(x) / max(w, 0.0001);
			float cut = step(y, head) * step(abs(y), 1.0) * step(0.004, w);
			float heat = 1.0 - d * 0.86 - (1.0 - left) * 0.5;
			vec4 one = burn(heat, (1.0 - smoothstep(0.86, 1.0, d)) * cut * smoothstep(0.0, 0.25, left));
			c = mix(c, vec4(one.rgb, 1.0), one.a);
		}
		// The spark where the fist met the body.
		float r = length(p);
		float a = atan(p.y, p.x);
		float ray = 0.34 + 0.3 * pow(abs(cos(a * 3.5 + mark.y)), 5.0);
		float flash = 1.0 - smoothstep(0.0, 0.3, t);
		float s = r / max(ray * (0.35 + 0.65 * flash), 0.001);
		vec4 star = burn(1.05 - s * 0.72, (1.0 - smoothstep(0.88, 1.0, s)) * step(0.02, flash));
		c = mix(c, vec4(star.rgb, 1.0), star.a);
	} else if (kind == 1) {
		// A claw's stroke that runs: pointed ahead, thinning behind. Seed 1 or more: the
		// ground stays torn a while (the dash).
		float t = (now - mark.x) / max(mark.z, 0.01);
		float metres = UV.y * mark.w;
		float stays = step(1.0, mark.y);
		float front = t * mark.w;
		float over = max(now - mark.x - mark.z, 0.0);
		float long = mix(3.0 * (1.0 - smoothstep(0.0, 0.16, over)), 60.0, stays);
		float cool = mix(clamp(over / 0.2, 0.0, 1.0), clamp((now - mark.x - mark.z * UV.y) / 0.55, 0.0, 1.0), stays);
		front = min(front, mark.w);
		for (int i = 0; i < 3; i++) {
			float k = float(i) - 1.0;
			float behind = front - metres - abs(k) * 0.55;
			float u = behind / max(long, 0.01);
			float x = p.x - k * 0.56 - (noise(vec2(metres * 1.1 + mark.y * 7.0, float(i) * 3.0)) - 0.5) * 0.16;
			float w = 0.27 * smoothstep(0.0, 0.8, behind) * (1.0 - smoothstep(0.35, 1.0, u)) * smoothstep(0.0, 0.5, metres) * (1.0 - 0.5 * cool);
			float d = abs(x) / max(w, 0.0001);
			float heat = 1.05 - d * 0.85 - mix(u * 0.4, 0.0, stays) - cool * 0.7;
			vec4 one = burn(heat, (1.0 - smoothstep(0.85, 1.0, d)) * step(0.012, w) * (1.0 - smoothstep(0.6, 1.0, cool)));
			c = mix(c, vec4(one.rgb, 1.0), one.a);
		}
		c.a *= step(0.0, t);
	} else if (kind == 2) {
		// Four long claw marks ahead of the blow, short torn cracks round it.
		float t = now / life;
		float open = 1.0 - pow(1.0 - clamp(now / 0.16, 0.0, 1.0), 3.0);
		float r = length(p);
		float a = atan(p.x, -p.y);
		float cool = smoothstep(0.1, 0.62, t);
		float shape = 0.0;
		float core = 0.0;
		for (int i = 0; i < 4; i++) {
			float k = float(i) - 1.5;
			float reach = (0.97 - 0.1 * abs(k)) * open;
			float bend = k * 0.3 + (noise(vec2(r * 7.0, float(i) * 5.0)) - 0.5) * 0.12 / (0.35 + r) + k * 0.1 * r;
			float d = abs(a - bend) * r;
			float w = 0.062 * pow(clamp(1.0 - r / max(reach, 0.01), 0.0, 1.0), 0.55) * smoothstep(0.02, 0.24, r);
			shape = max(shape, (1.0 - smoothstep(w * 0.9, w * 1.0 + 0.004, d)) * step(0.003, w));
			core = max(core, 1.0 - d / max(w, 0.0001));
		}
		float cell = a * 1.75;
		float jag = (noise(vec2(floor(cell) * 9.0, r * 13.0)) - 0.5) * 0.5;
		float side = abs(fract(cell) - 0.5 + jag);
		float long = (0.24 + 0.24 * hash(vec2(floor(cell), 2.0))) * open;
		float w2 = 0.028 * clamp(1.0 - r / max(long, 0.01), 0.0, 1.0) + 0.0001;
		float d2 = side * r * 0.57;
		shape = max(shape, (1.0 - smoothstep(w2 * 0.85, w2 + 0.004, d2)) * step(r, long) * 0.95);
		core = max(core, (1.0 - d2 / w2) * step(r, long));
		// The hollow under the fist.
		float pit = 0.15 * open * (0.85 + 0.3 * noise(vec2(a * 3.0, 4.0)));
		float hole = 1.0 - smoothstep(pit * 0.9, pit, r);
		shape = max(shape, hole);
		core = max(core, hole * (1.0 - r / max(pit, 0.01)));
		c = burn(clamp(core, 0.0, 1.0) * (1.05 - cool * 0.7) + 0.05, shape * (1.0 - smoothstep(0.7, 1.0, t)));
		c.rgb = mix(c.rgb, burnt.rgb, smoothstep(0.3, 0.8, t) * 0.7);
	} else if (kind == 3) {
		float t = clamp(now / life, 0.0, 1.0);
		float r = length(p);
		float a = atan(p.y, p.x);
		float at = mix(0.12, 0.86, 1.0 - pow(1.0 - t, 2.6));
		float tongue = noise(vec2(a * 6.0 + 20.0, now * 5.0)) * 0.7 + noise(vec2(a * 15.0 + 50.0, now * 8.0)) * 0.3;
		float wide = 0.15 * (1.0 - t * 0.75);
		float d = r - at;
		float up = d / (wide * (0.35 + 1.1 * tongue));
		float down = -d / (wide * 0.34);
		float s = d > 0.0 ? up : down;
		c = burn(1.0 - s * 0.95, (1.0 - smoothstep(0.86, 1.0, s)) * (1.0 - smoothstep(0.55, 1.0, t)));
	} else if (kind == 4) {
		float d = abs(p.x) + abs(p.y);
		c = burn(1.1 - d * 0.75, 1.0 - smoothstep(0.85, 1.0, d));
	} else if (kind == 5) {
		float r = length(p);
		float a = atan(p.y, p.x);
		// Streaks winding in, each a thin leaf with a bright head.
		for (int i = 0; i < 2; i++) {
			float k = float(i);
			float n = 9.0 + 4.0 * k;
			float turn = (a + r * 2.6 + k * 0.4) / 6.2832 * n;
			float id = mod(floor(turn), n);
			float run = fract(now * (0.85 + 0.3 * k) + hash(vec2(id, k + 1.0)));
			float where = 1.0 - run;
			float len = 0.4;
			float u = (r - where) / len;
			float w = 0.11 * smoothstep(0.0, 0.1, u) * (1.0 - smoothstep(0.2, 1.0, u));
			float d = abs(fract(turn) - 0.5) / max(w * (1.6 - r), 0.001);
			vec4 one = burn(1.0 - d * 0.7 - u * 0.35, (1.0 - smoothstep(0.8, 1.0, d)) * step(0.0, u) * step(u, 1.0) * smoothstep(0.08, 0.2, r) * (1.0 - smoothstep(0.82, 1.0, r)));
			c = mix(c, vec4(one.rgb, 1.0), one.a);
		}
	} else {
		float r = length(p);
		float a = atan(p.y, p.x);
		float lick = 0.72 + 0.2 * noise(vec2(a * 4.0 + 9.0, now * 3.0 - r * 2.0));
		float s = clamp(1.0 - r / lick, 0.0, 1.0);
		c = vec4(mix(fire.rgb, gold.rgb, s), s * s * 0.72);
	}
	ALBEDO = c.rgb;
	ALPHA = clamp(c.a * fade, 0.0, 1.0);
	if (ALPHA < 0.01) {
		discard;
	}
}
