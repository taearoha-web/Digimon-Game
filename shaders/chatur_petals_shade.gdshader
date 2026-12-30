shader_type spatial;
// The assassin's shade in พายุกลีบโลหิต (combat/chatur_ult/_blood_petals.gd): worn by copies
// of the figure's own meshes while the figure itself is hidden. Black with a blood-red rim; it
// is torn away along a rising line (way 1: what is above "line" still stands), or put
// together below it (way -1), the torn edge burning.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 ink : source_color = vec4(0.06, 0.012, 0.035, 1.0);
uniform vec4 blood : source_color = vec4(0.95, 0.06, 0.14, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.72, 0.6, 1.0);
uniform float line = -10.0;
uniform float way = 1.0;
// 0 .. 1: thinned out all over (a glimpse in the stream).
uniform float thin = 0.0;
varying vec3 v_world;
varying vec3 v_n;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1130, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 a = vec4(hash(i), hash(i + vec3(1.0, 0.0, 0.0)), hash(i + vec3(0.0, 1.0, 0.0)), hash(i + vec3(1.0, 1.0, 0.0)));
	vec4 b = vec4(hash(i + vec3(0.0, 0.0, 1.0)), hash(i + vec3(1.0, 0.0, 1.0)), hash(i + vec3(0.0, 1.0, 1.0)), hash(i + vec3(1.0)));
	vec4 c = mix(a, b, f.z);
	vec2 d = mix(c.xy, c.zw, f.y);
	return mix(d.x, d.y, f.x);
}

void fragment() {
	// Long in one direction: it tears into shapes like petals, not into dots.
	vec3 p = v_world + 40.0;
	float grain = noise(vec3(p.x + p.y * 0.6, p.y - p.x * 0.4, p.z) * vec3(6.0, 2.6, 6.0));
	float d = (v_world.y - line) * way + (grain - 0.5) * 0.45;
	if (d < 0.0 || grain < thin) {
		discard;
	}
	vec3 n = normalize(v_n);
	vec3 eye = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float rim = pow(1.0 - clamp(abs(dot(n, eye)), 0.0, 1.0), 2.0);
	vec3 col = mix(ink.rgb, blood.rgb, smoothstep(0.25, 0.75, rim) * 0.9);
	float torn = max(1.0 - smoothstep(0.03, 0.16, d), (1.0 - smoothstep(thin, thin + 0.08, grain)) * step(0.001, thin));
	ALBEDO = mix(col, mix(blood.rgb, hot.rgb, torn), torn);
}
