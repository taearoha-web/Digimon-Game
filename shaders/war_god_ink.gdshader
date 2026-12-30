shader_type spatial;
// The ink line round the Lancer's war god: its hull grown along the normals, back faces only.
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled;
#include "res://shaders/war_god_pose.gdshaderinc"
#include "res://shaders/war_god_window.gdshaderinc"
uniform vec4 ink : source_color = vec4(0.2, 0.07, 0.12, 1.0);
uniform float width = 0.032;
uniform float open = 0.0;

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	float size = wg_pose(p, n, CUSTOM0, CUSTOM1);
	VERTEX = p + n * width * size;
	NORMAL = n;
}

void fragment() {
	if (open > 0.5 && wg_window(SCREEN_UV, VIEWPORT_SIZE) > 0.02) {
		discard;
	}
	ALBEDO = ink.rgb;
}
