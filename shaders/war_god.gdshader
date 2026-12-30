shader_type spatial;
// The Lancer's four-armed war god, solid (war_god_paint.gdshaderinc has its colours).
render_mode unshaded, cull_back, depth_draw_opaque, shadows_disabled;
#include "res://shaders/war_god_paint.gdshaderinc"

void fragment() {
	ALBEDO = wg_paint(normalize(NORMAL), normalize(VIEW), UV, COLOR, FRAGCOORD.xy);
}
