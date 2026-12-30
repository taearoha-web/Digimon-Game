shader_type spatial;
// The small things of foxfire round the summoned nine-tailed fox (FoxSummonFx): the shrine gate it
// leaps out of and the little spirits it wakes. Solid, so they write depth and stay sharp.
//   mode 0  the gate: painted by its vertex colours; foxfire builds it from the ground up and
//           takes it away from the top down
//   mode 1  a spirit (one MultiMesh for all of them): pale at its heart, deep blue on its edge.
//           UV2.x how much a vertex swings, UV2.y its leg's beat (over 1: the tail)
render_mode unshaded, cull_back, depth_draw_opaque, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
uniform int mode = 0;
uniform float tall = 4.0;
uniform float rise = 0.6;
uniform float land = 1.2;
uniform float leave = 0.45;
varying vec3 v_n;
varying vec3 v_at;
varying vec3 v_eye;
varying vec3 v_tone;

void vertex() {
	v_tone = COLOR.rgb;
	if (mode == 1) {
		float beat = UV2.y;
		if (beat > 1.0) {
			VERTEX.x += sin(age * 17.0 - UV2.x * 3.2 + float(INSTANCE_ID)) * 0.16 * UV2.x;
			VERTEX.y += sin(age * 14.0 - UV2.x * 2.6) * 0.12 * UV2.x;
		} else {
			VERTEX.z += sin(age * 24.0 + beat * FULL + float(INSTANCE_ID)) * 0.34 * UV2.x;
			VERTEX.y += max(0.0, cos(age * 24.0 + beat * FULL + float(INSTANCE_ID))) * 0.16 * UV2.x;
		}
	}
	v_at = VERTEX;
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_eye = CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = normalize(v_n);
	vec3 v = normalize(v_eye);
	float face = clamp(dot(n, v), 0.0, 1.0);
	if (mode == 1) {
		float streak = texture(grain, vec2(v_at.x * 0.4 + v_at.y * 0.3, v_at.z * 0.35 + age * 1.6)).r;
		float d = 0.10 + face * 0.80 + (streak - 0.45) * 0.45 + v_tone.r * 0.25 - v_tone.b * 0.35;
		ALBEDO = fox_ramp(1.0, clamp(d, 0.0, 1.0));
	} else {
		float torn = texture(grain, vec2(v_at.x * 0.35, v_at.y * 0.35)).r * 0.5;
		float up = v_at.y + torn;
		float built = clamp(age / rise, 0.0, 1.0) * (tall + 0.9);
		float kept = tall + 0.9 - clamp((age - land) / leave, 0.0, 1.0) * (tall + 1.2);
		float edge = min(built, kept) - up;
		if (edge < 0.0) discard;
		float l = smoothstep(0.30, 0.72, dot(n, normalize(vec3(0.25, 0.9, 0.2) + v * 0.6)) * 0.5 + 0.5);
		vec3 col = v_tone * mix(vec3(0.70, 0.58, 0.78), vec3(1.05), l);
		col += vec3(1.0, 0.75, 0.4) * pow(1.0 - face, 3.0) * 0.30;
		// The foxfire that builds it.
		ALBEDO = mix(fox_ramp(1.0, 0.95 - smoothstep(0.0, 0.45, edge) * 0.6), col, smoothstep(0.18, 0.62, edge));
	}
}
