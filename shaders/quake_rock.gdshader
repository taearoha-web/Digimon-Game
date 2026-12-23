shader_type spatial;
// The solid pieces of combat/ascend_ult/_quake_kit.gd: lava-cracked rock (spires, broken
// plates, boulders) and dark crystal blades with thin gold edges. One mesh and one draw a
// burst; each piece rises, flies, lands and sinks here. Opaque and unshaded with a fixed
// light from the camera's upper left (the kit turns the burst to the camera), so it reads
// the same on a noon meadow and at night.
//   UV       the crust's pattern          UV2    x height along the piece, y how much it
//   COLOR    the stone's own colour              glows by itself (0..1); 2 and up: crystal
//   CUSTOM0  the piece's foot / centre, w its delay
//   CUSTOM1  w 0: xyz the way it stands (its length); w > 0: xyz its speed, w its spin
//   CUSTOM2  metres to the face's three drawn edges, w a random number of the piece
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
#include "res://shaders/quake_move.gdshaderinc"
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
// How hot the lava starts, and the share of the life at which it has gone black.
uniform float heat = 1.0;
uniform float cold_at = 0.85;
uniform vec3 edge_color : source_color = vec3(1.0, 0.8, 0.36);
uniform float edge_width = 0.035;
varying vec3 v_n;
varying vec3 v_tint;
varying vec3 v_edge;
varying vec2 v_piece;

void vertex() {
	float lt = age - CUSTOM0.w;
	// Each a little earlier or later, all of them down at the end.
	float gone = smoothstep(life - leave, life - 0.02, age + CUSTOM2.w * leave * 0.45);
	gone *= gone;
	vec3 at = CUSTOM0.xyz;
	vec3 n = NORMAL;
	vec3 mid = NODE_POSITION_WORLD;
	if (CUSTOM1.w <= 0.0) {
		// Rooted: it shoots up along its own axis, a little too far, and settles.
		float p = clamp(lt / 0.24, 0.0, 1.0);
		float up = 1.0 - pow(1.0 - p, 3.0) + sin(p * 3.14159) * 0.1 * p;
		vec3 foot = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
		up *= quake_clear(foot, mid, CAMERA_POSITION_WORLD) * (1.0 - gone);
		vec3 off = VERTEX - at;
		vec3 axis = normalize(CUSTOM1.xyz);
		vec3 wide = off - axis * dot(off, axis);
		VERTEX = at + off - wide * 0.35 * (1.0 - min(up, 1.0)) - CUSTOM1.xyz * (1.0 - up) * 1.08;
	} else {
		vec4 f = quake_fly(at, CUSTOM1.xyz, max(lt, 0.0), 0.12);
		// It tumbles forward, over the axis across its flight.
		vec3 axis = normalize(vec3(CUSTOM1.z, 0.15 + 0.5 * CUSTOM2.w, -CUSTOM1.x) + vec3(0.001));
		float a = CUSTOM1.w * f.w + CUSTOM2.w * 6.0;
		float c = cos(a);
		float s = sin(a);
		vec3 off = VERTEX - at;
		off = off * c + cross(axis, off) * s + axis * dot(axis, off) * (1.0 - c);
		n = n * c + cross(axis, n) * s + axis * dot(axis, n) * (1.0 - c);
		vec3 lens = CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(f.xyz, 1.0)).xyz;
		float size = step(0.0, lt) * smoothstep(0.0, 0.06, lt) * smoothstep(1.2, 3.2, length(lens));
		VERTEX = f.xyz + off * size - vec3(0.0, gone * 1.6, 0.0);
	}
	v_n = n;
	v_tint = quake_lin(COLOR.rgb);
	v_edge = CUSTOM2.xyz;
	v_piece = vec2(CUSTOM2.w, lt);
}

vec3 lava(float x) {
	vec3 c = mix(vec3(0.02, 0.006, 0.006), vec3(0.42, 0.03, 0.006), smoothstep(0.05, 0.32, x));
	c = mix(c, vec3(1.0, 0.16, 0.012), smoothstep(0.26, 0.58, x));
	c = mix(c, vec3(1.0, 0.56, 0.08), smoothstep(0.52, 0.8, x));
	return mix(c, vec3(1.0, 0.92, 0.55), smoothstep(0.78, 1.0, x));
}

