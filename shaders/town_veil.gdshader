shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// What is seen through in the town's sky (TownSky), one mesh, back to front: a rainbow,
// painted clouds that drift round, the islands' waterfalls and their mist. Lit like the land,
// so the evening colours it and the night puts it out.
//   UV2.x 0 cloud (UV in the sheet) · 1 waterfall (UV.x across, UV.y metres down, COLOR.a
//   fades it) · 2 mist (UV from its middle) · 3 rainbow (UV.y across the band) · 4 haze
//   UV2.y below 1: hangs on the island that bobs with that number (town_sky)
#include "res://shaders/town_far.gdshaderinc"

// 0 by day, 1 at night (TownSky): the clouds darken, the rainbow and the haze go.
uniform float night = 0.0;
uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_disable;

varying flat int kind;
varying float veil;

void vertex() {
	kind = int(UV2.x + 0.5);
	veil = COLOR.a;
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	if (kind == 0) {
		float a = TIME * 0.0016;
		VERTEX.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xz;
	} else if (UV2.y < 0.99) {
		VERTEX.y += sin(TIME * 0.45 + UV2.y * 40.0) * 0.8;
	}
	VERTEX = bring_near(VERTEX, CAMERA_POSITION_WORLD, PROJECTION_MATRIX);
}

void fragment() {
	vec3 c = COLOR.rgb;
	float a = veil;
	float own = 0.22;
	if (kind == 0) {
		// (A step softer than painted: they are far away.)
		vec4 t = texture(clouds, UV, 1.0);
		// Blue-lilac folds, warm white tops, light caught along the edges.
		c *= mix(t.rgb * vec3(0.88, 0.96, 1.06), vec3(1.10, 1.06, 1.0), max(smoothstep(0.62, 1.0, t.r), 0.8 - 0.8 * smoothstep(0.55, 0.97, t.a)));
		own = 0.42;
		a *= smoothstep(0.02, 0.96, t.a);
	} else if (kind == 1) {
		float lane = floor(UV.x * 7.0);
		float h = fract(sin(lane * 91.7 + 3.1) * 43758.5453);
		float run = fract(UV.y * (0.10 + h * 0.07) - TIME * (0.38 + h * 0.25) + h);
		float streak = smoothstep(0.0, 0.25, run) * (1.0 - smoothstep(0.25, 1.0, run));
		float rim = 1.0 - pow(abs(UV.x * 2.0 - 1.0), 3.0);
		c = mix(c, vec3(1.0), 0.25 + streak * 0.75);
		a *= rim * (0.55 + 0.45 * streak);
	} else if (kind == 2) {
		float d = max(0.0, 1.0 - length(UV));
		a *= d * d * (3.0 - 2.0 * d);
	} else if (kind == 3) {
		float s = clamp(UV.y, 0.0, 1.0);
		vec3 band = clamp(vec3(abs(s * 5.0 - 0.9) , 2.0 - abs(s * 5.0 - 2.4), 2.1 - abs(s * 5.0 - 4.4)), vec3(0.0), vec3(1.0));
		band.r = clamp(2.2 - s * 4.2, 0.0, 1.0) + clamp(s * 5.0 - 4.3, 0.0, 0.5);
		c = mix(vec3(1.0), band, 0.62);
		a *= smoothstep(0.0, 0.2, s) * (1.0 - smoothstep(0.8, 1.0, s));
	}
	if (kind > 2) {
		a *= 1.0 - night * (kind == 3 ? 1.0 : 0.88);
	}
	c *= mix(vec3(1.0), vec3(0.20, 0.25, 0.42), night);
	// Lit as if it all looked up, from whichever side it is seen.
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ALBEDO = c;
	EMISSION = c * own;
	ALPHA = clamp(a, 0.0, 1.0);
	ROUGHNESS = 1.0;
}
