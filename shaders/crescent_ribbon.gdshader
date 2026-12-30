shader_type spatial;
// The ribbons of moonlight the eight blades leave (combat/chatur_ult/_crescent_dance.gd), all in
// one draw: a hair of light from each horn and a slip of silk from the belly, laid where the
// blade was a moment ago. VERTEX: x how far back (0 the blade .. 1 the ribbon's end), y its
// side (-1, 1), z which ribbon (0, 1 the horns, 2 the silk). UV2.x: the blade.
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "crescent_dance.gdshaderinc"
uniform vec4 moonlight : source_color = vec4(0.38, 0.72, 1.0, 1.0);
uniform vec4 deep : source_color = vec4(0.16, 0.3, 0.95, 1.0);
varying vec3 v_at;
varying flat float silk;
varying flat float on;

vec3 point(float b, float t, vec2 spot) {
	vec3 c;
	vec3 x;
	vec3 z;
	pose(b, t, c, x, z);
	return c + x * spot.x + cross(z, x) * spot.y;
}

void vertex() {
	float back = VERTEX.x;
	float side = VERTEX.y;
	float kind = VERTEX.z;
	silk = step(1.5, kind);
	vec2 spot = silk > 0.5 ? vec2(0.1, 0.0) : vec2(-0.85, kind < 0.5 ? 1.0 : -1.0);
	float span = mix(0.6, 0.62, silk) + 0.22 * smoothstep(beat.z, beat.z + 0.3, clock);
	float t = clock - back * span - 0.01;
	vec3 p = point(UV2.x, t, spot);
	vec3 q = point(UV2.x, t - 0.02, spot);
	vec3 way = p - q;
	float speed = length(way) / 0.02;
	vec3 look = normalize(p - CAMERA_POSITION_WORLD + MODEL_MATRIX[3].xyz);
	vec3 wide = cross(way + vec3(0.0001), look);
	wide = normalize(wide + vec3(0.00001));
	float w = mix(0.075, 0.27 + 0.08 * heat, silk) * (1.0 - back) * (0.35 + 0.65 * smoothstep(0.0, 0.12, back));
	// The silk flutters behind.
	p += wide * silk * sin(back * 9.0 - clock * 11.0 + UV2.x * 2.0) * 0.16 * back;
	VERTEX = p + wide * side * w;
	v_at = vec3(back, side, t * 3.0 + UV2.x);
	// (They thin out as the great moon stands, and come again as it breaks.)
	on = there(clock) * fade * (1.0 - 0.7 * smoothstep(beat.z, beat.z + 0.35, clock)) * smoothstep(1.0, 4.0, speed) * smoothstep(leaves(UV2.x) - 0.05, leaves(UV2.x) + 0.15, clock);
}

void fragment() {
	float edge = abs(v_at.y);
	float w = max(fwidth(v_at.y), 0.001);
	float body = 1.0 - smoothstep(1.0 - w * 1.5, 1.0, edge);
	float gone = pow(1.0 - v_at.x, 1.3);
	float hem = smoothstep(0.62 - w, 0.8, edge) * silk;
	float vein = (0.5 + 0.5 * sin(v_at.y * 9.0 + sin(v_at.z * 2.0) * 1.5)) * silk;
	vec3 col = mix(deep.rgb, moonlight.rgb, clamp(gone + 0.25 * vein + 0.4 * heat, 0.0, 1.0));
	col = mix(col, vec3(1.0), max(hem, (1.0 - silk) * gone) * (0.55 + 0.45 * gone));
	float a = body * gone * mix(0.95, max(0.42 + 0.2 * vein, hem * 0.95), silk) * on;
	if (a < 0.004) discard;
	ALBEDO = col * a;
	ALPHA = a * 0.85;
}