void fragment() {
	vec3 n = normalize(v_n);
	float d = dot(n, vec3(-0.52, 0.66, 0.54)) * 0.5 + 0.5;
	float edge = min(v_edge.x, min(v_edge.y, v_edge.z));
	float px = fwidth(edge);
	vec3 col;
	if (UV2.y < 1.5) {
		// Rock: three flat tones, its worn edges a little paler.
		float band = 0.5 + smoothstep(0.42, 0.5, d) * 0.45 + smoothstep(0.7, 0.78, d) * 0.65;
		vec4 tex = texture(grain, UV);
		col = v_tint * band * (0.82 + 0.36 * tex.r);
		float worn = 1.0 - smoothstep(0.02, 0.05 + px, edge);
		col += v_tint * worn * 0.55 * smoothstep(0.3, 0.7, d);
		// The lava in its cracks: white-gold at first, then orange, red and black; the foot
		// and the inside stay hot longest.
		float warm = heat * (1.0 - smoothstep(0.1, cold_at, age / life + (v_piece.x - 0.5) * 0.16));
		float inner = clamp(UV2.y, 0.0, 1.0);
		// Not everywhere alike: veins and patches, not a net.
		float vein = smoothstep(0.32, 0.62, texture(grain, UV * 0.37 + vec2(v_piece.x)).r);
		float here = warm * mix(1.0, 0.4, UV2.x) * (0.3 + 0.75 * vein);
		float wide = mix(0.02, 0.27, here);
		float crack = 1.0 - smoothstep(wide * 0.3, wide + 0.02, tex.g);
		float halo = (1.0 - smoothstep(0.0, 0.75, tex.g)) * here;
		col = mix(col, vec3(0.012, 0.008, 0.008), (1.0 - smoothstep(0.02, 0.12, tex.g)) * 0.7);
		col += vec3(1.0, 0.2, 0.03) * halo * 0.3;
		col = mix(col, lava(clamp(here * 1.25, 0.0, 1.0)), crack * smoothstep(0.02, 0.2, here));
		// Its glowing inside: molten, with a crust that closes over it.
		float melt = clamp(warm * (1.18 - 0.3 * UV2.x) - tex.g * 0.34 * (1.0 - warm * 0.4), 0.0, 1.0);
		col = mix(col, lava(melt), smoothstep(0.08, 0.75, inner) * smoothstep(0.04, 0.25, melt));
		// Light from the hot ground on its foot.
		col += vec3(1.0, 0.27, 0.04) * warm * pow(max(1.0 - UV2.x, 0.0), 3.0) * 0.3 * (0.4 + 0.6 * (1.0 - d));
	} else {
		// Crystal: smoky, near black at the foot, amber where the tip lets light through.
		float glint = texture(grain, UV).r;
		float band = 0.5 + smoothstep(0.4, 0.46, d) * 0.45 + smoothstep(0.66, 0.72, d) * 0.75;
		vec3 deep = v_tint * band;
		vec3 amber = vec3(0.34, 0.13, 0.03) * (0.45 + 0.8 * d);
		col = mix(deep, amber, smoothstep(0.25, 1.0, UV2.x) * 0.75);
		col *= 0.75 + 0.5 * smoothstep(0.35, 0.65, glint);
		// A slanting sheen on the lit faces.
		float sheen = 1.0 - smoothstep(0.07, 0.11, abs(fract(UV.x * 0.55 + UV.y * 0.45) - 0.5));
		col += vec3(1.0, 0.72, 0.36) * sheen * smoothstep(0.55, 0.8, d) * 0.1;
		float fresh = exp(-max(v_piece.y, 0.0) * 3.2);
		float line = 1.0 - smoothstep(edge_width, edge_width + max(px * 1.2, 0.006), edge - px * 0.35);
		float soft = exp(-edge * 7.0);
		col += edge_color * soft * (0.16 + 0.9 * fresh);
		col = mix(col, mix(edge_color, vec3(1.0, 0.95, 0.75), 0.25 + 0.6 * fresh), line * (0.55 + 0.45 * UV2.x));
	}
	ALBEDO = col;
}
