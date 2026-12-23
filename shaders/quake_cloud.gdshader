shader_type spatial;
// The airy pieces of combat/ascend_ult/_quake_kit.gd: rolling dust and smoke, long needles
// of light, embers and the flash. One mesh of cards and one draw a burst; each card flies,
// turns to the camera, rolls and thins out here. A puff is lit as the ball it is (its
// normals come from the picture): sun from above, golden fire from inside the burst.
// Pre-multiplied: dust covers, light adds.
//   VERTEX  where the card starts      UV   its corner (-1..1)     UV2  delay, how long it lives
//   CUSTOM0 speed, w the air's drag    COLOR its colour (a: how thick)
//   CUSTOM1 puff: size at first, size at last, turn, roll | needle: width, seconds of trail
//   CUSTOM2 x kind (0 puff, 1 needle, 2 flash, 3 ember, 4 curtain), y picture, z fire, w fall
// The curtain is no card: a band round the middle (UV.x round it, UV.y up) that runs
// outwards with the wall and frays at the top (CUSTOM1: height, lean).
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "res://shaders/quake_move.gdshaderinc"
uniform sampler2D puffs : filter_linear_mipmap, repeat_disable;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
// Where the fire is (model space) and how far its light reaches.
uniform vec3 fire_at = vec3(0.0, 0.3, 0.0);
uniform float fire_reach = 9.0;
// What a puff's shaded side keeps of its colour.
uniform vec3 shade_color = vec3(0.6, 0.42, 0.28);
uniform vec3 fire_color : source_color = vec3(1.0, 0.76, 0.3);
varying vec2 v_uv;
varying vec4 v_a;	// share of its life, kind, picture, height over the ground
varying vec4 v_b;	// turn (cos, sin), fire on it, near fade
varying vec3 v_key;
varying vec3 v_fire;
varying vec3 v_tint;

