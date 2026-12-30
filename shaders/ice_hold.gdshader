shader_type spatial;
// A foe held in ice (combat/ice_hold.gd): one mesh, one draw. UV2.y says which part:
// 0 the cold mist on the ground, 1 blades at the foot, 2 the clear cut block, 3 the small
// sign over it, a snowflake in a ring that empties. The block cracks and trembles as the
// time runs out, then its facets fly off.
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
// Seconds since it closed; how much of the time is left (1..0); 0..1 over its last second.
uniform float age = 0.0;
uniform float left = 1.0;
uniform float crack = 0.0;
// Seconds since it broke (below 0: whole).
uniform float broken = -1.0;
// How much of the block is up; the sign's half width in metres (0: none).
uniform float grown = 1.0;
uniform float sign_size = 0.3;
uniform vec4 deep : source_color = vec4(0.03, 0.24, 0.66, 1.0);
uniform vec4 blue : source_color = vec4(0.22, 0.62, 0.98, 1.0);
uniform vec4 pale : source_color = vec4(0.78, 0.95, 1.0, 1.0);
varying vec3 wp;
varying vec3 edges;
varying vec3 facet;
varying float up;
varying flat float part;

void vertex() {
	part = floor(UV2.y + 0.5);
	edges = vec3(UV, UV2.x);
	up = VERTEX.y;
	float gone = max(broken, 0.0);
	vec3 v = VERTEX;
	facet = normalize(mat3(MODEL_MATRIX) * NORMAL);
	if (part > 2.5) {
		vec3 at = (MODEL_MATRIX * vec4(0.0, 1.2, 0.0, 1.0)).xyz + vec3(0.0, sign_size + 0.12, 0.0);
		float size = sign_size * grown * (1.0 - smoothstep(0.0, 0.12, gone));
		wp = at + (INV_VIEW_MATRIX[0].xyz * (UV.x * 2.0 - 1.0) + INV_VIEW_MATRIX[1].xyz * (UV.y * 2.0 - 1.0)) * size;
	} else {
		if (part > 0.5) {
			v.y *= grown;
			v.xz *= 0.55 + 0.45 * grown;
			v += NORMAL * gone * 2.1 + vec3(0.0, gone * 0.9 - gone * gone * 5.0, 0.0);
			v.xz += vec2(sin(age * 83.0), cos(age * 71.0)) * 0.014 * crack * step(broken, 0.0);
		} else {
			v.xz *= grown;
		}
		wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
	}
	VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	NORMAL = normalize(mat3(VIEW_MATRIX) * facet);
}

void fragment() {
	vec3 col;
	float a;
	float gone = max(broken, 0.0);
	if (part > 2.5) {
		vec2 p = edges.xy * 2.0 - 1.0;
		float r = length(p);
		float turn = fract(atan(p.x, p.y) / TAU + 1.0);
		float ring = smoothstep(0.68, 0.74, r) * (1.0 - smoothstep(0.92, 0.98, r));
		float fold = abs(fract((turn) * 6.0) - 0.5) * (TAU / 6.0);
		float arm = r * sin(TAU / 12.0 - fold);
		float along = r * cos(TAU / 12.0 - fold);
		float flake = (1.0 - smoothstep(0.045, 0.085, arm)) * (1.0 - smoothstep(0.50, 0.56, r));
		flake = max(flake, (1.0 - smoothstep(0.035, 0.075, abs(along - arm * 0.6 - 0.27))) * step(arm, 0.17));
		float lit = ring * step(turn, left);
		col = mix(vec3(0.01, 0.05, 0.16), mix(blue.rgb, pale.rgb, 0.55), lit);
		col = mix(col, vec3(1.0), flake * (1.0 - ring));
		a = max((1.0 - smoothstep(0.92, 0.98, r)) * 0.62, max(lit, flake));
		if (a < 0.05) {
			discard;
		}
	} else {
		vec3 g = texture(grain, wp.xz * 0.16 + vec2(age * 0.03, 0.0)).rgb;
		if (part < 0.5) {
			float reach = edges.x;
			a = (1.0 - smoothstep(0.35, 1.0, reach + (0.5 - g.g) * 0.8)) * 0.62 * (1.0 - smoothstep(0.0, 0.3, gone));
			col = mix(blue.rgb, pale.rgb, 0.55 + g.g * 0.6);
			if (a < 0.03) {
				discard;
			}
		} else {
			vec3 wn = normalize(facet);
			vec3 wv = normalize(mat3(INV_VIEW_MATRIX) * VIEW);
			float rim = pow(1.0 - clamp(abs(dot(wn, wv)), 0.0, 1.0), 2.0);
			vec3 px = max(fwidth(edges), vec3(0.0001));
			vec3 l3 = smoothstep(px * 0.4, px * 1.9, edges);
			float line = 1.0 - min(l3.x, min(l3.y, l3.z));
			float bevel = 1.0 - smoothstep(0.0, 0.17, min(edges.x, min(edges.y, edges.z)));
			vec3 side = normalize(cross(wn, vec3(0.31, 0.95, 0.02)));
			vec3 rise = cross(wn, side);
			vec3 bend = refract(-wv, wn, 0.75);
			vec3 q = wp + bend * 0.3;
			vec3 t = texture(grain, vec2(dot(q, side), dot(q, rise)) * 0.30).rgb;
			float flaw = 1.0 - smoothstep(0.015, 0.05, t.r);
			float split = 1.0 - smoothstep(0.02, 0.05 + 0.17 * crack, t.r);
			vec3 sun = normalize(mat3(INV_VIEW_MATRIX) * vec3(0.72, 0.52, 0.30));
			float lit = dot(wn, sun) * 0.5 + 0.5;
			vec3 mirror = reflect(-wv, wn);
			col = mix(deep.rgb, blue.rgb, smoothstep(0.35, 0.95, lit));
			col = mix(col, pale.rgb, smoothstep(0.8, 1.0, lit) * 0.5 + rim * 0.3 + bevel * 0.2);
			col = mix(col, vec3(1.0), max(line * (0.35 + 0.55 * lit), pow(max(dot(mirror, sun), 0.0), 30.0) * 0.9));
			// Rime creeps up from the foot, white and thick.
			float rime = 1.0 - smoothstep(0.0, 0.42, up - (t.g - 0.4) * 0.5);
			col = mix(col, mix(pale.rgb, vec3(1.0), 0.5), rime * 0.6);
			col = mix(col, vec3(1.0), split * crack);
			a = 0.42 + 0.26 * (1.0 - lit);
			a = max(a, max(max(rim * 0.8, line * 0.9), max(bevel * 0.5, flaw * 0.45)));
			a = max(a, max(rime * 0.62, split * crack));
			if (part < 1.5) {
				a = max(a, 0.8);
			}
			a *= 1.0 - smoothstep(0.12, 0.42, gone);
		}
	}
	ALBEDO = col;
	ALPHA = a;
}
