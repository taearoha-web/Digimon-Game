shader_type spatial;
// The golden spirit dragon on the ground (combat/ascend_ult/_sky_dragon.gd): a soft ribbon
// under its path. In flight it is its shadow, thinner the higher it flies; while it still
// swims under the earth (molten 1) it is the light running through the soil.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "ascend_sky_dragon.gdshaderinc"
uniform vec4 shade : source_color = vec4(0.12, 0.05, 0.02, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.62, 0.12, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.95, 0.7, 1.0);
uniform float molten = 0.0;
uniform float strength = 0.42;
varying float near;

void vertex() {
	vec3 c;
	vec3 dir;
	vec3 up;
	path_at(now.x - VERTEX.z, c, dir, up);
	vec2 flat_dir = dir.xz;
	float run = length(flat_dir);
	vec2 across = run > 0.05 ? vec2(-flat_dir.y, flat_dir.x) / run : vec2(1.0, 0.0);
	float swim = sin(VERTEX.z * 0.62 - now.y * 7.0) * 0.3 * smoothstep(3.0, 9.0, VERTEX.z);
	float high = max(c.y, 0.0);
	c.xz += across * (VERTEX.x * (1.0 + high * 0.05) + swim);
	near = (1.0 - smoothstep(0.0, 11.0, high)) * mix(smoothstep(-0.8, 0.6, c.y), 1.0, molten);
	VERTEX = vec3(c.x, 0.05, c.z);
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	float side = abs(UV.x - 0.5) * 2.0;
	float body = (1.0 - smoothstep(0.25, 1.0, side)) * smoothstep(0.0, 0.06, UV.y) * (1.0 - smoothstep(0.72, 1.0, UV.y));
	float left = 1.0 - smoothstep(0.0, 0.6, now.w);
	vec3 light = mix(gold.rgb, pale.rgb, 1.0 - smoothstep(0.0, 0.45, side));
	ALBEDO = mix(shade.rgb, light, molten);
	ALPHA = body * near * left * mix(strength, 0.9, molten);
}
