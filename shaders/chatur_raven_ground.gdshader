shader_type spatial;
// The giant raven's shadow on the ground: one card, the bird drawn in it (its body, two bent
// wings that shorten as they beat, the wedge of its tail), softer the higher it flies.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
uniform vec4 shade : source_color = vec4(0.05, 0.02, 0.1, 1.0);
uniform float strength = 0.45;
uniform float soft = 0.1;
uniform float span = 1.0;
uniform float swept = 0.0;

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(1.0, 1.0);
	p.y = -p.y;
	float x = abs(p.x) / max(span, 0.05);
	float body = 1.0 - smoothstep(0.7, 1.0 + soft * 4.0, length(vec2(p.x / 0.13, (p.y - 0.06) / 0.52)));
	float lead = mix(0.22, 0.05, x) + 0.1 * sin(x * 3.1) - swept * x * 0.8;
	float back = mix(-0.16, -0.12, x) - 0.1 * sin(x * 3.0) - swept * x * 0.75;
	float wing = smoothstep(back - soft, back + soft, p.y) * (1.0 - smoothstep(lead - soft, lead + soft, p.y)) * (1.0 - smoothstep(0.8, 1.0, x));
	float fan = smoothstep(-0.78 - soft, -0.7, p.y) * (1.0 - smoothstep(-0.3, -0.2, p.y)) * (1.0 - smoothstep(0.5, 1.0 + soft * 3.0, abs(p.x) / (0.06 + 0.3 * max(-p.y - 0.25, 0.0))));
	ALBEDO = shade.rgb;
	ALPHA = max(max(body, wing), fan) * strength;
}
