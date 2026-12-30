shader_type spatial;
// The daylight that dims under the storm of ล็อกเป้าจากฟ้า (the hero's own view): one sheet of
// storm light laid over the world before anything see-through is drawn, so that the bolts,
// the sights and the numbers keep their full light. It stands where others flash white.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform vec4 shade : source_color = vec4(0.05, 0.1, 0.16, 0.0);

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0);
}

void fragment() {
	// A little darker towards the corners.
	vec2 q = SCREEN_UV - 0.5;
	ALBEDO = shade.rgb;
	ALPHA = shade.a * clamp(0.88 + dot(q, q) * 0.5, 0.0, 1.2);
}
