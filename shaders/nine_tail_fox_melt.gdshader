shader_type spatial;
// The fox's fall: the same body burning away into foxfire. A shader of its own, as a
// discard costs a phone its early depth test: only the dying fox pays it.
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;
#define MELT
#include "res://shaders/nine_tail_fox.gdshaderinc"
