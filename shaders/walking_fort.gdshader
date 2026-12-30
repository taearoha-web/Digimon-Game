shader_type spatial;
// The walking fortress (combat/chatur_ult/_fort_sculpt.gd): one mesh, its rigid parts set in
// place by one array of matrices. UV.x the part, UV.y the paint (0 steel, 1 brass, 2 glowing,
// 3 cloth, 4 dark iron), UV2.x how far a cloth hangs from its rod. The last row of a part's
// matrix carries its heat (x) - a part that has just locked on glows.
// WebGL2 / Compatibility safe: no screen or depth reads.
render_mode diffuse_toon, specular_disabled, cull_back;
uniform mat4 parts[36];
// The furnace's fire, 0 cold .. 1 lit (above: a flare).
uniform float fire = 1.0;
uniform float age = 0.0;
// Nearer to the camera than this (m) it thins out into a fine mesh.
uniform float veil = 2.6;
varying float v_kind;
varying float v_heat;
varying float v_far;

void vertex() {
	mat4 m = parts[int(UV.x + 0.5)];
	v_kind = UV.y;
	v_heat = m[0].w;
	m[0].w = 0.0;
	vec3 p = VERTEX;
	if (UV2.x > 0.0) {
		float k = UV2.x;
		float a = age * 5.2 - k * 3.4 + p.y * 1.5;
		p += NORMAL * sign(NORMAL.x + NORMAL.z * 0.31 + 0.001) * sin(a) * 0.09 * k;
	}
	VERTEX = (m * vec4(p, 1.0)).xyz;
	NORMAL = normalize(mat3(m) * NORMAL);
	COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	v_far = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z;
}

void fragment() {
	if (v_far < veil) {
		// A 4 x 4 screen of dots, no blending to sort.
		vec2 q = mod(floor(FRAGCOORD.xy), 4.0);
		float cell = mod(q.x * 5.0 + q.y * 7.0 + q.x * q.y * 3.0, 16.0) / 16.0;
		if (cell > clamp((v_far - veil * 0.45) / (veil * 0.55), 0.12, 1.0)) discard;
	}
	vec3 base = COLOR.rgb;
	float brass = step(0.5, v_kind) * step(v_kind, 1.5);
	float glow = step(1.5, v_kind) * step(v_kind, 2.5);
	float cloth = step(2.5, v_kind) * step(v_kind, 3.5);
	// What the metal mirrors: a pale sky, a dark horizon, warm ground.
	vec3 w = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float sky = smoothstep(0.34, 0.46, w.y);
	float line = smoothstep(-0.34, -0.2, w.y) * (1.0 - smoothstep(0.02, 0.16, w.y));
	float sun = smoothstep(0.9, 0.95, dot(w, normalize(vec3(0.45, 0.75, 0.48))));
	float shine = (0.35 + 0.65 * brass) * (1.0 - glow) * (1.0 - cloth);
	vec3 col = base * (1.0 - 0.38 * line * shine);
	col = mix(col, base * 1.25 + vec3(0.05, 0.05, 0.045), sky * 0.55 * shine);
	ALBEDO = mix(col, base, glow);
	ROUGHNESS = 0.55;
	RIM = 0.25;
	RIM_TINT = 0.5;
	float flick = 0.9 + 0.1 * sin(age * 9.0) * sin(age * 5.3 + 1.0);
	EMISSION = base * glow * fire * flick * 1.15
		+ vec3(1.0, 0.93, 0.75) * sun * shine * 0.55
		+ vec3(1.0, 0.55, 0.16) * v_heat;
}
