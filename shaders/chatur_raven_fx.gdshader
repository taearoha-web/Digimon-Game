shader_type spatial;
// What the giant raven and its lord leave behind them (combat/chatur_ult/_raven_fx.gd): strips
// laid along a flight and cards on the ground. UV: across and along (metres on a strip);
// UV2.y: when the flight passes that point (seconds of this piece's clock), so each strip is
// drawn as the bird goes by. Blended, not added: black fire stays black on a bright field.
//   0 the furrows its claws tear   1 the curtain of black fire off its wings
//   2 a fork of violet lightning   3 a comet's tail of black fire
//   4 a comet's tail of violet lightning
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
uniform int mode = 0;
uniform vec4 c_black : source_color = vec4(0.05, 0.02, 0.09, 1.0);
uniform vec4 c_fire : source_color = vec4(0.55, 0.22, 1.0, 1.0);
uniform vec4 c_pale : source_color = vec4(0.93, 0.84, 1.0, 1.0);
uniform float age = 0.0;
uniform float life = 1.0;
// The flight broke off here: what lies beyond is never drawn.
uniform float stop = 1000.0;
uniform float seed = 0.0;
uniform float hold = 0.6;
varying float pass_;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) { return noise(p) * 0.62 + noise(p * 2.3 + 3.7) * 0.38; }

void vertex() {
	pass_ = UV2.y;
}

// Black fire from how much flame there is: a black heart, a violet lip, a pale thread in it.
vec3 dark_fire(float body, float width, out float lip) {
	lip = 1.0 - smoothstep(0.02, width, body);
	vec3 col = mix(c_black.rgb, c_fire.rgb, lip);
	return mix(col, c_pale.rgb, pow(lip, 4.0) * 0.5);
}

