shader_type spatial;
// The aura that follows a worn piece's own outline (AuraLook.hull): an overlay pass drawn on
// the inside faces of the piece, a little bigger and pushed behind the hero, so only what
// stands out past the silhouette shows. The cloth, the metal and the face keep their colours.
//   style 1  a clean bright line of light, a glint running along it
//   style 2  licking flames, reaching upwards
//   style 3  a silk edge whose colour flows between two hues
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_front, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0);
uniform vec4 second : source_color = vec4(1.0);
uniform float style = 1.0;
// Metres it stands out.
uniform float size = 0.03;
uniform float strength = 1.0;
uniform float push = 0.35;
// A flat pair of wings has no side to swell: it grows from [root] (its own space) instead.
uniform vec3 root = vec3(0.0);
uniform float grow = 0.0;

varying vec3 v_w;
varying float v_out;

void vertex() {
	vec3 at = VERTEX + (VERTEX - root) * grow;
	vec3 w = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
	vec3 v = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	vec3 n = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	float s = size;
	v_out = 1.0;
	if (style > 1.5 && style < 2.5) {
		float lick = g_noise(vec2(w.x * 7.0 + w.z * 5.0, w.y * 4.0 - TIME * 3.4));
		s *= 0.45 + 0.9 * lick;
		v += up * size * 2.4 * lick * lick * smoothstep(-0.5, 0.6, dot(n, up));
		v_out = lick;
	}
	v.xy += normalize(n.xy + vec2(0.0001)) * s * smoothstep(0.0, 0.35, length(n.xy));
	vec4 c = PROJECTION_MATRIX * vec4(v, 1.0);
	vec4 b = PROJECTION_MATRIX * vec4(v * (1.0 + push / length(v)), 1.0);
	c.z = b.z / b.w * c.w;
	POSITION = c;
	v_w = w;
}

void fragment() {
	float t = TIME;
	vec3 tone;
	float a;
	if (style < 1.5) {
		float run = pow(0.5 + 0.5 * sin(v_w.y * 3.4 + v_w.x * 1.6 - t * 2.4), 12.0);
		tone = mix(color.rgb, vec3(1.0), 0.3 + 0.6 * run);
		a = 0.8 + 0.2 * run;
	} else if (style < 2.5) {
		float f = g_noise(vec2(v_w.x * 9.0 + v_w.z * 7.0, v_w.y * 5.0 - t * 4.2));
		tone = mix(color.rgb, second.rgb, smoothstep(0.42, 0.62, f));
		tone = mix(tone, vec3(1.0), 0.25 * smoothstep(0.7, 0.8, f));
		a = 0.72 + 0.28 * f;
	} else {
		float f = 0.5 + 0.5 * sin(v_w.y * 3.0 + v_w.x * 2.2 - t * 1.3);
		tone = mix(color.rgb, second.rgb, f);
		tone = mix(tone, vec3(1.0), 0.28);
		a = 0.62;
	}
	a *= strength;
	ALBEDO = tone * a;
	ALPHA = a * 0.9;
}
