shader_type spatial;
// Wing aura look F · ปีกประกายอัสนี (EnhanceFx.WING_STYLE 6, EnhanceFx._wing_sparks):
// the feathers of enhanced wings (+10 .. +15) carry veins of light, and a surge of
// lightning runs out along them from the shoulder blades to the tips, feather after
// feather across the fan (shaders/enhance_vein.gdshaderinc draws the veins).
// One mesh of strips for each mesh of the pair (EnhanceFx._wing_vein_mesh), laid on its
// feathers and hung under it, so the veins move with the wing: a skinned pair's veins are
// skinned to the same bones, a pair placed by its nodes carries them along; one draw each,
// no script runs per frame.
// Per vertex: VERTEX the path point, NORMAL the path's direction, TANGENT the way the side
// of the wing it lies on looks, UV (side, t), UV2 (the step along the path times segs, how
// far out the wing the point is 0..1), COLOR (seed, the feather's place across the fan
// 0..1, the feather's sway phase, tier: drawn while tier < density).
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;

#include "res://shaders/enhance_vein.gdshaderinc"

// The wing's own sway in its vertex stage (dragon_wing, legend_wing), so the veins stay on
// it: along z and along y (amplitude, speed, phase per unit out the wing, phase), growing
// with the square of how far out the point is; and the phase a feather's own adds.
uniform vec4 sway_z = vec4(0.0);
uniform vec4 sway_y = vec4(0.0);
uniform float sway_phase = 0.0;
// How far the veins are drawn towards the eye of the surface they lie on (world units):
// clear of it from any angle without leaving their place on it.
uniform float lift = 0.06;

void vertex() {
	float stp = UV2.x / segs;
	float out_there = UV2.y;
	float own = COLOR.b * sway_phase;
	vec3 moved = vec3(0.0, sway_y.x * sin(TIME * sway_y.y + out_there * sway_y.z + own + sway_y.w),
			sway_z.x * sin(TIME * sway_z.y + out_there * sway_z.z + own + sway_z.w)) * out_there * out_there;
	vec3 at = VERTEX + moved;
	vec3 dir = NORMAL;
	vec3 v0 = (MODELVIEW_MATRIX * vec4(at, 1.0)).xyz;
	vec3 va = (MODELVIEW_MATRIX * vec4(at - dir * stp, 1.0)).xyz;
	vec3 vb = (MODELVIEW_MATRIX * vec4(at + dir * stp, 1.0)).xyz;
	vec3 nearer = normalize(-v0) * lift;
	v0 += nearer;
	va += nearer;
	vb += nearer;
	vec2 lit;
	VERTEX = vein_vertex(v0, va, vb, UV, COLOR, lit);
	// A vein on the far side of the wing is not drawn (it would show past a narrow
	// feather's edge).
	vec3 face = normalize((MODELVIEW_MATRIX * vec4(TANGENT, 0.0)).xyz);
	lit.x *= smoothstep(-0.2, 0.05, dot(face, normalize(-v0)));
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
