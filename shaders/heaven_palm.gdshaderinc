// How the golden hand of ฝ่ามือสวรรค์ bends (combat/chatur_ult/_heaven_palm.gd): shared by its
// skin, by the flakes it crumbles into and by anything else that must sit on it. The mesh is a
// right hand lying open (tools/sculpt_heaven_palm.py): +X to the little finger, +Y to the tips,
// +Z out of its back. Every finger is laid along a line of straight bones and round joints, so
// it keeps its thickness when it closes; nothing is moved bone by bone on the CPU.
// COLOR: the two fingers that move a corner (in fifths), and how much of each.

// Thumb, index, middle, ring, little: how far it spreads sideways, then the bend of its three
// joints (radians; positive closes it).
uniform vec4 pose[5];
// The thumb's turn at its root (an axis times an angle): how it comes over the fingers.
uniform vec3 oppose = vec3(0.0);
// The wrist: x how far the forearm rises behind the hand, y how far it swings sideways.
uniform vec2 wrist = vec2(0.0);

const vec3 ROOT[5] = { vec3(-0.250, 0.205, -0.075), vec3(-0.345, 1.040, 0.010), vec3(-0.108, 1.105, 0.026), vec3(0.132, 1.050, 0.012), vec3(0.350, 0.925, -0.022) };
const vec3 ALONG[5] = { vec3(-0.700, 0.700, -0.110), vec3(-0.265, 1.0, 0.0), vec3(0.070, 1.0, 0.0), vec3(0.215, 1.0, 0.0), vec3(0.415, 1.0, 0.0) };
const vec3 BACK[5] = { vec3(-0.42, -0.20, 0.885), vec3(0.0, 0.0, 1.0), vec3(0.0, 0.0, 1.0), vec3(0.0, 0.0, 1.0), vec3(0.0, 0.0, 1.0) };
const vec3 BONES[5] = { vec3(0.500, 0.390, 0.350), vec3(0.540, 0.360, 0.330), vec3(0.590, 0.410, 0.350), vec3(0.545, 0.385, 0.340), vec3(0.440, 0.290, 0.290) };
// Half the length of the round part at each joint.
const vec3 KNEE = vec3(0.130, 0.085, 0.066);
const float WRIST_AT = 0.02;
const float WRIST_HALF = 0.17;

vec3 swing(vec3 v, vec3 turn) {
	float a = length(turn);
	if (a < 0.0001) {
		return v;
	}
	vec3 k = turn / a;
	return v * cos(a) + cross(k, v) * sin(a) + k * dot(k, v) * (1.0 - cos(a));
}

// q: x along the bone, y out of its back. Bends what lies past "at" by "a" over a round part of
// half length "h"; s is the corner's own place along the straight finger.
void knee(inout vec2 q, inout vec2 nq, float s, float at, float h, float a) {
	float t = clamp((s - at + h) / (2.0 * h), 0.0, 1.0);
	if (t <= 0.0 || abs(a) < 0.0005) {
		return;
	}
	float b = a * t;
	float c = cos(b);
	float d = sin(b);
	float r = 2.0 * h / a;
	vec2 hub = vec2(at - h + r * d, -r * (1.0 - c));
	vec2 far = vec2(t < 1.0 ? 0.0 : q.x - at - h, q.y);
	q = hub + vec2(c * far.x + d * far.y, -d * far.x + c * far.y);
	nq = vec2(c * nq.x + d * nq.y, -d * nq.x + c * nq.y);
}

vec3 bend_finger(int f, vec3 v, vec3 n, out vec3 turned) {
	vec3 y = normalize(ALONG[f]);
	vec3 z = normalize(BACK[f] - y * dot(BACK[f], y));
	vec3 x = cross(y, z);
	vec3 p = v - ROOT[f];
	float s = dot(p, y);
	float side = dot(p, x);
	vec2 q = vec2(s, dot(p, z));
	vec2 nq = vec2(dot(n, y), dot(n, z));
	vec3 l = BONES[f];
	knee(q, nq, s, l.x + l.y, KNEE.z, pose[f].w);
	knee(q, nq, s, l.x, KNEE.y, pose[f].z);
	knee(q, nq, s, f == 0 ? 0.06 : 0.0, KNEE.x, pose[f].y);
	vec3 at = x * side + y * q.x + z * q.y;
	vec3 m = x * dot(n, x) + y * nq.x + z * nq.y;
	// Sideways, and the thumb's own turn, eased in over its root.
	float root = smoothstep(-0.14, 0.16, s);
	vec3 turn = z * (-pose[f].x) * root;
	if (f == 0) {
		root = smoothstep(-0.05, 0.42, s);
		at = swing(at, turn);
		m = swing(m, turn);
		turn = oppose * root;
	}
	turned = swing(m, turn);
	return ROOT[f] + swing(at, turn);
}

// A corner of the hand (v, n) as the hand is held now; who: its COLOR.
vec3 hold(vec3 v, inout vec3 n, vec4 who) {
	int a = int(who.r * 5.0 + 0.5);
	int b = int(who.g * 5.0 + 0.5);
	vec3 at = v * (1.0 - who.b - who.a);
	vec3 nor = n * (1.0 - who.b - who.a);
	vec3 m;
	if (who.b > 0.002) {
		at += bend_finger(a, v, n, m) * who.b;
		nor += m * who.b;
	}
	if (who.a > 0.002) {
		at += bend_finger(b, v, n, m) * who.a;
		nor += m * who.a;
	}
	n = normalize(nor);
	// The forearm: everything behind the wrist turns up from the palm.
	float s = -v.y;
	if (s > WRIST_AT - WRIST_HALF - 0.04 && (abs(wrist.x) > 0.0005 || abs(wrist.y) > 0.0005)) {
		vec2 q = vec2(-at.y, at.z);
		vec2 nq = vec2(-n.y, n.z);
		knee(q, nq, s, WRIST_AT, WRIST_HALF, -wrist.x);
		at = vec3(at.x, -q.x, q.y);
		n = vec3(n.x, -nq.x, nq.y);
		vec3 turn = vec3(0.0, 0.0, wrist.y * smoothstep(WRIST_AT - WRIST_HALF, WRIST_AT + WRIST_HALF, s));
		at = swing(at, turn);
		n = swing(n, turn);
	}
	return at;
}
