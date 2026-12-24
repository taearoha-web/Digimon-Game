shader_type spatial;
// The light an enhanced piece gives off past its own outline (EnhanceFx.hull, the glow
// overlay's next pass): shaders/enhance_hull.gdshaderinc on the piece's inside faces.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_front, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_hull.gdshaderinc"
