shader_type spatial;
// Petals and whole blossoms of the umbrella caster (ParasolMeshes "petal", "sakura",
// "blossom", "peony"): opaque and self-shaded, so a storm of them costs no blending. One
// MultiMesh is a rain, a whirl or a burst. They come and go by growing and shrinking.
// Vertex data: UV = (across, root 0 .. tip 1), UV2 = (the petal's turn round its flower,
// layer 1.. from the outside, 0 a loose petal, -1 the golden heart).
// INSTANCE_CUSTOM: x start delay, y seed; motion 3 (whirl): z the radius, w the height.
// WebGL2 / Compatibility safe.
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
// 0 still, 1 drift on the air, 2 burst along the piece's +Y, 3 whirl round the node's
// axis, 4 fall onto its origin and lie there, 5 gather in along +Y.
uniform int motion = 0;
uniform vec3 drift = vec3(0.0, -0.8, 0.0);
uniform float sway = 0.35;
uniform float tumble = 3.0;
uniform float burst = 6.0;
uniform float gravity = 3.0;
uniform float spin = 6.0;
uniform float rise = 1.0;
uniform vec2 widen = vec2(0.4, 1.0);
uniform float fall = 6.0;
uniform float flight = 0.5;
uniform vec3 slant = vec3(0.0, 1.0, 0.0);
uniform float bloom = 1.0;
uniform float breathe = 0.0;
uniform float prism = 0.0;
uniform vec4 tint_a : source_color = vec4(1.0, 0.60, 0.72, 1.0);
uniform vec4 tint_b : source_color = vec4(1.0, 0.86, 0.90, 1.0);
uniform vec4 tint_c : source_color = vec4(0.94, 0.28, 0.35, 1.0);
uniform vec4 deep : source_color = vec4(0.84, 0.16, 0.34, 1.0);
uniform vec4 heart : source_color = vec4(1.0, 0.82, 0.36, 1.0);
varying vec3 v_wn;
varying vec3 v_col;
varying float v_heart;
varying float v_layer;

