shader_type spatial;
// The Parasol's held beam (ParasolBeamArt): one mesh, one draw, all of it moved here from
// `age`, so ten seconds of laser cost the CPU a handful of uniforms a frame.
// Local space: the origin is the umbrella's tip, +Z runs down the beam. UV2.x is the piece:
//   0 ground ripple   1 halo      2 rainbow ribbon   3 white core   4 streaming petal
//   5 open canopy     6 muzzle flower   7 muzzle glow   8 hit bloom   9 aurora curtain
// UV2.y is the piece's own phase, COLOR.r its colour's place on the palette.
// Premultiplied alpha: the paint covers the ground (so the colours hold by day) and only
// the lights add to it.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 tint[5] : source_color;
uniform float reach = 12.0;
uniform float width = 1.1;
// How far behind the tip the caster stands, and the floor under it.
uniform float back = 0.9;
uniform float floor_y = -1.2;
uniform float age = 0.0;
// The gathering 0..1, the beam's front 0..1 of its reach, the whole's fade 1..0.
uniform float charge = 0.0;
uniform float front = 0.0;
uniform float fade = 1.0;
uniform float big = 0.0;
// Hit blooms: local place and age 0..1 (1: none).
uniform vec4 bloom[6];

varying float part;
varying float phase;
varying float dye;
varying vec2 q;
varying float along;
varying float lit;
// A ribbon's far half is drawn before the core, its near half after it.
varying float side_of;

const float TAU_ = 6.2831853;

vec3 palette(float t) {
	t = fract(t) * 5.0;
	int i = int(floor(t)) % 5;
	return mix(tint[i], tint[(i + 1) % 5], smoothstep(0.25, 0.75, fract(t)));
}

// The beam's girth: it leaves the tip thin, fills out, and tapers off at its far end.
float girth(float z) {
	float t = z / reach;
	return mix(0.16, 1.0, smoothstep(0.0, 1.5, z)) * mix(1.0, 0.45, smoothstep(0.72, 1.0, t)) * mix(0.25, 1.0, fade);
}

