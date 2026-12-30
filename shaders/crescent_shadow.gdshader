shader_type spatial;
// The eight blades' shadows on the ground (combat/chatur_ult/_crescent_dance.gd): they hold the
// dance to the earth. One draw. VERTEX: a card (-1..1) on the ground, UV2.x its blade.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "crescent_dance.gdshaderinc"
uniform vec4 shade : source_color = vec4(0.04, 0.07, 0.22, 1.0);
varying float on;

void vertex() {
	vec3 c;
	vec3 x;
	vec3 z;
	pose(UV2.x, clock, c, x, z);
	vec2 f = normalize(x.xz + vec2(0.0001));
	vec2 g = vec2(-f.y, f.x);
	float soft = 1.0 + 0.12 * c.y;
	vec2 q = f * VERTEX.x * 0.85 * soft + g * VERTEX.z * 1.35 * soft;
	on = there(clock) * loose(UV2.x, clock) * fade * 0.4 / soft;
	VERTEX = vec3(c.x + q.x, 0.06, c.z + q.y);
}

void fragment() {
	// A crescent, blurred.
	vec2 p = UV * 2.0 - 1.0;
	float a = (1.0 - smoothstep(0.55, 1.0, length(p))) * smoothstep(0.3, 0.95, length(p * vec2(1.0, 0.8) + vec2(0.62, 0.0)));
	ALBEDO = shade.rgb;
	ALPHA = a * on;
}
