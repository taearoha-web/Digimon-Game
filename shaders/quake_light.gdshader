shader_type spatial;
// The flat pieces of combat/ascend_ult/_quake_kit.gd, one mesh and one draw each: what a
// burst leaves on the ground (scorched earth, glowing cracks running outwards, the ring of
// light, the shadows of its flying stones) and the turning trail of the blade.
// Pre-multiplied: scorch and shadow cover, light adds.
//   UV2.x kind: 0 scorch      UV = place / radius (COLOR.a 0: its glow alone)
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
		vec4 fine = texture(grain, v_uv * 3.1);
		float n2 = fine.b;
		float grown = 1.0 - exp(-t * 9.0);
		float edge = r + (n - 0.5) * 0.5 + (n2 - 0.4) * 0.16;
		// It heals from its edge inwards: fading it would leave a dark ghost on the grass.
		float reach_ = grown * 0.86 * (leaving * 1.3 - 0.3);
		float within = reach_ - edge;
		a = smoothstep(0.0, 0.07, within) * v_a.w * (1.0 - smoothstep(0.84, 0.97, r));
		// Dry earth at the edge, burnt rock inside: warm on any ground.
		cover = mix(vec3(0.36, 0.19, 0.085), v_tint * (0.95 + 1.0 * n2), smoothstep(0.02, 0.24, within + (n2 - 0.4) * 0.1));
		// Broken like dry mud.
		cover *= mix(0.5, 1.0, smoothstep(0.02, 0.2, fine.g));
		light = vec3(1.0, 0.34, 0.06) * burn * exp(-t * 3.0) * (1.0 - smoothstep(0.0, 0.75, r)) * (0.4 + n) * mix(0.55, 0.2 + 0.8 * a, step(0.01, v_a.w));
	} else if (kind < 1.5) {
		float x = abs(v_uv.x);
		float head = t * run - v_uv.y;
		if (head < 0.0) {
			discard;
		}
		// Out of nothing at its start: the glow must not begin at the ribbon's straight end.
		float born = smoothstep(0.0, 1.3, v_uv.y);
		// They close before the scorched ground round them is gone.
		leaving = smoothstep(0.7, 1.0, leaving);
		float hot = v_a.z * (1.0 - smoothstep(0.1, cold_at, age / life));
		float n = texture(grain, vec2(v_uv.y * 0.29, v_uv.x * 0.07 + v_a.z * 3.0)).r;
		float wide = 0.62 * smoothstep(0.0, 1.6, head) * smoothstep(0.18, 0.85, n) * born * leaving;
		float slit = 1.0 - smoothstep(wide * 0.75, wide + 0.06, x);
		float rim = 1.0 - smoothstep(wide, wide + 0.3 * leaving + 0.01, x);
		float fresh = exp(-head * 0.55) + exp(-t * 2.5) * 0.4;
		float x2 = clamp(hot * (0.62 + 0.4 * n) + fresh * 0.35 + (0.25 - x) * 0.4, 0.0, 1.0);
		// A dark lip keeps the light readable on bright grass.
		a = max(rim * 0.72, slit) * v_a.w * born * smoothstep(0.0, 0.12, leaving);
		cover = mix(vec3(0.03, 0.014, 0.01), mix(lava(x2), v_tint * (0.35 + x2), 0.3), slit);
		light = vec3(1.0, 0.42, 0.08) * (1.0 - smoothstep(0.0, 1.0, x)) * hot * 0.4 * v_a.w * born * leaving;
	} else if (kind < 2.5) {
		float r = length(v_uv);
		a = (1.0 - smoothstep(0.35, 1.0, r)) * 0.42 * v_a.w;
		cover = vec3(0.02, 0.014, 0.02);
	} else if (kind < 3.5) {
		// The blade's trail: a hard white front that leans back towards the hero, a bright
		// line where the tip went, all the way round, amber silk between them that thins
		// to a thread.
		float v = v_uv.y;
		float u = v_uv.x - (1.0 - v) * (1.0 - v) * 0.1;
		float shown = smoothstep(0.0, 0.1, age) * step(0.0, u);
		// When the blade stops its silk and its front go first; the ring stays whole and fades.
		float gone = 1.0 - smoothstep(life - leave, life, age);
		float grown = max(smoothstep(-0.05, 0.4, age / life * 4.0), 0.02);
		float tail = clamp(1.0 - u / grown, 0.0, 1.0);
		float swift = smoothstep(0.55, 1.0, gone);
		float inner = mix(0.05, 0.86, pow(clamp(v_uv.x, 0.0, 1.0), 0.55));
		float body = smoothstep(inner, inner + 0.3, v) * (1.0 - smoothstep(0.95, 1.0, v));
		float silk = texture(grain, vec2(u * 0.8 - age * 0.5, v * 1.5)).r * 0.55 + texture(grain, vec2(u * 0.3 - age * 0.25, v * 3.7)).b * 0.75;
		float strand = smoothstep(0.42, 0.75, silk);
		float tip = (1.0 - smoothstep(0.022, 0.062, abs(v - 0.925))) * (0.62 + 0.38 * tail) * step(v_uv.x, grown);
		float thin = (1.0 - smoothstep(0.004, 0.022, abs(v - 0.6 - 0.18 * u))) * tail * 0.8 * swift;
		float front = (1.0 - smoothstep(0.0, 0.05 + 0.05 * v, u)) * smoothstep(0.0, 0.35, v) * (1.0 - smoothstep(0.96, 1.0, v)) * swift;
		float sheet = body * pow(tail, 1.1) * (0.4 + 0.6 * strand) * swift;
		float white = clamp(front * 1.2 + tip * (0.45 + 0.55 * tail) + thin * 0.5 + sheet * strand * tail * 0.55, 0.0, 1.0);
		a = clamp(max(sheet * 0.85, max(tip, max(front, thin))), 0.0, 1.0) * shown * v_a.w * gone;
		cover = mix(mix(vec3(0.85, 0.3, 0.04), v_tint, strand * 0.7 + tip), vec3(1.0, 0.96, 0.8), white);
		light = v_tint * a * 0.25;
	} else {
		float p = clamp(t / ring_time, 0.0, 1.0);
		float n = texture(grain, vec2(v_uv.x * 5.0, v_uv.y * 0.4 - p * 0.3)).r;
		float v = v_uv.y;
		float front = smoothstep(0.78, 0.94, v) * (1.0 - smoothstep(0.95, 1.0, v));
		float wake = pow(max(v, 0.0), 2.2) * smoothstep(0.25, 0.75, n) * (1.0 - smoothstep(0.9, 1.0, v));
		float out_ = 1.0 - smoothstep(0.45, 1.0, p);
		a = clamp(front + wake * 0.6, 0.0, 1.0) * out_ * v_a.w;
		cover = mix(v_tint, vec3(1.0, 0.96, 0.8), front);
		light = v_tint * a * 0.35;
	}
	ALBEDO = cover * a + light;
	ALPHA = a;
}
