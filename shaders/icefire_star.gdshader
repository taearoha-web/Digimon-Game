shader_type spatial;
// The falling fireball's heart (combat/chatur_ult/_ice_fire.gd): a burning star, dark broken
// crust over churning lava. Opaque; the flames round it are icefire_flame.
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float now = 0.0;
uniform vec4 crust : source_color = vec4(0.10, 0.025, 0.02, 1.0);
uniform vec4 ember : source_color = vec4(0.86, 0.14, 0.02, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.50, 0.06, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.92, 0.55, 1.0);
varying vec3 at;

void vertex() {
	at = NORMAL;
	// Rough: plates of crust stand out of it.
	float a = sin(at.x * 5.1 + now * 0.7) * sin(at.y * 4.3 + 1.7) * sin(at.z * 4.7 + now * 0.5);
	float b = sin(at.x * 11.0 + 2.0) * sin(at.y * 12.0) * sin(at.z * 10.0 + 0.6);
	VERTEX += NORMAL * (a * 0.10 + b * 0.05);
}

float layer(vec3 p, float s, vec2 run) {
	// Three flat looks at the grain, blended by the way the surface faces.
	vec3 w = pow(abs(at), vec3(4.0));
	w /= w.x + w.y + w.z;
	return texture(grain, p.zy * s + run).r * w.x + texture(grain, p.xz * s + run).r * w.y + texture(grain, p.xy * s + run).r * w.z;
}

void fragment() {
	vec3 p = at;
	float churn = texture(grain, p.xy * 0.35 + vec2(now * 0.10, -now * 0.07)).g;
	vec3 q = p + (churn - 0.5) * 0.22;
	float big = layer(q, 0.36, vec2(0.0, now * 0.02));
	float small = layer(q, 0.85, vec2(now * 0.03, 0.0));
	float beat = 0.5 + 0.5 * sin(now * 7.0 + churn * 9.0);
	float open = 1.0 - smoothstep(0.03, 0.22 + 0.06 * beat, big);
	float fine = 1.0 - smoothstep(0.02, 0.12, small);
	float heat = clamp(open + fine * 0.45 + smoothstep(0.62, 0.9, churn) * 0.35, 0.0, 1.0);
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, VIEW), 0.0, 1.0);
	float shade = 0.55 + 0.75 * smoothstep(0.1, 0.6, small);
	vec3 col = crust.rgb * shade;
	col = mix(col, ember.rgb, smoothstep(0.08, 0.4, heat));
	col = mix(col, hot.rgb, smoothstep(0.35, 0.7, heat));
	col = mix(col, core.rgb, smoothstep(0.72, 1.0, heat));
	// Its own flames light the rim.
	col = mix(col, hot.rgb, pow(1.0 - facing, 1.6) * 0.9);
	col = mix(col, core.rgb, pow(1.0 - facing, 4.0) * 0.8);
	ALBEDO = col;
}
