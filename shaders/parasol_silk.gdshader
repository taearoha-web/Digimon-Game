shader_type spatial;
// The umbrella caster's coloured light and cloth, alpha blended so the rainbow keeps its
// hues on a sunny meadow (an additive one burns to white there).
//   0 rainbow ribbon on a strip (UV.x across, UV.y 1 at its start), drawn out from its
//     start in the first p1 of its life, times COLOR (many strips in one mesh)   1 silk curtain on a tube (UV.x round, UV.y 1 at
//     the foot): folds, painted flowers, gold hems; p1 how far it has come down
//   2 the umbrella printed on the ground: ribs, scallops and flowers; p1 its opening
//   3 a scalloped rainbow ring running out   4 a rainbow arch (the quad's upper half)
//   5 a soft pool of colour   6 shafts of coloured light on a column
// INSTANCE_CUSTOM (MultiMesh): x start delay, y seed.
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform int mode = 0;
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
uniform float gain = 1.0;
uniform float p1 = 0.3;
uniform float panels = 10.0;
uniform float prism = 1.0;
uniform float wave = 0.0;
uniform vec4 c_a : source_color = vec4(0.94, 0.28, 0.35, 1.0);
uniform vec4 c_b : source_color = vec4(1.0, 0.60, 0.72, 1.0);
uniform vec4 c_gold : source_color = vec4(1.0, 0.85, 0.47, 1.0);
varying float v_k;
varying float v_seed;
varying vec3 v_paint;

vec3 rainbow(float h) {
	h = clamp(h, 0.0, 1.0) * 6.0;
	vec3 c = mix(vec3(0.96, 0.27, 0.36), vec3(1.0, 0.58, 0.25), clamp(h, 0.0, 1.0));
	c = mix(c, vec3(1.0, 0.86, 0.36), clamp(h - 1.0, 0.0, 1.0));
	c = mix(c, vec3(0.46, 0.88, 0.56), clamp(h - 2.0, 0.0, 1.0));
	c = mix(c, vec3(0.42, 0.82, 1.0), clamp(h - 3.0, 0.0, 1.0));
	c = mix(c, vec3(0.62, 0.50, 1.0), clamp(h - 4.0, 0.0, 1.0));
	return mix(c, vec3(1.0, 0.56, 0.78), clamp(h - 5.0, 0.0, 1.0));
}

vec2 bloom(vec2 q, float turn) {
	float r = length(q);
	float a = atan(q.y, q.x) + turn;
	float edge = 0.62 + 0.38 * sqrt(abs(cos(a * 2.5)));
	return vec2(1.0 - smoothstep(edge - 0.1, edge, r), 1.0 - smoothstep(0.2, 0.28, r));
}

