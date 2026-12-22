shader_type spatial;
// The umbrella caster's painted umbrellas (ParasolMeshes "parasol", "parasol_lite" and the
// nine-tier "chatr"): oiled paper in two hues, ribs, a ring of painted flowers and a gold
// hem drawn here, so one mesh is every umbrella. "open" folds it shut (0) or wide (1).
// Vertex data: UV = (turn round the canopy, 0 at the hub .. 1 at the hem), COLOR the paint
// of the solid parts, COLOR.a how self-lit, UV2 = (1 if the part folds, 0 solid / 1 paper /
// 2 + tier of the chatr). INSTANCE_CUSTOM (MultiMesh): x start delay, y seed, z own spin
// (rad/s), w 1..9 one of the nine colours (0: canopy_a / canopy_b).
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always, shadows_disabled;
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
uniform float open = 1.0;
uniform float alpha = 1.0;
uniform float glow = 0.0;
uniform float panels = 10.0;
uniform vec4 canopy_a : source_color = vec4(0.94, 0.28, 0.35, 1.0);
uniform vec4 canopy_b : source_color = vec4(0.78, 0.13, 0.25, 1.0);
uniform vec4 flower : source_color = vec4(1.0, 0.93, 0.95, 1.0);
uniform vec4 trim : source_color = vec4(1.0, 0.85, 0.47, 1.0);
uniform vec4 rim_light : source_color = vec4(1.0, 0.75, 0.85, 1.0);
uniform float rim = 0.5;
const float APEX = 0.3;
varying vec3 v_wn;
varying vec4 v_paint;
varying vec2 v_part;
varying float v_on;
varying float v_nine;

vec3 nine(float k) {
	if (k < 1.5) { return vec3(0.94, 0.27, 0.34); }
	if (k < 2.5) { return vec3(1.0, 0.52, 0.22); }
	if (k < 3.5) { return vec3(1.0, 0.78, 0.25); }
	if (k < 4.5) { return vec3(0.45, 0.80, 0.36); }
	if (k < 5.5) { return vec3(0.18, 0.74, 0.68); }
	if (k < 6.5) { return vec3(0.28, 0.66, 0.98); }
	if (k < 7.5) { return vec3(0.42, 0.42, 0.95); }
	if (k < 8.5) { return vec3(0.68, 0.38, 0.95); }
	return vec3(1.0, 0.48, 0.72);
}

