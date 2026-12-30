shader_type spatial;
// The sword feathers the phoenix sheds (combat/chatur_ult/_phoenix_stage.gd), many in one draw:
// ground steel as its wings' primaries are, a golden guard shaped as two small wings, a quill's
// vane for a grip. INSTANCE_CUSTOM: x how much has burnt away, y how hot it glows, z its seed.
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
#include "phoenix_heat.gdshaderinc"
uniform float clock = 0.0;
varying flat vec3 own;
varying flat float part;
varying vec3 where;

void vertex() {
	own = INSTANCE_CUSTOM.xyz;
	part = floor(COLOR.g * 16.0 + 0.5);
	where = VERTEX;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 sun = normalize((VIEW_MATRIX * vec4(0.3, 0.85, 0.35, 0.0)).xyz);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.4, 0.47, lit) * 0.6 + smoothstep(0.76, 0.83, lit) * 0.4;
	float w = max(fwidth(UV.x), 0.0001);
	float thin = clamp(0.16 / w, 0.0, 1.0);
	vec3 col;
	float edge;
	if (part < 0.5) {
		// The blade: UV.x 0 on its edges and 1 on its ridge, UV.y from the guard to the tip.
		edge = (1.0 - smoothstep(0.12, 0.12 + w * 1.2, UV.x - w * 0.8)) * thin;
		float ridge = smoothstep(0.9 - w, 0.97 - w * 0.3, UV.x) * thin * 0.75;
		float run = smoothstep(0.86, 1.0, sin(UV.y * 4.5 - clock * 7.0 + own.z * 9.0));
		float t = mix(0.34, 0.84, COLOR.a) + UV.y * 0.14 + (band - 0.5) * 0.12 + run * 0.14 - (1.0 - smoothstep(0.0, 0.16, UV.y)) * 0.16;
		col = heat(clamp(t + own.y * 0.3, 0.05, 1.0));
		col = mix(col, mix(gold.rgb, pale.rgb, 0.5), COLOR.a * smoothstep(0.5, 1.0, UV.y) * 0.4);
		col = mix(col, mix(gold.rgb, pale.rgb, 0.5 + 0.5 * UV.y), ridge);
	} else if (part < 1.5) {
		// Gold.
		col = mix(scarlet.rgb * 0.7, flame.rgb, smoothstep(0.0, 0.5, band + UV.y * 0.3));
		col = mix(col, gold.rgb, smoothstep(0.4, 1.0, band * 0.5 + UV.y * 0.5) * 0.7);
		edge = 0.0;
	} else {
		// The quill's vane.
		edge = (1.0 - smoothstep(0.1, 0.1 + w * 1.2, UV.x - w * 0.8)) * thin;
		col = heat(clamp(0.42 + UV.y * 0.4 + (band - 0.45) * 0.3 + own.y * 0.3, 0.05, 1.0));
	}
	col = mix(col, mix(gold.rgb, pale.rgb, 0.45 + 0.4 * band), edge);
	col = mix(col, pale.rgb, clamp(own.y - 0.6, 0.0, 1.0) * 0.7);
	float a = 1.0;
	if (own.x > 0.0) {
		// It goes out from the hilt down, embers eating the steel.
		float left = grain(where.xy * 5.0 + own.z * 7.0) * 0.5 + (1.0 - where.y / 3.6) * 0.62 - own.x * 1.2 + 0.08;
		col = mix(col, flame.rgb, 1.0 - smoothstep(0.1, 0.2, left));
		col = mix(col, mix(gold.rgb, pale.rgb, 0.5), 1.0 - smoothstep(0.02, 0.08, left));
		a = smoothstep(-0.02, 0.02, left);
	}
	if (a < 0.03) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
