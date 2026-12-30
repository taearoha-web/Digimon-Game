shader_type spatial;
// Petals of foxfire by the hundred (one MultiMesh, FoxFx.fall, emerge and seal). The instance's
// place is where the petal starts, INSTANCE_CUSTOM its delay, seed, size and tone; everything
// after that is moved here.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
uniform float life = 3.6;
// 0 rising to `goal` in a slow spiral, 1 drawn into `goal`.
uniform float draw_in = 0.0;
uniform vec3 goal = vec3(0.0, 60.0, 0.0);
// The size of the fox against the world boss (its little summoned kin: under 1).
uniform float unit = 1.0;
// The middle of the body they leave.
uniform vec3 heart = vec3(0.0, 6.0, 0.0);
varying vec2 v_uv;
varying vec4 v_a;	// share of its life, tone, near fade, seed

void vertex() {
	float t = age - INSTANCE_CUSTOM.x;
	float seed = INSTANCE_CUSTOM.y;
	float k = clamp(t / life, 0.0, 1.0);
	vec3 from = MODEL_MATRIX[3].xyz;
	vec3 at;
	if (draw_in < 0.5) {
		// First it only loosens from the body, then the moon takes it.
		float go = k * k * (1.6 - 0.6 * k);
		at = mix(from, goal, go);
		float turn = go * 5.0 + seed * FULL;
		float r = (1.5 + 5.5 * seed) * unit * sin(min(k * 1.25, 1.0) * 3.14159);
		at += vec3(cos(turn) * r, 0.0, sin(turn) * r);
		at.y += sin(k * 9.0 + seed * 20.0) * 0.6 * unit;
		at += normalize(from - heart + vec3(0.001)) * (1.0 - exp(-t * 2.5)) * 2.0 * unit * (1.0 - go);
	} else {
		float go = k * k;
		float turn = go * 4.0;
		vec3 off = (from - goal) * (1.0 - go);
		at = goal + vec3(off.x * cos(turn) - off.z * sin(turn), off.y + sin(k * 3.14159) * (1.0 + 4.0 * seed), off.x * sin(turn) + off.z * cos(turn));
	}
	float a = seed * 40.0 + t * mix(2.0, 6.0, seed);
	float flip = 0.3 + 0.7 * abs(cos(a * 1.2));
	float size = max(INSTANCE_CUSTOM.z, distance(at, CAMERA_POSITION_WORLD) * 0.0042) * smoothstep(0.0, 0.03, k) * (1.0 - smoothstep(0.75, 1.0, k)) * step(0.0, t);
	vec2 q = vec2(UV.x * flip * 0.62, UV.y) * size;
	vec3 w = at + INV_VIEW_MATRIX[0].xyz * (q.x * cos(a) - q.y * sin(a)) + INV_VIEW_MATRIX[1].xyz * (q.x * sin(a) + q.y * cos(a));
	v_uv = UV;
	v_a = vec4(k, INSTANCE_CUSTOM.w, smoothstep(1.0, 4.0, distance(at, CAMERA_POSITION_WORLD)), seed);
	MODELVIEW_MATRIX = VIEW_MATRIX;
	VERTEX = w;
}

void fragment() {
	float y = v_uv.y * 0.5 + 0.5;
	float half_ = 1.6 * sqrt(max(y, 0.0)) * pow(max(1.0 - y, 0.0), 0.7);
	float d = half_ - abs(v_uv.x);
	float a = smoothstep(0.0, 0.14, d) * v_a.z;
	if (a < 0.004) discard;
	vec3 col = fox_ramp(v_a.y, clamp(0.22 + d * 1.0 + 0.2 * v_a.w, 0.0, 1.0));
	ALBEDO = col * a;
	ALPHA = a;
}
