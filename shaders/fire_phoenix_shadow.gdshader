shader_type spatial;
// The fire phoenix's shadow (combat/chatur_ult/_fire_phoenix.gd): its wings, trunk and tail laid
// flat on the ground by the same bones, thinner the higher it flies.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "fire_phoenix.gdshaderinc"
uniform vec4 shade : source_color = vec4(0.14, 0.03, 0.03, 1.0);
uniform float strength = 0.4;
varying float near;

void vertex() {
	float kind = floor(COLOR.b * 8.0 + 0.5);
	float far = VERTEX.z;
	vec3 c = lay(VERTEX, NORMAL, CUSTOM0, CUSTOM1, kind, vec3(0.0, 60.0, 0.0));
	near = (1.0 - smoothstep(1.0, 13.0, c.y)) * smoothstep(-0.8, 0.5, c.y);
	if (kind > 1.5) {
		// Where the tail hangs straight down it has no length on the ground.
		vec3 at;
		vec3 dir;
		vec3 up;
		path_at(now.x - far * length(body[0].xyz), at, dir, up);
		near *= smoothstep(0.3, 0.75, length(dir.xz));
	}
	VERTEX = vec3(c.x, 0.05, c.z);
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	float side = 1.0 - abs(UV.x);
	ALBEDO = shade.rgb;
	ALPHA = smoothstep(0.0, 0.3, side) * near * strength * (1.0 - smoothstep(0.0, 0.7, now.w));
}
