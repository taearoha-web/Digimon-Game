shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;

// The killing stone (FoxShrineArt): one mesh of broken pieces that fit together. burst 0 the
// whole stone, light in its cracks .. 1 its pieces lying in a ring of low shards.
//   CUSTOM0.xyz the middle of the piece, .w its number (below 0: the core of light, the rope
//   and the papers, which are gone once it breaks)    COLOR.a 1 rock, 0 broken glowing face
uniform float burst = 0.0;
uniform float awake = 0.0;
varying vec3 glow;

vec3 roll(vec3 p, vec3 axis, float a) {
	return p * cos(a) + cross(axis, p) * sin(a) + axis * dot(axis, p) * (1.0 - cos(a));
}

void vertex() {
	vec3 centre = CUSTOM0.xyz;
	float id = CUSTOM0.w;
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	float beat = 0.72 + 0.28 * sin(TIME * 1.6 + VERTEX.y * 0.6);
	vec3 calm = vec3(0.30, 0.75, 1.0);
	vec3 hot = vec3(1.5, 0.34, 0.07);
	glow = vec3(0.0);
	if (id < -0.5) {
		float gone = 1.0 - smoothstep(0.0, 0.32, burst);
		VERTEX = id < -1.5 ? centre + (VERTEX - centre) * gone : VERTEX * vec3(gone, mix(0.4, 1.0, gone), gone);
		if (id > -1.5) {
			glow = mix(calm, hot, smoothstep(0.0, 0.2, burst)) * mix(beat, 2.2, smoothstep(0.0, 0.25, burst));
			COLOR.rgb = vec3(0.0);
		} else {
			glow = COLOR.rgb * 0.18;
		}
	} else {
		// Every piece flies its own arc and lies down in the ring, worn small.
		float start = fract(id * 0.37) * 0.22;
		float t = clamp((burst - start) / (1.0 - 0.22), 0.0, 1.0);
		float go = 1.0 - (1.0 - t) * (1.0 - t);
		float a = id * 2.39996;
		float r = 6.4 + 2.4 * fract(id * 0.618);
		vec3 rest = vec3(sin(a) * r, 0.12, cos(a) * r);
		vec3 axis = normalize(vec3(cos(id * 1.7), 0.35, sin(id * 2.3)));
		vec3 local = VERTEX - centre;
		local = roll(local, axis, go * (3.0 + fract(id * 0.73) * 4.0));
		NORMAL = roll(NORMAL, axis, go * (3.0 + fract(id * 0.73) * 4.0));
		local *= mix(1.0, 0.26 + 0.12 * fract(id * 0.31), go);
		local.y *= mix(1.0, 0.6, go);
		VERTEX = mix(centre, rest, go) + vec3(0.0, sin(go * 3.14159) * (2.0 + 3.0 * fract(id * 0.91)), 0.0) + local;
		float crack = 1.0 - COLOR.a;
		glow = mix(calm * 0.75 * beat, hot, awake) * crack * mix(1.0, 0.5, smoothstep(0.7, 1.0, burst));
	}
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 eye = normalize(CAMERA_POSITION_WORLD - at);
	float edge = 1.0 - abs(dot(normalize(NORMAL), eye));
	glow += mix(vec3(0.45, 0.52, 1.0), vec3(1.0, 0.22, 0.08), awake) * edge * edge * (0.12 + 0.6 * max(-NORMAL.z, 0.0));
}

void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = glow;
	ROUGHNESS = 1.0;
}
