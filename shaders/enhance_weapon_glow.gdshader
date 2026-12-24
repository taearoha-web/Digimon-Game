shader_type spatial;
// The soft glow of an enhanced (+7 up) weapon (EnhanceWeaponFx): an additive overlay
// (material_overlay). The weapon shines in its own paint (painted: its vertex colours; a
// textured one takes a faint fill), a fresnel rim lights the silhouette in the outfit's
// colour; a slow breath and a light band sliding up the weapon. No script runs per frame.
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_hot.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.6, 0.85, 1.0);
uniform float fill = 0.04;
uniform float rim = 0.45;
uniform float rim_power = 2.4;
// Breath: relative swing and radians a second.
uniform float breath = 0.25;
uniform float speed = 1.6;
// The sliding band's strength (0 none).
uniform float shimmer = 0.0;
uniform float painted = 0.0;

varying float along;

void vertex() {
	along = VERTEX.y;
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float f = pow(1.0 - facing, rim_power);
	float b = 1.0 + breath * sin(TIME * speed);
	// Bands of light running the length of the weapon (from +7; brighter each step).
	float band = shimmer * pow(0.5 + 0.5 * sin(along * 6.0 - TIME * 3.4), 8.0);
	vec3 own = COLOR.rgb;
	own = max(mix(vec3(dot(own, vec3(0.3, 0.59, 0.11))), own, 1.35), vec3(0.0)) * (1.0 - 0.85 * smoothstep(0.25, 0.75, min(own.r, min(own.g, own.b))));
	vec3 inner = mix(tint * fill, own * fill * 5.0, painted);
	vec3 hot = e_hot(tint, 0.4);
	ALBEDO = (inner * 1.35 + mix(tint, hot, 0.5) * rim * f + mix(hot, own * 1.6, 0.35 * painted) * band * (0.4 + 0.6 * f)) * b;
	ALPHA = 1.0;
}
