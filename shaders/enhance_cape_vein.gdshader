shader_type spatial;
// Wing aura look F · ปีกประกายอัสนี on a cape worn in the wing slot (the Dark Lord's capes,
// the Muay Thai fighter's ring robes; EnhanceFx._cape_veins): veins of light run down the
// cloth from between the shoulders to the hem and the surge of lightning runs out along
// them (shaders/enhance_vein.gdshaderinc draws the veins, as on wings). The cloth has no
// shape of its own to lie on: the cape shader builds it from UV every frame, so these
// strips are laid out in the cloth's UV space and placed by the same shape()
// (cape_shape.gdshaderinc) with the cape's own parameters: they ripple, stream and gather
// up with it. One draw, no script runs per frame.
// Per vertex: VERTEX the path point in the cloth's UV (x across, y down), NORMAL the path's
// direction there, UV (side, t), UV2 (path length in UV), COLOR (seed, the vein's place
// across the fan 0..1, unused, tier: drawn while tier < density).
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;

#include "res://shaders/cape_shape.gdshaderinc"
#include "res://shaders/enhance_vein.gdshaderinc"

// How far off the cloth, towards the eye, the veins float (metres): they show on
// whichever face of the cloth is seen.
uniform float lift = 0.03;

void vertex() {
	float t = cape_time();
	vec2 at = VERTEX.xy;
	vec2 stp = NORMAL.xy * (UV2.x / segs);
	vec3 v0 = (MODELVIEW_MATRIX * vec4(shape(at, t), 1.0)).xyz;
	vec3 va = (MODELVIEW_MATRIX * vec4(shape(at - stp, t), 1.0)).xyz;
	vec3 vb = (MODELVIEW_MATRIX * vec4(shape(at + stp, t), 1.0)).xyz;
	v0 -= normalize(v0) * lift;
	va -= normalize(va) * lift;
	vb -= normalize(vb) * lift;
	vec2 lit;
	VERTEX = vein_vertex(v0, va, vb, UV, COLOR, lit);
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_side = UV.x;
	v_light = lit.x;
	v_head = lit.y;
}

void fragment() {
	if (v_light <= 0.002) {
		discard;
	}
	vec4 light = vein_light(v_side, v_light, v_head);
	ALBEDO = light.rgb;
	ALPHA = light.a;
}
