// The body plan the coiled guardian dragon's shaders share (combat/chatur_ult/_coil_dragon.gd):
// a mesh along +Z (0 = the nose) laid on a spine that the script bends anew every frame:
// "pts" an even step apart from the nose, "ups" where its back turns to at each.
uniform vec3 pts[64];
uniform vec3 ups[64];
uniform float spacing = 1.24;
// x: how thick the body is (1 full), y: the clock, z: how wide the jaw is open,
// w: how much of the dragon has turned to light (0 none .. 1 gone).
uniform vec4 now = vec4(1.0, 0.0, 0.0, 0.0);
// The shield scales: x how far they stand off at rest (rad), y the metres from the nose the
// running wave has reached, z how far it raises them (rad), w how brightly the coil shines.
uniform vec4 wall = vec4(0.16, -10.0, 1.1, 0.0);
// The skull does not bend: up to here the mesh is carried stiffly by the neck.
const float SKULL = 3.6;
const vec2 HINGE = vec2(-0.12, 2.6);

void path_at(float metres, out vec3 c, out vec3 dir, out vec3 up) {
	float p = clamp(metres / spacing, 0.0, 62.999);
	int i = int(floor(p));
	float f = p - float(i);
	vec3 p1 = pts[i];
	vec3 p2 = pts[i + 1];
	vec3 p0 = i > 0 ? pts[i - 1] : 2.0 * p1 - p2;
	vec3 p3 = i < 62 ? pts[i + 2] : 2.0 * p2 - p1;
	vec3 a = p2 - p0;
	vec3 b = 2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3;
	vec3 d = 3.0 * p1 - p0 - 3.0 * p2 + p3;
	c = p1 + 0.5 * f * (a + f * (b + f * d));
	// Towards the nose.
	dir = -normalize(a + f * (2.0 * b + 3.0 * f * d) + vec3(0.00001));
	up = mix(ups[i], ups[i + 1], f);
}

// How far the scale at "s" stands off: the wave throws it up past its place, and it settles.
float raised(float s) {
	float k = clamp((wall.y - s) / 5.0, 0.0, 1.0);
	return k <= 0.0 ? 0.0 : 1.0 - exp(-k * 5.5) * cos(k * 11.0);
}

// Lays a mesh point (and its normal) on the spine. move: x the metres it sways, y its phase,
// z the metres its limb swims to and fro, w 1 on the lower jaw; on a shield scale: x the
// angle round the body it sits at, y metres from its hinge, z how proud it stands.
vec3 lay(vec3 v, inout vec3 n, vec4 move, bool scale) {
	float t = now.y;
	if (scale) {
		float r = raised(v.z - move.y);
		float a = wall.x + r * wall.z + 0.05 * sin(t * 2.2 - v.z * 0.35);
		float ca = cos(a);
		float sa = sin(a);
		float big = 1.0 + 0.3 * r;
		vec2 rad = vec2(cos(move.x), sin(move.x));
		float out_by = dot(v.xy, rad);
		vec2 across = v.xy - rad * out_by;
		float d = move.y * big;
		v.xy = across * big + rad * (out_by + d * sa + move.z * (ca - 1.0));
		v.z += d * ca - move.y - move.z * sa;
		float nn = dot(n.xy, rad);
		vec2 rest = n.xy - rad * nn;
		n = vec3(rest + rad * (n.z * sa + nn * ca), n.z * ca - nn * sa);
	} else {
		if (move.w > 0.5) {
			float g = -0.03 + now.z * 0.62;
			vec2 h = vec2(v.y, v.z) - HINGE;
			float cg = cos(g);
			float sg = sin(g);
			v.yz = HINGE + vec2(cg * h.x + sg * h.y, -sg * h.x + cg * h.y);
			n.yz = vec2(cg * n.y + sg * n.z, -sg * n.y + cg * n.z);
		}
		v.x += sin(t * 2.6 - v.z * 0.8 + move.y) * move.x;
		v.y += cos(t * 2.1 - v.z * 0.7 + move.y * 1.7) * move.x * 0.7;
		v.z += sin(t * 2.4 + move.y) * move.z;
		v.y += cos(t * 2.4 + move.y) * move.z * 0.4;
	}
	float s = max(v.z, SKULL);
	vec3 c;
	vec3 dir;
	vec3 up;
	path_at(s, c, dir, up);
	vec3 side = normalize(cross(dir, up));
	up = cross(side, dir);
	float thick = mix(1.0, now.x, smoothstep(5.0, 13.0, s));
	n = normalize(side * n.x + up * n.y - dir * n.z);
	return c + (side * v.x + up * v.y) * thick + dir * (s - v.z);
}
