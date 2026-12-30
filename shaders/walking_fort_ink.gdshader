shader_type spatial;
// The blueprint of light of the walking fortress: its creases as ribbons turned to the camera
// (CUSTOM0 the way to the segment's other end, UV.x the part, UV2.x the side, UV2.y when it is
// drawn). `drawn` sweeps the lines on from the ground up; `gone` wipes them off the same way.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
uniform mat4 parts[36];
uniform float drawn = 1.0;
uniform float gone = 0.0;
uniform float width = 0.022;
uniform vec4 line_color : source_color = vec4(0.1, 0.62, 1.0, 1.0);
uniform vec4 tip_color : source_color = vec4(1.0, 0.97, 0.8, 1.0);
varying float v_on;
varying float v_tip;
varying float v_side;

void vertex() {
	mat4 m = parts[int(UV.x + 0.5)];
	m[0].w = 0.0;
	vec3 p = (MODELVIEW_MATRIX * m * vec4(VERTEX, 1.0)).xyz;
	vec3 q = (MODELVIEW_MATRIX * m * vec4(VERTEX + CUSTOM0.xyz, 1.0)).xyz;
	vec2 d = normalize(q.xy / min(q.z, -0.05) - p.xy / min(p.z, -0.05) + vec2(0.00001, 0.0));
	// Never thinner than about a pixel and a half on a phone.
	float w = width * (1.0 + max(-p.z - 6.0, 0.0) * 0.09);
	p.xy += vec2(-d.y, d.x) * UV2.x * w;
	POSITION = PROJECTION_MATRIX * vec4(p, 1.0);
	float t = drawn * 1.25 - UV2.y;
	v_on = smoothstep(0.0, 0.04, t) * (1.0 - smoothstep(0.0, 0.1, gone * 1.2 - UV2.y));
	v_tip = 1.0 - smoothstep(0.02, 0.22, t);
	v_side = UV2.x * (UV.y > 0.5 ? -1.0 : 1.0);
}

void fragment() {
	float core = 1.0 - smoothstep(0.25, 1.0, abs(v_side));
	ALBEDO = mix(mix(line_color.rgb, vec3(0.85, 0.97, 1.0), smoothstep(0.55, 1.0, core)), tip_color.rgb, v_tip);
	ALPHA = v_on * core;
}
