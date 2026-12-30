shader_type spatial;
// The cuts of the storm of blood petals (combat/chatur_ult/_blood_petals.gd): a slit of light
// drawn from one end to the other, open for a moment, then closed; it turns its flat side to
// the camera. Many in one MultiMesh: an instance's X column is half the cut (its direction
// and length), its origin the middle, its Y column (start, seconds, half width) and its Z
// column (kind: 0 a thin cut, 1 the last one with the dark showing through it, metres it is
// drawn nearer to the camera, seed).
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, skip_vertex_transform, shadows_disabled, fog_disabled;
uniform vec4 ink : source_color = vec4(0.05, 0.0, 0.025, 1.0);
uniform vec4 blood : source_color = vec4(0.96, 0.05, 0.13, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.86, 0.8, 1.0);
uniform float age = 0.0;
varying vec2 at;
varying float k;
varying float open;
varying float kind;

void vertex() {
	vec3 life = MODEL_MATRIX[1].xyz;
	vec3 more = MODEL_MATRIX[2].xyz;
	vec3 half_ = MODEL_MATRIX[0].xyz;
	vec3 mid = MODEL_MATRIX[3].xyz;
	kind = more.x;
	float t = age - life.x;
	k = clamp(t / max(life.y, 0.01), 0.0, 1.0);
	// The last cut is first a hair, then opens; the thin ones open at once.
	open = kind > 0.5 ? 0.16 + 0.84 * smoothstep(0.1, 0.24, k) * (1.0 - smoothstep(0.42, 0.95, k)) : smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.25, 1.0, k));
	open *= 1.0 - smoothstep(0.9, 1.0, k);
	vec3 eye = INV_VIEW_MATRIX[3].xyz;
	vec3 w = cross(half_, eye - mid);
	w /= max(length(w), 0.0001);
	vec3 world = mid + half_ * VERTEX.x + w * VERTEX.y * life.z;
	world += normalize(eye - world) * more.y;
	at = VERTEX.xy;
	if (t < 0.0 || k >= 1.0) {
		world = vec3(0.0, -1000.0, 0.0);
	}
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

float hash(float n) { return fract(sin(n * 12.9898) * 43758.5453); }

void fragment() {
	// Drawn from its left end to its right one.
	float reach = -1.0 + 2.2 * smoothstep(0.0, kind > 0.5 ? 0.09 : 0.14, k);
	float taper = pow(max(1.0 - at.x * at.x, 0.0), 0.75);
	float px = max(fwidth(at.y), 0.0001);
	float drawn = step(at.x, reach);
	vec3 col;
	float a;
	if (kind > 0.5) {
		// The last cut: a bowed stroke, white-hot along its keen lower edge with a line of ink
		// round it (it must read on pale ground), crimson behind that, a thin dark slit, then
		// torn threads of red that trail off above.
		float y = at.y - 0.3 * (1.0 - at.x * at.x) + 0.12;
		float wide = max(0.62 * taper * open, px * 1.3 * step(0.02, taper));
		float d = y / wide;
		float soft = px / wide;
		float under = (0.30 - d) / 1.30;
		float lane = d * 9.0 + 0.6 * sin(at.x * 5.0);
		float id = floor(lane);
		float torn = smoothstep(0.2, 0.55, 0.5 + 0.5 * sin(at.x * (3.0 + 4.0 * hash(id)) + hash(id + 5.0) * 30.0)) * (1.0 - smoothstep(0.25, 0.5, abs(fract(lane) - 0.5)));
		float keen = smoothstep(0.58, 0.72, d) * (1.0 - smoothstep(0.91 - soft, 0.92 + soft, d));
		float rim = smoothstep(0.91 - soft, 0.92 + soft, d);
		float band = smoothstep(0.14 - soft, 0.16 + soft, d);
		float slit = smoothstep(0.02 - soft, 0.06 + soft, d) * (1.0 - band);
		col = mix(blood.rgb, mix(hot.rgb, vec3(1.0), 0.6), max(keen, 0.35 * smoothstep(0.25, 0.65, d)));
		col = mix(col, ink.rgb, max(slit, rim));
		col = mix(col, hot.rgb, 1.0 - smoothstep(0.2, 0.45, open));
		a = 1.0 - smoothstep(1.0 - soft, 1.0 + soft * 0.5, d);
		float below = torn * (1.0 - smoothstep(0.35, 1.0, under)) * 0.95 + 0.22 * (1.0 - smoothstep(0.2, 1.0, under));
		a *= d > 0.02 ? 1.0 : clamp(below, 0.0, 1.0);
		a *= step(-1.0, d);
	} else {
		float wide = max(taper * open, px * 1.2 * step(0.02, taper));
		float d = abs(at.y) / wide;
		float soft = px / wide;
		a = 1.0 - smoothstep(1.0 - soft, 1.0 + soft * 0.5, d);
		col = mix(hot.rgb, blood.rgb, smoothstep(0.18, 0.4, d));
		col = mix(col, ink.rgb, smoothstep(0.66, 0.85, d) * 0.9);
	}
	ALBEDO = col;
	ALPHA = a * drawn * (1.0 - smoothstep(0.75, 1.0, k));
}
