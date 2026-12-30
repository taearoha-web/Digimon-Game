shader_type spatial;
// What burns round the fire phoenix (combat/chatur_ult/_fire_phoenix.gd): tongues of drawn
// flame behind the tips of its swords and plumes, the embers it sheds on its way, and those it
// goes up in at the end. Drawn before the bird, so the flames lie behind it and never over its
// shape, and redder than its blades, so their tips stay sharp. Mixed, not added: it must read on a sunlit meadow too.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "fire_phoenix.gdshaderinc"
uniform vec4 low : source_color = vec4(0.74, 0.04, 0.03, 1.0);
uniform vec4 mid : source_color = vec4(0.96, 0.25, 0.03, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.56, 0.08, 1.0);
uniform float strength = 0.85;
varying flat float seed;
// x: 0 a tongue, 1 an ember; y: how far through its life.
varying vec2 bit;

void vertex() {
	vec3 eye = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	float kind = floor(COLOR.b * 8.0 + 0.5);
	seed = COLOR.r * 23.0;
	bit = vec2(0.0);
	if (UV2.x == 0.0) {
		VERTEX = lay(VERTEX, NORMAL, CUSTOM0, CUSTOM1, kind, eye);
	} else {
		vec2 k = (UV - 0.5) * 2.0;
		vec3 c;
		float size;
		if (UV2.x > 0.0) {
			// Shed on the way. VERTEX: x across, y up from the path, z where on it; UV2: life, size.
			vec3 dir;
			vec3 up;
			path_at(VERTEX.z, c, dir, up);
			float passed = now.x - VERTEX.z;
			float life = clamp(passed / (UV2.x * 20.0), 0.0, 1.0);
			vec3 side = normalize(cross(dir, up));
			c += side * VERTEX.x + up * VERTEX.y + vec3(0.0, 0.9, 0.0) * life * (1.0 - life) - vec3(0.0, 1.1, 0.0) * life * life;
			c.x += sin(now.y * 3.0 + seed) * 0.25 * life;
			size = UV2.y * step(0.0, passed) * smoothstep(0.0, 0.05, life) * (1.0 - life);
			bit = vec2(1.0, life);
		} else {
			// Of the bird itself: it comes off as the fire reaches it, and rises.
			float life = clamp((now.w - (-UV2.x) * 0.55) / 0.45, 0.0, 1.0);
			c = lay(VERTEX, NORMAL, CUSTOM0, CUSTOM1, kind, eye);
			c += vec3(sin(seed * 3.0 + now.y * 2.0) * 0.7, 2.4, cos(seed * 5.0 + now.y * 2.0) * 0.7) * life * (1.0 + fract(seed));
			size = UV2.y * smoothstep(0.0, 0.12, life) * (1.0 - life * life);
			bit = vec2(1.0, life);
		}
		VERTEX = c + (INV_VIEW_MATRIX[0].xyz * k.x * 0.55 + INV_VIEW_MATRIX[1].xyz * k.y) * size;
		NORMAL = vec3(0.0, 1.0, 0.0);
	}
}

void fragment() {
	if (bit.x > 0.5) {
		vec2 k = abs(UV - 0.5) * 2.0;
		float d = k.x + k.y;
		ALBEDO = mix(mid.rgb, vec3(1.0, 0.8, 0.3), 1.0 - smoothstep(0.25, 0.75, d));
		ALPHA = 1.0 - smoothstep(0.78, 1.0, d);
	} else {
		// A tongue: UV.x across (-1..1), UV.y root to tip; it streams to the tip in long licks and
		// tears there.
		float t = now.y * 2.8;
		float bend = (grain(vec2(UV.y * 2.2 - t * 0.8, seed)) - 0.5) * UV.y * 0.9;
		float x = UV.x + bend;
		float lick = grain(vec2(x * 3.2 + seed, UV.y * 2.6 - t + seed)) * 0.6 + grain(vec2(x * 6.5 - seed, UV.y * 5.0 - t * 1.6)) * 0.4;
		float shape = (1.0 - x * x) * smoothstep(0.0, 0.3, UV.y) * 0.95 - UV.y * UV.y * 0.95;
		float f = shape + (lick - 0.5) * 1.5 - 0.12;
		float w = fwidth(f);
		vec3 col = mix(low.rgb, mid.rgb, smoothstep(0.2, 0.2 + w + 0.04, f));
		col = mix(col, hot.rgb, smoothstep(0.55, 0.55 + w + 0.05, f));
		ALBEDO = col;
		ALPHA = smoothstep(0.1, 0.1 + w + 0.05, f) * strength * (1.0 - smoothstep(0.0, 0.5, now.w));
	}
}
