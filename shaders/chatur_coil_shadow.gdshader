shader_type spatial;
// The guardian dragon on the ground (combat/chatur_ult/_coil_dragon.gd): a soft dark ribbon
// under its spine, thinner the higher it flies, which lifts the jade off the grass.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "chatur_coil.gdshaderinc"
uniform vec4 shade : source_color = vec4(0.01, 0.1, 0.1, 1.0);
uniform float strength = 0.5;
varying float near;

void vertex() {
	vec3 c;
	vec3 dir;
	vec3 up;
	path_at(VERTEX.z, c, dir, up);
	float run = length(dir.xz);
	vec2 across = run > 0.05 ? vec2(-dir.z, dir.x) / run : vec2(1.0, 0.0);
	float high = max(c.y, 0.0);
	c.xz += across * VERTEX.x * (1.0 + high * 0.05) * mix(1.0, now.x, 0.7) - vec2(-0.12, 0.16) * high;
	near = 1.0 - smoothstep(1.0, 11.0, high);
	VERTEX = vec3(c.x, 0.05, c.z);
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	float side = abs(UV.x - 0.5) * 2.0;
	float soft = (1.0 - smoothstep(0.2, 1.0, side)) * smoothstep(0.0, 0.04, UV.y) * (1.0 - smoothstep(0.85, 1.0, UV.y));
	ALBEDO = shade.rgb;
	ALPHA = soft * near * strength * (1.0 - smoothstep(0.1, 0.7, now.w));
}
