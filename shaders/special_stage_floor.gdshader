shader_type spatial;
render_mode diffuse_burley, specular_disabled, cull_disabled;
// The inlaid floors of the special stages: opaque, level, one draw each. Everything is
// drawn from the world position (no texture, nothing repeats at the seams): courses of
// worn paving, then the stage's own inlay, kept soft so monsters and the bosses' red
// warning circles stay the strongest thing on the floor.
uniform int surface_kind = 0; // 0 star summit, 1 garden coliseum, 2 ranked coliseum, 3 blood temple, 4 dragon tomb, 5 eclipse court, 6 celestial court
uniform vec4 base_color : source_color = vec4(0.36, 0.34, 0.44, 1.0);
uniform vec4 accent_color : source_color = vec4(0.64, 0.58, 0.71, 1.0);
// The metal of the inlay, and the dark stone behind it.
uniform vec4 inlay_color : source_color = vec4(0.78, 0.66, 0.42, 1.0);
uniform vec4 deep_color : source_color = vec4(0.22, 0.20, 0.30, 1.0);
// The middle of the second medallion (where the boss stands).
uniform vec2 focus = vec2(0.0);
varying vec2 world_xz;

const float TURN = 6.2831853;

float hash21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float noise21(vec2 p) {
	vec2 c = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(c), hash21(c + vec2(1.0, 0.0)), f.x),
		mix(hash21(c + vec2(0.0, 1.0)), hash21(c + vec2(1.0)), f.x), f.y);
}
// 1 inside a shape (d < 0), softened by a pixel.
float fill(float d, float aa) {
	return 1.0 - smoothstep(-aa * 0.5, aa * 0.5, d);
}
float line(float d, float w, float aa) {
	return fill(abs(d) - w, aa) * clamp(w * 2.6 / aa, 0.25, 1.0);
}
// Folds the plane into n mirrored wedges: x runs outwards, y >= 0 sideways.
vec2 fold(float ang, float r, float n) {
	float s = TURN / n;
	float a = abs(mod(ang + s * 0.5, s) - s * 0.5);
	return r * vec2(cos(a), sin(a));
}
float petal(vec2 q, float r0, float r1, float w) {
	float t = clamp((q.x - r0) / (r1 - r0), 0.0, 1.0);
	return q.y - w * sin(3.14159 * pow(t, 0.8)) + max(r0 - q.x, 0.0) + max(q.x - r1, 0.0);
}
float lozenge(vec2 q, float at, float a, float b) {
	return (abs(q.x - at) / a + q.y / b - 1.0) * min(a, b) * 0.8;
}
float ray(vec2 q, float r0, float r1, float w) {
	// A long facet: widest at r0, a point at r1.
	return max(q.y - w * (r1 - q.x) / (r1 - r0), r0 - q.x);
}
// Leaves in pairs along a circle of radius `at`.
float laurel(float ang, float r, float at, float n, float h) {
	float v = abs(r - at) / h;
	float u = fract(ang / TURN * n - v * 0.45) - 0.5;
	float cell = TURN * at / n;
	return abs(u) * cell - cell * 0.30 * (1.0 - v * v) * step(0.10, v) + max(v - 1.0, 0.0) * h;
}
// A ring of cut signs (no letters: strokes from a hash) h tall.
float signs(float ang, float r, float at, float n, float h, float aa) {
	float v = (r - at) / h + 0.5;
	if (v < 0.0 || v > 1.0) {
		return 0.0;
	}
	float k = ang / TURN * n + n;
	float id = mod(floor(k), n);
	float cell = TURN * at / n;
	float u = (fract(k) - 0.5) * cell;
	float a = hash21(vec2(id, 3.0));
	float b = hash21(vec2(id, 9.0));
	float lim = h * 0.30;
	float d = abs(u);
	d = min(d, max(abs((v - 0.25 - a * 0.4) * h - abs(u) * 0.7), abs(u) - lim));
	d = min(d, max(abs((v - 0.75 + b * 0.3) * h + u * (b > 0.5 ? 0.9 : -0.9)), abs(u) - lim));
	if (a > 0.6) {
		d = min(d, abs(length(vec2(u, (v - 0.5) * h)) - h * 0.24));
	}
	return fill(max(d - h * 0.045, abs(v - 0.5) * h - h * 0.44), aa);
}

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 p = world_xz;
	float px = length(fwidth(p));
	float aa = max(px, 0.03);
	float broad = noise21(p * 0.12);
	float wear = noise21(p * 0.73 + broad * 0.5);
	float near_detail = 1.0 - smoothstep(0.12, 0.6, px);
	float grain = near_detail > 0.0 ? noise21(p * 5.2) : 0.5;
	float r = length(p);
	float ang = atan(p.y, p.x);
	vec2 pf = p - focus;
	float rf = length(pf);
	float af = atan(pf.y, pf.x);

	// Courses of nearly square stones round the middle, each its own tone, with a dark
	// joint, a lit edge towards the light and corners rubbed by feet.
	float wide = surface_kind == 4 ? 4.2 : (surface_kind == 1 ? 2.7 : 3.2);
	float course = floor(r / wide);
	float stones = max(floor(4.6 * (course + 0.5)), 3.0);
	float turn = ang / TURN * stones + stones + hash21(vec2(course, 7.0));
	float side = fract(turn);
	float across = fract(r / wide) * wide;
	float along = min(side, 1.0 - side) * TURN * r / stones;
	float edge = min(along, min(across, wide - across));
	float tile = hash21(vec2(mod(floor(turn), stones), course));
	float chip = wear * wear * 0.10;
	float joint = fill(edge - 0.035 - chip, aa) * (1.0 - smoothstep(0.5, 2.0, px) * 0.6);
	float lip = fill(edge - 0.16 - chip, aa) * (1.0 - joint) * near_detail;

	vec3 stone = base_color.rgb * (0.80 + broad * 0.22 + wear * 0.08 + tile * 0.17);
	stone = mix(stone, stone * (deep_color.rgb / max(max(deep_color.r, max(deep_color.g, deep_color.b)), 0.01)), tile > 0.8 ? 0.35 : 0.0);
	vec3 color = stone;
	// How much of the inlay time has left, patch by patch.
	float kept = mix(0.55, 1.0, smoothstep(0.20, 0.55, wear));
	float metal = 0.0;
	float tint = 0.0;
	float deep = 0.0;
	float glint = 0.0;
	float clean = 0.0;

	if (surface_kind == 0) {
		// The star map: an eight-pointed star, the orbits of six worlds, a dial of ticks
		// and signs, star dust everywhere in dark night-blue stone.
		vec3 night = mix(deep_color.rgb, accent_color.rgb * 0.55, smoothstep(0.35, 0.85, noise21(p * 0.075 + vec2(broad, 3.0))));
		color = mix(color, night * (0.85 + tile * 0.3), 0.45);
		vec2 q4 = fold(ang, r, 4.0);
		vec2 q8 = fold(ang + TURN / 8.0, r, 4.0);
		float s1 = ray(q4, 0.0, 8.6, 1.9);
		float s2 = ray(q8, 0.0, 6.0, 1.7);
		float half_side = step(0.0, sin(ang * 4.0));
		clean = max(fill(s1, aa), fill(s2, aa));
		tint = fill(s2, aa) * (0.35 + 0.25 * half_side);
		deep = fill(r - 9.6, aa) * 0.45 * (1.0 - clean);
		metal = fill(s1, aa) * (0.45 + 0.35 * half_side) + max(line(s1, 0.05, aa), line(s2, 0.04, aa) * (1.0 - fill(s1, aa)));
		metal = max(metal, max(line(r - 9.6, 0.07, aa), line(r - 11.6, 0.05, aa)));
		metal = max(metal, signs(ang, r, 10.6, 26.0, 1.25, aa) * 0.75);
		float orbits = max(max(line(r - 16.0, 0.05, aa), line(r - 21.0, 0.05, aa)), max(line(r - 33.0, 0.06, aa), line(r - 39.5, 0.05, aa)));
		vec2 dial = fold(ang, r, 72.0);
		float ticks = fill(max(dial.y - 0.045, abs(r - 26.8) - (mod(floor(ang / TURN * 72.0 + 0.5), 6.0) < 0.5 ? 0.95 : 0.45)), aa);
		metal = max(metal, max(orbits * 0.6, max(ticks * 0.7, max(line(r - 25.6, 0.06, aa), line(r - 28.0, 0.09, aa)))));
		// The worlds on their orbits.
		for (int i = 0; i < 6; i++) {
			float at = float(i) * 2.399 + 0.6;
			float far = i < 2 ? 16.0 : (i < 3 ? 21.0 : (i < 5 ? 33.0 : 39.5));
			float size = 0.8 + 0.35 * float(i % 3);
			vec2 w = p - vec2(cos(at), sin(at)) * far;
			float d = length(w) - size;
			float lit = fill(length(w - vec2(size * 0.35)) - size * 0.95, aa);
			deep = max(deep, fill(d - 0.5, aa) * 0.8);
			metal = metal * (1.0 - fill(d - 0.5, aa)) + fill(d, aa) * lit * 0.7 + line(d - 0.5, 0.05, aa);
			tint = max(tint, fill(d, aa) * (1.0 - lit) * 0.8);
		}
		metal = max(metal, max(line(r - 45.4, 0.08, aa), line(r - 48.2, 0.10, aa)));
		metal = max(metal, signs(ang, r, 46.8, 96.0, 1.7, aa) * 0.7);
		vec2 cell = floor(p / 1.9);
		vec2 dot_at = (fract(p / 1.9) - 0.5) * 1.9 - (vec2(hash21(cell), hash21(cell + 17.0)) - 0.5) * 1.4;
		float bright = hash21(cell + 41.0);
		glint = bright > 0.45 ? fill(length(dot_at) - 0.03 - bright * 0.045, aa) * near_detail * bright : 0.0;
		glint *= 0.55 + 0.45 * sin(TIME * (0.6 + bright) + bright * 40.0);
	} else if (surface_kind == 1) {
		// The garden coliseum: a sunflower rosette, rings of laurel, sunbeams of slate, and
		// lawn coming in between the last flagstones.
		vec2 qa = fold(ang, r, 16.0);
		vec2 qb = fold(ang + TURN / 32.0, r, 16.0);
		float back = petal(qb, 2.6, 10.0, 1.35);
		float front = petal(qa, 2.2, 8.6, 1.05);
		clean = fill(r - 10.6, aa) * 0.8;
		color = mix(color, base_color.rgb * 1.10, fill(r - 10.6, aa) * 0.7);
		float f = fill(front, aa);
		tint = fill(back, aa) * (1.0 - f) * 0.62;
		metal = f * (0.32 + 0.22 * smoothstep(8.6, 2.0, r)) + line(front, 0.045, aa) * 0.7 + line(back, 0.04, aa) * (1.0 - f) * 0.6;
		metal = mix(metal, 0.75 * (0.8 + 0.2 * sin(r * 9.0)), fill(r - 2.3, aa));
		deep = line(r - 2.4, 0.09, aa);
		metal = max(metal, max(line(r - 10.6, 0.08, aa), line(r - 13.2, 0.08, aa)));
		tint = max(tint, fill(laurel(ang, r, 11.9, 44.0, 0.95), aa) * 0.85);
		// Sunbeams out to the great ring, in pairs.
		vec2 qc = fold(ang, r, 12.0);
		float beam = max(line(qc.y - 1.25, 0.06, aa), fill(abs(qc.y - 0.85) - 0.11, aa) * 0.8);
		float between = step(13.2, r) * step(r, 25.0) + step(28.6, r) * step(r, 40.6);
		deep = max(deep, beam * between * 0.55);
		tint = max(tint, fill(lozenge(qc, 19.2, 2.2, 0.62), aa) * 0.7);
		metal = max(metal, line(lozenge(qc, 19.2, 2.9, 0.95), 0.045, aa) * 0.8);
		tint = max(tint, fill(lozenge(qc, 34.6, 2.6, 0.62), aa) * 0.7);
		// The great ring: a chain of lozenges and discs on slate.
		float ring = fill(abs(r - 26.8) - 1.8, aa);
		clean = max(clean, ring);
		deep = max(deep, ring * 0.42);
		vec2 qd = fold(ang, r, 42.0);
		vec2 qe = fold(ang + TURN / 84.0, r, 42.0);
		metal = max(metal, max(line(lozenge(qd, 26.8, 1.25, 1.5), 0.07, aa), fill(length(qe - vec2(26.8, 0.0)) - 0.32, aa)) * 0.8);
		metal = max(metal, max(line(r - 25.0, 0.10, aa), line(r - 28.6, 0.10, aa)));
		metal = max(metal, max(line(r - 40.6, 0.08, aa), line(r - 43.8, 0.08, aa)));
		tint = max(tint, fill(laurel(ang, r, 42.2, 116.0, 1.2), aa) * 0.8);
	} else if (surface_kind == 2) {
		// The ranked coliseum: swept golden sand-stone, a blue ring of waves and the sun.
		vec2 qa = fold(ang, r, 8.0);
		vec2 qb = fold(ang + TURN / 16.0, r, 8.0);
		float blue = fill(abs(r - 10.4) - 2.4, aa);
		clean = fill(r - 13.2, aa);
		tint = blue * 0.92;
		float wave = abs(fract(ang / TURN * 28.0 + 0.10 * sin(r * 3.0)) - 0.5) * TURN * r / 28.0;
		float scallop = length(vec2(wave, r - 9.3)) - 1.1;
		metal = blue * max(line(scallop, 0.05, aa), line(scallop + 0.45, 0.04, aa)) * 0.55;
		float big = ray(qa, 1.6, 7.9, 1.25);
		float small = ray(qb, 1.6, 6.4, 0.85);
		float half_side = step(0.0, sin(ang * 8.0));
		metal = max(metal, max(fill(big, aa) * (0.55 + 0.35 * half_side), fill(small, aa) * 0.5));
		deep = max(line(r - 8.0, 0.10, aa), line(big, 0.05, aa) * 0.8);
		metal = max(metal, max(fill(r - 1.9, aa), max(line(r - 7.75, 0.12, aa), line(r - 13.0, 0.16, aa))));
		deep = max(deep, line(r - 1.5, 0.05, aa) + line(r - 0.9, 0.05, aa));
		// The field: a cloud band, eight guard plates and a gold border.
		metal = max(metal, max(line(r - 23.6, 0.12, aa), line(r - 24.4, 0.05, aa)));
		float plate = lozenge(qa, 18.4, 3.2, 1.5);
		tint = max(tint, fill(plate, aa) * 0.45);
		metal = max(metal, max(line(plate, 0.06, aa), fill(lozenge(qa, 18.4, 1.2, 0.55), aa) * 0.8));
		vec2 qd = fold(ang, r, 24.0);
		deep = max(deep, line(qd.y, 0.05, aa) * step(24.4, r) * step(r, 31.0) * 0.5);
		metal = max(metal, max(line(r - 31.0, 0.10, aa), line(r - 34.0, 0.16, aa)));
		deep = max(deep, step(34.0, r) * 0.55);
		vec2 qe = fold(ang, r, 60.0);
		metal = max(metal, fill(lozenge(qe, 32.5, 0.95, 1.05), aa) * 0.42);
		// Each fighter's half leans to its colour, very lightly.
		color = mix(color, color * vec3(0.90, 0.97, 1.10), smoothstep(2.0, 18.0, -p.x) * 0.5);
	} else if (surface_kind == 3) {
		// The blood temple: soot-dark stone, brass thorns, a wheel of blades under the
		// demon's seat, old stains.
		float stain = smoothstep(0.60, 0.86, noise21(p * 0.21 + 31.0)) * smoothstep(0.25, 0.7, wear);
		color = mix(color, color * vec3(0.62, 0.40, 0.42), stain * 0.6);
		vec2 qa = fold(af, rf, 12.0);
		vec2 qb = fold(af + TURN / 24.0, rf, 12.0);
		float blade = petal(qa, 3.0, 12.2, 1.15);
		float barb = petal(qb, 5.5, 11.4, 0.7);
		float inside = fill(rf - 12.8, aa);
		clean = inside * 0.9;
		deep = inside * 0.5 * (1.0 - fill(blade, aa));
		tint = fill(blade, aa) * 0.45 + fill(barb, aa) * 0.3;
		metal = max(line(blade, 0.055, aa), line(barb, 0.045, aa) * 0.7) * inside;
		metal = max(metal, max(line(rf - 12.8, 0.10, aa), line(rf - 15.2, 0.08, aa)));
		metal = max(metal, signs(af, rf, 14.0, 34.0, 1.6, aa) * 0.7);
		float outside = 1.0 - fill(rf - 15.2, aa);
		vec2 qc = fold(ang, r, 60.0);
		vec2 qd = fold(ang, r, 10.0);
		float thorn = fill(ray(vec2(90.0 - qc.x, qc.y), 90.0 - 46.0, 90.0 - 41.8, 1.5), aa);
		metal = max(metal, outside * max(thorn * 0.30, max(line(r - 46.1, 0.12, aa), line(r - 48.6, 0.06, aa))));
		deep = max(deep, outside * fill(abs(r - 47.3) - 1.2, aa) * 0.6);
		metal = max(metal, outside * max(line(r - 30.0, 0.08, aa), line(r - 31.2, 0.05, aa)) * 0.75);
		float channel = fill(qd.y - 0.35, aa) * step(31.2, r) * step(r, 41.0);
		deep = max(deep, channel * outside * 0.8);
		metal = max(metal, line(qd.y - 0.45, 0.05, aa) * step(31.2, r) * step(r, 41.0) * outside * 0.7);
		metal = max(metal, fill(lozenge(qd, 36.0, 1.8, 1.1), aa) * outside * 0.6);
	} else if (surface_kind == 4) {
		// The dragon's tomb: great crypt slabs under moss, a medallion of dragon scales.
		float row = floor(rf / 1.35);
		float scales = floor(6.0 + row * 5.0);
		float su = (fract(af / TURN * scales + 0.5 * mod(row, 2.0)) - 0.5) * TURN * (rf + 0.4) / scales;
		float sv = fract(rf / 1.35) * 1.35;
		float scale_edge = sv - 1.28 + su * su * 0.95;
		float inside = fill(rf - 12.1, aa);
		clean = inside;
		tint = inside * (0.22 + 0.34 * smoothstep(-1.2, 0.0, scale_edge));
		deep = inside * max(line(scale_edge, 0.07, aa) * 0.8, fill(-scale_edge, aa) * 0.45);
		metal = max(max(line(rf - 12.1, 0.10, aa), line(rf - 14.6, 0.08, aa)), signs(af, rf, 13.35, 30.0, 1.7, aa) * 0.7);
		float outside = 1.0 - fill(rf - 14.6, aa);
		vec2 qa = fold(ang, r, 36.0);
		// A ring of claws, and one of coins.
		metal = max(metal, outside * max(line(r - 29.0, 0.08, aa), line(r - 32.0, 0.08, aa)) * 0.8);
		float coin = length(qa - vec2(30.5, 0.0));
		metal = max(metal, outside * max(line(coin - 0.85, 0.08, aa), fill(coin - 0.38, aa)) * 0.7);
		float claw = fill(petal(fold(ang + 0.04 * (r - 44.0) * 0.5, r, 48.0), 41.5, 47.0, 0.75), aa);
		metal = max(metal, outside * max(claw * 0.4, line(r - 47.4, 0.10, aa)));
		float moss = smoothstep(0.55, 0.80, noise21(p * 0.26 + 11.0) * 0.55 + wear * 0.35 + joint * 0.18 + smoothstep(34.0, 54.0, r) * 0.25);
		glint = 0.0;
		kept *= 1.0 - moss * 0.8;
		color = mix(color, accent_color.rgb * (0.50 + grain * 0.22 + wear * 0.15), moss * 0.85 * (1.0 - clean * 0.7));
	} else if (surface_kind == 5) {
		// The eclipse court: a road from the west gate to the black sun before the throne,
		// the moon's faces round the floor.
		float road = max(abs(p.y) - 2.7, p.x - focus.x);
		road = max(road, 9.0 - rf);
		float on_road = fill(road, aa) * step(-54.0, p.x);
		deep = on_road * 0.75;
		clean = on_road;
		metal = max(line(abs(p.y) - 2.7, 0.10, aa), line(abs(p.y) - 2.25, 0.04, aa)) * step(p.x, focus.x) * step(9.0, rf);
		vec2 step_at = vec2(mod(p.x + 3.0, 6.0) - 3.0, abs(p.y));
		metal = max(metal, on_road * line((abs(step_at.x) / 1.9 + step_at.y / 1.3 - 1.0) * 0.9, 0.06, aa) * 0.8);
		tint = on_road * fill((abs(step_at.x) / 1.1 + step_at.y / 0.7 - 1.0) * 0.6, aa) * 0.8;
		float off = 1.0 - on_road;
		// The black sun and its corona.
		vec2 qa = fold(af, rf, 24.0);
		vec2 qb = fold(af + TURN / 48.0, rf, 24.0);
		float sun = fill(rf - 9.0, aa);
		clean = max(clean, sun);
		deep = max(deep, sun * (rf < 4.4 ? 1.0 : 0.55));
		metal = max(metal, max(fill(ray(qa, 4.4, 8.6, 0.42), aa) * 0.75, fill(ray(qb, 4.4, 7.0, 0.36), aa) * 0.5));
		glint = line(rf - 4.4, 0.16, aa) * 0.9 + smoothstep(7.0, 4.4, rf) * step(4.4, rf) * 0.28;
		metal = max(metal, max(line(rf - 9.0, 0.10, aa), line(rf - 11.4, 0.07, aa)));
		metal = max(metal, signs(af, rf, 10.2, 26.0, 1.5, aa) * 0.7 * off);
		float outside = off * step(11.4, rf);
		metal = max(metal, outside * max(max(line(r - 20.0, 0.06, aa), line(r - 34.6, 0.06, aa)), max(line(r - 39.4, 0.06, aa), max(line(r - 46.0, 0.10, aa), line(r - 47.0, 0.05, aa)))) * 0.8);
		// The phases, sixteen round the ring.
		float seat = mod(floor(ang / TURN * 16.0 + 16.5), 16.0);
		float mid_a = (floor(ang / TURN * 16.0 + 0.5)) * TURN / 16.0;
		vec2 m = p - vec2(cos(mid_a), sin(mid_a)) * 37.0;
		float phase = (seat - 8.0) / 8.0;
		float moon = fill(length(m) - 1.45, aa);
		float shade = fill(length(m - vec2(cos(mid_a + 1.57), sin(mid_a + 1.57)) * phase * 2.9) - 1.45, aa);
		deep = max(deep, moon * outside * 0.8);
		metal = max(metal, outside * max(moon * (1.0 - shade) * 0.6, line(length(m) - 1.7, 0.05, aa)));
	} else {
		// The celestial court: veined marble, a road of pale stone to the altar's lotus,
		// clouds round the rim.
		float vein = abs(noise21(p * 0.32 + wear * 0.5) - 0.5);
		color = mix(color, color * 0.80, (1.0 - smoothstep(0.0, 0.035 + px * 0.05, vein)) * 0.55);
		float road = max(max(abs(p.y) - 2.7, p.x - focus.x), 15.0 - rf);
		float on_road = fill(road, aa);
		clean = on_road * 0.4;
		color = mix(color, inlay_color.rgb * 0.35 + base_color.rgb * 0.75, on_road * 0.55);
		metal = max(line(abs(p.y) - 2.7, 0.10, aa), line(abs(p.y) - 2.3, 0.04, aa)) * step(p.x, focus.x) * step(15.0, rf);
		vec2 step_at = vec2(mod(p.x + 3.5, 7.0) - 3.5, abs(p.y));
		metal = max(metal, on_road * line(length(step_at) - 1.25, 0.06, aa) * 0.8);
		tint = on_road * fill((abs(step_at.x) / 0.95 + step_at.y / 0.95 - 1.0) * 0.7, aa) * 0.8;
		vec2 qa = fold(af, rf, 16.0);
		vec2 qb = fold(af + TURN / 32.0, rf, 16.0);
		float front = petal(qa, 6.0, 12.4, 1.5);
		float back = petal(qb, 7.0, 14.4, 1.7);
		float inside = fill(rf - 15.0, aa);
		clean = max(clean, inside);
		float f = fill(front, aa);
		float b2 = fill(back, aa) * (1.0 - f);
		deep = max(deep, inside * (1.0 - f) * (1.0 - b2) * 0.45);
		tint = max(tint, b2 * 0.75);
		color = mix(color, base_color.rgb * 1.28, f * 0.8);
		metal = max(metal, max(line(front, 0.06, aa), line(back, 0.05, aa) * (1.0 - f)) * inside);
		metal = max(metal, max(line(rf - 15.0, 0.12, aa), fill(length(qb - vec2(14.35, 0.0)) - 0.2, aa)));
		float outside = (1.0 - on_road) * (1.0 - inside);
		metal = max(metal, outside * max(max(line(r - 30.0, 0.07, aa), line(r - 31.0, 0.04, aa)), max(line(r - 43.0, 0.08, aa), line(r - 48.0, 0.10, aa))) * 0.8);
		// Clouds: scallops in two rows.
		float cu = abs(fract(ang / TURN * 48.0) - 0.5) * TURN * r / 48.0;
		float cv = abs(fract(ang / TURN * 48.0 + 0.5) - 0.5) * TURN * r / 48.0;
		float c1 = length(vec2(cu, r - 43.0));
		float c2 = length(vec2(cv, r - 45.0));
		float band = outside * step(43.0, r) * step(r, 48.0);
		tint = max(tint, band * (0.45 - 0.25 * fill(c1 - 2.3, aa)));
		metal = max(metal, band * max(line(c1 - 2.3, 0.06, aa), max(line(c1 - 1.5, 0.04, aa), line(c2 - 2.2, 0.05, aa) * (1.0 - fill(c1 - 2.3, aa)))) * 0.7);
	}

	kept = mix(kept, 1.0, clean * 0.65);
	joint *= 1.0 - clean * 0.75;
	color = mix(color, deep_color.rgb * (0.85 + tile * 0.15 + wear * 0.2), clamp(deep, 0.0, 1.0) * mix(kept, 1.0, 0.5));
	color = mix(color, accent_color.rgb * (0.80 + wear * 0.3), clamp(tint, 0.0, 1.0) * kept * 0.75);
	color = mix(color, inlay_color.rgb * (0.78 + wear * 0.35), clamp(metal, 0.0, 1.0) * kept * 0.72);
	color *= 1.0 - joint * 0.34;
	color *= 1.0 + lip * 0.07;
	if (surface_kind == 1) {
		// Grass between the last flagstones, then lawn.
		float lawn = smoothstep(44.0, 53.0, r + (broad - 0.5) * 9.0);
		float tuft = smoothstep(0.55, 0.30, edge * 0.55 + wear * 0.35 - lawn * 0.75);
		color = mix(color, accent_color.rgb * (0.62 + wear * 0.35 + grain * 0.16), clamp(tuft * lawn * 1.4, 0.0, 0.95));
	}
	color *= 1.0 + (grain - 0.5) * 0.09 * near_detail;
	ALBEDO = clamp(color, vec3(0.0), vec3(0.90));
	EMISSION = inlay_color.rgb * glint * 0.7;
	ROUGHNESS = 0.96;
}