void vertex() {
	part = floor(UV2.x + 0.5);
	phase = UV2.y;
	dye = COLOR.r;
	side_of = COLOR.g;
	q = UV;
	along = 0.0;
	lit = 1.0;
	vec3 cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	vec3 p = VERTEX;
	float open = smoothstep(0.0, 1.0, charge);
	if (part < 0.5) {
		along = VERTEX.z * (reach + back);
		p = vec3(VERTEX.x * width * 1.12, floor_y + 0.07, along - back);
		q = vec2(VERTEX.x, along);
	} else if (part < 1.5 || (part > 2.5 && part < 3.5)) {
		along = VERTEX.z * reach;
		vec3 side = normalize(cross(vec3(0.0, 0.0, 1.0), cam - vec3(0.0, 0.0, along)) + vec3(0.0001, 0.0, 0.0));
		float beat = 1.0 + 0.09 * sin(along * 2.6 - age * 21.0) + 0.05 * sin(age * 34.0);
		float w = part < 1.5 ? width * 1.02 : width * 0.39 * beat;
		p = vec3(0.0, 0.0, along) + side * VERTEX.x * w * girth(along);
		q = vec2(VERTEX.x, along);
	} else if (part < 2.5) {
		// A flat band wound round the beam, turning as it runs.
		float z = VERTEX.z * reach;
		along = clamp(z + VERTEX.y * (0.27 + 0.09 * big), 0.0, reach);
		float a = phase * TAU_ + z * mix(1.15, 0.85, big) - age * mix(6.0, 4.6, big);
		float r = width * (0.5 + 0.1 * sin(z * 0.9 + phase * 17.0 - age * 3.0)) * girth(along);
		vec3 n = vec3(cos(a), sin(a), 0.0);
		p = n * r + vec3(0.0, 0.0, along);
		lit = dot(n, normalize(cam - vec3(0.0, 0.0, along)));
		q = vec2(z, VERTEX.y);
	} else if (part < 4.5) {
		float rnd = fract(phase * 7.31 + 0.17);
		float rnd2 = fract(phase * 13.7 + 0.41);
		float run = fract(phase + age * mix(0.5, 0.85, rnd));
		vec3 c;
		if (front > 0.0) {
			along = run * reach;
			float a = phase * 61.0 + along * 0.7 - age * 2.4;
			float r = width * (0.5 + 0.55 * rnd2) * mix(0.3, 1.0, smoothstep(0.0, 1.6, along));
			c = vec3(cos(a) * r, sin(a) * r, along);
			lit = smoothstep(0.0, 0.06, run) * (1.0 - smoothstep(0.8, 1.0, run)) * step(along, front * reach);
		} else {
			// Gathering: they spiral in to the tip.
			float in_ = fract(phase + age * 1.7);
			float a = phase * 61.0 + in_ * 5.0;
			float r = width * 1.9 * (1.0 - in_);
			c = vec3(cos(a) * r, sin(a) * r, 0.75 * (1.0 - in_) * rnd2);
			lit = smoothstep(0.0, 0.25, in_) * open;
		}
		float s = mix(0.1, 0.17, rnd) * mix(1.0, 1.35, big) * mix(0.2, 1.0, fade);
		float t = age * mix(3.0, 7.0, rnd2) + phase * 40.0;
		vec3 view = normalize(cam - c);
		vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), view));
		vec3 up = cross(view, right);
		vec2 v = VERTEX.xy * vec2(0.62, 1.0) * vec2(mix(0.35, 1.0, abs(sin(t * 0.7))), 1.0);
		v = vec2(v.x * cos(t) - v.y * sin(t), v.x * sin(t) + v.y * cos(t));
		p = c + (right * v.x + up * v.y) * s;
	} else if (part < 5.5) {
		// The canopy of light: eight gores, swept back from the tip, spinning.
		float r = VERTEX.x;
		float a = VERTEX.y;
		float gore = abs(fract(a / TAU_ * 8.0) - 0.5) * 2.0;
		float size = width * mix(0.92, 1.0, big) * open * mix(0.5, 1.0, fade);
		size *= 1.0 + 0.03 * sin(age * 18.0);
		float rr = r * mix(1.0, 0.9 + 0.1 * gore, r);
		float turn = a + age * mix(7.0, 3.4, smoothstep(0.0, 1.0, front)) + 0.4;
		p = vec3(cos(turn) * rr * size, sin(turn) * rr * size, -0.06 - 0.5 * r * r * size);
		q = vec2(r, a);
	} else if (part < 6.5) {
		float s = width * mix(0.56, 0.5, big) * smoothstep(0.0, 0.12, front) * mix(0.4, 1.0, fade) * (1.0 + 0.07 * sin(age * 26.0));
		p = vec3(VERTEX.xy * s, 0.14 + dot(VERTEX.xy, VERTEX.xy) * 0.22 * s);
		q = VERTEX.xy;
	} else {
		vec3 c = vec3(0.0, 0.0, 0.1);
		float s = width * mix(0.32, 0.62, front) * open;
		if (part > 8.5) {
			along = VERTEX.z * reach;
			float sway = sin(along * 0.75 + phase * 9.0 + age * 1.6) * 0.32 + sin(along * 1.9 - age * 2.3 + phase * 4.0) * 0.12;
			float rise = VERTEX.y * width * (1.05 + 0.35 * sin(along * 0.6 - age * 1.1 + phase * 7.0)) * smoothstep(0.0, 3.0, along) * fade;
			p = vec3((VERTEX.x * 0.3 + sway * (0.35 + VERTEX.y)) * width, rise, along);
			q = vec2(along, VERTEX.y);
		} else {
			if (part > 7.5) {
				vec4 b = bloom[int(phase + 0.5)];
				c = b.xyz;
				lit = b.w;
				s = width * mix(0.5, 1.02, 1.0 - pow(1.0 - b.w, 3.0)) * step(b.w, 0.999);
				// In front of the body it bursts on.
				c += normalize(cam - c) * 0.55;
			}
			vec3 view = normalize(cam - c);
			vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), view));
			p = c + (right * VERTEX.x + cross(view, right) * VERTEX.y) * s;
			q = VERTEX.xy;
		}
	}
	VERTEX = p;
}

