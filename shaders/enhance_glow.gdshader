shader_type spatial;
// The light of an enhanced piece (EnhanceFx.glow_material): an overlay pass on the
// piece's own meshes, in the outfit's colour. A rim where the surface turns away from the
// camera and a slow band of light running up it take that colour; the piece itself shines
// in its own paint (painted: the mesh's vertex colours), so red stays red, gold gold, and
// every line of the work stays to be seen. All of it breathes gently. Premultiplied: rim and
// band partly replace the colour under them, so a light piece never washes out to white.
// strength: +7 about 0.35, +9 0.6, +10 and up 0.75 to 0.9.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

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
	vec3 inner = mix(color.rgb * 0.07, own, painted) * s;
	float line = s * 0.95 * rim * edge * breathe;
	float band = s * 0.8 * sweep * (0.35 + 0.65 * rim) * sheen;
	vec3 tone = mix(color.rgb, vec3(1.0), 0.12 * rim * edge);
	ALBEDO = inner + tone * line + mix(color.rgb, own * 2.6, 0.45 * painted) * band;
	ALPHA = clamp(line * 0.75 + band * 0.5, 0.0, 0.75);
}