void vertex() {
	float lt = age - INSTANCE_CUSTOM.x;
	v_seed = INSTANCE_CUSTOM.y;
	v_paint = COLOR.rgb;
	v_k = clamp(lt / max(life, 0.001), 0.0, 1.0);
	if (mode == 1) {
		float loose = UV.y;
		VERTEX.xz *= 1.0 + (sin(UV.x * 62.83 + age * 2.4) * 0.03 + sin(UV.x * 18.85 - age * 3.1) * 0.035) * (0.3 + loose);
	}
	if (wave > 0.0) {
		VERTEX += NORMAL * sin(UV.y * 14.0 - age * 7.0 + v_seed * 6.0) * wave;
	}
	VERTEX *= step(0.0, lt) * step(lt, life);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p.y = -p.y;
	float r = length(p);
	float ang = atan(p.y, p.x);
	float al = 0.0;
	vec3 col = vec3(1.0);
	if (mode == 0) {
		float y = 1.0 - UV.y;
		float across = abs(UV.x - 0.5) * 2.0;
		float shown = 1.0 - smoothstep(v_k / max(p1, 0.01) - 0.05, v_k / max(p1, 0.01), y);
		float gone = smoothstep((v_k - 0.55) / 0.45 - 0.12, (v_k - 0.55) / 0.45, y);
		col = mix(mix(c_a.rgb, c_b.rgb, UV.x), rainbow(UV.x), prism) * v_paint;
		float streak = pow(0.5 + 0.5 * sin(y * 26.0 - age * 22.0 + UV.x * 5.0), 6.0);
		col = mix(col, vec3(1.0), streak * 0.5 + (1.0 - smoothstep(0.0, 0.16, across)) * 0.35);
		al = (1.0 - smoothstep(0.82, 1.0, across)) * smoothstep(0.0, 0.05, y) * (1.0 - smoothstep(0.9, 1.0, y)) * shown * gone * 0.92;
	} else if (mode == 1) {
		float y = UV.y;
		float fold = sin(UV.x * 62.83 + sin(y * 5.0) * 0.4);
		float cell = UV.x * 10.0;
		vec2 q = vec2((fract(cell) - 0.5) * 1.1, y - 0.62 + 0.12 * step(0.5, fract(cell * 0.5))) / 0.17;
		vec2 fl = bloom(q, 1.57);
		col = mix(c_b.rgb, c_a.rgb, smoothstep(0.0, 1.0, y));
		col = mix(col, rainbow(fract(UV.x * 2.0 + age * 0.05)), prism * 0.55);
		col *= 0.94 + 0.14 * fold;
		col = mix(col, vec3(1.0, 0.96, 0.97), fl.x * 0.85);
		col = mix(col, c_gold.rgb, fl.y);
		float scallop = 0.035 * abs(sin(UV.x * 62.83));
		float hem = max(smoothstep(0.90 - scallop, 0.915 - scallop, y), 1.0 - smoothstep(0.03, 0.045, y));
		col = mix(col, c_gold.rgb, hem);
		float drop_ = 1.0 - smoothstep(p1 - 0.03, p1, y);
		float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
		al = drop_ * (mix(0.78, 0.46, facing) + 0.10 * fold + 0.5 * hem + fl.x * 0.4) * (1.0 - smoothstep(0.985, 1.0, y));
	} else if (mode == 2) {
		float o = max(p1, 0.02);
		float cell = (ang / 6.2832 + 0.5) * panels;
		float f = fract(cell) - 0.5;
		float odd = mod(floor(cell), 2.0);
		// The hem curves in between the ribs, as the paper does.
		float hem_r = o * (0.965 - 0.075 * cos(f * 3.1416));
		float v = r / hem_r;
		float wide = max(v, 0.05) * 6.2832 / panels;
		float inside = 1.0 - smoothstep(0.985, 1.0, v);
		col = mix(mix(c_a.rgb, c_b.rgb, smoothstep(0.2, 1.0, v)), rainbow(fract(cell / panels)), prism * 0.6);
		float wash = (0.34 + 0.24 * smoothstep(0.2, 1.0, v) + 0.08 * odd) * inside;
		float rib = (1.0 - smoothstep(0.010, 0.024, (0.5 - abs(f)) * wide)) * step(0.17, v) * inside;
		float hem = (1.0 - smoothstep(0.0, 0.028, abs(v - 0.965))) ;
		float ring = 1.0 - smoothstep(0.004, 0.016, min(abs(v - 0.3), abs(v - 0.86)));
		vec2 fl = bloom(vec2(f * wide, v - mix(0.61, 0.55, odd)) / mix(0.20, 0.12, odd), 1.5708);
		float hub = bloom(p / (0.17 * o), age * 0.4).x;
		al = wash;
		float ink = max(max(rib * 0.8, ring * 0.7), hem) * inside;
		col = mix(col, c_gold.rgb, clamp(ink, 0.0, 1.0));
		al = max(al, ink * 0.9);
		col = mix(col, vec3(1.0, 0.95, 0.97), fl.x * inside);
		al = max(al, fl.x * inside * 0.78);
		col = mix(col, c_gold.rgb, max(fl.y, hub) * inside);
		al = max(al, max(fl.y, hub) * inside * 0.92);
	} else if (mode == 3) {
		float e = 1.0 - pow(1.0 - v_k, 3.0);
		float scallop = 0.05 * abs(sin(ang * panels * 0.5)) * e;
		float r0 = mix(0.08, 0.93, e) + scallop - 0.04;
		float w = mix(0.30, 0.17, e) * max(p1, 0.1);
		float t = (r - (r0 - w)) / w;
		col = mix(mix(c_a.rgb, c_b.rgb, t), rainbow(1.0 - t), prism);
		col = mix(col, vec3(1.0), smoothstep(0.86, 0.98, t) * 0.8);
		al = smoothstep(0.0, 0.18, t) * (1.0 - smoothstep(0.97, 1.03, t)) * (1.0 - smoothstep(0.55, 1.0, v_k)) * 0.85;
		al = max(al, smoothstep(r0 - 0.6, r0, r) * step(r, r0) * 0.22 * (1.0 - smoothstep(0.4, 0.9, v_k)));
	} else if (mode == 4) {
		float t = (r - 0.62) / 0.34;
		float a01 = ang / 3.1416;
		float drawn = 1.0 - smoothstep(v_k / max(p1, 0.01) - 0.08, v_k / max(p1, 0.01), a01);
		col = rainbow(1.0 - t);
		col = mix(col, vec3(1.0), pow(0.5 + 0.5 * sin(a01 * 18.0 - age * 6.0), 8.0) * 0.45);
		al = smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.88, 1.0, t)) * step(0.0, p.y) * smoothstep(0.0, 0.1, p.y) * drawn * 0.8;
	} else if (mode == 5) {
		col = mix(c_a.rgb, c_b.rgb, smoothstep(0.0, 0.8, r));
		al = pow(max(1.0 - r, 0.0), max(p1, 0.2)) * 0.8;
	} else if (mode == 6) {
		float y = 1.0 - UV.y;
		float cell = UV.x * panels;
		float f = abs(fract(cell) - 0.5) * 2.0;
		float facing = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.8);
		col = mix(mix(c_a.rgb, c_b.rgb, fract(cell * 0.5)), rainbow(fract(floor(cell) / panels + v_seed)), prism);
		col = mix(col, vec3(1.0), 0.25);
		float beam = 1.0 - smoothstep(0.35, 0.95, f);
		al = beam * facing * smoothstep(0.0, 0.05, y) * (1.0 - smoothstep(p1, 1.0, y)) * (0.75 + 0.25 * sin(age * 5.0 + floor(cell) * 2.0)) * 0.55;
	}
	al = clamp(al * gain, 0.0, 1.0) * fade;
	if (al < 0.004) {
		discard;
	}
	ALBEDO = col;
	ALPHA = al;
}
