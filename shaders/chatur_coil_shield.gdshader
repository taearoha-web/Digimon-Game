shader_type spatial;
// Kite shields of jade and gold standing by themselves (combat/chatur_ult/_coil_dragon.gd):
// the great shield the Defender plants, the small ones that circle the guarded, the scales
// that burst off and those left sticking in the ground. COLOR.r the tone, COLOR.g 1 on one
// of the great shield's four marks (COLOR.r then its number, in fifths).
// INSTANCE_CUSTOM (a swarm): x its delay, y its seed.
render_mode unshaded, cull_disabled, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
#include "chatur_coil_paint.gdshaderinc"
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
// How many of the four marks burn, and how the whole pulses (0 .. 1).
uniform float marks = 0.0;
uniform float beat = 0.0;
// 1: they spring up at their delay and pale away at the end.
uniform float springs = 0.0;
// Metres a second they fly off along their own -Y, tumbling, under this gravity.
uniform float burst = 0.0;
uniform float gravity = 0.0;
varying float old;

void vertex() {
	float t = age - INSTANCE_CUSTOM.x;
	float seed = INSTANCE_CUSTOM.y;
	old = 0.0;
	if (springs > 0.5) {
		float k = clamp(t / 0.22, 0.0, 1.0);
		VERTEX *= t <= 0.0 ? 0.0 : 1.0 - pow(1.0 - k, 3.0) * cos(k * 5.0);
		old = smoothstep(life - 0.7 - INSTANCE_CUSTOM.x, life - INSTANCE_CUSTOM.x, t + seed * 0.2);
	}
	if (burst > 0.0) {
		float a = t * (6.0 + seed * 9.0) + seed * 6.28;
		float c = cos(a);
		float s = sin(a);
		VERTEX.yz = vec2(VERTEX.y * c - VERTEX.z * s, VERTEX.y * s + VERTEX.z * c);
		NORMAL.yz = vec2(NORMAL.y * c - NORMAL.z * s, NORMAL.y * s + NORMAL.z * c);
		vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
		world.xyz -= normalize(MODEL_MATRIX[1].xyz) * burst * (0.6 + 0.8 * seed) * (1.0 - exp(-t * 3.0)) / 3.0;
		world.y -= 0.5 * gravity * t * t;
		MODELVIEW_MATRIX = VIEW_MATRIX;
		VERTEX = world.xyz;
		NORMAL = normalize(mat3(MODEL_MATRIX) * NORMAL);
		MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
		old = smoothstep(0.55, 1.0, t / life);
	}
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 sun = normalize((VIEW_MATRIX * vec4(-0.35, 0.85, 0.45, 0.0)).xyz);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float w = max(fwidth(UV.x), 0.0001);
	vec3 col;
	if (COLOR.g > 0.5) {
		float on = smoothstep(COLOR.r * 5.0 - 1.0, COLOR.r * 5.0, marks);
		col = mix(ink.rgb, mix(gold.rgb, pale.rgb, 0.4 + 0.6 * smoothstep(0.3, 0.8, UV.x)), on);
	} else {
		float trim;
		col = shield(UV.x, w, clamp(lit * 0.85 + (COLOR.r - 0.5) * 0.3, 0.0, 1.0), beat, trim);
		col = FRONT_FACING ? col : mix(col * 0.62, bronze.rgb, 0.12);
	}
	col = mix(col, mix(mint.rgb, pale.rgb, 0.4), beat * 0.22 + old * 0.8);
	ALBEDO = col;
	ALPHA = fade * (1.0 - smoothstep(0.3, 1.0, old));
}
