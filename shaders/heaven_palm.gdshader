shader_type spatial;
// The golden hand of ฝ่ามือสวรรค์ (combat/chatur_ult/_heaven_palm.gd): clear gold with bright
// edges, ลายไทย drawn on its back, a sun and the three lines in its palm, a bracelet of worked
// gold and rubies. Two draws of one mesh: `veil` first lays down its depth alone, so the clear
// gold behind it never shows through itself.
render_mode unshaded, cull_back, depth_draw_always, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "heaven_palm.gdshaderinc"
uniform sampler2D ornament : filter_linear_mipmap, repeat_disable;
uniform vec4 deep : source_color = vec4(0.60, 0.20, 0.02, 1.0);
uniform vec4 amber : source_color = vec4(1.0, 0.60, 0.08, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.83, 0.32, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.98, 0.86, 1.0);
uniform vec4 lacquer : source_color = vec4(0.66, 0.13, 0.03, 1.0);
uniform vec4 ruby : source_color = vec4(0.86, 0.06, 0.16, 1.0);
uniform float glass : hint_range(0.0, 1.0) = 0.24;
uniform bool veil = false;
// x: the sun in the palm lit (0..1), y: the light held in the fist, z: the lines blazing.
uniform vec3 blaze = vec3(0.35, 0.0, 0.0);
// Where that light burns, in the hand's own space, and how far it reaches.
uniform vec4 heart = vec4(0.0, 0.72, -0.32, 0.7);
// Crumbling to flakes: 0 whole .. 1 gone, the finger tips first.
uniform float gone = 0.0;
uniform float age = 0.0;
// The arm is lost in the clouds past here (metres of the mesh behind the wrist).
uniform vec2 cloud = vec2(1.6, 2.5);
uniform float fade = 1.0;
// The hero under it: x, z on the ground and the radius that is kept clear to see (0 none).
uniform vec3 clear = vec3(0.0);
varying vec3 rest;
varying float back_side;
varying vec3 held;
varying vec3 held_n;
varying vec2 ground;
varying flat float part;

