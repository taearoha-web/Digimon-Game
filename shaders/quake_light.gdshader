shader_type spatial;
// The flat pieces of combat/ascend_ult/_quake_kit.gd, one mesh and one draw each: what a
// burst leaves on the ground (scorched earth, glowing cracks running outwards, the ring of
// light, the shadows of its flying stones) and the turning trail of the blade.
// Pre-multiplied: scorch and shadow cover, light adds.
//   UV2.x kind: 0 scorch      UV = place / radius
//               1 crack       UV.x across (-1..1), UV.y metres from its start
//               2 shadow      UV corner; CUSTOM0 the stone's speed, w its size
//               3 blade trail UV.x 0 (the blade) .. 1 (the tail), UV.y 0 inside .. 1 tip
//               4 light ring  UV.x round it, UV.y 0 inside .. 1 its front
//   UV2.y delay; COLOR the light's colour, a its strength; CUSTOM1.x the crack's heat
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "res://shaders/quake_move.gdshaderinc"
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float cold_at = 0.85;
// How fast the cracks run (m/s), how hard the ground burns.
uniform float run = 16.0;
uniform float burn = 1.0;
// The blade trail's turns in a second; the light ring's reach (m) and seconds.
uniform float turns = 1.6;
uniform float reach = 11.0;
uniform float ring_time = 0.6;
varying vec2 v_uv;
varying vec4 v_a;	// kind, seconds, heat, strength
varying vec3 v_tint;

void vertex() {
	float t = age - UV2.y;
	float kind = UV2.x;
	v_a = vec4(kind, t, CUSTOM1.x, COLOR.a);
	v_uv = UV;
	v_tint = quake_lin(COLOR.rgb);
	if (kind > 1.5 && kind < 2.5) {
		vec4 f = quake_fly(VERTEX, CUSTOM0.xyz, max(t, 0.0), 0.12);
		float h = max(f.y, 0.0);
		VERTEX = vec3(f.x + UV.x * CUSTOM0.w * (1.0 + h * 0.2), 0.05, f.z + UV.y * CUSTOM0.w * (1.0 + h * 0.2));
		v_a.w *= exp(-h * 0.45) * smoothstep(0.0, 0.15, t) * (1.0 - smoothstep(life - leave, life - leave * 0.3, age));
	} else if (kind > 2.5 && kind < 3.5) {
		// The blade starts fast and slows a little before it stops.
		float a = -6.28318 * turns * (age - 0.12 * age * age / max(life, 0.1));
		float c = cos(a);
		float s = sin(a);
		VERTEX = vec3(VERTEX.x * c + VERTEX.z * s, VERTEX.y, -VERTEX.x * s + VERTEX.z * c);
	} else if (kind > 3.5) {
		float p = clamp(t / ring_time, 0.0, 1.0);
		float r = reach * (1.0 - pow(1.0 - p, 2.6));
		float band = min(r, 2.6) * (1.0 - 0.45 * p);
		VERTEX = vec3(VERTEX.x * (r - (1.0 - UV.y) * band), VERTEX.y, VERTEX.z * (r - (1.0 - UV.y) * band));
	}
}

vec3 lava(float x) {
	vec3 c = mix(vec3(0.05, 0.01, 0.006), vec3(0.55, 0.05, 0.008), smoothstep(0.05, 0.32, x));
	c = mix(c, vec3(1.0, 0.22, 0.015), smoothstep(0.26, 0.55, x));
	c = mix(c, vec3(1.0, 0.62, 0.12), smoothstep(0.5, 0.78, x));
	return mix(c, vec3(1.0, 0.93, 0.6), smoothstep(0.78, 1.0, x));
}

