shader_type spatial;
// The flower of blood-red light that opens on every foe the last cut crossed
// (combat/chatur_ult/_blood_petals.gd): a spider lily, its slender petals curling back, long
// threads round them. The mesh is flat strips; the shader bends them, from the bud to the
// open flower, and lets them go one by one at the end. UV: across, along; UV2: the angle
// round the flower, what it is (0 a petal, 1 a thread, 2 the glow behind it).
// INSTANCE_CUSTOM: x = start, y = seed. WebGL2 / Compatibility safe.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 ink : source_color = vec4(0.30, 0.0, 0.05, 1.0);
uniform vec4 blood : source_color = vec4(0.90, 0.015, 0.075, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.72, 0.6, 1.0);
uniform float age = 0.0;
uniform float life = 1.15;
varying vec2 at;
varying float part;
varying float gone;
varying float glint;

void vertex() {
	float t = age - INSTANCE_CUSTOM.x;
	float seed = INSTANCE_CUSTOM.y;
	float k = clamp(t / life, 0.0, 1.0);
	at = UV;
	part = UV2.y;
	float up = 1.0 - pow(1.0 - clamp(t / 0.3, 0.0, 1.0), 3.0);
	float loose = clamp((k - 0.58 - 0.12 * fract(UV2.x * 3.1 + seed)) / 0.3, 0.0, 1.0);
	gone = loose;
	glint = 1.0 - smoothstep(0.0, 0.35, t);
	if (part > 1.5) {
		vec3 mid = MODEL_MATRIX[3].xyz;
		float s = length(MODEL_MATRIX[0].xyz) * 1.35 * (0.4 + 0.6 * up);
		vec3 r = INV_VIEW_MATRIX[0].xyz;
		vec3 u = INV_VIEW_MATRIX[1].xyz;
		vec3 world = mid + (r * (UV.x - 0.5) + u * (UV.y - 0.5)) * 2.0 * s - INV_VIEW_MATRIX[2].xyz * 0.3;
		VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
		gone = smoothstep(0.35, 1.0, k);
	} else {
		float phi = UV2.x + seed * 6.28 + (1.0 - up) * 1.6;
		// Bent along an arc: the lean at its foot, and how much more towards its tip.
		float foot = part > 0.5 ? mix(0.05, 0.75 + 0.25 * sin(UV2.x * 5.0), up) : mix(0.1, 0.45, up);
		float curl = part > 0.5 ? mix(0.25, -0.85, up) : mix(0.35, 3.3, up);
		float len = (part > 0.5 ? 1.75 : 1.6) * (0.25 + 0.75 * up);
		float v = UV.y;
		float r = (cos(foot) - cos(foot + curl * v)) / curl * len + 0.05;
		float h = (sin(foot + curl * v) - sin(foot)) / curl * len;
		vec3 out_ = vec3(cos(phi), 0.0, sin(phi));
		vec3 across = vec3(-out_.z, 0.0, out_.x);
		float wide = part > 0.5 ? 0.016 : 0.118 * pow(sin(clamp(v * 0.93 + 0.07, 0.0, 1.0) * 3.1416), 0.75) * (1.0 + 0.2 * sin(v * 17.0 + phi * 3.0));
		VERTEX = out_ * r + vec3(0.0, h, 0.0) + across * (UV.x - 0.5) * 2.0 * wide;
		VERTEX += (out_ * 0.9 + vec3(0.0, 0.5, 0.0) + across * 0.5) * loose * loose;
	}
	if (t < 0.0 || k >= 1.0) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	if (part > 1.5) {
		float r = length(at - 0.5) * 2.0;
		ALBEDO = mix(blood.rgb, hot.rgb, glint * (1.0 - smoothstep(0.0, 0.5, r)));
		ALPHA = pow(max(1.0 - r, 0.0), 1.5) * (0.5 + 0.35 * glint) * (1.0 - gone);
	} else if (part > 0.5) {
		ALBEDO = mix(blood.rgb, hot.rgb, smoothstep(0.7, 0.85, at.y));
		ALPHA = 1.0 - gone;
	} else {
		float e = min(at.x, 1.0 - at.x) * 2.0;
		float w = max(fwidth(e), 0.001);
		float edge = 1.0 - smoothstep(0.14, 0.14 + w * 1.3, e - w * 0.4);
		vec3 col = mix(ink.rgb, blood.rgb, smoothstep(0.0, 0.4, at.y) * (0.65 + 0.35 * smoothstep(0.2, 0.9, e)));
		col = mix(col, mix(blood.rgb, hot.rgb, 0.55), max(edge, glint * 0.5));
		ALBEDO = col;
		ALPHA = mix(0.94 - 0.1 * at.y, 1.0, edge) * (1.0 - gone);
	}
}
