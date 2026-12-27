shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
// Grass, ferns and wild flowers in the town (TownGarden): clumps of painted cards, each a
// MultiMesh. COLOR is the meadow's green where a clump stands, INSTANCE_CUSTOM the colour of
// its flowers and, in a, which picture of the sheet it shows (0..7, over 8; how the sheet is
// painted: tools/make_town_plants.py). One texture read.
#include "res://shaders/town_snow.gdshaderinc"

uniform sampler2D plants : filter_linear_mipmap, repeat_disable;
// Past this many metres a clump has shrunk into the ground.
uniform float fade_at = 46.0;

varying vec3 tint;
varying vec3 flower;
varying vec3 at;
varying float high;

void vertex() {
	tint = pow(COLOR.rgb, vec3(2.2));
	flower = pow(INSTANCE_CUSTOM.rgb, vec3(2.2));
	vec3 root = MODEL_MATRIX[3].xyz;
	VERTEX *= 1.0 - smoothstep(fade_at * 0.70, fade_at, distance(root, CAMERA_POSITION_WORLD));
	high = 1.0 - UV.y;
	float cell = floor(INSTANCE_CUSTOM.a * 8.0 + 0.5);
	UV = (vec2(mod(cell, 2.0), floor(cell * 0.5)) + UV) * vec2(0.5, 0.25);
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// The wind comes over the meadow in long waves.
	float gust = sin(TIME * 1.1 + at.x * 0.23 + at.z * 0.17) + 0.5 * sin(TIME * 2.7 + at.x * 0.9 + at.z * 0.8);
	VERTEX.x += gust * high * high * 0.07;
	VERTEX.z += cos(TIME * 0.9 + at.z * 0.31) * high * high * 0.05;
}

void fragment() {
	vec4 t = texture(plants, UV);
	// Far away the outlines have run thin in the small pictures: keep more of them.
	if (t.a < mix(0.5, 0.24, clamp(-VERTEX.z / 34.0, 0.0, 1.0))) {
		discard;
	}
	vec3 c = tint * mix(vec3(0.66, 0.76, 0.72), vec3(1.42, 1.32, 0.98), t.r);
	c = mix(c, flower * (0.42 + 0.66 * t.r), t.g);
	c = mix(c, vec3(1.0, 0.66, 0.12) * t.r, t.b);
	if (snow_line > 0.0) {
		float d = snow_line - ts_field(at.xz) + 0.04;
		c = mix(c, ts_color(at.xz, d), 0.7 * high * smoothstep(-0.008, 0.008, d));
	}
	// Cards take the light of the ground they stand on, from either side.
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ALBEDO = c;
	EMISSION = c * (0.15 + 0.12 * t.g);
	ROUGHNESS = 1.0;
}
