// The body plan the fire phoenix's three shaders share (combat/chatur_ult/_fire_phoenix.gd: the
// bird, its flames and embers, its shadow). The bird is sculpted in its own metres, looking
// along -Z: the trunk rides one matrix, each wing three bones (the left one mirrored), and the
// tail's plumes lie on the flight's path behind the rump, so they pass where the bird passed.
#include "phoenix_heat.gdshaderinc"
uniform vec3 pts[64];
uniform vec3 ups[64];
uniform int count = 2;
uniform float spacing = 1.2;
// x: metres of the path the rump has passed, y: the clock, z: how far the tail fans out,
// w: how much of the bird has burnt away (0 none .. 1 gone).
uniform vec4 now = vec4(0.0, 0.0, 0.0, 0.0);
// The trunk's place on the field, and the right wing's bones in the trunk's metres.
uniform mat4 body;
uniform mat4 arm;
uniform mat4 fore;
uniform mat4 hand;
// x: the wings' spread (0 folded for the dive, 1 open, over 1 thrown up and wide), y: how far the feathers' tips lag
// behind the beat, z and w: the neck's turn and lift.
uniform vec4 pose = vec4(1.0, 0.0, 0.0, 0.0);
// x and y: the head's own turn and lift on the neck.
uniform vec4 nod = vec4(0.0, 0.0, 0.0, 0.0);
// xyz: across the tail as a whole, w: how far the plumes keep to that in a bend. Fanned out by
// the bend's own turning, their ends would fold over each other on its inner side.
uniform vec4 fan = vec4(1.0, 0.0, 0.0, 0.0);
const vec3 NAPE = vec3(0.0, 0.12, -0.98);
const vec3 SKULL = vec3(0.0, 1.78, -1.5);
const vec3 RUMP = vec3(0.0, 0.1, 1.15);
// How a vertex is carried (COLOR.b, in eighths).
const float TRUNK = 0.0;
const float WING = 1.0;
const float PLUME = 2.0;
const float CREST = 3.0;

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
	c += dir * (p - q) * spacing;
}

vec3 lift(vec3 v, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(v.x, c * v.y - s * v.z, s * v.y + c * v.z);
}

vec3 turn(vec3 v, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(c * v.x + s * v.z, v.y, c * v.z - s * v.x);
}

// The neck bends from its root to the head (w 0..1), the head turns on top of it (h 0..1).
void steer(inout vec3 v, inout vec3 n, float w, float h) {
	v = SKULL + lift(turn(v - SKULL, nod.x * h), nod.y * h);
	n = lift(turn(n, nod.x * h), nod.y * h);
	// Turning, it snakes: its middle bows out to that side and the head comes back over the breast.
	v = NAPE + lift(v - NAPE, pose.w * w);
	n = lift(n, pose.w * w);
	v.x += sin(w * w * PI) * 0.4 * pose.z;
}

// A plume's middle line, s bird metres behind the rump. a: how far across and up it fans, its
// phase, its length.
vec3 plume_at(float s, vec4 a, float size) {
	vec3 c;
	vec3 dir;
	vec3 up;
	path_at(now.x - s * size, c, dir, up);
	vec3 side = normalize(cross(dir, up));
	up = cross(side, dir);
	// It leaves the rump the way the body points, then finds the path.
	float near = 1.0 - smoothstep(0.0, 3.0, s);
	c = mix(c, (body * vec4(RUMP, 1.0)).xyz + normalize(body[2].xyz) * s * size, near);
	side = mix(side, normalize(body[0].xyz), near);
	up = mix(up, normalize(body[1].xyz), near);
	side = normalize(mix(side, fan.xyz, fan.w * smoothstep(0.5, 4.0, s)));
	float f = s / 7.0;
	float ph = s * 0.92 - now.y * 3.6 + a.z;
	// Its end curls outwards, like a lyre's arm.
	float tip = smoothstep(a.w - 2.8, a.w, s);
	// The wider it is held the calmer the plumes sway, so that no two lie on each other.
	float calm = 1.0 - 0.45 * smoothstep(0.6, 1.4, now.z);
	float wide = a.x * (0.03 + now.z * 3.6 * f) + sin(ph) * 0.55 * calm * f + a.x * tip * tip * (0.35 + 0.6 * now.z);
	float high = a.y * (0.05 + now.z * 1.5 * f) + cos(ph * 0.86 + a.z) * 0.46 * calm * f;
	return c + (side * wide + up * high) * size;
}

// Lays a point of the mesh (and its normal) on the field. a, b: CUSTOM0 and CUSTOM1, eye: the
// camera on the field. The plumes and the crest are ribbons that always show it their face.
vec3 lay(vec3 v, inout vec3 n, vec4 a, vec4 b, float kind, vec3 eye) {
	float t = now.y;
	mat3 basis = mat3(body);
	if (kind < 0.5) {
		// a: along the neck, on the head, how it sways, its phase.
		v.x += sin(t * 5.0 + a.w) * a.z;
		v.y += cos(t * 4.3 + a.w * 1.7) * a.z * 0.8;
		steer(v, n, a.x, a.y);
	} else if (kind < 1.5) {
		// a: its bone (0 arm, 1 forearm, 2 hand), how it bends, its phase, +1 right and -1 left;
		// b: its root, and how far it folds back round it.
		v.x *= a.w;
		n.x *= a.w;
		float g = pose.x > 1.0 ? (b.w + 0.3) * (1.0 - pose.x) * step(1.5, a.x) : b.w * (1.0 - pose.x);
		float c = cos(g);
		float s = sin(g);
		vec3 r = v - b.xyz;
		v = b.xyz + vec3(c * r.x - s * r.z, r.y, s * r.x + c * r.z);
		n = vec3(c * n.x - s * n.z, n.y, s * n.x + c * n.z);
		v.y += (pose.y + sin(t * 9.0 + a.z) * 0.05) * a.y;
		mat4 m = a.x < 1.0 ? arm * (1.0 - a.x) + fore * a.x : fore * (2.0 - a.x) + hand * (a.x - 1.0);
		v = (m * vec4(v, 1.0)).xyz;
		n = mat3(m) * n;
		v.x *= a.w;
		n.x *= a.w;
	} else if (kind < 2.5) {
		float size = length(body[0].xyz);
		vec3 c = plume_at(v.z, a, size);
		vec3 on = normalize(plume_at(v.z + 0.12, a, size) - c);
		vec3 look = normalize(eye - c);
		vec3 across = cross(on, look);
		across /= max(length(across), 0.25);
		n = normalize(look + across * sign(v.x) * 0.55);
		return c + across * v.x * size;
	} else {
		// a: along the neck, on the head, its phase, how it sways; b.x: half its width.
		v.x += sin(t * 5.2 + a.z) * a.w;
		v.y += cos(t * 4.6 + a.z * 1.6) * a.w * 0.6;
		vec3 on = n;
		steer(v, on, a.x, a.y);
		vec3 c = (body * vec4(v, 1.0)).xyz;
		on = normalize(basis * on);
		vec3 look = normalize(eye - c);
		vec3 across = cross(on, look);
		across /= max(length(across), 0.4);
		n = normalize(look + across * sign(b.x) * 0.5);
		return c + across * b.x * length(basis[0]);
	}
	n = normalize(basis * n);
	return (body * vec4(v, 1.0)).xyz;
}
