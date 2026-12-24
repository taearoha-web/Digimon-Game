shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

// The night over the shrine and its gigantic moon (FoxShrineArt): one dome that travels
// with the camera. The moon hangs at a real place (moon_at, moon_r) behind the fox, so it
// grows and shifts as one walks. awake 0 silver-gold .. 1 blood red.
uniform float awake = 0.0;
uniform vec3 moon_at = vec3(0.0, 34.0, -175.0);
uniform float moon_r = 74.0;
varying vec3 ray;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	ray = VERTEX;
	VERTEX = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz + VERTEX * 280.0;
}

void fragment() {
	vec3 d = normalize(ray);
	float h = d.y;
	// Indigo overhead, violet, then a rose glow where the sky meets the clouds.
	vec3 top = mix(vec3(0.010, 0.014, 0.070), vec3(0.030, 0.006, 0.030), awake);
	vec3 mid = mix(vec3(0.052, 0.040, 0.205), vec3(0.085, 0.016, 0.085), awake);
	vec3 low = mix(vec3(0.38, 0.17, 0.42), vec3(0.50, 0.10, 0.13), awake);
	vec3 col = mix(mid, top, smoothstep(0.10, 0.75, h));
	col = mix(low, col, smoothstep(-0.06, 0.26, h));
	// Where the ray meets the moon's plane, in moon radii from its middle.
	vec3 to = moon_at - CAMERA_POSITION_WORLD;
	float away = length(to);
	vec3 m = to / away;
	vec3 right = normalize(cross(m, vec3(0.0, 1.0, 0.0)));
	vec3 up = cross(right, m);
	float ahead = dot(d, m);
	vec2 q = vec2(dot(d, right), dot(d, up)) / max(ahead, 0.001) * away / moon_r;
	float r = ahead > 0.0 ? length(q) : 9.0;
	vec3 halo = mix(vec3(0.62, 0.55, 0.85), vec3(0.85, 0.17, 0.07), awake);
	col += halo * (0.42 * exp(-max(r - 1.0, 0.0) * 3.2) + 0.16 * exp(-max(r - 1.0, 0.0) * 0.9)) * step(0.0, ahead);
	// Stars, and a pale river of them.
	if (h > 0.02 && r > 1.0) {
		vec2 s = vec2(atan(d.x, d.z) * 34.0, h * 46.0);
		vec2 cell = floor(s);
		float pick = hash(cell);
		vec2 off = fract(s) - 0.5 - (vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5) * 0.6;
		float star = step(0.86, pick) * (1.0 - smoothstep(0.02, 0.05 + 0.10 * fract(pick * 71.0), length(off)));
		star *= 0.7 + 0.3 * sin(TIME * (1.0 + pick * 3.0) + pick * 40.0);
		col += vec3(0.85, 0.88, 1.0) * star * smoothstep(0.02, 0.25, h) * (1.0 - awake * 0.6);
		float river = 1.0 - smoothstep(0.0, 0.34, abs(d.x * 0.55 + d.y * 0.62 - d.z * 0.1 - 0.42));
		col += mix(vec3(0.07, 0.06, 0.16), vec3(0.10, 0.02, 0.05), awake) * river * river * (0.5 + noise(s * 0.30));
	}
	float rim = fwidth(r) + 0.002;
	float disc = 1.0 - smoothstep(1.0 - rim, 1.0 + rim, r);
	if (disc > 0.0) {
		float seas = noise(q * 2.1 + 4.0) * 0.6 + noise(q * 4.7 + 1.7) * 0.3 + noise(q * 10.0) * 0.1;
		float dark = smoothstep(0.42, 0.66, seas);
		vec3 bright = mix(vec3(1.50, 1.33, 0.97), vec3(1.55, 0.36, 0.095), awake);
		vec3 shade = mix(vec3(0.70, 0.60, 0.68), vec3(0.50, 0.045, 0.045), awake);
		vec3 face = mix(bright, shade, dark * 0.62);
		// Craters strewn in two sizes, no two in a row: a lit lip over a shaded bowl.
		for (int n = 0; n < 2; n++) {
			float many = n == 0 ? 3.4 : 7.6;
			vec2 c = mat2(vec2(0.83, 0.56), vec2(-0.56, 0.83)) * q * many + float(n) * 5.3;
			vec2 id = floor(c);
			float size = 0.10 + 0.20 * hash(id + 11.0);
			vec2 bowl = fract(c) - 0.5 - (vec2(hash(id + 2.0), hash(id + 9.0)) - 0.5) * (0.96 - 2.0 * size);
			float b = length(bowl) / size;
			float crater = step(0.52, hash(id + 5.0)) * (1.0 - smoothstep(0.82, 1.0, b));
			face = mix(face, shade, crater * (0.30 + 0.26 * clamp(bowl.y / size, -1.0, 1.0)));
			face += bright * 0.10 * step(0.52, hash(id + 5.0)) * smoothstep(0.80, 0.96, b) * (1.0 - smoothstep(0.98, 1.16, b));
		}
		face *= 1.0 - 0.28 * smoothstep(0.55, 1.0, r);
		face += halo * 0.35 * smoothstep(0.86, 1.0, r);
		col = mix(col, face, disc);
	}
	ALBEDO = col;
}
