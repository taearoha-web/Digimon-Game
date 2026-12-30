// The four elements of the Lancer's war god, one palette for everything they draw:
// 0 fire, 1 ice, 2 lightning, 3 light, 4 the armour's gold.
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 el_edge(int e) {
	return e == 0 ? vec3(0.62, 0.02, 0.0) : (e == 1 ? vec3(0.02, 0.24, 0.72) : (e == 2 ? vec3(0.13, 0.02, 0.58) : (e == 3 ? vec3(0.86, 0.36, 0.02) : vec3(0.6, 0.22, 0.01))));
}

vec3 el_mid(int e) {
	return e == 0 ? vec3(1.0, 0.25, 0.01) : (e == 1 ? vec3(0.2, 0.7, 1.0) : (e == 2 ? vec3(0.42, 0.14, 1.0) : (e == 3 ? vec3(1.0, 0.76, 0.16) : vec3(1.0, 0.56, 0.05))));
}

vec3 el_core(int e) {
	return e == 0 ? vec3(1.0, 0.82, 0.25) : (e == 1 ? vec3(0.86, 0.98, 1.0) : (e == 2 ? vec3(0.94, 0.86, 1.0) : (e == 3 ? vec3(1.0, 0.98, 0.84) : vec3(1.0, 0.9, 0.5))));
}

// Heat 0..1 to colour, in clear steps like a cartoon's.
vec3 el_ramp(int e, float h) {
	vec3 c = mix(el_edge(e), el_mid(e), smoothstep(0.22, 0.34, h));
	return mix(c, el_core(e), smoothstep(0.62, 0.76, h));
}
