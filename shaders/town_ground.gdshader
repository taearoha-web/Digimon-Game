shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// The town's ground (TownGround, baked by tools/bake_town_ground.gd): storybook meadow,
// cobbled streets, the plaza's mosaic round the Tree of Light and the floors of the courts.
// Two texture reads a pixel: the mask (where is what, over the whole town) and one painted
// tile (cobbles and grass); every mosaic is drawn from distances, its lines fading by their
// size in pixels, so nothing shimmers far away.
//   COLOR the meadow's tint, CUSTOM0.x the stones' (8 bits a channel in one number), .y the
//         flowers' and how many (6 bits each)
//   UV2.x 0 the land · 1 a kerb stone (UV.x counts them, UV.y across) · 2 a medallion (UV
//         from its middle, 1 its rim); UV2.y a number of its own
#include "res://shaders/town_snow.gdshaderinc"
#include "res://shaders/town_far.gdshaderinc"

uniform sampler2D mask : filter_linear_mipmap, repeat_enable, hint_default_black;
uniform sampler2D tile : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
// Lawns inside the paving (x, z, radius).
uniform vec3 lawns[32];
uniform int lawn_count = 0;

uniform vec3 gold : source_color = vec3(0.96, 0.74, 0.32);
uniform vec3 border : source_color = vec3(0.60, 0.52, 0.62);
uniform vec3 rose : source_color = vec3(0.96, 0.62, 0.66);
uniform vec3 wine : source_color = vec3(0.83, 0.42, 0.52);
uniform vec3 aqua : source_color = vec3(0.56, 0.85, 0.86);
uniform vec3 teal : source_color = vec3(0.27, 0.62, 0.72);
uniform vec3 sky : source_color = vec3(0.66, 0.79, 0.97);
uniform vec3 indigo : source_color = vec3(0.37, 0.42, 0.78);
uniform vec3 lilac : source_color = vec3(0.80, 0.70, 0.95);
uniform vec3 lemon : source_color = vec3(1.0, 0.89, 0.60);
uniform vec3 mint : source_color = vec3(0.68, 0.90, 0.72);
uniform vec3 sand : source_color = vec3(0.96, 0.87, 0.66);
uniform vec3 soil : source_color = vec3(0.70, 0.62, 0.40);

const float SPAN = 288.0;

varying highp vec2 at;
varying vec3 grass_tint;
varying vec3 stone_tint;
varying vec4 bloom;
varying flat int kind;
varying flat float own;
varying float beyond;

void vertex() {
	at = VERTEX.xz;
	grass_tint = pow(COLOR.rgb, vec3(2.2));
	stone_tint = pow(mod(floor(CUSTOM0.x / vec3(65536.0, 256.0, 1.0)), 256.0) / 255.0, vec3(2.2));
	bloom = mod(floor(CUSTOM0.y / vec4(262144.0, 4096.0, 64.0, 1.0)), 64.0) / 63.0;
	bloom.rgb = pow(bloom.rgb, vec3(2.2));
	kind = int(UV2.x + 0.5);
	own = UV2.y;
	beyond = step(143.0, max(abs(at.x), abs(at.y)));
	VERTEX = bring_near(VERTEX, CAMERA_POSITION_WORLD, PROJECTION_MATRIX);
}

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// How much of a pixel (px metres) a line of half width w covers, d from its middle.
float line(float d, float w, float px) {
	return clamp((w - abs(d)) / px + 0.5, 0.0, 1.0) * min(1.0, 2.0 * w / px);
}

// 1 inside (d > 0), softened over a pixel.
float fill(float d, float px) {
	return clamp(d / px + 0.5, 0.0, 1.0);
}

