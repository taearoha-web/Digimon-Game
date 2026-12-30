shader_type spatial;
// The wall over the team in มังกรขดพิทักษ์'s first seconds: a dome of six-sided jade plates,
// each a leaf of its own (CUSTOM0: its middle on the unit dome, its seed). Clear where one
// looks through it, drawn at its edges; a blow lights the plates round where it lands.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "chatur_coil_paint.gdshaderinc"
uniform float clock = 0.0;
// 0 not there .. 1 closed at the top; and how far it has flown apart at its end.
uniform float rise = 1.0;
uniform float gone = 0.0;
// The last blows: the way to them from the middle, w how long ago (s).
uniform vec4 hits[6];
varying float hurt;
varying float shimmer;

void vertex() {
	vec3 c = CUSTOM0.xyz;
	float seed = CUSTOM0.w;
	float grow = smoothstep(c.y * 0.8, c.y * 0.8 + 0.2, rise);
	hurt = 0.0;
	for (int i = 0; i < 6; i++) {
		float away = acos(clamp(dot(c, normalize(hits[i].xyz + vec3(0.0, 0.0001, 0.0))), -1.0, 1.0));
		float ring = 1.0 - smoothstep(0.0, 0.3, abs(away - hits[i].w * 1.7));
		hurt = max(hurt, max(ring, 1.0 - smoothstep(0.1, 0.34, away)) * (1.0 - smoothstep(0.1, 0.55, hits[i].w)));
	}
	shimmer = pow(0.5 + 0.5 * sin(c.y * 7.0 - clock * 3.0 + seed * 1.6), 6.0);
	VERTEX = c + (VERTEX - c) * grow * (1.0 - gone * 0.7);
	VERTEX *= 1.0 + gone * (0.25 + 0.35 * seed) - hurt * 0.025;
}

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float rim = pow(1.0 - facing, 1.6);
	float w = max(fwidth(UV.x), 0.0001);
	float edge = 1.0 - smoothstep(0.13, 0.13 + w * 1.5, UV.x);
	float inner = 1.0 - smoothstep(0.03, 0.03 + w * 1.5, abs(UV.x - 0.3));
	vec3 col = mix(jade.rgb, mint.rgb, 0.35 + 0.4 * shimmer);
	col = mix(col, mix(gold.rgb, pale.rgb, 0.3), edge);
	col = mix(col, pale.rgb, hurt * 0.75);
	float a = 0.1 + rim * 0.22 + edge * (0.42 + rim * 0.35) + inner * (0.16 + 0.16 * rim) + shimmer * 0.12 + hurt * 0.5;
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 0.85) * (1.0 - gone);
}
