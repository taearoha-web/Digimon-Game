shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// The town's trees, bushes and hedges (TownGarden), each a MultiMesh of one mesh (TownLeaves).
// COLOR is the plant's own green (or pink, or gold), INSTANCE_CUSTOM the colour of its
// blossom and, in a, how much of it is in flower; COLOR.a below 0.5: without its stone.
//   UV2.x  2 a crown of leaves (UV counts them) · 4 a mossy stone · 5 bark
//   UV2.y  how light it is painted
// SEE_HERO: what may stand between the game camera and the hero opens there.
#include "res://shaders/town_snow.gdshaderinc"

// Past this many metres it has shrunk into the ground (0: never).
uniform float fade_at = 0.0;

varying vec3 tint;
varying vec4 flower;
varying float shade;
varying float up;
varying vec3 at;
varying flat int kind;

void vertex() {
	kind = int(UV2.x + 0.5);
	shade = UV2.y;
	tint = pow(COLOR.rgb, vec3(2.2));
	flower = vec4(pow(INSTANCE_CUSTOM.rgb, vec3(2.2)), INSTANCE_CUSTOM.a);
	if (kind == 4 && COLOR.a < 0.5) {
		VERTEX = vec3(0.0);
	}
	if (fade_at > 0.0) {
		VERTEX *= 1.0 - smoothstep(fade_at * 0.76, fade_at, distance(MODEL_MATRIX[3].xyz, CAMERA_POSITION_WORLD));
	}
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	if (kind == 2) {
		float gust = sin(TIME * 1.1 + at.x * 0.23 + at.z * 0.17) + 0.5 * sin(TIME * 2.3 + at.x * 0.7 + at.y);
		VERTEX.x += gust * 0.012 * VERTEX.y;
	}
}

#ifdef SEE_HERO
#include "res://shaders/see_hero.gdshaderinc"

// The camera looks level here (see_hero is for one that looks down): what comes between it
// and the hero, or right before it, opens in the same way.
bool before_hero(vec3 view_pos, vec2 pixel) {
	float open = 1.0 - smoothstep(1.2, 2.0, length(view_pos.xy));
	open = max(open, 1.0 - smoothstep(1.2, 3.0, -view_pos.z));
	return -view_pos.z < 7.6 && open > fract(52.9829189 * fract(dot(floor(pixel), vec2(0.06711056, 0.00583715))));
}
#endif

void fragment() {
#ifdef SEE_HERO
	if (before_hero(VERTEX, FRAGCOORD.xy) || hides_hero(VERTEX, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
#endif
	vec3 c;
	float own = 0.14;
	if (kind == 2) {
		// Leaf over leaf, as on the kit's trees (town.gdshader).
		float column = floor(UV.x);
		float down = UV.y + 1.3 * abs(fract(UV.x) - 0.5) + fract(sin(column * 12.9898) * 437.585);
		float leaf = fract(sin(column * 78.233 + floor(down) * 37.719) * 143.758);
		float near = 1.0 - smoothstep(0.35, 0.9, fwidth(UV.y));
		c = mix(tint * vec3(0.62, 0.68, 0.86), tint * vec3(1.18, 1.13, 0.98), shade);
		c *= mix(0.96, (0.82 + 0.28 * leaf) * mix(0.80, 1.12, fract(down)), near);
		if (flower.a > 0.0) {
			// Blossom: five round petals about a golden heart, one to every two leaves.
			vec2 g = UV * 0.5;
			vec2 cell = floor(g);
			float pick = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 437.585);
			vec2 p = (g - cell - 0.5 + (vec2(fract(pick * 7.3), fract(pick * 17.9)) - 0.5) * 0.18) * 2.3;
			float r = length(p);
			float edge = 0.66 + 0.34 * abs(cos(atan(p.y, p.x) * 2.5 + pick * 6.0));
			float here = step(pick, flower.a);
			vec3 petal = flower.rgb * (0.62 + 0.36 * r + 0.20 * shade);
			petal = mix(vec3(1.0, 0.66, 0.12), petal, smoothstep(0.22, 0.30, r));
			float sharp = here * (1.0 - smoothstep(edge - 0.08, edge + 0.02, r));
			c = mix(c, mix(flower.rgb * (0.62 + 0.40 * shade), petal, near), mix(flower.a * 0.5, sharp, near));
		}
		own = 0.30;
	} else if (kind == 4) {
		c = mix(vec3(0.46, 0.43, 0.52) * shade, tint * 0.85, smoothstep(0.35, 0.75, up));
	} else {
		c = mix(vec3(0.24, 0.13, 0.09), vec3(0.42, 0.25, 0.16), shade);
	}
	if (snow_line > 0.0) {
		vec2 q = ts_lift(at);
		float d = snow_line - ts_field(q) + 0.04;
		c = mix(c, ts_color(q, d), smoothstep(0.45, 0.8, up) * smoothstep(-0.008, 0.008, d));
	}
	ALBEDO = c;
	EMISSION = c * own;
	ROUGHNESS = 1.0;
}