// Stones laid in rings: (light, tone) of the one at radius r, angle a (turns), rings `wide`
// apart, stones `len` long.
vec2 course(float r, float a, float wide, float len, float px) {
	float row = floor(r / wide);
	float many = max(6.0, floor(6.2832 * (row + 0.5) * wide / len));
	float s = a * many + 0.5 * mod(row, 2.0);
	vec2 f = vec2(fract(s), fract(r / wide));
	vec2 e = min(f, 1.0 - f) * vec2(6.2832 * r / many, wide);
	// Rounded corners: the joint widens where two meet.
	float edge = min(e.x, e.y) - 0.022 * smoothstep(0.09, 0.0, max(e.x, e.y));
	float show = 1.0 - smoothstep(0.02, 0.07, px);
	float joint = clamp((edge - 0.012) / max(px, 0.012) + 0.3, 0.0, 1.0);
	float round = smoothstep(0.0, 0.07, edge);
	float h = hash(vec2(mod(floor(s), many), row));
	float seen = 1.0 - smoothstep(0.10, 0.4, px);
	return vec2(mix(0.93, mix(0.52, 0.93 + 0.09 * round, joint), show), 0.5 + (h - 0.5) * seen);
}

// A star of n points: x > 0 inside (metres to its edge), y which side of the point's spine.
vec2 star(float r, float a, float n, float outer, float inner, float turn) {
	float s = (fract(a * n + turn + 0.5) - 0.5) / n * 6.2832;
	vec2 p = vec2(cos(s), abs(sin(s))) * r;
	float half_way = 3.14159 / n;
	vec2 notch = vec2(cos(half_way), sin(half_way)) * inner;
	vec2 edge = notch - vec2(outer, 0.0);
	return vec2((p.x - outer) * edge.y - p.y * edge.x, s) / vec2(length(edge), 1.0) * vec2(-1.0, 1.0);
}

