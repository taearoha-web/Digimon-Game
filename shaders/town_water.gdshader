shader_type spatial;
render_mode diffuse_toon, specular_disabled, cull_disabled;
// The town's still water, falls and foam (WildKit.water): no textures, no reading of the screen.
//   COLOR  the water's own colour there (shallow to deep), its alpha how much it shines by itself
//   UV.x   0 a lake or pool · 1 falling water (UV2: metres across, metres down) · 2 churned foam
//   UV.y   metres to the shore (lake), 0..1 toward the edge (foam)
varying vec2 place;
varying vec2 run;
varying flat int kind;
varying float far;

void vertex() {
	kind = int(UV.x + 0.5);
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	place = at.xz;
	run = UV2;
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	far = smoothstep(18.0, 70.0, distance(at, CAMERA_POSITION_WORLD));
}

float cell(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// Bright lines between soft cells that wander: light on the floor of a shallow lake.
float web(vec2 p, float t) {
	float a = sin(p.x * 1.7 + 1.4 * sin(p.y * 1.1 + t * 0.7) + t * 0.5);
	float b = sin(p.y * 1.9 + 1.3 * sin(p.x * 1.3 - t * 0.6) - t * 0.4);
	return 1.0 - 0.5 * abs(a + b);
}

void fragment() {
	vec3 water = COLOR.rgb;
	float own = COLOR.a;
	vec3 shine = vec3(0.0);
	if (kind == 0) {
		float shore = UV.y;
		float near = web(place * 0.62, TIME);
		float wide = web(place.yx * 0.27 + 7.0, TIME * 0.8);
		float lines = smoothstep(0.80, 0.97, near * (0.72 + 0.32 * wide)) * (1.0 - far * 0.75);
		float shallow = 1.0 - smoothstep(0.4, 5.5, shore);
		// Broad slow bands of lighter water, then the net of light, stronger where it is shallow.
		water *= 0.90 + 0.26 * smoothstep(0.35, 0.75, wide);
		water = mix(water, water * 1.35 + vec3(0.05, 0.10, 0.10), lines * (0.35 + 0.65 * shallow));
		// The sky lies on the water toward the horizon.
		float flat_look = 1.0 - clamp(dot(normalize(VIEW), NORMAL), 0.0, 1.0);
		water = mix(water, vec3(0.62, 0.86, 1.0), 0.55 * flat_look * flat_look * flat_look * flat_look);
		// Foam: a line that breathes on the shore and a thinner one drawing away from it.
		float edge = shore + 0.10 * sin(place.x * 2.3 + TIME * 0.7) + 0.10 * sin(place.y * 2.9 - TIME * 0.6);
		float breath = fract(TIME * 0.13 + 0.09 * sin(place.x * 0.8 + place.y * 0.6));
		float foam = 1.0 - smoothstep(0.16, 0.30, edge);
		foam = max(foam, (1.0 - smoothstep(0.03, 0.09, abs(edge - 0.35 - 0.95 * breath))) * (1.0 - breath) * 0.8);
		water = mix(water, vec3(0.90, 0.98, 1.0), foam);
		// Little stars that open and close on the ripples.
		vec2 q = place * 0.85;
		vec2 id = floor(q);
		vec2 f = abs(fract(q) - 0.5 - 0.3 * (vec2(cell(id + 3.1), cell(id + 8.7)) - 0.5));
		float beat = sin(TIME * (0.7 + 0.8 * cell(id)) + 40.0 * cell(id + 1.7));
		float size = 0.40 * smoothstep(0.55, 1.0, beat);
		float star = 1.0 - smoothstep(0.7, 1.0, (sqrt(f.x) + sqrt(f.y)) / max(sqrt(size), 0.001));
		star *= step(0.02, size) * (1.0 - far);
		shine = vec3(0.85, 0.95, 1.0) * star + water * lines * 0.25;
	} else if (kind == 1) {
		float lane = floor(run.x * 4.5);
		float speed = 1.1 + 0.6 * cell(vec2(lane, 2.0));
		float dash = fract(run.y * 0.42 - TIME * speed + cell(vec2(lane, 5.0)));
		float side = abs(fract(run.x * 4.5) - 0.5);
		float streak = smoothstep(0.35, 0.6, dash) * (1.0 - smoothstep(0.85, 1.0, dash)) * (1.0 - smoothstep(0.25, 0.48, side));
		float bands = 0.5 + 0.5 * sin(run.x * 5.0 + 2.0 * sin(run.y * 0.8 - TIME * 2.2));
		water = mix(water * (0.86 + 0.24 * bands), vec3(0.94, 0.99, 1.0), max(streak * 0.85, UV.y));
	} else {
		float a = web(place * 1.9, TIME * 2.4);
		float solid = smoothstep(UV.y * 1.05 - 0.12, UV.y * 1.05 + 0.02, a);
		if (solid < 0.5) {
			discard;
		}
		water = mix(water, vec3(0.95, 1.0, 1.0), 0.75);
	}
	ALBEDO = water;
	EMISSION = water * (0.16 + own) + shine * (0.45 + own);
	ROUGHNESS = 1.0;
}
