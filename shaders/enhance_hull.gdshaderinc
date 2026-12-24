// The piece swollen by [size] metres and laid behind the hero, so only what stands out past the
// silhouette shows and nothing worn is painted over. Hot against the piece, the outfit's colour
// outside it, gone at the rim; it breathes, and tongues of light run up it.
#include "res://shaders/enhance_god.gdshaderinc"
#include "res://shaders/enhance_hot.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0);
uniform float size = 0.04;
uniform float strength = 1.0;
// How far behind the piece it lies (metres along the eye's ray): past the hero's own body.
uniform float push = 0.7;
// Wings are flat, with no side to swell: they grow from [root] (their own space) instead.
uniform vec3 root = vec3(0.0);
uniform float grow = 0.0;

varying vec3 v_w;
varying float v_flat;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	float lick = g_noise(vec2(w.x * 6.0 + w.z * 5.0, w.y * 3.4 - TIME * 2.2));
	if (grow > 0.0) {
		w += mat3(MODEL_MATRIX) * (VERTEX - root) * grow * (0.45 + 1.1 * lick);
	}
	vec3 v = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	v.xy += normalize(n.xy + vec2(0.0001)) * size * (0.65 + 0.7 * lick) * smoothstep(0.0, 0.3, length(n.xy));
	vec4 c = PROJECTION_MATRIX * vec4(v, 1.0);
	vec4 b = PROJECTION_MATRIX * vec4(v * (1.0 + push / length(v)), 1.0);
	c.z = b.z / b.w * c.w;
	POSITION = c;
	NORMAL = n;
	v_w = w;
}

void fragment() {
	// How near the shell's own rim: 0 there, 1 well inside.
	float deep = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float soft = grow > 0.0 ? 0.55 : smoothstep(0.0, 0.55, deep);
	float run = pow(0.5 + 0.5 * sin(v_w.y * 3.6 - TIME * 3.2), 6.0);
	float a = (0.35 + 0.65 * soft) * strength * (0.82 + 0.12 * sin(TIME * 1.6) + 0.3 * run);
	vec3 tone = e_hot(color.rgb, clamp(0.05 + 0.4 * soft + 0.25 * run, 0.0, 0.7));
	if (grow > 0.0) {
		// Feathers of light, not paper: a flow running up eats into them.
		float n = g_noise(vec2(v_w.x * 5.0 + v_w.z * 4.0, v_w.y * 3.2 - TIME * 2.8));
		a *= 0.3 + 0.85 * smoothstep(0.2, 0.72, n);
	}
	a = clamp(a, 0.0, 1.0);
	ALBEDO = tone * a;
	ALPHA = a * 0.9;
}