// The floor of a round square: q from its middle, r and a (turns) its polar place.
vec3 floor_of(int id, vec2 q, float r, float a, float size, vec3 base, float px, float grain) {
	vec2 st = course(r, a, 0.62, 0.72, px);
	vec3 field = base * (0.90 + 0.18 * st.y);
	vec3 c = field;
	float laid = st.x;
	float gild = 0.0;
	if (id == 0) {
		// The plaza: a compass rose round the Tree of Light.
		float ring_a = step(10.6, r) * step(r, 11.5);
		if (r > 11.5 && r < 21.2) {
			c = mix(field, mix(sky, base, 0.45) * (0.90 + 0.18 * st.y), 0.55);
			vec2 small = star(r, a, 16.0, 19.0, 11.8, 0.5);
			c = mix(c, mix(lemon, base, 0.35) * (small.y > 0.0 ? 1.0 : 0.9), fill(small.x, px));
			vec2 mid = star(r, a, 4.0, 20.0, 9.0, 0.5);
			c = mix(c, mid.y > 0.0 ? aqua : mix(teal, aqua, 0.35), fill(mid.x, px));
			gild = line(mid.x, 0.05, px);
			vec2 main = star(r, a, 4.0, 21.2, 10.2, 0.0);
			float in_main = fill(main.x, px);
			c = mix(c, main.y > 0.0 ? rose : mix(wine, rose, 0.4), in_main);
			gild = max(gild * (1.0 - in_main), line(main.x, 0.06, px));
			c *= 0.95 + 0.10 * st.y;
		} else if (ring_a > 0.5) {
			st = course(r - 10.6, a, 0.9, 1.0, px);
			float many = 72.0;
			c = mix(indigo, sky, 0.35 + 0.3 * step(0.5, fract(a * many * 0.5)));
			vec2 dots = vec2((fract(a * 36.0) - 0.5) * 6.2832 * r / 36.0, r - 11.05);
			gild = fill(0.2 - length(dots), px);
			laid = 1.0;
		} else if (r > 21.55 && r < 22.55) {
			// Pastel stones, one after another.
			float many = 130.0;
			float s = a * many;
			float pick = mod(floor(s), 5.0);
			c = pick < 1.0 ? rose : (pick < 2.0 ? lemon : (pick < 3.0 ? mint : (pick < 4.0 ? sky : lilac)));
			vec2 e = vec2((0.5 - abs(fract(s) - 0.5)) * 6.2832 * r / many, 0.5 - abs(r - 22.05));
			float edge = min(e.x, e.y) - 0.05 * smoothstep(0.2, 0.0, max(e.x, e.y));
			laid = mix(0.97, mix(0.55, 1.0, clamp((edge - 0.02) / max(px, 0.02) + 0.3, 0.0, 1.0)), 1.0 - smoothstep(0.03, 0.12, px));
		}
		gild = max(gild, max(line(r - 10.55, 0.07, px), max(line(r - 11.55, 0.07, px), max(line(r - 21.4, 0.08, px), line(r - 22.7, 0.08, px)))));
	} else if (id == 1) {
		// The academy: a great circle of magic.
		c = mix(field, mix(sky, base, 0.6) * (0.9 + 0.18 * st.y), step(r, 9.6));
		float s = (fract(a * 8.0) - 0.5) / 8.0 * 6.2832;
		float web = 9.0;
		for (int i = -1; i <= 1; i++) {
			web = min(web, abs(r * cos(s + float(i) * 0.7854) - 3.63));
		}
		float inside = step(r, 9.48);
		float rune = step(9.75, r) * step(r, 10.85) * step(0.34, abs(fract(a * 24.0) - 0.5) + 0.25 * step(0.0, sin(r * 9.0 + floor(a * 24.0) * 2.4)));
		c = mix(c, indigo, max(line(web, 0.13, px) * inside, max(fill(1.7 - r, px), rune * (1.0 - smoothstep(0.1, 0.3, px)))) * 0.85);
		vec2 heart = star(r, a, 8.0, 1.5, 0.6, 0.0);
		gild = max(fill(heart.x, px), max(line(r - 9.6, 0.07, px), max(line(r - 11.0, 0.07, px), line(r - 3.7, 0.05, px))));
	} else if (id == 2) {
		// The temple: a sun, and the moon's eight faces round it.
		vec2 ray = star(r, a, 16.0, 8.4, 3.2, 0.0);
		c = mix(c, ray.y > 0.0 ? lilac : mix(lilac, base, 0.5), fill(ray.x, px));
		gild = line(ray.x, 0.04, px);
		float s = (fract(a * 8.0) - 0.5) / 8.0 * 6.2832;
		vec2 m = vec2(cos(s), sin(s)) * r - vec2(9.6, 0.0);
		float phase = (floor(a * 8.0) - 3.5) * 0.24;
		float moon = fill(0.62 - length(m), px);
		c = mix(c, indigo, moon * 0.8);
		c = mix(c, lemon, moon * fill(0.58 - length(m - vec2(0.0, phase)), px));
		c = mix(c, lemon, fill(2.2 - r, px));
		gild = max(gild, max(line(r - 2.25, 0.07, px), max(line(r - 8.7, 0.05, px), line(r - 10.5, 0.07, px))));
	} else if (id == 3) {
		// The gates: four colours of other worlds, turning together.
		float turn = a * 4.0 + r * 0.095;
		float arm = fract(turn);
		float which = mod(floor(turn), 4.0);
		vec3 hue = which < 1.0 ? aqua : (which < 2.0 ? lilac : (which < 3.0 ? rose : lemon));
		float width = 6.2832 * r / 4.0;
		float in_arm = fill((0.22 - abs(arm - 0.5)) * width, px) * step(3.4, r) * step(r, 17.4);
		c = mix(c, hue * (0.92 + 0.14 * st.y), in_arm * 0.85);
		gild = line((0.22 - abs(arm - 0.5)) * width, 0.05, px) * step(3.4, r) * step(r, 17.4);
		vec2 eye = star(r, a, 8.0, 3.2, 1.3, 0.0);
		c = mix(c, eye.y > 0.0 ? indigo : mix(indigo, lilac, 0.5), fill(eye.x, px));
		gild = max(gild, max(line(r - 3.4, 0.07, px), line(r - 17.5, 0.07, px)));
	} else if (id == 4) {
		// The arena: wedges round the ring.
		float s = a * 28.0;
		float band = step(9.6, r) * step(r, 12.4);
		c = mix(c, mod(floor(s), 2.0) < 0.5 ? mix(wine, rose, 0.5) : lemon, band * 0.8);
		gild = max(line(r - 9.5, 0.08, px), line(r - 12.5, 0.08, px));
	} else if (id == 5) {
		// The guild door: a crest's star.
		vec2 crest = star(r, a, 8.0, 6.8, 3.0, 0.5);
		c = mix(c, crest.y > 0.0 ? rose : wine, fill(crest.x, px));
		gild = max(line(crest.x, 0.05, px), line(r - 7.3, 0.07, px));
	} else {
		// The harbour: a wind rose over rolling waves.
		float wave = abs(fract(r * 0.5 + 0.12 * sin(a * 75.4)) - 0.5) * 2.0;
		c = mix(c, sky, step(0.6, wave) * step(4.6, r) * step(r, 9.0) * (1.0 - smoothstep(0.15, 0.5, px)));
		vec2 wind = star(r, a, 4.0, 8.0, 1.8, 0.0);
		c = mix(c, wind.y > 0.0 ? sky : indigo, fill(wind.x, px));
		gild = max(line(wind.x, 0.05, px), line(r - 9.3, 0.07, px));
	}
	c *= laid * (0.86 + 0.28 * grain);
	// The dark laid border.
	if (r > size - 1.15) {
		vec2 slab = course(r - size + 1.15, a * (size - 0.55) / 0.5, 1.3, 3.0, px);
		float many = floor(6.2832 * size / 1.1);
		float s = a * many;
		float e = min(0.5 - abs(fract(s) - 0.5), 0.5) * 1.1;
		float tone = hash(vec2(floor(s), 3.0));
		c = mix(border, base, 0.22) * (0.90 + 0.2 * tone) * mix(0.55, 1.0, clamp(e / max(px, 0.02), 0.0, 1.0)) * (0.86 + 0.28 * grain);
		gild = max(gild, line(r - size + 1.15, 0.06, px));
	}
	return mix(c, gold * (0.85 + 0.3 * grain), gild);
}

