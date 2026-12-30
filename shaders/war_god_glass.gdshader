shader_type spatial;
// The war god while it stands between the player's camera and foes: whole, but for a soft
// window round each foe it covers. The same program draws it twice, so that nothing inside
// it shows in the windows: first its depth alone (prime 1), then its nearest skin.
render_mode unshaded, cull_back, blend_mix, depth_draw_always, shadows_disabled;
#include "res://shaders/war_god_paint.gdshaderinc"
#include "res://shaders/war_god_window.gdshaderinc"
uniform float prime = 0.0;

void fragment() {
	vec3 col = wg_paint(normalize(NORMAL), normalize(VIEW), UV, COLOR, FRAGCOORD.xy);
	// The spears stay the plainest: they are what strikes.
	float clear = wg_window(SCREEN_UV, VIEWPORT_SIZE) * (v_what.x > 3.5 && v_what.x < 7.5 ? 0.2 : 0.62);
	float rim = smoothstep(0.45, 0.95, 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0));
	ALBEDO = col;
	ALPHA = prime > 0.5 ? 0.0 : 1.0 - clear * (1.0 - rim * 0.5);
}