void vertex() {
	float t = age - UV2.x;
	float p = t / UV2.y;
	float kind = CUSTOM2.x;
	float size_m = length(MODEL_MATRIX[0].xyz);
	float ht = max(t, 0.0);
	float drag = max(CUSTOM0.w, 0.01);
	vec3 q = VERTEX + CUSTOM0.xyz * (1.0 - exp(-drag * ht)) / drag;
	q.y -= 0.5 * CUSTOM2.w * ht * ht;
	vec3 w = (MODEL_MATRIX * vec4(q, 1.0)).xyz;
	vec3 middle = NODE_POSITION_WORLD;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 back = INV_VIEW_MATRIX[2].xyz;
	vec3 lens = CAMERA_POSITION_WORLD - w;
	float shown = step(0.0, p) * step(p, 1.0) * COLOR.a;
	v_b = vec4(1.0, 0.0, 0.0, 1.0);
	v_key = vec3(0.0, 0.0, 1.0);
	v_fire = v_key;
	if (kind < 0.5) {
		float size = mix(CUSTOM1.x, CUSTOM1.y, 1.0 - exp(-3.2 * max(p, 0.0))) * size_m;
		// It rolls the way it travels, like a wheel on the ground.
		vec3 go = mat3(MODEL_MATRIX) * CUSTOM0.xyz;
		float a = CUSTOM1.z - CUSTOM1.w * (1.0 - exp(-1.6 * ht)) * clamp(dot(go, right) * 0.35 / size_m, -1.0, 1.0);
		float c = cos(a);
		float s = sin(a);
		float near = smoothstep(size * 0.55 + 0.6, size * 0.6 + 3.6, length(lens));
		vec3 off = right * (UV.x * c - UV.y * s) + up * (UV.x * s + UV.y * c);
		vec3 fire = (MODEL_MATRIX * vec4(fire_at, 1.0)).xyz - w;
		// Thinner between the camera and the middle: the fight shows through.
		vec2 look = CAMERA_POSITION_WORLD.xz - middle.xz;
		vec2 place = w.xz - middle.xz;
		near *= 1.0 - 0.6 * smoothstep(0.1, 0.8, dot(look, place) / max(length(look) * length(place), 0.01)) * smoothstep(1.5, 4.0, length(place) / size_m);
		v_b = vec4(c, s, CUSTOM2.z * exp(-length(fire) / (fire_reach * size_m) * 1.4), near);
		v_key = normalize((VIEW_MATRIX * vec4(mat3(MODEL_MATRIX) * vec3(-0.5, 0.8, 0.32), 0.0)).xyz);
		v_fire = normalize((VIEW_MATRIX * vec4(fire, 0.0)).xyz + vec3(0.0, 0.0, 0.05));
		w += off * size * step(0.004, near * shown);
	} else if (kind < 1.5) {
		// From where it was a moment ago to where it is.
		float bt = max(t - CUSTOM1.y, 0.0);
		vec3 q0 = VERTEX + CUSTOM0.xyz * (1.0 - exp(-drag * bt)) / drag;
		q0.y -= 0.5 * CUSTOM2.w * bt * bt;
		vec3 w0 = (MODEL_MATRIX * vec4(q0, 1.0)).xyz;
		vec3 along = w - w0;
		vec3 side = cross(along, lens);
		side = length(side) > 0.0001 ? normalize(side) : right;
		float wide = max(CUSTOM1.x * size_m, length(lens) * 0.0016);
		w = mix(w0, w, UV.y * 0.5 + 0.5) + side * UV.x * wide * step(0.0, t) * step(p, 1.0);
		v_b.w = smoothstep(1.0, 3.0, length(lens));
	} else if (kind < 2.5) {
		float size = mix(CUSTOM1.x, CUSTOM1.y, 1.0 - pow(1.0 - clamp(p, 0.0, 1.0), 3.0)) * size_m;
		w += (right * UV.x + up * UV.y) * size * shown + normalize(lens) * min(1.2 * size_m, length(lens) * 0.2);
	} else if (kind > 3.5) {
		vec3 dir = normalize(vec3(VERTEX.x, 0.0, VERTEX.z));
		float grown = smoothstep(0.0, 0.3, p) * (1.0 + 0.35 * p);
		float bow = UV.y * UV.y * CUSTOM1.y * grown;
		q = VERTEX + dir * (CUSTOM0.x * (1.0 - exp(-drag * ht)) / drag + bow);
		q.y = VERTEX.y + UV.y * CUSTOM1.x * grown;
		w = (MODEL_MATRIX * vec4(q, 1.0)).xyz;
		v_b.w = smoothstep(2.5, 7.0, distance(w, CAMERA_POSITION_WORLD)) * step(0.0, t);
	} else {
		float a = CUSTOM1.z + CUSTOM1.w * ht;
		float flip = abs(cos(a * 1.7)) * 0.75 + 0.25;
		float size = max(CUSTOM1.x * size_m, length(lens) * 0.0022) * (1.0 - smoothstep(0.6, 1.0, p));
		vec2 k = vec2(UV.x * flip, UV.y * 1.7);
		w += (right * (k.x * cos(a) - k.y * sin(a)) + up * (k.x * sin(a) + k.y * cos(a))) * size * step(0.0, t) * step(p, 1.0);
		v_b.w = smoothstep(2.0, 4.5, length(lens));
	}
	v_uv = UV;
	v_a = vec4(p, kind, CUSTOM2.y, (w.y - middle.y) / size_m);
	v_tint = quake_lin(COLOR.rgb);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}

