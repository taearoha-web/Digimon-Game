shader_type spatial;
// จันทร์สีเลือดล้างภพ on the ground (FoxFx): the court floods with crimson light but for the four
// safe circles, which stay calm blue-white water. Arrows of light on the floor run to the
// nearest circle from wherever one stands, and a gold ring closes on each until the blow.
// One draw. UV: metres from the middle.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
// x, z, radius of the safe circles (from the middle), and the flood's reach.
uniform vec4 safe[4];
uniform float reach = 60.0;
uniform float land = 5.0;
uniform float fade = 1.0;
// The arrows on the floor.
uniform float guide = 1.0;
// 1: the blow itself: the crimson burns white-hot and dies down.
uniform float blow = 0.0;
uniform float life = 1.6;
varying vec2 v_p;

void vertex() {
	v_p = UV;
}

float commas(vec2 p, float turn) {
	float l = length(p);
	float m = 0.0;
	for (int i = 0; i < 3; i++) {
		float r = turn + float(i) * FULL / 3.0;
		vec2 q = vec2(p.x * cos(r) - p.y * sin(r), p.x * sin(r) + p.y * cos(r));
		m = max(m, 1.0 - smoothstep(0.17, 0.20, length(q - vec2(0.36, 0.0))));
		float t = atan(q.y, q.x) / 2.0;
		float w = 0.15 * sqrt(max(1.0 - t, 0.0));
		m = max(m, step(0.0, t) * step(t, 1.0) * (1.0 - smoothstep(w - 0.03, w + 0.01, abs(l - mix(0.40, 0.68, t)))));
	}
	return m;
}

