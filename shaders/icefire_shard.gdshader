shader_type spatial;
// The mountain in pieces (combat/chatur_ult/_ice_fire.gd): one MultiMesh of cut ice, thrown,
// tumbled, landed and melted here in the vertex shader. Each piece is lit orange on the side
// of the blast, blue on the other. INSTANCE_CUSTOM: its throw (m/s), its seed.
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "see_hero.gdshaderinc"
uniform float now = 0.0;
uniform float show = 1.0;
uniform float burst = 99.0;
// Where the fire struck (world).
uniform vec3 blast = vec3(0.0);
uniform vec4 deep : source_color = vec4(0.02, 0.17, 0.52, 1.0);
uniform vec4 blue : source_color = vec4(0.16, 0.56, 0.96, 1.0);
uniform vec4 pale : source_color = vec4(0.74, 0.95, 1.0, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.38, 0.04, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.84, 0.42, 1.0);
varying vec3 wp;
varying vec3 edges;
varying flat float warmth;

const float G = 15.0;

mat3 turn(vec3 a, float r) {
	float s = sin(r);
	float c = cos(r);
	float o = 1.0 - c;
	return mat3(vec3(o * a.x * a.x + c, o * a.x * a.y + a.z * s, o * a.z * a.x - a.y * s),
			vec3(o * a.x * a.y - a.z * s, o * a.y * a.y + c, o * a.y * a.z + a.x * s),
			vec3(o * a.z * a.x + a.y * s, o * a.y * a.z - a.x * s, o * a.z * a.z + c));
}

void vertex() {
	vec3 thrown = INSTANCE_CUSTOM.xyz;
	float seed = INSTANCE_CUSTOM.w;
	float t = max(now - burst, 0.0);
	vec3 from = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[1].xyz);
	float floor_y = blast.y + size * 0.22;
	float drop = max(from.y - floor_y, 0.0);
	float land = (thrown.y + sqrt(max(thrown.y * thrown.y + 2.0 * G * drop, 0.0))) / G;
	float air = min(t, land);
	// The air holds the flight a little: fast out of the blast, slower after.
	float run = (1.0 - exp(-air * 1.5)) / 1.5;
	vec3 at = from + vec3(thrown.x, 0.0, thrown.z) * run;
	at.y = max(from.y + thrown.y * air - 0.5 * G * air * air, floor_y);
	float rest = t - land;
	at += vec3(thrown.x, 0.0, thrown.z) * 0.10 * (1.0 - exp(-max(rest, 0.0) * 6.0)) * exp(-land * 1.5);
	float melt = 1.0 - smoothstep(0.35 + 0.7 * fract(seed * 7.3), 1.2 + 0.9 * fract(seed * 7.3), rest);
	vec3 axis = normalize(vec3(sin(seed * 61.0), cos(seed * 47.0), sin(seed * 83.0 + 1.0)) + 0.001);
	mat3 spin = turn(axis, seed * 20.0 + air * (4.0 + 8.0 * fract(seed * 3.7)));
	vec3 v = spin * (mat3(MODEL_MATRIX) * VERTEX);
	v.y *= mix(0.35, 1.0, melt);
	v *= now < burst ? 0.0 : sqrt(melt);
	at.y -= (1.0 - melt) * size * 0.25;
	wp = at + v;
	VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	edges = vec3(UV, UV2.x);
	warmth = exp(-t * 0.9);
}

void fragment() {
	if (hides_hero(VERTEX, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	n *= sign(dot(n, VIEW) + 0.0001);
	mat3 back = mat3(INV_VIEW_MATRIX);
	vec3 wn = normalize(back * n);
	vec3 wv = normalize(back * VIEW);
	float rim = pow(1.0 - clamp(dot(wn, wv), 0.0, 1.0), 2.0);
	float lo = min(edges.x, min(edges.y, edges.z));
	vec3 px = max(fwidth(edges), vec3(0.0001));
	vec3 l3 = smoothstep(px * 0.4, px * 1.7, edges);
	float line = 1.0 - min(l3.x, min(l3.y, l3.z));
	vec3 sun = normalize(vec3(-0.35, 0.8, 0.48));
	float lit = dot(wn, sun) * 0.5 + 0.5;
	vec3 col = mix(deep.rgb, blue.rgb, smoothstep(0.2, 0.85, lit));
	col = mix(col, pale.rgb, smoothstep(0.75, 1.0, lit) * 0.6 + rim * 0.35 + (1.0 - smoothstep(0.0, 0.2, lo)) * 0.2);
	vec3 to = normalize(blast + vec3(0.0, 1.6, 0.0) - wp);
	float face = smoothstep(-0.02, 0.3, dot(wn, to));
	vec3 fire = mix(hot.rgb, core.rgb, smoothstep(0.5, 1.0, dot(wn, to)) * (0.3 + 0.6 * warmth));
	col = mix(col, fire, face * clamp(0.45 + 0.6 * warmth, 0.0, 1.0));
	line *= 1.0 - smoothstep(0.05, 0.2, min(px.x, min(px.y, px.z))) * 0.8;
	col = mix(col, mix(vec3(1.0), core.rgb, face), line * 0.6);
	ALBEDO = col;
	ALPHA = mix(0.84, 1.0, max(line, max(rim, face))) * show;
}
