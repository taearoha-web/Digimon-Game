shader_type spatial;
// ลำแสงเก้าหางล้างผลาญ (FoxFx): out of the fox's mouth, down onto the court and along it. One mesh, one
// draw, drawn from the back to the front: ribbons behind, the white-gold core, the vermilion
// shell, foxfire ribbons in front, rings running down it, the burst of light at the mouth.
// Node space: the fox's feet, +Z down the strip.
//   UV2.x piece: 0 core, 1 shell, 2 ribbon, 3 ring, 4 mouth, 5 streak     UV2.y its phase
//   UV    tube: round 0..1, along 0..1; ribbon and ring: across -1..1, along / round 0..1; cards: corner
//   COLOR.r a random number, g ribbon: 0 the far half, 1 the near half
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
uniform vec3 mouth = vec3(0.0, 8.0, 5.0);
uniform float reach = 62.0;
uniform float wide = 5.0;
uniform float life = 1.45;
varying vec2 v_uv;
varying vec4 v_a;	// piece, metres along, facing, metres from the camera
varying vec4 v_b;	// phase, seed, side of the ribbon, 1: the camera is in the beam

vec3 path(float s) {
	float fall = smoothstep(0.0, 1.0, clamp(s / 17.0, 0.0, 1.0));
	return vec3(mouth.x * (1.0 - fall), mix(mouth.y, wide * 0.80, fall), mouth.z + s);
}

float girth(float s) {
	float g = mix(0.30, 1.0, smoothstep(0.0, 13.0, s));
	float out_ = 1.0 - smoothstep(life - 0.34, life, age);
	float beat = 1.0 + 0.05 * sin(s * 0.8 - age * 38.0) + 0.03 * sin(age * 51.0);
	return wide * g * beat * mix(0.05, 1.0, out_) * smoothstep(0.0, 0.10, age);
}

void vertex() {
	float piece = floor(UV2.x + 0.5);
	float total = reach - mouth.z;
	vec3 cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	v_uv = UV;
	float s = 0.0;
	float facing = 1.0;
	vec3 p;
	if (piece < 1.5) {
		s = UV.y * total;
		float a = UV.x * FULL;
		vec3 n = vec3(cos(a), sin(a), 0.0);
		float r = girth(s) * (piece < 0.5 ? 0.50 : 0.98);
		vec3 c = path(s);
		p = c + n * r;
		p.y = max(p.y, 0.15);
		// Across the beam only: seen along its length it still has its white heart.
		facing = dot(n.xy, normalize(cam.xy - p.xy + vec2(0.0001, 0.0)));
	} else if (piece < 2.5) {
		s = clamp(UV.y * total + UV.x * 0.9, 0.0, total);
		float a = UV2.y * FULL + s * 0.17 - age * 7.5;
		vec3 n = vec3(cos(a), sin(a), 0.0);
		float r = girth(s) * (1.03 + 0.07 * sin(s * 0.5 + UV2.y * 30.0));
		p = path(s) + n * r;
		p.y = max(p.y, 0.2);
		facing = dot(n, normalize(cam - p));
	} else if (piece < 3.5) {
		// A ring of light thrown down the beam.
		float u = fract(UV2.y + age * 1.25);
		s = u * total;
		float a = UV.y * FULL;
		vec3 n = vec3(cos(a), sin(a), 0.0);
		p = path(s) + n * girth(s) * (1.14 + 0.13 * UV.x) + vec3(0.0, 0.0, UV.x * 1.1);
		p.y = max(p.y, 0.2);
	} else if (piece < 4.5) {
		vec3 view = normalize(cam - mouth);
		vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), view));
		float size = wide * 1.25 * smoothstep(0.0, 0.08, age) * (1.0 + 0.08 * sin(age * 33.0)) * (1.0 - smoothstep(life - 0.3, life, age));
		p = mouth + (right * UV.x + cross(view, right) * UV.y) * size + view * 1.5;
	} else {
		float run = fract(COLOR.r * 7.7 + age * mix(1.1, 2.0, fract(COLOR.r * 3.3)));
		s = run * total;
		float a = COLOR.r * 97.0 + s * 0.12;
		float r = girth(s) * mix(0.9, 1.75, fract(COLOR.r * 13.7));
		vec3 c = path(s) + vec3(cos(a), sin(a), 0.0) * r;
		c.y = abs(c.y) + 0.2;
		vec3 side = normalize(cross(vec3(0.0, 0.0, 1.0), cam - c));
		p = c + side * UV.x * 0.20 + vec3(0.0, 0.0, UV.y * mix(1.2, 3.2, fract(COLOR.r * 5.1)));
	}
	float along = cam.z - mouth.z;
	float in_ = step(0.0, along) * step(along, total) * step(length(cam.xy - path(along).xy), girth(along) * 0.95);
	v_a = vec4(piece, s, facing, distance(cam, p));
	v_b = vec4(UV2.y, COLOR.r, COLOR.g, in_);
	VERTEX = p;
}