void fragment() {
	float px = max(max(length(dFdx(at)), length(dFdy(at))), 0.0005);
	vec4 t = texture(tile, at * 0.25);
	vec3 c;
	float trodden = 0.0;
	// Metres into the paving (below 0 on grass); a kerb stone counts as its rim.
	float edge = 0.0;
	float paved = 0.0;
	// Cobbles, needed for the streets and round a medallion.
	float tone = t.g;
	vec3 stone = stone_tint * mix(vec3(0.84, 0.83, 0.86), vec3(1.08, 1.05, 1.0), tone);
	stone = mix(stone, bloom.rgb * 0.6 + stone_tint * 0.4, smoothstep(0.93, 0.95, tone) * 0.75);
	stone = mix(stone, stone_tint * vec3(0.80, 0.84, 1.0), smoothstep(0.10, 0.08, tone) * 0.8);
	float set_in = smoothstep(0.18, 0.40, t.r);
	if (kind == 1) {
		// A kerb stone: long, rounded, each a shade of its own.
		float f = 0.5 - abs(fract(UV.x) - 0.5);
		float across = abs(UV.y * 2.0 - 1.0);
		float h = hash(vec2(mod(floor(UV.x), 512.0), own * 61.0));
		float gap = clamp((f * 0.62 - 0.012 - 0.05 * across * across * across) / max(px, 0.014) + 0.4, 0.0, 1.0);
		gap = mix(0.9, gap, 1.0 - smoothstep(0.05, 0.16, px));
		vec3 slab = mix(border, stone_tint, 0.30 + 0.22 * h) * (0.88 + 0.2 * h);
		c = slab * mix(0.45, 1.0, gap) * (0.80 + 0.40 * t.b) * (1.06 - 0.16 * across);
		paved = 1.0;
	} else {
		vec3 m = texture(mask, at / SPAN + 0.5).rgb;
		float inside = (m.r - 0.5) * 8.0 * (1.0 - beyond) - beyond * 4.0;
		float patch = m.b;
		// Lawns the quarters asked for, a ring of kerb stones round each.
		float lawn = 9.0;
		int own_lawn = 0;
		if (inside > 0.0 && kind == 0) {
			for (int i = 0; i < lawn_count; i++) {
				vec2 q = at - lawns[i].xy;
				float d = length(q) - lawns[i].z;
				if (d < lawn) {
					lawn = d;
					own_lawn = i;
				}
			}
		}
		paved = min(fill(inside, px), fill(lawn, px));
		edge = min(inside, lawn);
		vec3 grass = vec3(0.0);
		if (paved < 1.0) {
			// Two greens over one another in broad strokes, blades in the light.
			vec3 deep = grass_tint * vec3(0.78, 0.86, 0.84);
			vec3 sunny = grass_tint * vec3(1.14, 1.06, 0.88);
			grass = mix(deep, sunny, smoothstep(0.10, 0.92, patch + (t.b - 0.5) * 0.9));
			grass *= 0.62 + 0.76 * t.b;
			float bare = smoothstep(0.35, 0.65, m.g + (t.b - 0.5) * 0.9) * (1.0 - beyond);
			vec3 ground = mix(soil, sand, smoothstep(0.55, 0.8, m.g)) * (0.80 + 0.40 * t.b);
			grass = mix(grass, ground, bare);
			// Flowers in drifts: only where the meadow's patches say, one colour to a drift.
			float drift = bloom.a * smoothstep(0.44, 0.60, patch) * (1.0 - bare);
			float petal = smoothstep(0.30, 0.62, t.a);
			grass = mix(grass, mix(vec3(1.0, 0.72, 0.18), bloom.rgb * (0.7 + 0.45 * t.a), smoothstep(0.5, 0.66, t.a)), petal * step(0.35, drift));
			grass = mix(grass, bloom.rgb, drift * 0.16 * smoothstep(0.03, 0.12, px));
			// Shade at the kerb's foot.
			grass *= 1.0 - 0.30 * smoothstep(-0.55, -0.02, max(inside, -lawn));
		}
		c = grass;
		if (paved > 0.0) {
			trodden = smoothstep(0.7, 2.4, inside);
			vec3 floor_col = vec3(0.0);
			int id = -1;
			vec2 q = at;
			float size = 26.0;
			if (dot(at, at) < 676.0) {
				id = 0;
			} else if (dot(at - vec2(-78.0, 0.0), at - vec2(-78.0, 0.0)) < 169.0) {
				id = 1;
				q = at - vec2(-78.0, 0.0);
				size = 13.0;
			} else if (dot(at - vec2(0.0, -84.0), at - vec2(0.0, -84.0)) < 144.0) {
				id = 2;
				q = at - vec2(0.0, -84.0);
				size = 12.0;
			} else if (dot(at - vec2(66.0, -66.0), at - vec2(66.0, -66.0)) < 400.0) {
				id = 3;
				q = at - vec2(66.0, -66.0);
				size = 20.0;
			} else if (dot(at - vec2(56.0, 56.0), at - vec2(56.0, 56.0)) < 196.0) {
				id = 4;
				q = at - vec2(56.0, 56.0);
				size = 14.0;
			} else if (dot(at - vec2(80.0, 80.0), at - vec2(80.0, 80.0)) < 81.0) {
				id = 5;
				q = at - vec2(80.0, 80.0);
				size = 9.0;
			} else if (dot(at - vec2(106.0, -44.0), at - vec2(106.0, -44.0)) < 121.0) {
				id = 6;
				q = at - vec2(106.0, -44.0);
				size = 11.0;
			}
			if (id >= 0) {
				floor_col = floor_of(id, q, length(q), atan(q.y, q.x) / 6.2832 + 0.5, size, stone_tint, px, t.b);
			} else {
				// A street: paler where it is trodden, moss in the joints along its sides.
				float side = 1.0 - smoothstep(0.3, 1.9, inside);
				vec3 joint = mix(stone_tint * vec3(0.42, 0.36, 0.38), grass_tint * 0.55, side * smoothstep(0.35, 0.6, patch));
				floor_col = mix(joint, stone * (t.r * 2.0), set_in) * (0.90 + 0.12 * trodden);
			}
			if (kind == 2) {
				// A medallion: a small picture in coloured stones.
				float r = length(UV);
				float a = atan(UV.y, UV.x) / 6.2832 + 0.5;
				float p2 = px / 1.25;
				vec3 pic = mix(border, bloom.rgb, 0.15);
				float n = own < 1.0 ? 8.0 : (own < 2.0 ? 6.0 : (own < 3.0 ? 5.0 : (own < 4.0 ? 12.0 : 7.0)));
				float petal = mod(own, 2.0) < 1.0 ? 0.76 * sqrt(abs(cos(a * n * 3.14159))) - r : star(r, a, n, 0.80, 0.36, 0.0).x;
				float inner = mod(own, 2.0) < 1.0 ? 0.42 * sqrt(abs(cos(a * n * 3.14159))) - r : star(r, a, n, 0.52, 0.22, 0.0).x;
				pic = mix(pic, mix(bloom.rgb, stone_tint, 0.25), fill(petal, p2));
				pic = mix(pic, stone_tint * 1.05, fill(inner, p2));
				pic = mix(pic, gold, max(line(r - 0.88, 0.055, p2), max(fill(0.15 - r, p2), line(petal, 0.018, p2))));
				pic *= 0.80 + 0.40 * t.b;
				floor_col = mix(floor_col, pic, fill(0.95 - r, p2));
			}
			// The lawns' own kerb.
			if (lawn < 0.42) {
				float h = floor(atan(at.x - lawns[own_lawn].x, at.y - lawns[own_lawn].y) * lawns[own_lawn].z / 0.62);
				float f = fract(atan(at.x - lawns[own_lawn].x, at.y - lawns[own_lawn].y) * lawns[own_lawn].z / 0.62);
				float own_tone = hash(vec2(h, 5.0));
				float gap = clamp((min(f, 1.0 - f) * 0.62 - 0.02) / max(px, 0.014) + 0.4, 0.0, 1.0);
				vec3 slab = mix(border, stone_tint, 0.30 + 0.22 * own_tone) * (0.88 + 0.2 * own_tone) * mix(0.45, 1.0, mix(0.9, gap, 1.0 - smoothstep(0.05, 0.16, px)));
				floor_col = mix(floor_col, slab * (0.80 + 0.40 * t.b), fill(0.36 - lawn, px));
			}
			c = mix(c, floor_col, paved);
		}
	}
	// Christmas snow (town_snow), a dusting: patches on the lawns, a bank of it swept to the
	// kerbs; the streets and the mosaics stay clear but for a breath along their sides.
	float shine = 0.0;
	if (snow_line > 0.0) {
		float grain = ts_value(at * 1.7) - 0.5;
		float bank = (1.0 - paved) * smoothstep(-1.9, -0.15, edge) * (0.11 + 0.16 * grain);
		float d = snow_line - 0.02 - ts_field(at) + bank * ts_full() - paved * 0.08 + grain * 0.035 + (t.b - 0.5) * 0.05;
		float s = smoothstep(-0.012, 0.022, d) * (1.0 - smoothstep(0.05, 0.9, edge));
		// The snow is a few fingers deep: a blue shade at its foot.
		c *= 1.0 - (1.0 - paved) * 0.30 * smoothstep(-0.05, -0.005, d);
		// Frost on the tips of the grass round a patch.
		s = max(s, (1.0 - paved) * ts_full() * smoothstep(-0.16, 0.0, d) * smoothstep(0.52, 0.8, t.b) * 0.5);
		c = mix(c, ts_color(at, d) * (0.94 + 0.12 * t.b), s);
		shine = s * ts_glint(at, px);
	}
	ALBEDO = c;
	// The sky's light on a floor that looks straight up into it (as on the town's roofs).
	EMISSION = c * 0.16 + vec3(1.5 * shine);
	ROUGHNESS = 1.0;
}
