// The three streams of the storm of blood petals (combat/chatur_ult/_blood_petals.gd), shared
// by its petals and by the silk they fly in: three paths of LEGS points each, fixed for a
// cast (from the caster, round the foes, across them, up to the flower). "heads" says how far
// along its path (in points) each stream's first petal has come, "rates" how fast it goes.
const int LEGS = 15;
// How many points long a stream is, from its first petal to its last.
uniform float tail = 2.5;
uniform vec3 pts[45];
uniform vec3 heads = vec3(0.0);
uniform vec3 rates = vec3(0.0);
// How far the foes have moved since the cast (their middle): the storm goes with them.
uniform vec3 drift = vec3(0.0);
uniform float age = 0.0;

vec3 stream(int k, float p) {
	p = clamp(p, 0.0, float(LEGS - 1) - 0.001);
	int i = int(floor(p));
	float f = p - float(i);
	int o = k * LEGS;
	vec3 p0 = pts[o + max(i - 1, 0)];
	vec3 p1 = pts[o + i];
	vec3 p2 = pts[o + i + 1];
	vec3 p3 = pts[o + min(i + 2, LEGS - 1)];
	vec3 c = p1 + 0.5 * f * (p2 - p0 + f * (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3 + f * (3.0 * p1 - p0 - 3.0 * p2 + p3)));
	return c + drift * smoothstep(1.0, 3.0, p);
}
