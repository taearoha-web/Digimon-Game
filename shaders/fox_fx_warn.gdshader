shader_type spatial;
// The nine-tailed fox's warnings on the ground (FoxFx.telegraph): vermilion ink laid with a wide
// brush, a gold rim right on the edge of the blow, foxfire licking up along it. The ink fills
// from the fox outwards (a circle from its middle) and is full when the blow lands. One mesh
// and one draw for all shapes of a move; the shape is worked out here in metres.
//   UV       piece 0: metres from the shape's origin, x across and y ahead of it
//            piece 1 (the foxfire standing on the rim): metres along the rim, height 0..1
//   UV2      x the piece, y the second the shape lands
//   CUSTOM0  x shape (0 circle, 1 fan, 2 line), y radius or length, z half angle or width, w seed
//   CUSTOM1  x the angle to the neighbour strip on its -x side, y on its +x side (0: none),
//            z sign: 0 none, 1 claw marks, 2 arrows, 3 three commas
//   COLOR.r  0 the blow hurts (vermilion), 1 it does not (a foxfire gate)
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
uniform float fade = 1.0;
varying vec2 v_p;
varying vec4 v_a;
varying vec4 v_b;
varying vec3 v_c;	// piece, second it lands, tone
varying float v_near;

void vertex() {
	v_p = UV;
	v_a = CUSTOM0;
	v_b = CUSTOM1;
	v_c = vec3(UV2.x, UV2.y, COLOR.r);
	v_near = 1.0;
	if (UV2.x > 0.5) {
		float k = clamp(age / max(UV2.y, 0.01), 0.0, 1.0);
		float tall = mix(0.55, 1.0, k) * smoothstep(0.0, 0.3, age);
		VERTEX.y += UV.y * CUSTOM0.w * tall;
		v_near = smoothstep(1.5, 5.0, distance((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, CAMERA_POSITION_WORLD));
	}
}

float line_in(vec2 p, vec2 size) {
	return min(size.y * 0.5 - abs(p.x), min(p.y, size.x - p.y));
}

vec2 turned(vec2 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(p.x * c - p.y * s, p.x * s + p.y * c);
}

float commas(vec2 p, float turn) {
	float l = length(p);
	float m = 0.0;
	for (int i = 0; i < 3; i++) {
		vec2 q = turned(p, turn + float(i) * FULL / 3.0);
		m = max(m, 1.0 - smoothstep(0.17, 0.20, length(q - vec2(0.36, 0.0))));
		float t = atan(q.y, q.x) / 2.0;
		float w = 0.15 * sqrt(max(1.0 - t, 0.0));
		m = max(m, step(0.0, t) * step(t, 1.0) * (1.0 - smoothstep(w - 0.03, w + 0.01, abs(l - mix(0.40, 0.68, t)))));
	}
	return m;
}

void fragment() {
	float land = max(v_c.y, 0.01);
	float k = clamp(age / land, 0.0, 1.0);
	float after = age - land;
	float leave = (1.0 - smoothstep(0.0, 0.16, after)) * fade;
	float blue = step(0.5, v_c.z);
	vec3 col;
	float a;
	if (v_c.x > 0.5) {
		// Foxfire on the rim.
		float n = texture(grain, vec2(v_p.x * 0.17, v_p.y * 0.3 - age * 0.85)).r;
		float n2 = texture(grain, vec2(v_p.x * 0.43 + 0.3, v_p.y * 0.55 - age * 1.5)).b;
		float d = (1.0 - v_p.y) * 1.15 - (n * 0.85 + n2 * 0.45) * (0.25 + v_p.y) - 0.02;
		a = smoothstep(0.0, 0.1, d) * 0.92 * leave * v_near;
		col = fox_ramp(1.0, d * 1.15 + 0.12);
		ALBEDO = col * a;
		ALPHA = a;
	} else {
		float shape = floor(v_a.x + 0.5);
		vec2 p = v_p;
		float l = length(p);
		float px = 0.5 * (length(dFdx(p)) + length(dFdy(p)));
		float inside;	// metres in from the edge
		float way;		// metres the ink has to run to here
		float reach = v_a.y;
		vec2 brush;		// metres along the stroke, across it
		if (shape < 0.5) {
			inside = reach - l;
			way = l;
			brush = vec2(atan(p.y, p.x) * reach * 0.7 + l * 1.4, l);
		} else if (shape < 1.5) {
			float ang = atan(p.x, p.y);
			float side = v_a.z - abs(ang);
			// (Half a metre round its point is hit from any side, as in FoxMoves.hits.)
			inside = max(min(reach - l, side < 1.57 ? l * sin(side) : l), 0.5 - l);
			way = l;
			brush = vec2(ang * l, l);
		} else {
			inside = line_in(p, v_a.yz);
			float ang = atan(p.x, p.y);
			if (v_b.x > 0.0) {
				if (ang < -v_b.x * 0.5) discard;
				inside = max(inside, line_in(turned(p, -v_b.x), v_a.yz));
			}
			if (v_b.y > 0.0) {
				if (ang > v_b.y * 0.5) discard;
				inside = max(inside, line_in(turned(p, v_b.y), v_a.yz));
			}
			way = p.y;
			brush = vec2(p.y, p.x);
		}
		if (inside < -0.06) discard;
		float lod = clamp(log2(px * 60.0), 0.0, 5.0);
		float s1 = textureLod(grain, vec2(brush.x * 0.021 + v_a.w, brush.y * 0.23), lod).r;
		float s2 = textureLod(grain, vec2(brush.x * 0.05, brush.y * 0.71 + v_a.w), lod).b;
		float ink = s1 * 0.6 + s2 * 0.5;
		// The ink's front: ragged on its way, exact at the end.
		float front = k * reach - way + (ink - 0.5) * 2.2 * (1.0 - k) * smoothstep(0.0, 0.1, k);
		float full = smoothstep(0.0, 0.12 + px, front);
		vec3 wash = mix(vec3(0.78, 0.07, 0.09), vec3(0.14, 0.40, 0.86), blue);
		vec3 deep = mix(vec3(0.90, 0.10, 0.06), vec3(0.20, 0.60, 1.0), blue);
		vec3 dark = mix(vec3(0.23, 0.01, 0.05), vec3(0.03, 0.07, 0.34), blue);
		vec3 gold = mix(vec3(1.0, 0.80, 0.36), vec3(0.74, 0.96, 1.0), blue);
		col = mix(wash, deep, full);
		a = mix(0.58 + 0.22 * ink, 0.80 + 0.16 * ink, full);
		// Dry strokes: darker threads where the brush ran out of ink.
		float dry = 1.0 - smoothstep(0.26, 0.46, ink);
		col = mix(col, dark, dry * mix(0.42, 0.6, full));
		col = mix(col, gold, smoothstep(0.66, 0.86, ink) * 0.28 * full);
		// The sign of the move.
		float sign_ = 0.0;
		if (v_b.z > 2.5) {
			sign_ = commas(p / reach, -age * 1.6);
		} else if (v_b.z > 1.5) {
			float wide = v_a.z;
			float step_ = wide * 0.75;
			float at = fract((p.y - abs(p.x) * 0.85) / step_ - age * 1.6);
			sign_ = smoothstep(0.0, 0.05, at) * (1.0 - smoothstep(0.26, 0.34, at)) * (1.0 - smoothstep(0.30, 0.36, abs(p.x) / wide));
		} else if (v_b.z > 0.5) {
			float ang = atan(p.x, p.y);
			float open = max(cos(ang / v_a.z * 1.5708), 0.0);
			for (int i = 0; i < 3; i++) {
				float r = reach * (0.44 + 0.24 * float(i)) + ang * 1.5;
				float w = 0.75 * pow(open, 0.6) + (ink - 0.5) * 0.5;
				sign_ = max(sign_, 1.0 - smoothstep(w - 0.12, w + px, abs(l - r)));
			}
			sign_ *= step(0.02, open);
		}
		col = mix(col, mix(dark, gold, full), sign_ * mix(0.62, 0.8, full));
		a = max(a, sign_ * mix(0.6, 0.94, full));
		// The front itself, white-hot.
		float hot = exp(-abs(front) * 2.6) * step(0.004, k) * (1.0 - step(1.0, k));
		col = mix(col, vec3(1.0, 0.95, 0.80), hot);
		a = max(a, hot * 0.96);
		// It beats slowly as the blow comes near.
		float beat = smoothstep(0.7, 0.95, k) * (0.5 + 0.5 * sin(age * FULL * 2.4));
		col = mix(col, gold, beat * 0.22 * full);
		// The rim: gold on a dark stroke, right on the edge of the blow.
		float wide = 0.17 + px * 0.8;
		float under = 1.0 - smoothstep(wide * 2.2, wide * 2.2 + 0.28, inside + (s2 - 0.4) * 0.3);
		col = mix(col, dark, under * 0.92);
		a = max(a, under * 0.92);
		float rim = smoothstep(-0.02, 0.05, inside) * (1.0 - smoothstep(wide, wide + 0.05 + px * 0.5, inside));
		col = mix(col, gold, rim);
		a = max(a, rim);
		a *= smoothstep(-0.05, 0.02, inside);
		// It is laid in one stroke, and bursts with the blow.
		a *= smoothstep(0.0, 0.16, age + 0.02) * leave;
		col = mix(col, mix(vec3(1.0, 0.56, 0.20), vec3(0.62, 0.92, 1.0), blue), smoothstep(0.0, 0.04, after) * 0.8);
		ALBEDO = col * a;
		ALPHA = a;
	}
}
