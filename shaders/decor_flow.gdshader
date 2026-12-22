shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Falling and running things of the maps' decorations (DecorKit.Brush.flow): waterfalls,
// lava falls, streams of light. UV.y is metres along the flow, UV.x runs 0..1 across it,
// COLOR.a is the speed (1 = 4 m/s).

varying vec4 tint;

void vertex() {
	tint = vec4(pow(COLOR.rgb, vec3(2.2)), COLOR.a);
}

void fragment() {
	float run = UV.y - TIME * tint.a * 4.0;
	float lane = UV.x * 9.0;
	float streak = sin(lane + sin(run * 1.3) * 0.8) * 0.5 + 0.5;
	float beads = sin(run * 2.6 + sin(lane * 2.0) * 1.7) * 0.5 + 0.5;
	float bright = smoothstep(0.55, 0.95, streak * 0.55 + beads * 0.45);
	float rim = smoothstep(0.34, 0.5, abs(UV.x - 0.5));
	ALBEDO = mix(tint.rgb * 0.82, tint.rgb * 1.25 + vec3(0.16), max(bright, rim * 0.7));
}
