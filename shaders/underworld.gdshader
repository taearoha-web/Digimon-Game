shader_type spatial;
render_mode diffuse_burley, specular_disabled, cull_disabled;

// ยมโลก (UnderworldArt), every surface opaque: no screen or depth texture, no
// transparency, no extra lights. Colour comes from the vertex / instance colour.
//   mode 0  the obsidian ground: a web of cracks, glowing with lava where COLOR.a is
//           low (alpha 1 = cold stone, 0 = the hottest ground beside a lava river)
//   mode 1  lava: bright veins crawling along UV.x over a dark crust (COLOR = the glow)
//   mode 2  the river of souls: pale wisps streaming along UV.x (COLOR = the water)
//   mode 3  a glowing prop (lantern, ember, rune, eye): its colour, unlit, pulsing
//   mode 4  the far sky wall and the gulf below: its colour, unlit
//   mode 5  a flame: the tip (UV.y -> 1) sways and flickers, unlit
//   mode 6  dark iron and obsidian lit from below: a faint ember sheen on it
//   mode 7  the lava sea round the plateau: drifting plates of crust, glowing seams
uniform int mode = 0;
varying vec3 wpos;
varying float seed;

// Arithmetic hashes (no sin: the ground and the lava sea fill most of a phone's screen,
// and the cracks take nine cells a pixel, twice on the ground).
float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec2 hash2(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

// Distance to the nearest cell border of a jittered grid (cracks).
float cracks(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = hash2(cell + g);
			float d = length(g + o - f);
			if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
		}
	}
	return d2 - d1;
}

void vertex() {
	seed = dot(MODEL_MATRIX[3].xz, vec2(0.37, 0.61));
	if (mode == 5) {
		float t = UV.y;
		VERTEX.x += sin(TIME * 5.3 + seed * 3.0 + t * 4.0) * 0.14 * t;
		VERTEX.z += cos(TIME * 4.1 + seed * 2.0 + t * 3.0) * 0.14 * t;
		VERTEX.y *= 1.0 + sin(TIME * 7.0 + seed * 5.0) * 0.12 * t;
	}
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 col = COLOR.rgb;
	ROUGHNESS = 1.0;
	if (mode == 0) {
		vec2 p = wpos.xz;
		float heat = 1.0 - COLOR.a;
		float c = cracks(p * 0.42);
		float fine = cracks(p * 1.31 + 7.0);
		float line = 1.0 - smoothstep(0.0, 0.07, c);
		float hair = 1.0 - smoothstep(0.0, 0.05, fine);
		// Plates of stone: a little tone a plate, dark seams between them.
		float plate = hash(floor(p * 0.42 + 0.5)) - 0.5;
		col *= 1.0 + plate * 0.10;
		col *= 1.0 - line * 0.45 - hair * 0.12;
		float sheen = smoothstep(0.55, 1.0, sin(p.x * 0.31 + sin(p.y * 0.17) * 2.0) * sin(p.y * 0.23)) * 0.06;
		col += vec3(0.20, 0.12, 0.26) * sheen;
		float pulse = 0.78 + 0.22 * sin(TIME * 1.3 + p.x * 0.21 + p.y * 0.17);
		float glow = (line * 1.0 + hair * 0.35) * heat * pulse;
		ALBEDO = col;
		EMISSION = vec3(1.0, 0.36, 0.08) * glow * 1.9 + vec3(0.9, 0.2, 0.05) * heat * heat * 0.22;
	} else if (mode == 1) {
		vec2 uv = vec2(UV.x * 0.55 - TIME * 0.11, UV.y * 2.2);
		float a = sin(uv.x * 3.1 + sin(uv.y * 2.7 + TIME * 0.4) * 1.6);
		float b = sin(uv.x * 1.3 - uv.y * 4.1 + TIME * 0.23);
		float vein = smoothstep(-0.25, 0.85, a * 0.6 + b * 0.4);
		float crust = smoothstep(0.7, 0.98, hash(floor(vec2(uv.x * 2.0, uv.y * 3.0))) * (1.0 - vein)) * 0.6;
		float edge = smoothstep(0.72, 1.0, abs(UV.y - 0.5) * 2.0);
		vec3 hot = mix(col * 0.55, vec3(1.0, 0.86, 0.42), vein * vein);
		hot = mix(hot, vec3(0.12, 0.03, 0.03), max(crust * 0.75, edge * 0.8));
		ALBEDO = vec3(0.0);
		EMISSION = hot * 1.45;
	} else if (mode == 2) {
		vec2 uv = vec2(UV.x * 0.5 - TIME * 0.07, UV.y);
		float lane = floor(uv.y * 7.0);
		float h = hash(vec2(lane, 3.0));
		float run = fract(uv.x * (0.35 + h * 0.5) - TIME * (0.05 + h * 0.07) + h);
		float wisp = smoothstep(0.0, 0.22, run) * (1.0 - smoothstep(0.22, 0.9, run));
		float side = abs(fract(uv.y * 7.0) - 0.5) * 2.0;
		float swirl = sin(uv.x * 2.3 + sin(uv.y * 5.0 + TIME * 0.3) * 1.4) * 0.5 + 0.5;
		float edge = smoothstep(0.6, 1.0, abs(UV.y - 0.5) * 2.0);
		vec3 water = mix(col * 0.42, col, swirl * 0.5);
		water = mix(water, vec3(0.86, 1.0, 0.96), wisp * (1.0 - side) * 0.85);
		water = mix(water, col * 0.2, edge * 0.7);
		ALBEDO = vec3(0.0);
		EMISSION = water * 1.25;
	} else if (mode == 3) {
		float pulse = 0.82 + 0.18 * sin(TIME * 2.1 + seed * 4.0);
		ALBEDO = vec3(0.0);
		EMISSION = col * 1.5 * pulse;
	} else if (mode == 4) {
		ALBEDO = vec3(0.0);
		EMISSION = col;
	} else if (mode == 5) {
		float t = UV.y;
		float flick = 0.8 + 0.2 * sin(TIME * 9.0 + seed * 6.0 + t * 5.0);
		ALBEDO = vec3(0.0);
		EMISSION = mix(vec3(1.0, 0.9, 0.55), col, smoothstep(0.0, 0.7, t)) * 1.7 * flick;
	} else if (mode == 7) {
		vec2 p = wpos.xz * 0.12 + vec2(TIME * 0.012, -TIME * 0.008);
		float c = cracks(p);
		float seam = 1.0 - smoothstep(0.0, 0.09, c);
		float core = 1.0 - smoothstep(0.0, 0.03, c);
		float plate = hash(floor(p + 0.5));
		float breathe = 0.85 + 0.15 * sin(TIME * 0.7 + plate * 6.0);
		vec3 crust = col * (0.05 + plate * 0.05);
		vec3 hot = mix(col, vec3(1.0, 0.85, 0.45), core);
		ALBEDO = vec3(0.0);
		EMISSION = mix(crust, hot * 1.35 * breathe, seam);
	} else {
		ALBEDO = col;
		EMISSION = vec3(0.5, 0.12, 0.05) * 0.16 + col * 0.12;
	}
}