void vertex() {
	rest = VERTEX;
	back_side = NORMAL.z;
	part = floor(UV2.x * 4.0 + 0.5);
	VERTEX = hold(VERTEX, NORMAL, COLOR);
	held = VERTEX;
	held_n = NORMAL;
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float dice(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 eye = normalize(VIEW);
	float facing = clamp(dot(n, eye), 0.0, 1.0);
	// Its own light, over the camera's left shoulder: the same by noon and by night.
	vec3 sun = vec3(-0.50, 0.62, 0.60);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.40, 0.56, lit) * 0.55 + smoothstep(0.74, 0.88, lit) * 0.45;
	float gleam = smoothstep(0.90, 0.96, dot(n, normalize(sun + eye)));
	float rim = smoothstep(0.52, 0.82, 1.0 - facing);
	float light = 0.0;
	vec3 col;
	float a = 1.0 - glass;
	if (part < 0.5) {
		vec4 ink = texture(ornament, UV);
		float px = max(fwidth(ink.r), 0.004);
		float line = smoothstep(0.5 - px, 0.5 + px, ink.r);
		float leaf = smoothstep(0.5 - px, 0.5 + px, ink.g);
		float mark = smoothstep(0.5 - px, 0.5 + px, ink.b);
		float over = smoothstep(0.10, 0.35, back_side);
		float under = smoothstep(0.10, 0.35, -back_side);
		line *= over;
		leaf *= over;
		mark *= under;
		col = mix(deep.rgb, amber.rgb, 0.18 + 0.82 * band);
		col = mix(col, gold.rgb, smoothstep(0.70, 0.98, lit) * 0.75);
		// Deeper where it turns away, like honey; light wells up in it towards the tips.
		col = mix(col, deep.rgb, smoothstep(0.30, 0.62, 1.0 - facing) * 0.45);
		col = mix(col, gold.rgb, smoothstep(1.2, 2.5, rest.y) * 0.22);
		col = mix(col, pale.rgb, gleam * 0.45);
		col = mix(col, lacquer.rgb * (0.75 + 0.45 * band), leaf * 0.82);
		float run = 0.5 + 0.5 * sin(length(rest.xy - vec2(0.0, 0.65)) * 9.0 - age * 5.0);
		col = mix(col, mix(gold.rgb, pale.rgb, 0.45 + 0.4 * run + blaze.z), line);
		// The palm: its lines are sunk, the sun burns.
		float disc = 1.0 - smoothstep(0.30, 0.36, length(rest.xy - vec2(-0.005, 0.625)));
		col = mix(col, mix(deep.rgb * 0.9, mix(gold.rgb, pale.rgb, 0.85), step(0.02, max(disc, blaze.z) * blaze.x) * smoothstep(0.0, 0.3, max(disc, blaze.z) * blaze.x)), mark * 0.92);
		light = disc * under * blaze.x * (0.45 + 0.55 * mark) * 0.7;
		a = mix(a, 0.97, max(max(line, leaf * 0.6), max(mark, rim)));
	} else if (part < 1.5) {
		// The arm: a net of light like brocade, thinning into the clouds.
		vec2 q = vec2(UV.x * 16.0, UV.y * 7.5);
		vec2 g = abs(fract(vec2(q.x + q.y, q.x - q.y) * 0.5) - 0.5);
		vec2 w = max(fwidth(vec2(q.x + q.y, q.x - q.y) * 0.5), vec2(0.0001));
		float net = max(1.0 - smoothstep(0.0, 1.6, g.x / w.x), 1.0 - smoothstep(0.0, 1.6, g.y / w.y)) * (1.0 - smoothstep(0.2, 0.5, max(w.x, w.y)));
		float bud = 1.0 - smoothstep(0.16, 0.2, abs(g.x - 0.5) + abs(g.y - 0.5));
		col = mix(deep.rgb, amber.rgb, 0.25 + 0.7 * band);
		col = mix(col, gold.rgb, max(net * 0.8, bud * 0.9));
		a = mix(a, 0.95, max(net * 0.6, rim));
		a *= 1.0 - smoothstep(cloud.x, cloud.y, -rest.y);
	} else if (part < 2.5) {
		// Worked gold: dark in its hollows, a hard gleam on its rounds.
		float tone = UV2.y;
		col = mix(deep.rgb, amber.rgb, 0.25 + 0.75 * band);
		col = mix(col, gold.rgb, smoothstep(0.45, 0.9, lit) * (0.35 + 0.55 * tone));
		if (tone < 0.4) {
			// The wide band: rows of leaves round it.
			vec2 q = vec2(UV.x * 24.0, (UV.y - 0.38) * 10.0);
			float leafy = abs(fract(q.x) - 0.5) * 2.0 + abs(q.y) * 0.9;
			float w = max(fwidth(leafy), 0.01);
			col = mix(col, lacquer.rgb * (0.7 + 0.5 * band), (1.0 - smoothstep(0.62 - w, 0.62 + w, leafy)) * 0.9);
			col = mix(col, pale.rgb, (1.0 - smoothstep(0.05, 0.05 + w, abs(leafy - 0.72))) * 0.8);
		} else if (tone < 0.9) {
			// Petals: bright edges, a vein.
			float edge = smoothstep(0.62, 0.92, abs(UV.x - 0.5) * 2.0);
			col = mix(col, lacquer.rgb * (0.8 + 0.4 * band), (1.0 - edge) * 0.55);
			col = mix(col, pale.rgb, max(edge, 1.0 - smoothstep(0.0, 0.12, abs(UV.x - 0.5) * 2.0)) * 0.75);
		}
		col = mix(col, pale.rgb, gleam);
		a = 1.0;
	} else {
		col = mix(ruby.rgb * 0.45, ruby.rgb, band);
		col = mix(col, vec3(1.0, 0.75, 0.7), smoothstep(0.86, 0.9, dot(n, normalize(sun + eye))));
		a = 1.0;
		rim *= 0.3;
	}
	col = mix(col, pale.rgb, gleam * 0.35);
	col = mix(col, mix(gold.rgb, pale.rgb, 0.8), rim * 0.95);
	// The light in the fist shines on whatever looks at it, and through the thin of the fingers.
	vec3 to = heart.xyz - held;
	float d = length(to);
	float near = exp(-d * d / (heart.w * heart.w));
	light += blaze.y * near * (0.30 + 0.95 * clamp(dot(normalize(held_n), to / max(d, 0.001)), 0.0, 1.0));
	col = mix(col, pale.rgb, clamp(light, 0.0, 1.0));
	a = mix(a, 1.0, clamp(light, 0.0, 1.0));
	if (gone > 0.0) {
		float cell = dice(floor(rest.xy * 13.0) + floor(rest.z * 13.0) * 7.0) * 0.45 + dice(floor(rest.xy * 31.0 + rest.z * 9.0)) * 0.12;
		float left = (rest.y + 0.9) / 3.4 * 0.62 + cell - 1.24 + gone * 1.35;
		// left > 0: gone; just before that it burns.
		if (left > 0.0) {
			discard;
		}
		float burn = smoothstep(-0.12, -0.01, left);
		col = mix(col, pale.rgb, burn);
		a = mix(a, 1.0, burn);
	}
	// The hero under it, and the fight behind a finger right in front of the lens, show through:
	// clear gold by its alpha; the solid hand, which has no veil under it, by a fine sieve.
	float see = clear.z > 0.0 ? mix(0.22, 1.0, smoothstep(clear.z * 0.6, clear.z, length(ground - clear.xy))) : 1.0;
	see *= mix(0.12, 1.0, smoothstep(2.0, 6.0, -VERTEX.z));
	if (glass > 0.0) {
		a *= see;
	} else if (see < fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))))) {
		discard;
	}
	a = clamp(a, 0.0, 1.0) * fade;
	// It covers less than it shines: the ground behind lights it up instead of dulling it.
	ALBEDO = veil ? vec3(0.0) : col * mix(a, fade, 0.6);
	ALPHA = veil ? 0.0 : a;
}
