shader_type spatial;
render_mode diffuse_toon, specular_disabled, cull_disabled;
#include "res://shaders/town_snow.gdshaderinc"
// Everything built in the town (TownKit): colours from the vertices, no textures; tiles,
// stones, planks and leaves are drawn from the coordinates the kit gives them.
//   UV.x   0 paint · 1 lit window or paper · 2 magic light · 3 gold · 4 leaves (UV2 counts
//          them) · 5 roof shingles (UV2: tiles across, rows down) · 6 stone blocks (UV2:
//          metres) · 7 wood (UV2: planks across, metres along) · 8 crystal
//   UV.y   how freely it sways in the wind
// SEE_HERO: what may stand between the game camera and the hero opens there.
//   UV2    see above; for paint: stripes (x runs across them, y is their strength)
varying vec3 glow;
varying vec3 wpos;
varying vec3 wnormal;
varying vec2 grid;
varying flat int kind;

void vertex() {
	kind = int(UV.x + 0.5);
	grid = UV2;
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (UV.y > 0.0) {
		float gust = sin(TIME * 1.1 + at.x * 0.23 + at.z * 0.17) + 0.5 * sin(TIME * 2.7 + at.x * 0.9 + at.y * 0.8);
		VERTEX.x += gust * 0.05 * UV.y;
		VERTEX.z += cos(TIME * 0.9 + at.z * 0.31) * 0.035 * UV.y;
	}
	wpos = at;
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	wnormal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 eye = normalize(CAMERA_POSITION_WORLD - at);
	float edge = 1.0 - abs(dot(wnormal, eye));
	// The sky's light on what looks up, a soft bright edge all round.
	glow = COLOR.rgb * (0.13 + 0.07 * max(wnormal.y, 0.0) + 0.16 * edge * edge);
	if (kind == 4) {
		glow += COLOR.rgb * (0.08 + 0.18 * edge);
	} else if (kind == 3) {
		glow += COLOR.rgb * (0.14 + 0.55 * pow(max(1.0 - abs(wnormal.y - 0.5), 0.0), 6.0));
	} else if (kind == 8) {
		float beat = 0.9 + 0.1 * sin(TIME * 1.3 + at.x * 0.9 + at.z * 0.7);
		glow = COLOR.rgb * (0.42 + 0.9 * edge * edge) * beat;
	} else if (kind == 2) {
		float beat = 0.9 + 0.1 * sin(TIME * 2.1 + at.x * 1.1 + at.z * 0.9);
		glow = COLOR.rgb * 1.15 * beat;
		COLOR.rgb *= 0.2;
	} else if (kind == 1) {
		float beat = 0.95 + 0.05 * sin(TIME * 2.3 + at.x * 0.7 + at.z * 0.9);
		glow = COLOR.rgb * 0.95 * beat;
		COLOR.rgb *= 0.25;
	}
}

#ifdef SEE_HERO
#include "res://shaders/see_hero.gdshaderinc"
#endif

float cell(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
#ifdef SEE_HERO
	if (hides_hero(VERTEX, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
#endif
	float tone = 1.0;
	if (kind == 5) {
		// Round-ended shingles, each row half a tile over, every tile a shade of its own.
		float row = floor(grid.y);
		vec2 q = vec2(grid.x + 0.5 * mod(row, 2.0), fract(grid.y));
		float mid = abs(fract(q.x) - 0.5);
		float lip = 1.0 - 0.55 * mid * mid * 4.0;
		float soft = clamp(fwidth(grid.y) * 1.5, 0.02, 1.0);
		float under = smoothstep(lip - soft - 0.12, lip, q.y);
		tone = (0.88 + 0.24 * cell(vec2(floor(q.x), row))) * mix(0.84, 1.12, q.y) * mix(1.0, 0.58, under);
		tone = mix(tone, 0.94, smoothstep(0.35, 0.9, soft));
	} else if (kind == 6) {
		float row = floor(grid.y / 0.42);
		vec2 q = vec2(grid.x / 0.78 + 0.5 * mod(row, 2.0), grid.y / 0.42);
		vec2 f = abs(fract(q) - 0.5);
		float soft = clamp(fwidth(q.y) * 1.2, 0.01, 1.0);
		float joint = max(smoothstep(0.47 - soft * 0.5, 0.5, f.x), smoothstep(0.445 - soft, 0.5, f.y));
		tone = mix(0.90 + 0.20 * cell(floor(q)), 0.66, joint * (1.0 - smoothstep(0.3, 0.8, soft)));
	} else if (kind == 7) {
		float plank = floor(grid.x);
		float f = abs(fract(grid.x) - 0.5);
		float soft = clamp(fwidth(grid.x), 0.01, 1.0);
		float gap = smoothstep(0.46 - soft * 0.5, 0.5, f);
		float grain = 0.5 + 0.5 * sin(grid.x * 23.0 + sin(grid.y * 2.1 + plank * 5.0) * 1.6);
		tone = mix((0.90 + 0.18 * cell(vec2(plank, 3.0))) * (0.95 + 0.07 * grain), 0.6, gap * (1.0 - smoothstep(0.3, 0.8, soft)));
	} else if (kind == 4) {
		// Leaf over leaf: pointed scales in columns, each a shade of its own.
		float column = floor(grid.x);
		float down = grid.y + 1.3 * abs(fract(grid.x) - 0.5) + fract(sin(column * 12.9898) * 437.585);
		float shade = fract(sin(column * 78.233 + floor(down) * 37.719) * 143.758);
		float near = 1.0 - smoothstep(0.35, 0.9, fwidth(grid.y));
		tone = mix(0.96, (0.76 + 0.36 * shade) * mix(0.74, 1.16, fract(down)), near);
	} else if (kind == 0) {
		tone = 1.0 - grid.y * smoothstep(0.26, 0.44, abs(fract(grid.x) - 0.5));
	}
	vec3 c = COLOR.rgb * tone;
	vec3 light = glow * tone;
	// Christmas snow (town_snow), a dusting: never on lights, crystal and gold.
	if (snow_line > 0.0 && kind != 1 && kind != 2 && kind != 3 && kind != 8) {
		vec2 q = ts_lift(wpos);
		float up = kind == 5 ? smoothstep(0.08, 0.25, wnormal.y) : smoothstep(0.55, 0.85, wnormal.y) * smoothstep(0.12, 0.3, wpos.y);
		if (up > 0.0) {
			float d;
			if (kind == 5) {
				// Roofs: a cap along the ridge, its rim ragged, running down here and there; and
				// thin patches further down, so the jewel colours are what is seen.
				float rag = ts_value(q * 0.9 + vec2(5.0, 2.0)) * 0.6 + ts_value(q * 2.9) * 0.4;
				float cap = grid.y >= 0.0 ? ts_full() * (0.5 + 4.2 * rag * rag) - grid.y : (wnormal.y - 0.93 + 0.08 * rag) * 12.0 * ts_full();
				d = max(cap * 0.05, snow_line - 0.10 - ts_field(q) + (rag - 0.5) * 0.10);
			} else {
				d = snow_line - mix(ts_field(q), ts_value(q * 1.3), 0.5) + 0.02;
			}
			float lies = up * smoothstep(-0.012, 0.012, d) * (kind == 4 ? 0.8 : 1.0);
			vec3 snow = ts_color(q, d);
			c = mix(c, snow, lies);
			light = mix(light, snow * (0.10 + 1.6 * ts_glint(q, fwidth(q.x) + fwidth(q.y))), lies);
		}
	}
	ALBEDO = c;
	EMISSION = light;
	ROUGHNESS = 1.0;
}
