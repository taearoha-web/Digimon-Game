// The full moon's face in ระบำเสี้ยวจันทร์, on the moons themselves (crescent_moon.gdshader) and
// where the last one lies on the ground (crescent_seal.gdshader): a body of deep night, seas of
// silver with their shores engraved, a sprinkle of gold. p: -1..1 over the disc, y up; px: one
// pixel in those units.
const vec3 NIGHT_DEEP = vec3(0.018, 0.03, 0.15);
const vec3 NIGHT_BODY = vec3(0.05, 0.1, 0.42);
const vec3 SEA_SILVER = vec3(0.66, 0.78, 0.98);
const vec3 MOON_GOLD = vec3(1.0, 0.7, 0.2);

float moon_blob(vec2 p, vec2 at, vec2 size) {
	vec2 d = (p - at) / size;
	return exp(-dot(d, d) * 1.4);
}

float moon_ring(vec2 p, vec2 at, float r, float wide, float px) {
	return 1.0 - smoothstep(wide, wide + px * 1.5, abs(length(p - at) - r));
}

vec3 moon_face(vec2 p, float px) {
	// Lit from the upper left, in three steps.
	float dome = sqrt(max(1.0 - dot(p, p), 0.0));
	float lit = dot(vec3(p, dome), normalize(vec3(-0.45, 0.55, 0.7)));
	float w = 0.02 + px;
	float step_ = 0.34 * smoothstep(0.2 - w, 0.2 + w, lit) + 0.33 * smoothstep(0.55 - w, 0.55 + w, lit) + 0.33 * smoothstep(0.84 - w, 0.84 + w, lit);
	vec3 col = mix(NIGHT_DEEP, NIGHT_BODY, step_);
	// The seas.
	vec2 q = p + 0.045 * vec2(sin(p.y * 11.0 + 1.0), sin(p.x * 10.0)) + 0.02 * vec2(sin(p.y * 27.0), sin(p.x * 25.0 + 2.0));
	float sea = moon_blob(q, vec2(-0.3, 0.34), vec2(0.32, 0.24)) + moon_blob(q, vec2(-0.5, -0.02), vec2(0.18, 0.3))
			+ moon_blob(q, vec2(0.1, 0.46), vec2(0.27, 0.14)) + moon_blob(q, vec2(0.42, 0.22), vec2(0.16, 0.22)) + moon_blob(q, vec2(-0.16, -0.5), vec2(0.34, 0.15));
	float shore = 0.52;
	float slope = max(fwidth(sea), 0.004);
	float in_ = smoothstep(shore - slope, shore + slope, sea);
	vec3 water = SEA_SILVER * mix(0.62, 1.0, step_);
	float line_ = 1.0 - smoothstep(0.02, 0.02 + slope * 1.6, abs(fract(sea * 4.5) - 0.5) / 4.5);
	water = mix(water, NIGHT_BODY * 1.6, line_ * 0.55);
	col = mix(col, water, in_);
	col = mix(col, SEA_SILVER, (1.0 - smoothstep(0.0, slope * 2.0, abs(sea - shore + 0.09))) * 0.6);
	// Craters, and a few stars of gold.
	float pit = max(moon_ring(p, vec2(0.4, -0.36), 0.14, 0.014, px), moon_ring(p, vec2(0.4, -0.36), 0.085, 0.006, px));
	pit = max(pit, max(moon_ring(p, vec2(0.12, -0.14), 0.07, 0.01, px), moon_ring(p, vec2(0.5, 0.02), 0.045, 0.008, px)));
	col = mix(col, SEA_SILVER, pit * 0.85);
	float star = 1.0 - smoothstep(0.02, 0.02 + px, length(p - vec2(0.4, -0.36)));
	star = max(star, 1.0 - smoothstep(0.013, 0.013 + px, length(p - vec2(0.14, 0.1))));
	star = max(star, 1.0 - smoothstep(0.016, 0.016 + px, length(p - vec2(0.18, -0.52))));
	star = max(star, 1.0 - smoothstep(0.012, 0.012 + px, length(p - vec2(-0.08, -0.24))));
	return mix(col, MOON_GOLD, star);
}
