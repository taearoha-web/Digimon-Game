// The body plan the golden spirit dragon's three shaders share (combat/ascend_ult/_sky_dragon.gd:
// its body, its halo and its shadow): a mesh along +Z (0 = the nose), laid on a path behind the
// nose. The path is fixed for a flight (points an even step apart, each with the direction the
// dragon's back turns to there); only "now" changes from frame to frame.
uniform vec3 pts[64];
uniform vec3 ups[64];
uniform int count = 2;
uniform float spacing = 1.2;
// x: metres the nose has flown along the path, y: the clock, z: how wide the jaw is open,
// w: how much of the dragon has turned to light (0 none .. 1 gone).
uniform vec4 now = vec4(0.0, 0.0, 0.0, 0.0);
// The skull does not bend: up to here the mesh is carried stiffly by the neck.
const float SKULL = 3.2;
const vec2 HINGE = vec2(-0.12, 2.35);

void path_at(float metres, out vec3 c, out vec3 dir, out vec3 up) {
	float p = metres / spacing;
	float last = float(count - 1);
	float q = clamp(p, 0.0, last - 0.001);
	int i = int(floor(q));
	float f = q - float(i);
	vec3 p0 = pts[max(i - 1, 0)];
	vec3 p1 = pts[i];
	vec3 p2 = pts[i + 1];
	vec3 p3 = pts[min(i + 2, count - 1)];
	vec3 a = p2 - p0;
	vec3 b = 2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3;
	vec3 d = 3.0 * p1 - p0 - 3.0 * p2 + p3;
	c = p1 + 0.5 * f * (a + f * (b + f * d));
	dir = normalize(a + f * (2.0 * b + 3.0 * f * d));
	up = mix(ups[i], ups[i + 1], f);
	// Off either end it runs straight on (up out of the ground, down into it).
	c += dir * (p - q) * spacing;
}

// Lays a mesh point (and its normal) on the path. move: x the metres it sways, y its phase,
// z the metres its limb swims to and fro, w 1 on the lower jaw.
vec3 lay(vec3 v, inout vec3 n, vec4 move) {
	float t = now.y;
	if (move.w > 0.5) {
		float g = 0.1 + now.z * 0.62;
		vec2 h = vec2(v.y, v.z) - HINGE;
		float cg = cos(g);
		float sg = sin(g);
		v.yz = HINGE + vec2(cg * h.x + sg * h.y, -sg * h.x + cg * h.y);
		n.yz = vec2(cg * n.y + sg * n.z, -sg * n.y + cg * n.z);
	}
	v.x += sin(t * 9.0 - v.z * 0.9 + move.y) * move.x;
	v.y += cos(t * 7.5 - v.z * 0.8 + move.y * 1.7) * move.x * 0.75;
	v.z += sin(t * 8.0 + move.y) * move.z;
	v.y += cos(t * 8.0 + move.y) * move.z * 0.4;
	float s = max(v.z, SKULL);
	vec3 c;
	vec3 dir;
	vec3 up;
	path_at(now.x - s, c, dir, up);
	vec3 side = normalize(cross(dir, up));
	up = cross(side, dir);
	// The swim: a slow wave running down the body, none at the neck.
	float loose = smoothstep(SKULL, 9.0, s);
	float ph = s * 0.62 - t * 7.0;
	c += (up * sin(ph) * 0.22 + side * cos(ph * 0.8) * 0.3) * loose;
	n = normalize(side * n.x + up * n.y - dir * n.z);
	return c + side * v.x + up * v.y + dir * (s - v.z);
}
