// Jade and gold for the guardian dragon, its scales and its shields (มังกรขดพิทักษ์).
uniform vec4 ink : source_color = vec4(0.01, 0.13, 0.11, 1.0);
uniform vec4 deep : source_color = vec4(0.01, 0.27, 0.23, 1.0);
uniform vec4 jade : source_color = vec4(0.02, 0.56, 0.4, 1.0);
uniform vec4 mint : source_color = vec4(0.6, 0.96, 0.78, 1.0);
uniform vec4 bronze : source_color = vec4(0.62, 0.36, 0.06, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.7, 0.14, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.96, 0.72, 1.0);

vec3 metal(float light) {
	vec3 c = mix(bronze.rgb, gold.rgb, smoothstep(0.18, 0.5, light));
	return mix(c, pale.rgb, smoothstep(0.88, 1.02, light));
}

// A kite shield's face: u 0 on its edge .. 1 on its boss, w how much of u one pixel spans,
// light 0..1, pulse the light running through it. trim: 1 on the gold.
vec3 shield(float u, float w, float light, float pulse, out float trim) {
	float edge = 1.0 - smoothstep(0.24, 0.24 + w * 1.3, u);
	float groove = (1.0 - smoothstep(0.31, 0.31 + w * 1.4, u)) * (1.0 - edge);
	float inlay = 1.0 - smoothstep(0.02, 0.02 + w * 1.4, abs(u - 0.56));
	float boss = smoothstep(0.8 - w, 0.8 + w, u);
	vec3 col = mix(deep.rgb, jade.rgb, smoothstep(0.3, 0.55, light));
	col = mix(col, mint.rgb, smoothstep(0.72, 1.0, light) * 0.4 + pulse * 0.4);
	col = mix(col, ink.rgb, groove * 0.75);
	col = mix(col, metal(light), inlay * 0.55 * (1.0 - smoothstep(0.1, 0.25, w)));
	trim = max(edge, boss);
	return mix(col, metal(clamp(light * 0.9 + 0.08 + pulse * 0.3, 0.0, 1.0)), trim);
}