void fragment() {
	vec2 p = v_p;
	float l = length(p);
	if (l > reach) discard;
	float px = 0.5 * (length(dFdx(p)) + length(dFdy(p)));
	float out_ = 1000.0;	// metres outside the nearest safe circle
	vec2 to = vec2(0.0, 1.0);
	float r0 = 1.0;
	for (int i = 0; i < 4; i++) {
		if (safe[i].z > 0.0) {
			vec2 q = p - safe[i].xy;
			float d = length(q) - safe[i].z;
			if (d < out_) {
				out_ = d;
				to = q;
				r0 = safe[i].z;
			}
		}
	}
	float k = clamp(age / max(land, 0.01), 0.0, 1.0);
	float lod = clamp(log2(px * 18.0), 0.0, 5.0);
	float n = textureLod(grain, p * 0.027 + vec2(age * 0.012, -age * 0.018), lod).r;
	float n2 = textureLod(grain, p * 0.083 - vec2(age * 0.03, 0.0), clamp(log2(px * 40.0), 0.0, 5.0)).b;
	vec3 col;
	float a;
	if (out_ > 0.0) {
		// Blood light: clouds of ink, deeper as the blow comes.
		float cloud = n * 0.75 + n2 * 0.4;
		vec3 lo = vec3(0.30, 0.0, 0.06);
		vec3 hi = vec3(0.92, 0.07, 0.10);
		col = mix(lo, hi, smoothstep(0.22, 0.80, cloud + 0.10 * k));
		float flood = age * 55.0 - l + (n - 0.5) * 9.0;
		float full = smoothstep(0.0, 1.5, flood);
		a = full * mix(0.60, 0.80, k);
		// Waves drawn towards the safe light.
		float ring_ = fract(out_ * 0.16 + age * 0.55);
		float wave = smoothstep(0.72, 0.94, ring_) * (1.0 - smoothstep(0.95, 1.0, ring_));
		col = mix(col, vec3(1.0, 0.36, 0.22), wave * 0.30);
		// Arrows: in lanes round each safe circle, all pointing in.
		float ang = atan(to.y, to.x);
		float lanes = 10.0;
		float lane = (fract(ang / FULL * lanes) - 0.5) * 2.0;
		float half_lane = (out_ + r0) * FULL / lanes * 0.5;
		float x = abs(lane) * half_lane;
		float w = min(half_lane * 0.55, 1.7);
		float run = fract((out_ - x * 0.85) / 6.4 + age * 0.8);
		float arrow = smoothstep(0.0, 0.04, run) * (1.0 - smoothstep(0.24, 0.30, run)) * (1.0 - smoothstep(w - 0.12, w + px * 0.5, x));
		arrow *= smoothstep(0.6, 2.0, out_) * mix(1.0, 0.30, smoothstep(7.0, 15.0, out_)) * (1.0 - smoothstep(24.0, 34.0, out_)) * smoothstep(0.2, 0.7, age) * guide;
		col = mix(col, vec3(0.70, 0.92, 1.0), arrow * 0.90);
		a = max(a, arrow * 0.92);
		// The ring that closes on the circle: when it touches, the moon falls.
		float gap = (1.0 - k) * 11.0;
		float ring = 1.0 - smoothstep(0.16 + px, 0.34 + px * 1.6, abs(out_ - gap - 0.3));
		col = mix(col, vec3(1.0, 0.84, 0.40), ring);
		a = max(a, ring * full);
		// The flood's front, and its far edge.
		float hot = exp(-abs(flood) * 0.45) * (1.0 - smoothstep(0.9, 1.3, age));
		col = mix(col, vec3(1.0, 0.72, 0.42), hot);
		a = max(a, hot * 0.9);
		float edge = 1.0 - smoothstep(0.35, 0.6, reach - l);
		col = mix(col, vec3(1.0, 0.80, 0.36), edge);
		// Dark lip outside the safe ring: it cuts the light out on any ground.
		float lip = 1.0 - smoothstep(0.25, 0.9, out_);
		col = mix(col, vec3(0.16, 0.0, 0.08), lip * 0.85);
		a = max(a, lip * 0.9 * smoothstep(0.0, 0.2, age));
		if (blow > 0.5) {
			// It lands: white-hot from the middle out, then embers in the ink.
			float t = age;
			float wave_t = clamp((t * 190.0 - l) / 14.0, 0.0, 1.0);
			float burn = exp(-t * 3.4) * wave_t;
			float vein = 1.0 - smoothstep(0.04, 0.34, textureLod(grain, p * 0.055, lod).g);
			float heat = clamp(burn * 1.15 + vein * exp(-t * 1.7) * 0.75 + (cloud - 0.5) * 0.35, 0.0, 1.0);
			col = fox_ramp(2.0, heat);
			float gone = smoothstep(life * 0.35, life, t);
			a = clamp(0.9 - smoothstep(-0.25, 0.25, gone * 1.4 - cloud - vein * 0.25), 0.0, 1.0);
			a *= 1.0 - gone;
		}
	} else {
		// The safe light: still water, a bright shore, the three commas turning slowly.
		float q = length(to) / r0;
		float shore = 1.0 - smoothstep(0.34 + px, 0.52 + px * 1.5, -out_);
		float rip = fract(q * 2.2 - age * 0.5);
		float ripple = smoothstep(0.80, 0.94, rip) * (1.0 - smoothstep(0.95, 1.0, rip));
		col = mix(vec3(0.66, 0.90, 1.0), vec3(0.24, 0.60, 0.98), smoothstep(0.0, 1.0, q));
		col = mix(col, vec3(0.94, 1.0, 1.0), ripple * 0.7);
		float c = commas(to / r0, age * 0.7);
		col = mix(col, vec3(0.98, 1.0, 1.0), c * 0.75);
		a = 0.70 + 0.2 * ripple + c * 0.2;
		col = mix(col, vec3(1.0), shore);
		a = max(a, shore);
		a *= smoothstep(0.0, 0.25, age);
		if (blow > 0.5) {
			a = max(shore, 0.8) * (1.0 - smoothstep(life * 0.55, life, age));
		}
	}
	a = clamp(a, 0.0, 1.0) * fade;
	if (blow < 0.5) {
		a *= 1.0 - smoothstep(0.0, 0.2, age - land);
	}
	ALBEDO = col * a;
	ALPHA = a;
}