vec3 hue(float h) { return clamp(abs(fract(h + vec3(0.0, 0.6667, 0.3333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }

mat3 turn(vec3 axis, float a) {
	float c = cos(a);
	float s = sin(a);
	float k = 1.0 - c;
	return mat3(
		vec3(c + axis.x * axis.x * k, axis.y * axis.x * k + axis.z * s, axis.z * axis.x * k - axis.y * s),
		vec3(axis.x * axis.y * k - axis.z * s, c + axis.y * axis.y * k, axis.z * axis.y * k + axis.x * s),
		vec3(axis.x * axis.z * k + axis.y * s, axis.y * axis.z * k - axis.x * s, c + axis.z * axis.z * k));
}

void vertex() {
	float seed = INSTANCE_CUSTOM.y;
	float lt = age - INSTANCE_CUSTOM.x;
	float on = step(0.0, lt) * step(lt, life);
	float k = clamp(lt / max(life, 0.001), 0.0, 1.0);
	v_heart = UV2.y < -0.5 ? 1.0 : 0.0;
	v_layer = max(UV2.y, 0.0);
	float pick = fract(seed * 7.31 + 0.13);
	v_col = pick < 0.45 ? tint_a.rgb : (pick < 0.8 ? tint_b.rgb : tint_c.rgb);
	v_col = mix(v_col, mix(vec3(1.0), hue(seed * 3.7), 0.62), prism);
	if (UV2.y > 0.5) {
		// A flower's petal swings on its foot from the bud (0) to the full bloom (1).
		float layer = UV2.y - 1.0;
		float b = clamp((bloom + sin(age * 2.6 + layer) * 0.03 * breathe) * 1.5 - layer * 0.16, 0.0, 1.0);
		float lift = mix(1.5, 0.16 + layer * 0.36, b);
		float c = cos(lift);
		float s = sin(lift);
		VERTEX.yz = vec2(VERTEX.y * c + VERTEX.z * s, VERTEX.z * c - VERTEX.y * s);
		NORMAL.yz = vec2(NORMAL.y * c + NORMAL.z * s, NORMAL.z * c - NORMAL.y * s);
		VERTEX.z += 0.05;
		float yc = cos(UV2.x);
		float ys = sin(UV2.x);
		VERTEX.xz = vec2(VERTEX.x * yc + VERTEX.z * ys, VERTEX.z * yc - VERTEX.x * ys);
		NORMAL.xz = vec2(NORMAL.x * yc + NORMAL.z * ys, NORMAL.z * yc - NORMAL.x * ys);
	}
	float show = on;
	if (motion > 0) {
		show *= smoothstep(0.0, 0.1, k) * (1.0 - smoothstep(0.72, 1.0, k));
		vec3 axis = normalize(vec3(sin(seed * 12.9), cos(seed * 7.3), sin(seed * 3.1 + 1.0)) + vec3(0.001));
		float still = 1.0;
		if (motion == 4) {
			still = 1.0 - smoothstep(0.8, 1.0, lt / max(flight, 0.001));
		}
		mat3 r = turn(axis, still * (tumble * lt + seed * 6.28) + (1.0 - still) * seed * 0.5);
		VERTEX = r * VERTEX;
		NORMAL = r * NORMAL;
	}
	VERTEX *= show * smoothstep(0.0, 1.0, fade);
	float t = max(lt, 0.0);
	float s2 = max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 0.0001);
	vec3 off = vec3(0.0);
	if (motion == 1) {
		off = drift * t + vec3(sin(t * 2.1 + seed * 6.28), 0.0, cos(t * 1.7 + seed * 9.4)) * sway;
	} else if (motion == 2 || motion == 5) {
		float run = burst * (1.0 - exp(-t * 3.5)) / 3.5;
		VERTEX.y += (motion == 2 ? run : burst * exp(-t * 4.0) / 3.5) / sqrt(s2);
		if (motion == 2) {
			off = vec3(sin(t * 2.6 + seed * 6.28) * sway * min(t, 1.0), -0.5 * gravity * t * t, cos(t * 2.2 + seed * 9.4) * sway * min(t, 1.0));
		}
	} else if (motion == 3) {
		float e = 1.0 - (1.0 - k) * (1.0 - k);
		float r = INSTANCE_CUSTOM.z * mix(widen.x, widen.y, e);
		float a = seed * 6.2832 * 7.0 + spin * t * (0.75 + 0.5 * fract(seed * 5.7));
		vec3 at = vec3(sin(a) * r, INSTANCE_CUSTOM.w + rise * t + 0.12 * sin(t * 5.0 + seed * 20.0), cos(a) * r);
		// The piece's own basis is a plain scale here: the node carries the turn.
		VERTEX += at / sqrt(s2);
	} else if (motion == 4) {
		float p = clamp(lt / max(flight, 0.001), 0.0, 1.0);
		off = slant * fall * (1.0 - p) + vec3(sin(t * 3.0 + seed * 6.28), 0.0, cos(t * 2.6 + seed * 9.4)) * sway * (1.0 - p);
	}
	VERTEX += (vec4(off, 0.0) * MODEL_MATRIX).xyz / s2;
	v_wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(v_wn);
	vec3 to_eye = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	if (dot(n, to_eye) < 0.0) {
		n = -n;
	}
	float d = dot(n, normalize(vec3(-0.35, 0.8, 0.45)));
	float lit = smoothstep(-0.25, 0.1, d) * 0.55 + smoothstep(0.4, 0.6, d) * 0.45;
	// Deep at the foot, pale at the lip, a soft vein down the middle.
	vec3 base = mix(mix(deep.rgb, v_col, 0.35), v_col, smoothstep(0.0, 0.5, UV.y));
	base = mix(base, mix(v_col, vec3(1.0), 0.5), smoothstep(0.7, 1.0, UV.y) * 0.8);
	base = mix(base, deep.rgb, (1.0 - smoothstep(0.02, 0.07, abs(UV.x - 0.5))) * 0.22 * (1.0 - UV.y));
	vec3 col = mix(base * vec3(0.80, 0.66, 0.82), base * 1.04, lit);
	float edge = pow(1.0 - clamp(dot(n, to_eye), 0.0, 1.0), 2.5);
	col += mix(v_col, vec3(1.0), 0.5) * edge * 0.25;
	col = mix(col, heart.rgb * (0.86 + 0.22 * lit), v_heart);
	ALBEDO = col;
}