void fragment() {
	float p = v_a.x;
	if (p < 0.0 || p > 1.0) {
		discard;
	}
	float leaving = 1.0 - smoothstep(life - leave, life, age);
	vec3 col;
	float a;
	float add;
	if (v_a.y < 0.5) {
		// Rounded: between the corners the number is not quite whole, and part of the card
		// would show its neighbour's picture (cut off by straight lines).
		float pic = floor(v_a.z + 0.5);
		vec2 cell = vec2(mod(pic, 2.0), floor(pic * 0.5));
		vec4 t = texture(puffs, (vec2(v_uv.x, -v_uv.y) * 0.485 + 0.5 + cell) * 0.5);
		vec2 m = t.rg * 2.0 - 1.0;
		vec3 n = vec3(m.x * v_b.x - m.y * v_b.y, m.x * v_b.y + m.y * v_b.x, 0.0);
		n.z = sqrt(max(1.0 - dot(n.xy, n.xy), 0.04));
		// It thins out in holes, not as a whole.
		float worn = texture(grain, v_uv * 0.32 + vec2(pic * 0.37, p * 0.35)).r;
		float hole = mix(0.12, 1.0, smoothstep(0.25, 1.0, max(p, 1.0 - leaving)));
		a = t.a * smoothstep(hole, hole + 0.32, worn * 0.62 + t.a * 0.38) * COLOR.a * v_b.w;
		a *= smoothstep(0.0, 0.05, p) * smoothstep(-0.05, 0.45, v_a.w);
		float key = (dot(n, v_key) * 0.5 + 0.5) * mix(0.62, 1.08, t.b);
		vec3 dark = v_tint * shade_color;
		vec3 pale = mix(v_tint, vec3(1.0, 0.94, 0.82), 0.5);
		col = mix(dark, v_tint, smoothstep(0.24, 0.56, key));
		col = mix(col, pale, smoothstep(0.52, 0.86, key));
		// The fire inside: the side turned to it burns gold, thin edges glow through.
		// and all of it glows near the ground while the burst is young.
		float lit = max(dot(n, v_fire) * 0.62 + 0.38, 0.0) + (1.0 - t.a) * 0.3 + exp(-max(v_a.w, 0.0) * 1.3) * 0.45;
		float glow = clamp(v_b.z * lit * (0.55 + 0.75 * exp(-p * 2.5)), 0.0, 1.6);
		col = mix(col, fire_color * (0.62 + 0.5 * key), clamp(glow, 0.0, 0.9));
		col += mix(fire_color, vec3(1.0, 0.95, 0.75), 0.6) * smoothstep(0.6, 1.4, glow) * (0.35 + 0.5 * key);
		add = 0.0;
	} else if (v_a.y < 1.5) {
		// A needle: widest near its head, a white core in a gold edge.
		float along = v_uv.y * 0.5 + 0.5;
		float wide = smoothstep(0.0, 0.78, along) * (1.0 - smoothstep(0.86, 1.0, along));
		float x = abs(v_uv.x) / max(wide, 0.001);
		a = (1.0 - smoothstep(0.55, 1.0, x)) * (0.35 + 0.65 * along);
		float core = 1.0 - smoothstep(0.1, 0.6, x);
		col = mix(v_tint, vec3(1.0, 0.97, 0.86), core * (1.0 - p * 0.6));
		a *= (1.0 - smoothstep(0.55, 1.0, p)) * leaving * v_b.w * COLOR.a;
		add = 0.45;
	} else if (v_a.y < 2.5) {
		float r = length(v_uv);
		vec2 dir = v_uv / max(r, 0.001);
		float ray = texture(grain, dir * 0.62 + vec2(v_a.z)).b;
		float orb = pow(max(1.0 - r, 0.0), 2.0);
		float star = smoothstep(0.35, 0.7, ray) * pow(max(1.0 - r, 0.0), 1.5) * 0.8;
		a = clamp(orb * 1.35 + star, 0.0, 1.0) * (1.0 - p) * (1.0 - p) * COLOR.a * smoothstep(0.0, 0.8, v_a.w);
		// White-hot in the middle, gold outside, a soft edge.
		col = mix(fire_color, v_tint, smoothstep(0.03, 0.3, a));
		col = mix(col, vec3(1.0, 0.99, 0.94), smoothstep(0.25, 0.6, a));
		add = 0.55;
	} else if (v_a.y > 3.5) {
		// The curtain: tongues of dust drawn upwards, white-gold where it leaves the ground.
		float h = v_uv.y;
		float n = texture(grain, vec2(v_uv.x * 7.0, h * 0.42 - p * 0.9)).r;
		float n2 = texture(grain, vec2(v_uv.x * 17.0 + 0.3, h * 0.8 - p * 1.7)).b;
		float body = n * 0.75 + n2 * 0.5;
		float top = h * (0.75 + 0.5 * p) + smoothstep(0.35, 1.0, p) * 0.7;
		a = smoothstep(top - 0.12, top + 0.34, body) * COLOR.a * v_b.w * smoothstep(0.0, 0.04, p) * smoothstep(0.0, 0.1 + 0.25 * p, h + 0.03);
		float heat = (1.0 - h) * (1.0 - 0.7 * p) + (n - 0.5) * 0.7;
		col = mix(v_tint * vec3(0.92, 0.74, 0.5), v_tint, smoothstep(0.3, 0.75, body));
		col = mix(col, fire_color, smoothstep(0.4, 0.85, heat) * 0.8);
		col = mix(col, vec3(1.0, 0.95, 0.74), smoothstep(0.62, 1.05, heat));
		add = 0.15;
	} else {
		float d = abs(v_uv.x) + abs(v_uv.y);
		a = (1.0 - smoothstep(0.75, 1.0, d)) * COLOR.a * leaving * v_b.w;
		col = mix(v_tint, vec3(1.0, 0.95, 0.75), (1.0 - smoothstep(0.1, 0.7, d)) * (1.0 - p));
		add = 0.3;
	}
	a = clamp(a, 0.0, 1.0);
	ALBEDO = col * a;
	ALPHA = a * (1.0 - add);
}