void fragment() {
	float piece = v_a.x;
	float s = v_a.y;
	float total = reach - mouth.z;
	float head = age * 520.0;	// it crosses the court in a tenth of a second
	float gone = 1.0 - smoothstep(life - 0.22, life, age);
	float shown = (1.0 - smoothstep(head - 4.0, head, s)) * gone;
	vec2 uv = v_uv;
	vec3 col = vec3(1.0);
	float a = 0.0;
	if (piece < 0.5) {
		if (v_a.z < 0.0) discard;
		float n = texture(grain, vec2(uv.x * 2.0 + s * 0.01, s * 0.045 - age * 3.4)).r;
		float d = 0.62 + 0.55 * v_a.z + (n - 0.5) * 0.4;
		float vein = texture(grain, vec2(uv.x * 4.0 - s * 0.012, s * 0.022 - age * 2.3)).b;
		col = mix(vec3(1.0, 0.74, 0.30), vec3(1.0, 0.985, 0.92), smoothstep(0.60, 0.95, d - smoothstep(0.42, 0.62, vein) * 0.35));
		a = 0.97 * shown;
	} else if (piece < 1.5 && v_b.w > 0.5) {
		// From inside: a tunnel of fire rushing past, white where it comes from.
		if (v_a.z > 0.0) discard;
		float n = texture(grain, vec2(uv.x * 4.0, s * 0.014 - age * 1.9)).r;
		float n2 = texture(grain, vec2(uv.x * 11.0, s * 0.03 - age * 3.3)).b;
		float strand = n * 0.6 + n2 * 0.55;
		float deep = smoothstep(4.0, 24.0, v_a.w);
		float d = 0.16 + (strand - 0.30) * 1.15 + deep * 0.34;
		col = fox_ramp(0.0, clamp(d, 0.0, 1.0));
		a = clamp(0.22 + (strand - 0.3) * 1.5 + deep * 0.35, 0.0, 0.94) * shown;
	} else if (piece < 1.5) {
		if (v_a.z < 0.0) discard;
		float rim = 1.0 - v_a.z;
		float n = texture(grain, vec2(uv.x * 3.0 + s * 0.016, s * 0.036 - age * 2.7)).r;
		float n2 = texture(grain, vec2(uv.x * 5.0 - s * 0.02, s * 0.09 - age * 4.4)).b;
		float strand = n * 0.6 + n2 * 0.55;
		// Dark at the very edge, vermilion, then gold threads that let the core through.
		float d = 1.0 - smoothstep(0.12, 0.92, rim) * 0.88 + (strand - 0.5) * 0.9;
		col = fox_ramp(0.0, clamp(d * 0.62, 0.0, 1.0));
		float veil = smoothstep(0.02, 0.46, rim + (strand - 0.42) * 0.9);
		a = mix(0.10, 0.96, veil) * shown;
	} else if (piece < 2.5) {
		if ((v_a.z < 0.0) != (v_b.z < 0.5)) discard;
		float v = abs(uv.x);
		float n = texture(grain, vec2(s * 0.05 - age * 2.2 + v_b.x, uv.x * 0.3)).r;
		float d = 1.0 - v - (n - 0.38) * 0.9;
		col = fox_ramp(1.0, d * 0.95 + 0.06);
		a = smoothstep(0.03, 0.12, d) * shown;
	} else if (piece < 3.5) {
		float v = abs(uv.x);
		float n = texture(grain, vec2(uv.y * 5.0, v_b.x + age * 0.5)).r;
		float d = 1.0 - v - (n - 0.35) * 0.8;
		col = fox_ramp(0.0, 0.45 + d * 0.5);
		a = smoothstep(0.0, 0.2, d) * 0.85 * shown * smoothstep(0.03, 0.12, s / total);
	} else if (piece < 4.5) {
		float r = length(uv);
		float ang = atan(uv.y, uv.x);
		// Spikes of fire of every length, never the same twice; foxfire between them.
		float turn = ang / FULL;
		float n = textureLod(grain, vec2(turn * 3.0, age * 1.3), 1.0).r;
		float n2 = textureLod(grain, vec2(turn * 8.0, 0.5 - age * 2.1), 1.0).b;
		float n3 = textureLod(grain, vec2(turn * 5.0, 0.2 + age * 1.7), 1.0).r;
		float d = 1.0 - r / min(0.34 + 0.50 * smoothstep(0.34, 0.68, n) + 0.42 * smoothstep(0.30, 0.62, n2), 1.0);
		float blue = 0.92 - r / min(0.36 + 0.75 * smoothstep(0.46, 0.72, n3), 1.0);
		float heart = 1.0 - r / 0.36;
		col = d > 0.0 ? fox_ramp(0.0, clamp(0.10 + max(d * 1.05, heart * 1.3), 0.0, 1.0)) : fox_ramp(1.0, clamp(blue * 1.2 + 0.2, 0.0, 1.0));
		a = smoothstep(0.0, 0.07, max(d, blue)) * gone * 0.96;
	} else {
		float d = (1.0 - abs(uv.x)) * (1.0 - abs(uv.y));
		col = fox_ramp(v_b.y > 0.45 ? 1.0 : 0.0, 0.40 + d * 0.6);
		a = smoothstep(0.02, 0.25, d) * shown;
	}
	float close = piece > 2.5 && piece < 3.5 ? 12.0 : 7.0;
	a = clamp(a * smoothstep(2.0, 2.0 + close, v_a.w), 0.0, 1.0);
	if (a < 0.004) discard;
	ALBEDO = col * a;
	ALPHA = a;
}
