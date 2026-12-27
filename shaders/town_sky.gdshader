shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled, fog_disabled;
// What stands round and over the town (TownSky): mountains, a castle, trees on the hills,
// the floating islands, birds; one mesh built with TownKit (UV.x what it is made of, as in
// town.gdshader). COLOR.a: 1 stands still; below, a floating island, and when it bobs.
//   UV.x = 10: a bird (VERTEX its shape, UV2.x how far out on the wing, UV2.y its flock)
#include "res://shaders/town_far.gdshaderinc"

// The festival's snow, on the trees on the hills (see town_snow.gdshaderinc).
global uniform float snow_line;

// The colour of the air between here and there, by the hour (TownSky): thicker than the fog,
// which knows nothing of how far away the mountains really are.
uniform vec3 air : source_color = vec3(0.6, 0.85, 0.95);

varying vec3 glow;
varying vec2 grid;
varying flat int kind;

void vertex() {
	kind = int(UV.x + 0.5);
	grid = UV2;
	if (kind == 10) {
		// Round the town in long circles, wings beating, gliding now and then.
		float own = COLOR.a * 40.0;
		float t = TIME * (0.055 + 0.01 * UV2.y) + UV2.y * 2.1;
		vec2 out_way = vec2(cos(t), sin(t));
		vec3 ahead = vec3(-out_way.y, 0.0, out_way.x);
		vec3 side = vec3(out_way.x, 0.0, out_way.y);
		float beat = sin(TIME * 7.0 + own) * smoothstep(-0.3, 0.5, sin(TIME * 0.5 + own * 0.3));
		vec3 body = side * VERTEX.x + ahead * VERTEX.z + vec3(0.0, VERTEX.y + abs(UV2.x) * (0.25 + 0.75 * beat), 0.0);
		VERTEX = vec3(out_way.x, 0.0, out_way.y) * (70.0 + 22.0 * UV2.y) + vec3(0.0, 30.0 + 7.0 * UV2.y + 2.0 * sin(TIME * 0.23 + UV2.y), 0.0) + body;
	} else if (COLOR.a < 0.99) {
		VERTEX.y += sin(TIME * 0.45 + COLOR.a * 40.0) * 0.8;
	}
	vec3 eye = normalize(CAMERA_POSITION_WORLD - VERTEX);
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	if (kind == 4) {
		COLOR.rgb = mix(COLOR.rgb, vec3(0.86, 0.91, 1.0), clamp(snow_line * 1.3, 0.0, 1.0) * smoothstep(0.35, 0.75, NORMAL.y));
	}
	float haze = 1.0 - exp(-0.0024 * distance(CAMERA_POSITION_WORLD, VERTEX));
	COLOR.rgb *= 1.0 - haze;
	float edge = 1.0 - abs(dot(NORMAL, eye));
	glow = COLOR.rgb * (0.14 + 0.08 * max(NORMAL.y, 0.0) + 0.12 * edge * edge);
	if (kind == 4) {
		glow += COLOR.rgb * (0.12 + 0.16 * edge);
	} else if (kind == 0) {
		// The bright haze below lights what looks down (the islands' rock).
		glow += COLOR.rgb * vec3(1.0, 0.86, 1.0) * 0.62 * max(-NORMAL.y, 0.0);
	}
	if (kind == 1) {
		glow = COLOR.rgb * 0.95;
		COLOR.rgb *= 0.25;
	} else if (kind == 2) {
		glow = COLOR.rgb * 1.1;
		COLOR.rgb *= 0.2;
	} else if (kind == 8) {
		glow = COLOR.rgb * (0.45 + 0.8 * edge * edge);
	}
	glow += air * haze;
	VERTEX = bring_near(VERTEX, CAMERA_POSITION_WORLD, PROJECTION_MATRIX);
}

void fragment() {
	float tone = 1.0;
	if (kind == 4) {
		float column = floor(grid.x);
		float down = grid.y + 1.3 * abs(fract(grid.x) - 0.5) + fract(sin(column * 12.9898) * 437.585);
		float near = 1.0 - smoothstep(0.35, 0.9, fwidth(grid.y));
		tone = mix(0.97, 0.80 + 0.32 * fract(down), near);
	} else if (kind == 5) {
		float near = 1.0 - smoothstep(0.35, 0.9, fwidth(grid.y));
		tone = mix(0.95, 0.80 + 0.3 * fract(grid.y), near);
	}
	ALBEDO = COLOR.rgb * tone;
	EMISSION = glow * tone;
	ROUGHNESS = 1.0;
}