float flower(vec2 p, float n, float turn) {
	float a = atan(p.y, p.x) + turn;
	return 0.5 + 0.5 * cos(a * n);
}

void fragment() {
	vec3 col = vec3(0.0);
	vec3 add = vec3(0.0);
	float cover = 0.0;
	float shown = 1.0;
	if (part < 4.5 || part > 8.5) {
		// Everything on the beam stops at its front, and thins out at the far end.
		float head = front * reach;
		shown = (1.0 - smoothstep(head - 0.5, head, along)) * step(0.001, front) * (1.0 - smoothstep(0.86, 1.0, along / reach));
	}
	if (part < 0.5) {
		float x = abs(q.x);
		float edge = smoothstep(0.1, 0.0, abs(x - 0.86));
		float rip = 0.5 + 0.5 * sin(q.y * 4.2 + x * x * 3.4 - age * 15.0);
		rip = pow(rip, 5.0) * (1.0 - smoothstep(0.2, 0.86, x));
		float mid = exp(-x * x * 26.0);
		vec3 c = palette(q.y * 0.07 - age * 0.35);
		float in_ = smoothstep(0.3, 1.6, q.y);
		cover = (edge * 0.6 + rip * 0.42 + mid * 0.5) * in_ * 0.8;
		col = mix(c, vec3(1.0, 0.97, 0.92), mid * 0.6) ;
		add = c * mid * 0.22 * in_;
		shown = (1.0 - smoothstep(front * reach - 0.4, front * reach + 0.3, q.y - back)) * step(0.001, front) * (1.0 - smoothstep(0.88, 1.0, q.y / (reach + back)));
	} else if (part < 1.5) {
		float x = abs(q.x);
		float g = exp(-x * x * 5.0) * (1.0 - smoothstep(0.75, 1.0, x));
		vec3 c = palette(q.y * 0.055 - age * 0.45 + q.x * 0.16);
		cover = g * 0.56;
		col = c;
		add = c * g * 0.2;
	} else if (part < 2.5) {
		if ((lit < 0.0) != (side_of < 0.5)) discard;
		float v = abs(q.y);
		float body = 1.0 - smoothstep(0.72, 1.0, v);
		float line = smoothstep(0.5, 0.62, v) * (1.0 - smoothstep(0.72, 0.86, v));
		float silk = 0.5 + 0.5 * sin(q.x * 9.0 - age * 24.0 + phase * 20.0);
		vec3 c = palette(dye);
		float near = smoothstep(-0.35, 0.35, lit);
		col = mix(c * 0.78, c, near);
		col = mix(col, vec3(1.0), line * 0.65 + silk * silk * 0.2);
		cover = body * mix(0.5, 0.94, near);
		add = c * silk * body * 0.12;
	} else if (part < 3.5) {
		float x = abs(q.x);
		float core = 1.0 - smoothstep(0.42, 0.66, x);
		float rim = 1.0 - smoothstep(0.6, 1.0, x);
		vec3 c = palette(q.y * 0.05 - age * 0.5);
		col = mix(mix(c, vec3(1.0, 0.95, 0.86), 0.45), vec3(1.0), core);
		cover = rim * 0.97;
		add = vec3(1.0, 0.94, 0.86) * core * 0.35;
	} else if (part < 4.5) {
		// A petal: round at the head, a small notch, narrow at the foot.
		vec2 p = q * 2.0 - 1.0;
		float half_ = 0.62 * sqrt(max(0.0, 1.0 - p.y * p.y)) * (0.78 + 0.3 * p.y);
		float notch = smoothstep(0.62, 1.0, p.y) * (1.0 - smoothstep(0.0, 0.22, abs(p.x)));
		float a = (1.0 - smoothstep(half_ - 0.1, half_, abs(p.x))) * (1.0 - notch);
		col = mix(palette(dye), vec3(1.0, 0.97, 0.95), 0.32 + 0.3 * p.y);
		cover = a * lit;
		if (front <= 0.0) shown = 1.0;
	} else if (part < 5.5) {
		float g = q.y / TAU_ * 8.0;
		float f = abs(fract(g) - 0.5) * 2.0;
		vec3 c = palette(floor(g) * 0.2 + 0.1);
		float rib = smoothstep(0.86, 0.97, f);
		float rim = smoothstep(0.9, 0.96, q.x);
		float ring = smoothstep(0.035, 0.0, abs(q.x - 0.62));
		float glow = exp(-q.x * q.x * 5.0);
		col = mix(c, vec3(1.0, 0.95, 0.82), clamp(rib + rim * 0.75 + ring * 0.7, 0.0, 1.0));
		cover = mix(0.56 + 0.1 * sin(q.x * 14.0 - age * 16.0), 0.94, clamp(rib + rim + ring * 0.8, 0.0, 1.0));
		cover = max(cover, glow * 0.8);
		col = mix(col, vec3(1.0), glow * 0.85);
		add = c * 0.1;
	} else if (part < 6.5) {
		float r = length(q);
		float f = flower(q, 6.0, age * 2.6);
		float f2 = flower(q, 6.0, -age * 1.9 + 0.5);
		float a = 1.0 - smoothstep(0.0, 0.07, r - (0.5 + 0.46 * sqrt(f)));
		float b = 1.0 - smoothstep(0.0, 0.07, r - (0.3 + 0.32 * sqrt(f2)));
		col = mix(mix(tint[0], tint[1], smoothstep(0.35, 0.95, r)), vec3(1.0, 0.95, 0.84), b * 0.8);
		cover = max(a * 0.8, b * 0.92);
		add = tint[2] * b * 0.15;
	} else if (part < 7.5) {
		float r = length(q);
		float star = exp(-abs(q.x) * 14.0 - abs(q.y) * 2.6) + exp(-abs(q.y) * 14.0 - abs(q.x) * 2.6);
		float g = exp(-r * r * 6.0);
		col = vec3(1.0, 0.97, 0.9);
		cover = clamp(g * 0.8 + star * 0.7, 0.0, 0.95) * (1.0 - smoothstep(0.8, 1.0, r));
		add = vec3(1.0, 0.9, 0.75) * g * 0.25;
	} else if (part < 8.5) {
		// The splash on a struck foe: a flower that opens, a ring that leaves it.
		float r = length(q);
		float turn = phase * 1.7 + lit * 1.2;
		float f = flower(q, 5.0, turn);
		float size = 0.34 + 0.4 * lit;
		float a = 1.0 - smoothstep(0.0, 0.05, r - size * (0.52 + 0.48 * sqrt(f)));
		float hole = smoothstep(size * 0.05, size * (0.2 + lit), r);
		float ring = smoothstep(0.06, 0.0, abs(r - (0.3 + 0.62 * lit))) * (1.0 - lit) * 0.8;
		float heart = exp(-r * r * mix(26.0, 90.0, lit));
		vec3 c = palette(phase * 0.23 + 0.1);
		float out_ = 1.0 - smoothstep(0.45, 1.0, lit);
		col = mix(mix(c, vec3(1.0, 0.96, 0.9), 0.35 * f), vec3(1.0), clamp(heart + ring * 0.6, 0.0, 1.0));
		cover = clamp(a * hole * 0.72 + ring * 0.7 + heart, 0.0, 0.95) * out_;
		add = c * heart * 0.3 * out_;
	} else {
		float y = q.y;
		float ray = 0.55 + 0.45 * sin(q.x * 5.3 + sin(q.x * 1.7 + age) * 2.0 + phase * 11.0);
		ray *= 0.7 + 0.3 * sin(q.x * 13.0 - age * 3.0);
		vec3 c = mix(palette(q.x * 0.03 + phase * 0.4 - age * 0.08), tint[4], y * 0.7);
		float a = smoothstep(0.0, 0.12, y) * pow(1.0 - y, 1.3) * ray;
		cover = a * 0.74;
		col = c;
		add = c * a * 0.16;
	}
	float k = shown * fade;
	cover = clamp(cover, 0.0, 1.0) * k;
	ALBEDO = col * cover + add * k;
	ALPHA = cover;
}
