shader_type spatial;
// The gilded pieces of วิหารศักดิ์สิทธิ์ (combat/star_art/_sanctum_kit.gd), one mesh and one
// draw: the opening in the sky (a wreath of small clouds round a halo with twelve points) and
// the four clasps, folded wings driven into the ground, that close round the Priest and hold
// him. UV2.x says which: 0 clouds, 1 halo, 2 a clasp (UV2.y: its corner, in turns), 3 the
// clouds' outline (a hull round them, its far side alone drawn).
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;
uniform vec4 ink : source_color = vec4(0.42, 0.20, 0.04, 1.0);
uniform vec4 amber : source_color = vec4(0.83, 0.47, 0.10, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.78, 0.30, 1.0);
uniform vec4 ivory : source_color = vec4(1.0, 0.95, 0.80, 1.0);
// How far from the Priest a clasp stands.
uniform float reach = 1.35;
uniform vec4 dusk : source_color = vec4(0.95, 0.66, 0.56, 1.0);
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
uniform float sky = 6.4;
// How far the sky is open, the clasps out of the ground, the clasps shut.
uniform float open = 1.0;
uniform float risen = 1.0;
uniform float shut = 1.0;
uniform float glow = 0.0;
uniform float jolt_at = -9.0;
uniform vec2 jolt = vec2(0.0);
varying float v_part;
varying float v_lit;
varying vec3 v_side;
varying vec3 v_at;

void vertex() {
	v_part = floor(UV2.x + 0.5);
	v_at = VERTEX;
	v_lit = 0.0;
	if (v_part < 1.5 || v_part > 2.5) {
		// The wreath rolls outward from its middle as the sky opens, and rocks; the halo turns.
		float turn = v_part < 0.5 || v_part > 2.5 ? 0.14 * sin(age * 0.6) : -0.16 * age;
		float c = cos(turn);
		float s = sin(turn);
		float puff = v_part < 0.5 || v_part > 2.5 ? 1.0 + 0.05 * sin(age * 1.3 + UV2.y * 31.0) : 1.0;
		vec3 p = VERTEX;
		p.y *= puff * smoothstep(0.0, 0.5, open);
		p.xz *= mix(0.12, 1.0, open);
		VERTEX = vec3(p.x * c - p.z * s, p.y + sky, p.x * s + p.z * c);
		NORMAL = vec3(NORMAL.x * c - NORMAL.z * s, NORMAL.y, NORMAL.x * s + NORMAL.z * c);
	} else {
		// A clasp: made shut, at its corner along +Z; it swings open about its foot.
		float corner = UV2.y * 6.2831853;
		vec2 out_ = vec2(sin(corner), cos(corner));
		float t = age - jolt_at;
		float hit = step(0.0, t) * exp(-t * 6.0);
		float side = dot(out_, -jolt);
		float swing = (1.0 - shut) * 1.45 - hit * cos(t * 26.0) * side * 0.24;
		v_lit = step(0.0, t) * min(1.5 * exp(-t * 3.6) * (0.55 + 0.45 * side), 1.0);
		vec3 p = VERTEX - vec3(0.0, 0.0, reach);
		float c = cos(swing);
		float s = sin(swing);
		float up = max(p.y, 0.0);
		vec3 q = vec3(p.x, up * c - p.z * s, up * s + p.z * c);
		if (p.y < 0.0) q = p;
		q *= smoothstep(0.0, 1.0, risen);
		vec3 m = vec3(NORMAL.x, NORMAL.y * c - NORMAL.z * s, NORMAL.y * s + NORMAL.z * c);
		q.z += reach;
		VERTEX = vec3(q.x * out_.y + q.z * out_.x, q.y, -q.x * out_.x + q.z * out_.y);
		NORMAL = vec3(m.x * out_.y + m.z * out_.x, m.y, -m.x * out_.x + m.z * out_.y);
	}
	v_side = (MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float ndv = clamp(abs(dot(n, normalize(VIEW))), 0.0, 1.0);
	vec3 sun = normalize((VIEW_MATRIX * vec4(-0.35, 0.85, 0.4, 0.0)).xyz);
	float d = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.40, 0.46, d) * 0.55 + smoothstep(0.70, 0.76, d) * 0.45;
	vec3 col;
	float a = fade;
	if (v_part < 0.5) {
		// Clouds: ivory tops, a warm middle, rose below.
		float up = dot(normalize(v_side), normalize((VIEW_MATRIX * vec4(-0.25, 0.9, -0.2, 0.0)).xyz));
		up += 0.07 * sin(v_at.x * 9.0 + v_at.z * 7.0) + 0.05 * sin(v_at.z * 17.0 - v_at.x * 5.0);
		// (Seen from below the pillar lights their inner side.)
		float lit_in = 1.0 - smoothstep(1.75, 2.75, length(v_at.xz) + 0.10 * sin(v_at.x * 11.0 + v_at.z * 6.0));
		col = mix(dusk.rgb, mix(dusk.rgb, ivory.rgb, 0.45), smoothstep(-0.55, -0.47, up));
		col = mix(col, mix(gold.rgb, ivory.rgb, 0.35), lit_in * 0.85);
		col = mix(col, mix(gold.rgb, dusk.rgb, 0.30) * 1.04, smoothstep(0.05, 0.14, up));
		col = mix(col, mix(gold.rgb, ivory.rgb, 0.74), smoothstep(0.34, 0.42, up));
		col = mix(col, ivory.rgb, smoothstep(0.62, 0.70, up));
		a *= smoothstep(0.05, 0.4, open) * 0.96;
	} else if (v_part > 2.5) {
		if (dot(normalize(v_side), normalize(VIEW)) > 0.0) {
			discard;
		}
		col = mix(gold.rgb, amber.rgb, 0.75);
		a *= smoothstep(0.05, 0.4, open);
	} else if (v_part < 1.5) {
		col = mix(amber.rgb, gold.rgb, band);
		col = mix(col, ivory.rgb, smoothstep(0.78, 0.9, d));
		col = mix(col, ink.rgb, smoothstep(0.80, 0.92, 1.0 - ndv) * 0.8);
		a *= smoothstep(0.1, 0.5, open);
	} else {
		// A wing of gold: UV.x across a feather, UV.y from its root to its tip.
		float across = abs(UV.x - 0.5) * 2.0;
		float w = max(fwidth(UV.x) * 2.0, 0.001);
		col = mix(amber.rgb, gold.rgb, band * 0.8 + 0.2);
		col = mix(col, ivory.rgb, smoothstep(0.35, 1.0, UV.y) * (0.35 + 0.5 * band));
		float barb = smoothstep(0.62, 0.75, fract(UV.y * 9.0 + across * 1.2)) * smoothstep(0.2, 0.4, across) * step(UV.y, 0.92);
		col = mix(col, amber.rgb, barb * 0.35);
		col = mix(col, ivory.rgb, (1.0 - smoothstep(0.09, 0.09 + w, across)) * 0.8);
		col = mix(col, ink.rgb, smoothstep(0.84 - w, 0.84 + w * 0.5, across) * 0.9);
		float lit = clamp(v_lit + glow, 0.0, 1.0);
		col = mix(col, vec3(1.0, 0.98, 0.86), lit * 0.9 * (1.0 - smoothstep(0.84 - w, 0.84 + w, across) * 0.5));
	}
	if (a < 0.01) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
