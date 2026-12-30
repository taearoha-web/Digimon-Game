shader_type spatial;
// Frost running over the ground as a growing fern (combat/chatur_ult/_ice_fire.gd): one flat
// mesh, uncovered along its own branches. COLOR.r: how far from the mage along the branch
// (tenths of its reach), COLOR.g: 1 on the leaf's rib, 0 at its edge, COLOR.b: a seed.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
uniform float now = 0.0;
uniform float show = 1.0;
uniform float burst = 99.0;
// Seconds until the last leaf is out.
uniform float grows = 1.1;
uniform vec4 blue : source_color = vec4(0.12, 0.55, 1.0, 1.0);
uniform vec4 pale : source_color = vec4(0.72, 0.93, 1.0, 1.0);
varying vec3 leaf;

void vertex() {
	leaf = COLOR.rgb;
}

void fragment() {
	float front = pow(clamp(now / grows, 0.0, 1.0), 0.75) * 1.06;
	float out_ = smoothstep(leaf.r - 0.004, leaf.r + 0.012, front - 0.012);
	float young = 1.0 - smoothstep(0.0, 0.16, front - leaf.r);
	vec3 col = mix(blue.rgb, pale.rgb, smoothstep(0.25, 0.85, leaf.g));
	col = mix(col, vec3(1.0), young * 0.8);
	float t = now - burst;
	ALBEDO = col;
	ALPHA = out_ * mix(0.7, 1.0, max(leaf.g, young)) * (1.0 - smoothstep(0.0, 0.5, t + 0.1 * leaf.b)) * show;
}