void fragment() {
	float kind = v_a.x;
	float t = v_a.y;
	if (t < 0.0) {
		discard;
	}
	float leaving = 1.0 - smoothstep(life - leave, life, age);
	vec3 light = vec3(0.0);
	vec3 cover = vec3(0.0);
	float a = 0.0;
	if (kind < 0.5) {
		// Scorched earth: ragged, spreading with the burst, hot in the middle for a moment.
		float r = length(v_uv);
		float n = texture(grain, v_uv * 1.1).r;
		float n2 = texture(grain, v_uv * 3.1).b;
		float grown = 1.0 - exp(-t * 9.0);
		float edge = r + (n - 0.5) * 0.5 + (n2 - 0.4) * 0.16;
		a = (1.0 - smoothstep(grown * 0.62, grown * 0.92, edge)) * v_a.w * leaving;
		a *= 0.72 + 0.28 * n2;
		cover = v_tint * (0.6 + 0.8 * n2);
		light = vec3(1.0, 0.34, 0.06) * burn * exp(-t * 3.0) * (1.0 - smoothstep(0.0, 0.75, r)) * (0.4 + n);
	} else if (kind < 1.5) {
		float x = abs(v_uv.x);
		float head = t * run - v_uv.y;
		if (head < 0.0) {
			discard;
		}
		float hot = v_a.z * (1.0 - smoothstep(0.1, cold_at, age / life));
		float n = texture(grain, vec2(v_uv.y * 0.21, v_uv.x * 0.1 + v_a.z * 3.0)).r;
		float wide = 0.44 * smoothstep(0.0, 1.6, head) * (0.7 + 0.6 * n);
		float slit = 1.0 - smoothstep(wide * 0.75, wide + 0.06, x);
		float rim = 1.0 - smoothstep(wide, wide + 0.3, x);
		float fresh = exp(-head * 0.55) + exp(-t * 2.5) * 0.4;
		float x2 = clamp(hot * (0.62 + 0.4 * n) + fresh * 0.35 + (0.25 - x) * 0.4, 0.0, 1.0);
		// A dark lip keeps the light readable on bright grass.
		a = max(rim * 0.72, slit) * v_a.w * leaving;
		cover = mix(vec3(0.03, 0.014, 0.01), mix(lava(x2), v_tint * (0.35 + x2), 0.3), slit);
		light = vec3(1.0, 0.42, 0.08) * (1.0 - smoothstep(0.0, 1.0, x)) * hot * 0.4 * v_a.w * leaving;
	} else if (kind < 2.5) {
		float r = length(v_uv);
		a = (1.0 - smoothstep(0.35, 1.0, r)) * 0.42 * v_a.w;
		cover = vec3(0.02, 0.014, 0.02);
	} else if (kind < 3.5) {
		// The blade's trail: a hard bright front, a thin line where the tip went, silk between.
		float u = v_uv.x;
		float v = v_uv.y;
		float shown = smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(life - leave, life, age));
		float inner = mix(0.0, 0.8, pow(u, 0.6));
		float body = smoothstep(inner, inner + 0.22, v) * (1.0 - smoothstep(0.93, 1.0, v));
		float silk = texture(grain, vec2(u * 0.9 - age * 0.6, v * 1.7)).r * 0.6 + texture(grain, vec2(u * 0.35 - age * 0.3, v * 4.3)).b * 0.6;
		float tail = pow(1.0 - u, 1.7);
		float tip = (1.0 - smoothstep(0.0, 0.055, abs(v - 0.93))) * pow(1.0 - u, 0.8);
		float front = (1.0 - smoothstep(0.0, 0.035, u)) * smoothstep(0.02, 0.4, v) * (1.0 - smoothstep(0.95, 1.0, v));
		float thin = (1.0 - smoothstep(0.0, 0.02, abs(v - 0.55 - 0.2 * u))) * 0.5 * (1.0 - u);
		float glow = body * tail * (0.28 + 0.75 * smoothstep(0.35, 0.8, silk));
		a = clamp(glow * 0.75 + tip + front + thin, 0.0, 1.0) * shown * v_a.w;
		cover = mix(v_tint * 0.85, vec3(1.0, 0.95, 0.78), clamp(tip * 0.8 + front + glow * 0.5 - u * 0.35, 0.0, 1.0));
		light = v_tint * a * 0.5;
		a *= 0.8;
	} else {
		float p = clamp(t / ring_time, 0.0, 1.0);
		float n = texture(grain, vec2(v_uv.x * 5.0, v_uv.y * 0.4 - p * 0.3)).r;
		float v = v_uv.y;
		float front = smoothstep(0.78, 0.94, v) * (1.0 - smoothstep(0.95, 1.0, v));
		float wake = pow(v, 2.2) * smoothstep(0.25, 0.75, n) * (1.0 - smoothstep(0.9, 1.0, v));
		float out_ = 1.0 - smoothstep(0.45, 1.0, p);
		a = clamp(front + wake * 0.6, 0.0, 1.0) * out_ * v_a.w;
		cover = mix(v_tint, vec3(1.0, 0.96, 0.8), front);
		light = v_tint * a * 0.35;
	}
	ALBEDO = cover * a + light;
	ALPHA = a;
}
