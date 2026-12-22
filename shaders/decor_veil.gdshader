shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Soft light round the maps' decorations (DecorKit.Brush): shafts, halos on the ground,
// auroras. COLOR.a is the opacity of each vertex, UV.y runs up a shaft.

varying vec4 tint;

void vertex() {
	tint = vec4(pow(COLOR.rgb, vec3(2.2)), COLOR.a);
	vec3 origin = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	tint.a *= 0.86 + 0.14 * sin(TIME * 1.1 + origin.x * 0.13 + origin.z * 0.17);
}

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = tint.a;
}
