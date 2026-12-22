shader_type spatial;
// Wing aura look D · ปีกดาราจักร (EnhanceFx.WING_STYLE 4, EnhanceFx._wing_aura): enhanced
// wings (+10 .. +15) open a second, greater pair onto the night sky. One mesh
// (EnhanceFx._wing_aura_mesh), one draw:
//   kind 0  a card standing behind the pair: wings cut out of space, feathered at the
//           trailing edge, a drifting nebula in the step's colour inside and stars
//           twinkling in it, the edge glowing. +10 a faint veil, deeper and wider each
//           step; +12 a constellation traced along the feathers; +14 a galaxy turning at
//           the shoulder blades; +15 an aurora of every colour rolling through the nebula
//   kind 1  shooting stars falling off the wing tips, more each step
// [level] 0 (+10) .. 1 (+15). Animated from TIME, no script per frame; no textures.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"

uniform vec4 color : source_color = vec4(0.6, 0.5, 1.0, 1.0);
uniform float level = 1.0;
// 0: the crowd's cheap dress (no shooting stars, a still nebula).
uniform float rich = 1.0;

varying float v_kind;
varying vec2 v_p;
varying float v_life;
varying float v_index;

const int FEATHERS = 8;

float wing_reach(float u, float lv) {
	float span = 1.45 + 0.85 * lv;
	return span * (0.48 + 0.62 * pow(sin(u * 3.1416 * 0.85), 0.7));
}

void vertex() {
	v_kind = floor(COLOR.r * 8.0 + 0.5);
	v_index = COLOR.b;
	v_life = 0.0;
	if (v_kind < 0.5) {
		vec2 off = (UV - 0.5) * UV2;
		v_p = off + vec2(0.0, VERTEX.y);
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.45, true), 1.0);
	} else {
		// A shooting star: off a wing tip, falling out and down, a streak behind it.
		float seed = COLOR.g;
		float shown = step(v_index, 0.15 + 0.85 * level) * rich;
		float life = fract(TIME * (0.3 + 0.15 * fract(seed * 9.7)) + seed * 4.71);
		float side = seed < 0.5 ? -1.0 : 1.0;
		float u = fract(seed * 5.3);
		float ang = radians(mix(10.0, 95.0, u));
		vec2 tip = vec2(0.12, 0.0) + vec2(cos(ang), sin(ang)) * wing_reach(u, level);
		vec2 travel = vec2(0.9, -1.6) * life;
		vec3 at = VERTEX + vec3(side * (tip.x + travel.x), tip.y + travel.y, -0.15);
		v_life = smoothstep(0.0, 0.08, life) * smoothstep(1.0, 0.6, life) * shown;
		v_p = UV - 0.5;
		// The streak lies along the fall (the card stretched and turned to it).
		float tilt = atan(-1.6, 0.9 * side);
		vec2 corner = (UV - 0.5) * UV2 * vec2(3.2, 0.7);
		corner = mat2(vec2(cos(tilt), sin(tilt)), vec2(-sin(tilt), cos(tilt))) * corner;
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, at, corner * shown, 0.25, false), 1.0);
	}
}

