shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// The light in the town's four great gates and the lines of power on the ground of their
// square, all one mesh (Portals quarter). No texture, no angle worked out a pixel: the
// mesh brings its own polar coordinates.
//   COLOR  the gate's colour; alpha: 0 at its heart, 1 at its rim
//   UV.x   0 the tower's galaxy · 1 the raid's furnace · 2 the dungeon's well · 3 the
//          maze's spiral · 4 a line of power
//   UV2    a gate: how far out (in 2.4 m) and how far round (turns); a line: metres along
//          it and -1..1 across
varying flat int kind;
varying vec3 deep;
varying vec3 hot;
varying vec2 arms;
varying vec2 at;

void vertex() {
	kind = int(UV.x + 0.5);
	at = UV2;
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	float light = max(COLOR.r, max(COLOR.g, COLOR.b));
	deep = COLOR.rgb * COLOR.rgb * 0.34 / max(light, 0.1) + vec3(0.004, 0.002, 0.012);
	hot = mix(COLOR.rgb, vec3(1.0), 0.72);
	float far = log(UV2.x + 0.10);
	float t = TIME;
	if (kind == 0) {
		arms = vec2(UV2.y * 3.0 - far * 1.05 + t * 0.16, UV2.y * 5.0 - far * 2.1 + t * 0.10);
	} else if (kind == 1) {
		arms = vec2(UV2.y * 5.0 - far * 0.75 + t * 0.12, UV2.y * 7.0 + far * 1.2 + t * 0.21);
	} else if (kind == 2) {
		arms = vec2(UV2.y * 4.0 + far * 0.9 - t * 0.13, UV2.y * 3.0 - far * 1.6 - t * 0.09);
	} else {
		arms = vec2(UV2.y - UV2.x * 4.6 + t * 0.22, UV2.y * 6.0 - UV2.x * 2.0 + t * 0.08);
	}
}

float spark(vec2 p) {
	vec2 q = fract(p) - 0.5;
	float who = fract(sin(dot(floor(p), vec2(12.9898, 78.233))) * 43758.5453);
	return smoothstep(0.24, 0.02, length(q)) * step(0.80, who);
}

void fragment() {
	vec3 body = COLOR.rgb;
	if (kind == 4) {
		float beat = 0.5 + 0.5 * sin(at.x * 1.15 - TIME * 3.4);
		beat *= beat * beat;
		// Light in a carved channel: dark stone either side, white hot along the middle.
		float off = abs(at.y);
		vec3 c = mix(hot, body, smoothstep(0.05, 0.42 + 0.18 * beat, off) * (1.0 - 0.35 * beat));
		ALBEDO = mix(c, deep * 0.6 + vec3(0.035, 0.03, 0.07), smoothstep(0.58, 0.70, off));
	} else {
		float r = at.x;
		float big = 0.5 + 0.5 * sin(6.2832 * arms.x);
		float fine = 0.5 + 0.5 * sin(6.2832 * arms.y + 2.2 * big);
		float f = big * 0.68 + fine * 0.32;
		if (kind == 3) {
			f = smoothstep(0.18, 0.62, big) * 0.82 + fine * 0.16;
		}
		// Deep between the arms, the arms bright, their crests white hot; a burning heart
		// and a rim of light.
		vec3 c = mix(deep, body, smoothstep(0.22, 0.66, f));
		c = mix(c, hot, smoothstep(0.74, 0.98, f) * 0.85);
		float heart = exp(-r * r * 26.0);
		c = mix(c, vec3(1.0), heart * 0.92);
		c += body * 0.55 * exp(-r * r * 7.0);
		float rim = smoothstep(0.80 + 0.06 * fine, 1.0, COLOR.a);
		c = mix(c, hot, rim * 0.80);
		float dust = spark(vec2(at.y * 22.0 + floor(r * 7.0 + TIME * 0.5) * 0.37, r * 7.0 + TIME * 0.5));
		c = mix(c, vec3(1.0), dust * (1.0 - rim) * smoothstep(0.12, 0.3, r));
		ALBEDO = c;
	}
}
