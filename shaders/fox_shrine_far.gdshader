shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

// Everything beyond the edge of the shrine (FoxShrineArt): the sea of cloud, the crags and
// their falls, the floating isles, the ridges. Painted with the vertex colours, lit by one
// sum per vertex and veiled by distance.
//   UV.x   0 matt · 1 lit paper · 2 foxfire · 3 gold · 4 cloud (UV.y = how fast it drifts)
//          · 5 falling water (UV2 = across, metres fallen)
uniform float awake = 0.0;
varying vec3 paint;
varying vec2 fall;

void vertex() {
	float kind = UV.x;
	vec3 col = pow(COLOR.rgb, vec3(2.2));
	fall = vec2(-9.0);
	if (kind > 3.5 && kind < 4.5) {
		// The clouds go round the mountain.
		float a = TIME * 0.0035 * UV.y;
		VERTEX.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xz;
		VERTEX.y += sin(TIME * 0.35 + UV.y * 2.0 + VERTEX.x * 0.03) * 0.5;
	} else if (kind > 4.5) {
		fall = UV2;
	}
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 moonlit = mix(vec3(0.62, 0.66, 1.0), vec3(1.0, 0.30, 0.16), awake);
	if (kind < 0.5 || kind > 2.5 && kind < 3.5) {
		vec3 face = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
		float key = max(dot(face, vec3(-0.39, 0.67, 0.63)), 0.0);
		vec3 to_eye = normalize(CAMERA_POSITION_WORLD - at);
		float edge = 1.0 - abs(dot(face, to_eye));
		col *= vec3(0.62, 0.60, 0.82) + key * vec3(0.55, 0.55, 0.62);
		col += moonlit * edge * edge * max(dot(face, vec3(0.0, 0.28, -0.96)), 0.0) * 0.4;
	} else if (kind > 0.5 && kind < 1.5) {
		col *= 1.25;
	} else if (kind > 1.5 && kind < 2.5) {
		col = mix(col * 1.3, vec3(1.5, 0.4, 0.1), awake);
	}
	col *= mix(vec3(1.0), vec3(1.12, 0.62, 0.62), awake * (kind > 0.5 && kind < 2.5 ? 0.0 : 1.0));
	float far = clamp((length(at.xz) - 70.0) / 170.0, 0.0, 1.0);
	vec3 veil = mix(vec3(0.27, 0.15, 0.40), vec3(0.42, 0.075, 0.095), awake);
	paint = mix(col, veil, far * (kind > 3.5 && kind < 4.5 ? 0.35 : 0.72));
}

void fragment() {
	vec3 col = paint;
	if (fall.x > -5.0) {
		float lane = floor(fall.x * 6.0);
		float seed = fract(sin(lane * 12.9898) * 43758.5453);
		float run = fract(fall.y * 0.055 * (0.7 + seed * 0.6) - TIME * (0.22 + seed * 0.12) + seed);
		float streak = smoothstep(0.0, 0.3, run) * (1.0 - smoothstep(0.5, 1.0, run));
		col *= 0.72 + 0.62 * streak;
		col += vec3(0.10, 0.12, 0.16) * smoothstep(0.8, 1.0, abs(fall.x - 0.5) * 2.0);
	}
	ALBEDO = col;
}