vec3 rainbow(float h) {
	return clamp(abs(fract(h + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}

float fbm(vec2 p) {
	return g_noise(p) * 0.55 + g_noise(p * 2.1 + 3.7) * 0.3 + g_noise(p * 4.3 + 8.1) * 0.15;
}

// Distance from [p] to the segment a-b.
float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h);
}

void fragment() {
	float t = TIME;
	float L = clamp(level, 0.0, 1.0);
	vec3 white = vec3(0.95, 0.96, 1.0);
	vec3 col;
	float g;
	if (v_kind < 0.5) {
		vec2 p = v_p;
		vec2 fp = vec2(abs(p.x), p.y);
		vec2 c = fp - vec2(0.12, 0.0);
		float r = length(c);
		float th = atan(c.y, c.x);
		float u = (th - radians(-22.0)) / radians(118.0);
		float uc = clamp(u, 0.0, 1.0);
		float k = float(FEATHERS);
		// Scalloped feather tips along the trailing edge.
		float tips = pow(abs(sin(uc * 3.1416 * k)), 0.5);
		float reach = wing_reach(uc, L) * (0.84 + 0.16 * tips);
		float depth = reach - r;
		float amask = smoothstep(-0.04, 0.05, u) * smoothstep(1.06, 0.95, u);
		float inside = smoothstep(-0.01, 0.01, depth) * amask;
		float rim = inside * smoothstep(0.06, 0.0, depth);
		float halo = exp(-max(-depth, 0.0) * 6.0) * amask * (1.0 - inside);
		// The nebula: clouds drifting outwards, the step's colour over deep space.
		float drift = rich > 0.5 ? t * 0.12 : 0.0;
		vec2 np = vec2(p.x * 1.3 - drift * sign(p.x), p.y * 1.3 + drift * 0.4);
		float neb = fbm(np * 1.6);
		float neb2 = fbm(np * 3.2 + 11.0);
		vec3 space = mix(vec3(0.03, 0.02, 0.09), color.rgb * 0.18, 0.5);
		vec3 cloud = mix(color.rgb, mix(color.rgb, vec3(1.0, 0.45, 0.85), 0.45), neb2);
		float aurora = smoothstep(0.85, 1.0, L);
		cloud = mix(cloud, rainbow(np.y * 0.35 + neb * 0.6 + t * 0.06) * 0.9 + 0.1, aurora * 0.75);
		float dens = smoothstep(0.3, 0.85, neb) * (0.55 + 0.5 * L);
		vec3 sky = mix(space, cloud, dens);
		// Stars in the wing: a jittered grid, each twinkling on its own clock.
		vec2 sg = p * 9.0;
		vec2 cell = floor(sg);
		vec2 jit = vec2(g_hash(cell), g_hash(cell + 7.1));
		vec2 dd = fract(sg) - jit;
		float bright = step(0.55 - 0.25 * L, g_hash(cell + 3.3));
		float twinkle = 0.5 + 0.5 * sin(t * (1.5 + 3.0 * jit.x) + jit.y * 30.0);
		float star = exp(-dot(dd, dd) * 260.0) * bright * (0.4 + 0.6 * twinkle);
		// The constellation (from +12): a star at each feather's tip, lines between them.
		float lines = 0.0;
		float nodes = 0.0;
		if (L > 0.35) {
			vec2 prev = vec2(0.0);
			for (int i = 0; i < FEATHERS; i++) {
				float fu = (float(i) + 0.5) / k;
				float a = radians(-22.0 + 118.0 * fu);
				vec2 pt = vec2(cos(a), sin(a)) * wing_reach(fu, L) * 0.72;
				nodes += exp(-dot(c - pt, c - pt) * 900.0);
				if (i > 0) {
					lines += exp(-pow(seg(c, prev, pt) / 0.008, 2.0));
				}
				prev = pt;
			}
			float on = smoothstep(0.35, 0.5, L);
			lines *= on * (0.6 + 0.4 * sin(t * 2.0));
			nodes *= on;
		}
		// The galaxy at the shoulder blades (from +14): spiral arms turning.
		float galaxy = 0.0;
		if (L > 0.7) {
			vec2 gp = p - vec2(0.0, 0.25);
			float gr = length(gp);
			float ga = atan(gp.y, gp.x);
			float arms = pow(0.5 + 0.5 * sin(ga * 2.0 - log(gr + 0.05) * 5.0 + t * 1.2), 3.0);
			galaxy = arms * exp(-gr * 2.4) * smoothstep(0.7, 0.9, L) + exp(-gr * gr * 40.0) * 0.8 * smoothstep(0.7, 0.9, L);
		}
		vec3 tone = sky + white * (star * 1.4 + nodes * 1.5) + mix(color.rgb, white, 0.5) * lines;
		tone = mix(tone, mix(color.rgb, white, 0.6), rim);
		vec3 gal = mix(color.rgb, white, 0.55);
		float veil = mix(0.45, 0.85, L);
		float body = inside * veil;
		g = body + rim * 0.5 + halo * (0.35 + 0.3 * L) + galaxy * 0.9;
		vec2 frame = smoothstep(vec2(0.5), vec2(0.4), abs(UV - 0.5));
		float fade = frame.x * frame.y * smoothstep(-1.15, -0.55, p.y);
		g *= fade;
		// The hero's own body stays clear in front: dimmer in the middle.
		float clear = 1.0 - 0.5 * exp(-dot(p / vec2(0.3, 0.65), p / vec2(0.3, 0.65)));
		g *= clear;
		col = inside > 0.01 ? tone : mix(color.rgb, white, 0.3);
		col = mix(col, gal, clamp(galaxy, 0.0, 1.0));
		ALPHA = clamp((inside * veil + rim * 0.3 + halo * 0.3 + galaxy * 0.5) * fade * clear, 0.0, 0.9);
		// Premultiplied: the dark sky darkens what is behind it, the stars and clouds add light.
		ALBEDO = col * clamp(g, 0.0, 1.5);
		if (g <= 0.003) {
			discard;
		}
	} else {
		// A shooting star: a bright head and a tapering tail.
		vec2 q = v_p;
		float head = exp(-dot(q - vec2(0.4, 0.0), q - vec2(0.4, 0.0)) * 60.0);
		float tail = smoothstep(0.5, -0.5, -q.x) * exp(-q.y * q.y * 90.0) * smoothstep(-0.5, 0.35, q.x);
		g = (head * 1.5 + tail * 0.6) * v_life;
		col = mix(color.rgb, white, 0.6 + head * 0.4);
		ALPHA = clamp(g * 0.8, 0.0, 0.95);
		if (g <= 0.003) {
			discard;
		}
		ALBEDO = col * g;
	}
}
