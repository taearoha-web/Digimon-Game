// The way the thousand butterflies fly (combat/chatur_ult/_butterfly_stage.gd): round the
// field, in from the caster's wings, closing on the foes. The butterflies and the band of
// light they trail read the same path, so they are one river. World space.
uniform vec3 heart = vec3(0.0);
uniform float round_ = 5.0;
// The angle it enters at (about Y, 0 = +Z), which way it turns, and how far round its head
// has come (radians; its tail is lag behind).
uniform float entry = 0.0;
uniform float way = 1.0;
uniform float head = -2.0;
uniform float age = 0.0;
uniform float lag = 4.4;
// How far the ring has drawn in.
uniform float drawn = 0.0;

// Its colour runs from teal at the head to rose at the tail.
float hue_at(float behind) {
	return 0.06 + 0.72 * behind;
}


vec3 river_at(float a) {
	float ang = entry + way * a;
	float r = round_ * (1.1 - 0.12 * smoothstep(0.0, 6.0, a) - drawn + 0.05 * sin(a * 2.0 + 0.6));
	return heart + vec3(sin(ang) * r, 1.25 + 0.5 * sin(a * 2.0 + 2.4) + 0.2 * sin(a * 3.0 - age * 4.0), cos(ang) * r);
}

// The place a radians round, the way it runs there, and how the ribbon lies across it.
vec3 river(float a, out vec3 dir, out vec3 across) {
	vec3 p = river_at(a);
	dir = normalize(river_at(a + 0.05) - p);
	vec3 out_ = normalize(vec3(p.x - heart.x, 0.0, p.z - heart.z));
	float roll = 0.45 + 0.5 * sin(a * 1.5 - age * 1.6);
	across = normalize(out_ * cos(roll) + vec3(0.0, sin(roll), 0.0));
	return p;
}
