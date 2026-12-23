// Shared by the three aura looks (AuraLook): line work, class motifs, flowing noise.
// Include after enhance_god.gdshaderinc (g_hash, g_noise, g_card, g_face_guard, g_body).

float l_line(float d, float w) {
	float a = max(fwidth(d), 0.0005) * 1.3;
	return 1.0 - smoothstep(w, w + a, abs(d));
}

float l_fill(float d) {
	float a = max(fwidth(d), 0.0005) * 1.3;
	return 1.0 - smoothstep(0.0, a, d);
}

float l_seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

mat2 l_rot(float a) {
	float s = sin(a);
	float c = cos(a);
	return mat2(vec2(c, s), vec2(-s, c));
}

float l_fbm(vec2 p) {
	return g_noise(p) * 0.55 + g_noise(p * 2.03 + 7.1) * 0.3 + g_noise(p * 4.1 + 3.7) * 0.15;
}

// A leaf / petal / flame blade along +y, [len] long, [wide] at its broadest: < 0 inside.
float l_blade(vec2 p, float len, float wide, float broad) {
	float y = clamp(p.y / len, 0.0, 1.0);
	float w = wide * pow(max(sin(3.14159 * pow(y, broad)), 0.0), 0.8);
	return max(abs(p.x) - w, max(-p.y, p.y - len));
}

// The class's own small shape, in about -1..1: 0 ember, 1 leaf, 2 star, 3 petal, 4 crystal,
// 5 crescent, 6 bolt, 7 note, 8 cog. < 0 inside.
float l_motif(vec2 p, float kind) {
	if (kind < 0.5) {
		p.x += 0.16 * sin(p.y * 3.0 + 1.0);
		return l_blade(p + vec2(0.0, 0.9), 1.9, 0.52, 0.62);
	} else if (kind < 1.5) {
		p = l_rot(0.5) * p;
		float leaf = l_blade(p + vec2(0.0, 0.95), 1.9, 0.44, 0.85);
		return max(leaf, 0.045 - abs(p.x));
	} else if (kind < 2.5) {
		vec2 q = abs(p);
		return min(q.x + q.y * 5.0 - 0.95, q.y + q.x * 5.0 - 0.95) * 0.3;
	} else if (kind < 3.5) {
		float petal = l_blade(p + vec2(0.0, 0.85), 1.7, 0.62, 1.25);
		return max(petal, 0.2 - length(p - vec2(0.0, 0.92)));
	} else if (kind < 4.5) {
		vec2 q = abs(p);
		return max(q.x * 1.9 + q.y - 0.95, 0.03 - abs(p.x + p.y * 0.12));
	} else if (kind < 5.5) {
		return max(length(p) - 0.8, 0.68 - length(p - vec2(0.38, 0.12)));
	} else if (kind < 6.5) {
		float a = l_seg(p, vec2(0.3, 0.9), vec2(-0.25, 0.05));
		float b = l_seg(p, vec2(-0.25, 0.05), vec2(0.25, 0.05));
		float c = l_seg(p, vec2(0.25, 0.05), vec2(-0.3, -0.9));
		return min(a, min(b, c)) - 0.13;
	} else if (kind < 7.5) {
		float head = length((p - vec2(-0.2, -0.55)) * vec2(0.85, 1.15)) - 0.32;
		float stem = l_seg(p, vec2(0.12, -0.5), vec2(0.12, 0.8)) - 0.07;
		float flag = l_seg(p, vec2(0.12, 0.8), vec2(0.55, 0.35)) - 0.1;
		return min(head, min(stem, flag));
	}
	float a = atan(p.x, p.y);
	float r = 0.62 + 0.16 * smoothstep(-0.2, 0.2, sin(a * 8.0));
	return max(length(p) - r, 0.3 - length(p));
}

// A band of made-up runes: [x] cell coordinate across, [y] -1..1 over the band.
float l_runes(float x, float y, float seed) {
	float cell = floor(x);
	vec2 p = vec2((fract(x) - 0.5) * 2.6, y * 1.25);
	float h = g_hash(vec2(cell, seed));
	float h2 = g_hash(vec2(cell, seed + 3.7));
	float d = l_seg(p, vec2(-0.45 + 0.9 * step(0.5, h), -0.9), vec2(-0.45 + 0.9 * step(0.5, h), 0.9));
	d = min(d, h2 < 0.5 ? l_seg(p, vec2(-0.45, 0.9), vec2(0.45, 0.1)) : l_seg(p, vec2(-0.45, -0.2), vec2(0.45, 0.9)));
	d = min(d, h < 0.33 ? l_seg(p, vec2(0.45, 0.1), vec2(-0.45, -0.9)) : (h < 0.66 ? l_seg(p, vec2(-0.45, 0.0), vec2(0.45, 0.0)) : length(p - vec2(0.0, -0.4)) - 0.12));
	float a = max(fwidth(y), 0.001) * 1.5;
	return 1.0 - smoothstep(0.13, 0.13 + a, d);
}

// A four-point glint.
float l_glint(vec2 q) {
	float arms = exp(-abs(q.x) * 34.0) * exp(-abs(q.y) * 4.0) + exp(-abs(q.y) * 34.0) * exp(-abs(q.x) * 4.0);
	return arms + exp(-dot(q, q) * 90.0) * 1.2;
}

// A clip position whose depth lies [push] metres farther along the camera's ray: it stays
// where it is on the screen, and whatever the hero wears always covers it.
vec4 l_behind(mat4 proj, vec3 v, float push) {
	vec4 c = proj * vec4(v, 1.0);
	vec4 b = proj * vec4(v * (1.0 + push / max(length(v), 0.05)), 1.0);
	c.z = b.z / b.w * c.w;
	return c;
}
