shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

// The shrine's floor (FoxShrineArt).
//   court 1: the round court's polished slabs with the nine-tailed mandala inlaid in gold and
//   vermilion; its rings lie 10, 17 (the claws' reach), 25 and 34 m (the tails' reach) from
//   the fox. court 0: the garden round it: raked gravel, moss (UV.x = metres to its edge,
//   below 0 on it) and the paved way (UV.y the same).
// awake 0 silver-gold under a calm moon .. 1 every line of the inlay burning.
uniform int court = 0;
uniform float awake = 0.0;
uniform vec2 heart = vec2(0.0, -12.0);
uniform vec3 moon_at = vec3(0.0, 34.0, -175.0);
varying vec3 wpos;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float line(float d, float half_width, float soft) {
	return 1.0 - smoothstep(half_width - soft, half_width + soft, abs(d));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz - heart;
	float r = length(p);
	float soft = length(fwidth(p)) * 0.6 + 0.004;
	vec3 col;
	vec3 light = vec3(0.0);
	float polish = 0.0;
	if (court == 1) {
		float turn = atan(p.x, p.y);
		// Slabs in rings, each ring half a slab on from the last.
		float ring = floor(r / 2.4);
		float count = max(6.0, floor((ring + 0.5) * 5.2));
		float slab = turn / 6.2831853 * count + ring * 0.5;
		float tone = hash(vec2(ring, mod(floor(slab), count)));
		float seam = line(fract(r / 2.4) * 2.4, 0.03, soft);
		float side = abs(fract(slab) - 0.5);
		seam = max(seam, 1.0 - smoothstep(0.03 - soft, 0.03 + soft, (0.5 - side) * 6.2831853 * r / count));
		col = mix(vec3(0.27, 0.24, 0.47), vec3(0.36, 0.33, 0.58), tone);
		col = mix(col, vec3(0.38, 0.25, 0.42), awake * 0.85);
		col *= 1.0 - seam * 0.45;
		polish = 0.7 + 0.3 * tone;
		// Nine tails sweep out from the heart, swelling and ending in a flame.
		float q = clamp((r - 6.6) / 25.0, 0.0, 1.0);
		float sector = 6.2831853 / 9.0;
		float bend = 0.30 * sin(q * 4.4 - 0.5);
		float slope = r * 0.30 * 4.4 / 25.0 * cos(q * 4.4 - 0.5);
		float across = (fract((turn + bend) / sector + 0.5) - 0.5) * sector * r / sqrt(1.0 + slope * slope);
		float wide = 4.1 * pow(q, 0.62) * pow(1.0 - q, 0.55) * (0.7 + 0.5 * q);
		float d = abs(across) - wide;
		float inside = 1.0 - smoothstep(-soft, soft, d);
		float tip = smoothstep(-0.02, 0.02, q - 0.70 - 0.055 * sin(across * 2.6 + 0.8) - 0.03 * abs(across));
		vec3 fur = mix(vec3(0.52, 0.48, 0.74), vec3(0.82, 0.78, 0.98), q);
		vec3 flame = mix(vec3(0.66, 0.085, 0.055), vec3(0.88, 0.24, 0.08), smoothstep(0.7, 1.0, q));
		fur = mix(fur, vec3(0.46, 0.29, 0.42), awake * 0.85);
		// Awake, the filled shapes go dark and only the lines burn: warnings must stand out.
		flame = mix(flame, vec3(0.27, 0.06, 0.10), awake * 0.85);
		vec3 tail = mix(fur, flame, tip);
		// Strands of fur along the tail.
		tail *= 0.90 + 0.14 * smoothstep(0.2, 0.8, abs(fract(across / max(wide, 0.2) * 2.5) - 0.5) * 2.0) * (1.0 - tip);
		col = mix(col, tail, inside);
		float gold = line(d, 0.13, soft) * step(6.6, r) * step(r, 31.6);
		gold = max(gold, line(d + 0.42, 0.045, soft) * step(7.6, r) * step(r, 30.4) * 0.8);
		// A foxfire between each two tails.
		float between_tails = (fract((turn + bend) / sector) - 0.5) * sector * r;
		float drop_q = clamp((r - 26.4) / 4.6, 0.0, 1.0);
		float drop = 0.95 * sqrt(drop_q) * (1.0 - drop_q) * 2.0;
		float ember = (1.0 - smoothstep(-soft, soft, abs(between_tails) - drop)) * step(26.4, r) * step(r, 31.0);
		col = mix(col, mix(vec3(0.16, 0.42, 0.62), vec3(0.50, 0.24, 0.14), awake), ember * mix(0.75, 0.3, awake));
		light += mix(vec3(0.05, 0.16, 0.25), vec3(0.30, 0.10, 0.02), awake) * ember;
		// The rings that tell how far the fox reaches.
		gold = max(gold, line(r - 10.0, 0.07, soft));
		gold = max(gold, max(line(r - 17.0, 0.16, soft), line(r - 17.55, 0.05, soft)));
		gold = max(gold, line(r - 25.0, 0.07, soft));
		// The border: vermilion between gold, set with flames.
		float band = smoothstep(32.0 - soft, 32.0 + soft, r) * (1.0 - smoothstep(34.0 - soft, 34.0 + soft, r));
		float cell = (fract(turn / 6.2831853 * 54.0) - 0.5) * 6.2831853 * r / 54.0;
		float leaf = clamp((r - 32.35) / 1.3, 0.0, 1.0);
		float leaf_d = abs(cell) - 1.05 * sqrt(leaf) * (1.0 - leaf);
		col = mix(col, mix(vec3(0.55, 0.075, 0.06), vec3(0.22, 0.035, 0.06), awake), band);
		gold = max(gold, max(line(r - 32.0, 0.12, soft), line(r - 34.0, 0.14, soft)));
		gold = max(gold, (1.0 - smoothstep(-soft, soft, leaf_d)) * band * 0.9);
		// The heart: a flower of eighteen petals round the stone's bed.
		float petal = abs(fract(turn / 6.2831853 * 18.0) - 0.5) * 2.0;
		float bloom = 6.2 - 0.55 * petal * petal;
		float hub = 1.0 - smoothstep(-soft, soft, r - bloom);
		col = mix(col, mix(mix(vec3(0.55, 0.075, 0.06), vec3(0.22, 0.035, 0.06), awake), vec3(0.20, 0.10, 0.26), step(r, 3.7)), hub);
		gold = max(gold, line(r - bloom, 0.11, soft));
		gold = max(gold, line(r - 3.7, 0.12, soft));
		gold = max(gold, (1.0 - smoothstep(0.03, 0.03 + soft, (1.0 - petal) * 0.1745 * r)) * step(3.7, r) * step(r, bloom));
		float shine = 0.75 + 0.25 * sin(p.x * 0.9 + p.y * 1.3);
		vec3 leafgold = mix(vec3(0.72, 0.50, 0.19), vec3(0.86, 0.72, 0.44), shine);
		col = mix(col, mix(leafgold, vec3(0.5, 0.12, 0.04), awake), gold);
		float wave = 0.5 + 0.5 * sin(r * 0.42 - TIME * 2.4);
		light += gold * mix(vec3(0.17, 0.12, 0.045), vec3(0.86, 0.25, 0.06) * (0.42 + 0.50 * wave * wave), awake);
	} else {
		float moss_edge = UV.x + 0.32 * sin(wpos.x * 1.1 + sin(wpos.z * 0.9) * 1.6) * sin(wpos.z * 1.3 + 0.7);
		float moss = 1.0 - smoothstep(-soft - 0.05, soft + 0.05, moss_edge);
		float way = 1.0 - smoothstep(-soft, soft, UV.y);
		// Gravel raked in rings round the court.
		float rows = r * 0.9;
		float rake = abs(fract(rows) - 0.5) * 2.0;
		rake = mix(rake, 0.5, clamp(fwidth(rows) * 1.6, 0.0, 1.0));
		col = mix(vec3(0.27, 0.25, 0.48), vec3(0.40, 0.37, 0.63), rake);
		col = mix(col, vec3(0.38, 0.23, 0.36), awake * 0.6);
		vec2 tuft = floor(wpos.xz * 1.7);
		vec3 green = mix(vec3(0.075, 0.25, 0.24), vec3(0.16, 0.42, 0.33), hash(tuft) * 0.45 + 0.55 * (0.5 + 0.5 * sin(wpos.x * 0.7 + sin(wpos.z * 0.6) * 2.0)));
		col = mix(col, vec3(0.05, 0.045, 0.11), line(moss_edge - 0.12, 0.13, soft));
		// Spider lilies in drifts, thicker than the ones that stand up (FoxShrineArt._lilies).
		float drift = sin(wpos.x * 0.55 + 1.0) * sin(wpos.z * 0.5) + 0.35 * sin(wpos.x * 1.3 + wpos.z);
		vec2 plot = wpos.xz * 2.3;
		vec2 seat = floor(plot);
		vec2 petal_at = fract(plot) - 0.5 - (vec2(hash(seat), hash(seat + 7.3)) - 0.5) * 0.5;
		float bloom_r = 0.30 + 0.10 * cos(atan(petal_at.x, petal_at.y) * 6.0 + hash(seat + 1.7) * 6.0);
		float blossom = 1.0 - smoothstep(bloom_r - 0.10, bloom_r + soft * 2.3, length(petal_at));
		float field = smoothstep(-0.05, 0.25, drift + 0.3 * hash(seat + 3.1) - 0.15);
		green = mix(green, mix(vec3(0.74, 0.10, 0.09), vec3(0.95, 0.24, 0.14), hash(seat + 5.0)), blossom * field * 0.92);
		col = mix(col, green, moss);
		// The way: long slabs, a dark kerb and a gold thread.
		vec2 grid = vec2(wpos.x / 1.75, wpos.z / 1.25);
		grid.x += 0.5 * mod(floor(grid.y), 2.0);
		vec2 cell = abs(fract(grid) - 0.5);
		float joint = max(smoothstep(0.478, 0.49, cell.x), smoothstep(0.468, 0.485, cell.y));
		vec3 slab = mix(vec3(0.30, 0.28, 0.52), vec3(0.42, 0.39, 0.66), hash(floor(grid)));
		slab *= 1.0 - joint * 0.45;
		col = mix(col, slab, way);
		col = mix(col, vec3(0.50, 0.07, 0.06), line(UV.y + 0.28, 0.24, soft));
		float gold = line(UV.y + 0.60, 0.06, soft) + line(UV.y - 0.02, 0.05, soft);
		col = mix(col, mix(vec3(0.72, 0.50, 0.19), vec3(0.7, 0.2, 0.05), awake), clamp(gold, 0.0, 1.0));
		light += clamp(gold, 0.0, 1.0) * mix(vec3(0.15, 0.10, 0.04), vec3(0.9, 0.24, 0.05), awake);
		polish = 0.35 * way;
		// The rim falls away into shade.
		col *= 1.0 - 0.45 * smoothstep(53.0, 56.0, length(wpos.xz));
	}
	// The moon lies on the polished stone.
	vec3 look = normalize(wpos - CAMERA_POSITION_WORLD);
	vec3 up = vec3(look.x, -look.y * 0.55, look.z);
	float near_moon = dot(normalize(up), normalize(moon_at - wpos));
	float sheen = smoothstep(0.80, 1.0, near_moon);
	light += mix(vec3(0.20, 0.22, 0.34), vec3(0.30, 0.10, 0.05), awake) * sheen * sheen * polish;
	ALBEDO = col;
	EMISSION = light;
	ROUGHNESS = 1.0;
}
