shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
// What grows in the town (TownGround.plant): grass, wild flowers, bushes, mossy stones and
// storybook trees, each a MultiMesh of one mesh. COLOR is the plant's own green (or pink, or
// gold), INSTANCE_CUSTOM the colour of its flowers and, in a, how many of them it has.
//   UV2.x  0 a blade of grass · 1 a flower's head (UV from its middle) · 2 a crown of leaves
//          (UV counts them) · 3 a blossom in a crown (UV from its middle) · 4 stone · 5 bark
//          (a flower's number, 0..1, times 0.4 is added)
//   UV2.y  how light it is painted; UV.y of a blade: how high up it is
// SEE_HERO: what may stand between the game camera and the hero opens there.
#include "res://shaders/town_snow.gdshaderinc"

// Past this many metres it has shrunk into the ground (0: never).
uniform float fade_at = 0.0;

varying vec3 tint;
varying vec3 flower;
varying float shade;
varying float up;
varying vec3 at;
varying flat int kind;

void vertex() {
	kind = int(UV2.x + 0.5);
	shade = UV2.y;
	tint = pow(COLOR.rgb, vec3(2.2));
	flower = pow(INSTANCE_CUSTOM.rgb, vec3(2.2));
	vec3 root = MODEL_MATRIX[3].xyz;
	if ((kind == 1 || kind == 3) && UV2.x - float(kind) > INSTANCE_CUSTOM.a * 0.4 - 0.001) {
		// Not one of this plant's flowers: nothing of it is drawn.
		VERTEX = vec3(0.0);
	}
	if (fade_at > 0.0) {
		VERTEX *= 1.0 - smoothstep(fade_at * 0.72, fade_at, distance(root, CAMERA_POSITION_WORLD));
	}
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	// The wind comes over the meadow in long waves; what is higher bends further.
	float gust = sin(TIME * 1.1 + at.x * 0.23 + at.z * 0.17) + 0.5 * sin(TIME * 2.7 + at.x * 0.9 + at.z * 0.8);
	float free = kind < 2 ? VERTEX.y * 0.16 : (kind < 4 ? 0.05 : 0.0);
	VERTEX.x += gust * free;
	VERTEX.z += cos(TIME * 0.9 + at.z * 0.31) * free * 0.7;
}

#ifdef SEE_HERO
#include "res://shaders/see_hero.gdshaderinc"
#endif

void fragment() {
#ifdef SEE_HERO
	if (hides_hero(VERTEX, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
#endif
	vec3 c = tint * shade;
	float own = 0.14;
	float top = up;
	if (kind == 0) {
		c = tint * mix(vec3(0.74, 0.84, 0.82), vec3(1.28, 1.20, 0.92), UV.y) * shade;
		top = 0.0;
	} else if (kind == 1 || kind == 3) {
		// Five round petals about a golden heart.
		float r = length(UV);
		float leaf = abs(cos(atan(UV.y, UV.x) * 2.5));
		if (r > 0.55 + 0.45 * leaf) {
			discard;
		}
		c = r < 0.27 ? vec3(1.0, 0.66, 0.12) : flower * (0.72 + 0.42 * r) * shade;
		own = 0.24;
		top = 0.0;
	} else if (kind == 2) {
		// Leaf over leaf, as on the kit's trees (town.gdshader).
		float column = floor(UV.x);
		float down = UV.y + 1.3 * abs(fract(UV.x) - 0.5) + fract(sin(column * 12.9898) * 437.585);
		float leaf = fract(sin(column * 78.233 + floor(down) * 37.719) * 143.758);
		float near = 1.0 - smoothstep(0.35, 0.9, fwidth(UV.y));
		c = mix(tint * vec3(0.66, 0.70, 0.88), tint * vec3(1.14, 1.10, 0.98), shade) * mix(0.96, (0.82 + 0.28 * leaf) * mix(0.80, 1.12, fract(down)), near);
		own = 0.34;
	} else if (kind == 4) {
		vec3 stone = vec3(0.46, 0.43, 0.52) * shade;
		c = mix(stone, tint * 0.85, smoothstep(0.35, 0.75, top));
	} else if (kind == 5) {
		c = mix(vec3(0.17, 0.09, 0.065), vec3(0.33, 0.19, 0.13), shade);
	}
	if (kind < 2 || kind == 3) {
		// Flat things take the light of the ground they stand on, from either side.
		NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	}
	if (snow_line > 0.0) {
		float lies = kind < 2 ? 0.75 * UV.y : smoothstep(0.45, 0.8, top);
		vec2 q = ts_lift(at);
		float d = snow_line - ts_field(q) + 0.04;
		c = mix(c, ts_color(q, d), lies * smoothstep(-0.008, 0.008, d));
	}
	ALBEDO = c;
	EMISSION = c * own;
	ROUGHNESS = 1.0;
}
