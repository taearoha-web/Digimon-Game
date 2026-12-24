shader_type spatial;
// The light enhanced wings give off past their own outline (EnhanceFx.hull, the
// glow overlay's next pass): shaders/enhance_hull.gdshaderinc on both
// sides of the feathers (many wings are one sheet).
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_hull.gdshaderinc"