void vertex() {
	float lt = age - INSTANCE_CUSTOM.x;
	v_on = step(0.0, lt);
	v_nine = INSTANCE_CUSTOM.w;
	v_paint = COLOR;
	v_part = UV2;
	if (UV2.y > 1.5) {
		// The chatr's tiers settle one by one, from the great one below to the tip.
		float tier = UV2.y - 2.0;
		float k = clamp(open * 3.0 - tier * 0.22, 0.0, 1.0);
		float pop = k * (2.2 - 1.2 * k);
		VERTEX.xz *= max(pop, 0.001);
		VERTEX.y += (1.0 - k) * 0.5;
	} else if (UV2.x > 0.5) {
		float r = length(VERTEX.xz);
		if (r > 0.0001) {
			vec2 d = VERTEX.xz / r;
			vec2 q = vec2(r, VERTEX.y - APEX);
			float a = -(1.0 - open) * 1.12;
			float c = cos(a);
			float s = sin(a);
			q = vec2(q.x * c - q.y * s, q.x * s + q.y * c);
			// Shut, the paper falls in pleats between the ribs.
			float pleat = abs(fract(UV.x * panels) - 0.5) * 2.0;
			q.x = max(q.x, 0.03) * mix(mix(0.62, 1.0, pleat), 1.0, open);
			VERTEX = vec3(d.x * q.x, q.y + APEX, d.y * q.x);
			vec2 n = vec2(length(NORMAL.xz) * sign(dot(NORMAL.xz, d) + 0.0001), NORMAL.y);
			n = vec2(n.x * c - n.y * s, n.x * s + n.y * c);
			vec3 side = NORMAL - vec3(d.x, 0.0, d.y) * dot(NORMAL.xz, d);
			side.y = 0.0;
			NORMAL = normalize(vec3(d.x * n.x, n.y, d.y * n.x) + side);
		}
	}
	float turn = INSTANCE_CUSTOM.z * lt;
	float tc = cos(turn);
	float ts = sin(turn);
	VERTEX.xz = vec2(VERTEX.x * tc + VERTEX.z * ts, -VERTEX.x * ts + VERTEX.z * tc);
	NORMAL.xz = vec2(NORMAL.x * tc + NORMAL.z * ts, -NORMAL.x * ts + NORMAL.z * tc);
	VERTEX *= v_on;
	v_wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

// A painted five-petal flower of radius 1: x the petals, y the heart.
vec2 bloom(vec2 q, float turn) {
	float r = length(q);
	float a = atan(q.y, q.x) + turn;
	float edge = 0.62 + 0.38 * sqrt(abs(cos(a * 2.5)));
	return vec2(1.0 - smoothstep(edge - 0.1, edge, r), 1.0 - smoothstep(0.2, 0.28, r));
}

void fragment() {
	vec3 n = normalize(v_wn);
	vec3 to_eye = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	bool under = v_part.y > 0.5 && dot(n, to_eye) < 0.0;
	if (dot(n, to_eye) < 0.0) {
		n = -n;
	}
	vec3 ca = canopy_a.rgb;
	vec3 cb = canopy_b.rgb;
	if (v_nine > 0.5) {
		ca = nine(v_nine);
		cb = ca * ca * 0.86;
	}
	vec3 base = v_paint.rgb;
	float lit_k = v_paint.a;
	float a = alpha;
	if (v_part.y > 1.5) {
		// Crystal tiers: each its own hue, faceted, with a gold hem.
		float tier = v_part.y - 2.0;
		float seg = UV.x * 24.0;
		float facet = 0.5 + 0.5 * step(0.5, fract(seg));
		vec3 hue_ = mix(ca, cb, tier / 8.0);
		base = mix(hue_, vec3(1.0), 0.05 + 0.22 * facet * UV.y);
		float scallop = 0.12 * abs(sin(seg * 3.1416 * 0.5));
		float hem = smoothstep(0.84 - scallop, 0.88 - scallop, UV.y);
		base = mix(base, trim.rgb, hem);
		lit_k = 0.45 + 0.35 * hem;
		a *= mix(0.84, 1.0, hem);
	} else if (v_part.y > 0.5) {
		float v = UV.y;
		float cell = UV.x * panels;
		float f = fract(cell) - 0.5;
		float odd = mod(floor(cell), 2.0);
		base = mix(cb, ca, smoothstep(0.0, 0.75, v));
		base = mix(base, base * 1.12 + 0.03, odd);
		// Two gold rings and the ring of painted flowers between them.
		float wide = max(v, 0.05) * 6.2832 / panels;
		float line = 1.0 - smoothstep(0.008, 0.02, min(abs(v - 0.3), abs(v - 0.9)));
		vec2 q = vec2(f * wide, v - mix(0.62, 0.55, odd)) / mix(0.21, 0.13, odd);
		vec2 leaf = vec2(abs(f) * wide - 0.17, v - 0.72) / vec2(0.09, 0.05);
		base = mix(base, vec3(0.36, 0.68, 0.42), (1.0 - smoothstep(0.7, 1.0, length(leaf))) * 0.8);
		vec2 fl = bloom(q, 1.5708 + odd * 0.6);
		vec3 petal_c = mix(flower.rgb, ca * 0.5 + flower.rgb * 0.5, smoothstep(0.75, 0.15, length(q)) * 0.7);
		base = mix(base, petal_c, fl.x);
		base = mix(base, trim.rgb, max(fl.y, line * 0.85));
		// The hub's rosette, the ribs and the scalloped hem.
		float hub = bloom(vec2(cos(UV.x * 6.2832), sin(UV.x * 6.2832)) * v / 0.17, 0.0).x;
		base = mix(base, trim.rgb, hub);
		float rib = 1.0 - smoothstep(0.012, 0.03, (0.5 - abs(f)) * wide);
		base = mix(base, under ? vec3(0.86, 0.66, 0.38) : cb * 0.62, rib * (under ? 0.95 : 0.55));
		float hem = smoothstep(0.945, 0.96, v);
		base = mix(base, trim.rgb, hem);
		lit_k = under ? 0.32 : 0.22;
		if (under) { base *= 0.9; }
	}
	float d = dot(n, normalize(vec3(-0.35, 0.8, 0.45)));
	float lit = smoothstep(-0.2, 0.05, d) * 0.6 + smoothstep(0.45, 0.6, d) * 0.4;
	vec3 shade = base * vec3(0.66, 0.56, 0.72);
	vec3 col = mix(mix(shade, base, lit), base * 1.05, clamp(lit_k + glow * 0.6, 0.0, 1.0));
	float edge = pow(1.0 - clamp(dot(n, to_eye), 0.0, 1.0), 2.4);
	col += rim_light.rgb * edge * rim;
	col += base * glow * 0.35;
	a *= smoothstep(0.0, 1.0, fade) * v_on;
	if (a < 0.02) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