void fragment() {
	float al = 0.0;
	vec3 col = c_black.rgb;
	float here = age - pass_;
	if (mode != 2) {
		if (here < 0.0 || pass_ > stop) {
			discard;
		}
	}
	float leave = 1.0 - smoothstep(life - 0.35, life, age);
	if (mode == 0) {
		// Two feet of three claws: six furrows, a gap between the feet.
		float x = UV.x * 2.0 - 1.0;
		float foot = abs(x) * 3.6 - 0.75;
		float wob = (noise(vec2(UV.y * 1.7, seed)) - 0.5) * 0.35;
		float f = abs(fract(clamp(foot + wob, 0.0, 2.999)) - 0.5) * 2.0;
		float on = step(0.0, foot + wob) * step(foot + wob, 2.99);
		float rag = noise(vec2(UV.y * 9.0, x * 11.0 + seed));
		float cut = (0.78 + 0.26 * rag) * (1.0 - smoothstep(0.55, 1.0, max(here - hold, 0.0) / max(life - hold, 0.1)));
		float gouge = on * (1.0 - smoothstep(cut - 0.16, cut, f));
		float heat = exp(-here * 1.5);
		float rim = gouge * smoothstep(cut - 0.42, cut - 0.1, f);
		float front = 1.0 - smoothstep(0.0, 0.1, here);
		col = mix(vec3(0.045, 0.03, 0.05), c_fire.rgb, rim * (0.25 + 0.75 * heat));
		col = mix(col, c_pale.rgb, clamp(gouge * front + rim * heat * heat * 0.6, 0.0, 1.0));
		float veins = 1.0 - smoothstep(0.0, 0.1, abs(noise(vec2(UV.y * 3.0, x * 6.0 + age * 0.8)) - 0.5));
		col += c_fire.rgb * veins * heat * 0.5 * gouge;
		// Scorched ground between them.
		float burnt = (1.0 - smoothstep(0.55, 1.0, abs(x))) * (0.3 + 0.35 * heat) * (1.0 - smoothstep(0.5, 1.0, here / life));
		col = mix(mix(c_black.rgb, c_fire.rgb, heat * 0.7), col, gouge);
		al = max(gouge * 0.94, burnt) * leave;
	} else if (mode == 1) {
		// It drops off the wing in streaks, takes root and burns down: tongues, no wall.
		float y = UV.y / max(UV2.x, 0.04);
		float t = age * 2.3;
		float tall = mix(1.0, 0.12, smoothstep(0.45, life - 0.1, here)) * smoothstep(0.02, 0.3, here);
		float lean = UV.x + sin(y * 2.2 - t * 1.7 + UV.x * 0.8) * 0.16 * y;
		float tongue = noise(vec2(lean * 1.25 + seed, t * 0.55)) * 0.75 + noise(vec2(lean * 3.1 + seed, t * 1.1 + 4.0)) * 0.42;
		float top = (0.16 + tongue * 0.98) * tall;
		float lick = noise(vec2(lean * 3.4, y * 2.6 - t * 2.6)) * 0.6 + noise(vec2(lean * 7.5, y * 5.0 - t * 4.2)) * 0.4;
		float body = (top - y) * 0.75 + (lick - 0.52) * (0.34 + 0.5 * y);
		float streak = noise(vec2(UV.x * 5.5 + seed, y * 0.8 + age * 3.0)) - 0.5 - 0.3 * abs(1.0 - y - here * 4.5);
		body = max(body, streak * 1.6 * (1.0 - smoothstep(0.12, 0.34, here)));
		float lip;
		col = dark_fire(body, 0.24, lip);
		col += c_fire.rgb * smoothstep(0.55, 0.85, lick) * 0.3 * (1.0 - lip);
		al = smoothstep(0.0, 0.06, body) * mix(0.8, 0.96, lip) * leave * smoothstep(0.0, 0.1, UV2.x);
	} else if (mode == 2) {
		float x = abs(UV.x - 0.5) * 2.0;
		float core = 1.0 - smoothstep(0.1, 0.3, x);
		float glow = 1.0 - smoothstep(0.25, 0.62, x);
		float dark = 1.0 - smoothstep(0.55, 1.0, x);
		col = mix(c_black.rgb, c_fire.rgb, glow);
		col = mix(col, vec3(1.0), core);
		al = max(max(core, glow * 0.95), dark * 0.5) * UV2.x * (1.0 - smoothstep(life * 0.55, life, age));
	} else {
		float x = (UV.x - 0.5) * 2.0;
		float w = clamp(1.0 - here / hold, 0.0, 1.0) * smoothstep(0.0, 1.0, UV2.x);
		if (mode == 3) {
			float n = fbm(vec2(UV.y * 1.3 - age * 3.2, x * 1.6 + seed)) * 0.75 + noise(vec2(UV.y * 4.0 - age * 6.0, x * 4.0)) * 0.3;
			float body = (n + 0.32) * w - abs(x) * 0.72 * (1.25 - 0.5 * w) + 0.08 * w - (1.0 - w) * 0.25;
			float lip;
			col = dark_fire(body, 0.34, lip);
			col += c_fire.rgb * smoothstep(0.62, 0.82, fbm(vec2(UV.y * 2.2 - age * 4.4, x * 2.4 + seed))) * 0.5;
			al = smoothstep(0.0, 0.07, body) * mix(0.9, 1.0, lip) * leave;
		} else {
			float tick = floor(age * 26.0);
			float bend = (noise(vec2(UV.y * 1.9 + tick * 7.0, seed)) - 0.5) * 0.9 + (noise(vec2(UV.y * 5.5, tick * 3.0 + seed)) - 0.5) * 0.45;
			float bolt = 1.0 - smoothstep(0.03, 0.16, abs(x - bend * 0.8));
			float bolt2 = 1.0 - smoothstep(0.02, 0.1, abs(x + bend * 0.9 - 0.15));
			float sheath = (1.0 - smoothstep(0.1, 0.85, abs(x) / max(w, 0.05)));
			col = mix(c_fire.rgb * 0.85, c_pale.rgb, pow(sheath, 4.0) * w * 0.8);
			col = mix(col, vec3(1.0), max(bolt, bolt2 * 0.8) * step(0.1, w));
			al = max(sheath * (0.62 + 0.38 * w) * smoothstep(0.0, 0.55, w), max(bolt, bolt2 * 0.7) * smoothstep(0.0, 0.3, w)) * leave;
		}
	}
	if (al < 0.01) {
		discard;
	}
	ALBEDO = col;
	ALPHA = clamp(al, 0.0, 1.0);
}
