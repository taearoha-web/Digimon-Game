shader_type spatial;
// The light of an enhanced piece (EnhanceFx.glow_material): an overlay pass on the
// piece's own meshes, in the outfit's colour. A rim where the surface turns away from the
// camera and a slow band of light running up it take that colour; the piece itself shines
// in its own paint (painted: the mesh's vertex colours), so red stays red, gold gold, and
// every line of the work stays to be seen. All of it breathes gently. Premultiplied: rim and
// band partly replace the colour under them, so a light piece never washes out to white.
// strength: +7 about 0.35, +9 0.6, +10 and up 0.75 to 0.9.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_hot.gdshaderinc"

uniform vec4 color : source_color = vec4(0.5, 0.8, 1.0, 1.0);
uniform float strength = 0.5;
uniform float phase = 0.0;
// How strong the rim and the sweeping band are (of the usual). Wings in aura look F
// (EnhanceFx.wing_glow_material) take both low: a feather's normals do not follow its
// faces, so the rim covered the whole pair and painted it over in the glow's colour.
uniform float edge = 1.0;
uniform float sheen = 1.0;
// 1: the mesh's colours are its vertices'; 0: a textured or plain mesh, only a breath of [color].
uniform float painted = 0.0;

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - facing, 2.0);
	float breathe = 0.84 + 0.16 * sin(TIME * 1.6 + phase);
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// A band of light running over the whole piece (feet to head), from +7 on.
	float sweep = pow(0.5 + 0.5 * sin(world.y * 3.6 - TIME * 3.2 + phase), 10.0);
	float s = clamp(strength, 0.0, 1.1);
	// Its own paint alight: brighter and deeper, never another colour.
	vec3 own = COLOR.rgb;
	float grey = dot(own, vec3(0.3, 0.59, 0.11));
	// (White and cream take little of it: they are bright already.)
	own = max(mix(vec3(grey), own, 1.35), vec3(0.0)) * (0.3 + 0.1 * sin(TIME * 1.6 + phase)) * (1.0 - 0.85 * smoothstep(0.25, 0.75, min(own.r, min(own.g, own.b))));
	// Gold lines and stones burn: the light wells up through them, wave after wave.
	float trim = clamp(max(1.0 - abs(COLOR.a - 0.92) * 25.0, 1.0 - abs(COLOR.a - 0.68) * 25.0), 0.0, 1.0) * painted;
	float well = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(world.y * 5.0 - TIME * 2.6 + phase), 2.0);
	vec3 inner = mix(color.rgb * 0.1, own * (1.5 + 1.1 * trim * well), painted) * s;
	// (Light of the outfit's colour, not its paint: paler, so it reads on cloth of that colour.)
	// White cloth has no room for more light: there it is laid on as colour instead.
	float pale = painted * smoothstep(0.4, 0.8, min(COLOR.r, min(COLOR.g, COLOR.b)));
	vec3 hot = e_hot(color.rgb, 0.4 * (1.0 - pale));
	float line = s * 1.1 * rim * edge * breathe;
	float band = s * 1.05 * sweep * (0.5 + 0.5 * rim) * sheen;
	vec3 tone = mix(color.rgb, hot, 0.3 + 0.5 * rim * edge);
	ALBEDO = inner + tone * line + mix(hot, own * 2.6, 0.25 * painted) * band;
	ALBEDO *= 1.0 - 0.35 * pale;
	ALPHA = clamp((line * 0.75 + band * 0.5) * (1.0 + 0.35 * pale), 0.0, 0.75);
}
