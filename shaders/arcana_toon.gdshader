shader_type spatial;
// Solid storybook pieces of the arcane classes' regular skills (combat/skill_art/_arcana.gd):
// vertex-coloured, two-tone toon light, a thin rim and an ink outline baked into the mesh as
// a shell (UV2.x < 0: only its far side is drawn), so a whole thicket, a wolf or a volley of
// blades is one draw with a dark edge that reads on bright grass.
// CUSTOM1.xyz is a piece's own foot: it pops up from there (pop), after its own delay
// (CUSTOM0.w), and shrinks back into it. COLOR.a runs 0..1 along a vine: it grows (draw)
// and withdraws from its root (wipe).
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;
#include "god_arcane.gdshaderinc"
uniform float pop = 0.0;
uniform float shrink = 1.0;
uniform float draw = 0.0;
uniform float hold = 0.0;
uniform float wipe = 0.2;
uniform float sway = 0.0;
uniform float lit = 0.0;
// Each piece drops in from this offset and lands fall_time after its own delay.
uniform vec3 fall = vec3(0.0);
uniform float fall_time = 0.0;
varying vec3 wn;
varying vec3 wp;
varying float emit;
varying float along;

void vertex() {
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	float lt = max(0.0, age - t0 - CUSTOM0.w);
	along = COLOR.a;
	emit = UV2.x;
	if (burst < 0.5) {
		vec3 foot = CUSTOM1.xyz;
		float s = 1.0;
		if (pop > 0.0) {
			float k = clamp(lt / pop, 0.0, 1.0) - 1.0;
			s = max(0.0, 1.0 + 2.7 * k * k * k + 1.7 * k * k);
		}
		if (draw > 0.0) {
			s *= smoothstep(0.0, 0.22, lt / draw * 1.22 - COLOR.a);
			if (hold > 0.0) s *= smoothstep(0.0, 0.22, COLOR.a * 1.0 + 0.22 - (lt - hold) / wipe * 1.22);
		}
		s *= mix(1.0, smoothstep(0.0, 1.0, fade), shrink);
		v = foot + (v - foot) * s;
		v.x += sin(age * 5.0 + v.y * 2.0 + foot.x) * sway * v.y;
		if (fall_time > 0.0) {
			float d = clamp(lt / fall_time, 0.0, 1.0);
			v += fall * (1.0 - d * d);
			v = mix(foot, v, step(0.001, lt));
		}
		god_move(v, n, vec4(COLOR.rgb, foot.x), UV2, vec4(0.0), vec4(0.0));
	} else {
		god_move(v, n, COLOR, UV2, CUSTOM0, CUSTOM1);
	}
	VERTEX = v;
	NORMAL = n;
	wn = normalize((MODEL_MATRIX * vec4(n, 0.0)).xyz);
	wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
}

void fragment() {
	if (emit < -0.5) {
		// The ink shell: its near side would cover the piece.
		if (FRONT_FACING) discard;
		ALBEDO = COLOR.rgb;
	} else {
		vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
		vec3 n = normalize(wn);
		// A leaf is lit on whichever face is seen, and never goes quite dark.
		n = dot(n, v) < 0.0 ? -n : n;
		ALBEDO = god_toon(COLOR.rgb, n, v, max(emit, max(lit, 0.22)));
	}
}
