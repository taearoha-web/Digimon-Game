shader_type spatial;
// The eight crescent blades of ระบำเสี้ยวจันทร์ (combat/chatur_ult/_crescent_dance.gd), one mesh
// and one draw: thin moon-silver steel, a hard bevel, a burning inner edge, the phases of the
// moon engraved along the flat, a breath of moonlight past the edges.
// UV: x across (0 the round edge .. 1 the inner edge), y horn to horn. UV2: x the blade,
// y 0 steel, 1 the ink round it, 2 the light past the round edge, 3 past the inner one.
render_mode unshaded, cull_back, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "crescent_dance.gdshaderinc"
uniform vec4 night : source_color = vec4(0.07, 0.11, 0.32, 1.0);
uniform vec4 steel : source_color = vec4(0.27, 0.47, 0.94, 1.0);
uniform vec4 silver : source_color = vec4(0.86, 0.93, 1.0, 1.0);
uniform vec4 moonlight : source_color = vec4(0.5, 0.83, 1.0, 1.0);
varying flat vec2 part;
varying flat float on;
varying vec3 wn;

void vertex() {
	vec3 c;
	vec3 x;
	vec3 z;
	pose(UV2.x, clock, c, x, z);
	vec3 y = cross(z, x);
	part = UV2;
	on = there(clock) * fade;
	wn = x * NORMAL.x + y * NORMAL.y + z * NORMAL.z;
	vec3 v = VERTEX;
	VERTEX = c + (x * v.x + y * v.y + z * v.z) * grown(UV2.x, clock);
	NORMAL = wn;
}

// A disc of radius r at m (metres along the blade, across it), as a sharp mask.
float disc(vec2 m, float r, float px) {
	return 1.0 - smoothstep(r - px, r + px, length(m));
}

void fragment() {
	if (on < 0.004) discard;
	float across = UV.x;
	float along = UV.y;
	if (part.y > 1.5) {
		// Moonlight past the edges: it pours from the inner one.
		float inner = step(2.5, part.y);
		float g = pow(across, mix(2.0, 1.6, inner)) * sin(along * 3.1416);
		vec3 light = mix(moonlight.rgb, vec3(1.0), 0.45 * g * inner);
		ALBEDO = light * g * mix(0.45, 0.8, inner) * (0.8 + 0.6 * heat) * on;
		ALPHA = g * mix(0.3, 0.42, inner) * on;
	} else if (part.y > 0.5) {
		ALBEDO = night.rgb * on * 0.85;
		ALPHA = on * 0.85;
	} else {
		vec3 n = normalize(wn);
		float lit = dot(n, normalize(vec3(-0.35, 0.85, 0.4))) * 0.5 + 0.5;
		float band = smoothstep(0.4, 0.46, lit) * 0.6 + smoothstep(0.74, 0.8, lit) * 0.4;
		// The bevels are silver, the flat between them blue enamel, lighter towards the edge
		// that burns.
		float w = max(fwidth(across), 0.001);
		float flat_ = smoothstep(0.24, 0.24 + w, across) * (1.0 - smoothstep(0.76, 0.76 + w, across));
		vec3 enamel = mix(steel.rgb * 0.62, mix(steel.rgb, silver.rgb, 0.5), smoothstep(0.2, 0.85, across)) * (0.82 + 0.26 * band);
		// Brushed steel: fine arcs of light that travel as the blade turns.
		enamel += 0.07 * sin(across * 46.0 + along * 5.0) * (1.0 - smoothstep(0.02, 0.06, w));
		vec3 col = mix(mix(silver.rgb * vec3(0.66, 0.77, 0.96), silver.rgb, band), enamel, flat_);
		// The engraving, in metres: a full moon in the middle, its phases to both horns.
		float wide = 0.62 * pow(max(sin(along * 3.1416), 0.0), 0.95);
		vec2 m = vec2((along - 0.5) * 4.1, (across - 0.5) * wide);
		float px = max(fwidth(m.y), 0.004);
		float s = abs(m.x);
		float cut = disc(vec2(s, m.y), 0.145, px) - disc(vec2(s, m.y), 0.115, px);
		cut = max(cut, disc(vec2(s, m.y), 0.08, px));
		for (int i = 1; i < 6; i++) {
			float at = 0.04 + 0.3 * float(i);
			float r = 0.122 - 0.014 * float(i);
			vec2 q = vec2(s - at, m.y);
			cut = max(cut, clamp(disc(q, r, px) - disc(q - vec2(0.012 + 0.014 * float(i), 0.0), r * 0.96, px), 0.0, 1.0));
			cut = max(cut, disc(vec2(s - at - 0.15, m.y), 0.016, px));
		}
		cut *= flat_;
		vec3 inlay = mix(silver.rgb, vec3(1.0), heat);
		col = mix(col, inlay, cut * 0.95);
		// A thread of night where the bevels meet the enamel.
		float seam = max(1.0 - smoothstep(0.0, 0.012 + w, abs(across - 0.24)), 1.0 - smoothstep(0.0, 0.012 + w, abs(across - 0.76)));
		col = mix(col, night.rgb, seam * 0.45);
		// A gleam runs from horn to horn.
		float run = abs(fract(along * 0.5 - clock * 0.75 + part.x * 0.37) - 0.5);
		col = mix(col, vec3(1.0), (1.0 - smoothstep(0.03, 0.09, run)) * 0.8);
		// The inner edge burns.
		float burn = smoothstep(0.7 - 0.3 * heat, 1.0, across);
		col = mix(col, mix(moonlight.rgb, vec3(1.0), 0.35), burn * 0.85);
		col = mix(col, vec3(1.0), smoothstep(0.9 - w, 0.9, across));
		col = mix(col, vec3(1.0), 1.0 - smoothstep(0.05, 0.05 + w, across));
		col += moonlight.rgb * heat * 0.22 * flat_;
		ALBEDO = min(col, vec3(1.0)) * mix(1.0, 1.28, smoothstep(0.72, 0.95, across)) * on;
		ALPHA = on;
	}
}
