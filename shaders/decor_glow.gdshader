shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Lit parts of the maps' decorations (DecorKit.Brush): flames, crystals, runes, lamps.
// COLOR.a says how steady the light is: 1 holds still, lower breathes deeper.

varying vec3 tint;
varying float beat;

void vertex() {
	tint = pow(COLOR.rgb, vec3(2.2));
	vec3 world = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + VERTEX * 0.2;
	float phase = world.x * 1.7 + world.z * 2.3;
	float wave = sin(TIME * 2.1 + phase) * 0.6 + sin(TIME * 5.3 + phase * 1.9) * 0.4;
	beat = 1.0 + wave * (1.0 - COLOR.a) * 0.6;
}

#ifdef SEE_HERO
#include "res://shaders/see_hero.gdshaderinc"
#endif

void fragment() {
#ifdef SEE_HERO
	if (hides_hero(VERTEX, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
#endif
	ALBEDO = tint * beat;
}
