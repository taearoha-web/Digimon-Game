// The Lancer's four-armed war god (combat/chatur_ult/_war_god.gd): how a point of its mesh
// (_war_god_body.gd) stands in the pose of the moment. Shared by the body, its ink line and
// its shadow, so the three agree to the pixel.
// CUSTOM0: x = bone + 32 * second bone, y = the second one's share, z = how far the wind
// carries it (metres), w = its phase. CUSTOM1: xyz = the middle of its piece of the armour
// at rest, w = the piece's chance number.
uniform vec3 bones[100];
uniform float age = 0.0;
// 0..1: the pieces whirl in and close, the feet first. 1..2: they break away upwards.
uniform float build = 1.0;
// Where the cloth is blown to (the figure's own axes; it trails a walk or a thrust).
uniform vec3 wind = vec3(0.0, 0.0, -0.25);

mat3 wg_turn(vec3 axis, float a) {
	float c = cos(a);
	float s = sin(a);
	float k = 1.0 - c;
	return mat3(
		vec3(c + axis.x * axis.x * k, axis.y * axis.x * k + axis.z * s, axis.z * axis.x * k - axis.y * s),
		vec3(axis.x * axis.y * k - axis.z * s, c + axis.y * axis.y * k, axis.z * axis.y * k + axis.x * s),
		vec3(axis.x * axis.z * k + axis.y * s, axis.y * axis.z * k - axis.x * s, c + axis.z * axis.z * k));
}

vec3 wg_carry(vec3 p, int a, int b, float share) {
	vec3 q = mat3(bones[a], bones[a + 1], bones[a + 2]) * p + bones[a + 3];
	if (share > 0.0) {
		q = mix(q, mat3(bones[b], bones[b + 1], bones[b + 2]) * p + bones[b + 3], share);
	}
	return q;
}

// Returns how large the point's piece is drawn now (1 whole).
float wg_pose(inout vec3 p, inout vec3 n, vec4 c0, vec4 c1) {
	float grown = 1.0;
	int code = int(c0.x + 0.5);
	int a = (code - (code / 32) * 32) * 4;
	int b = (code / 32) * 4;
	vec3 q = wg_carry(p, a, b, c0.y);
	n = mat3(bones[a], bones[a + 1], bones[a + 2]) * n;
	if (c0.z > 0.0) {
		float t = age * 4.2 - c0.w - p.y * 1.7;
		q += c0.z * (vec3(sin(t) * 0.34, cos(t * 0.8 + 0.6) * 0.16, sin(t * 0.9 + 1.3) * 0.26) + wind);
	}
	if (build < 0.999 || build > 1.001) {
		vec3 mid = wg_carry(c1.xyz, a, b, c0.y);
		float chance = c1.w;
		vec3 axis = normalize(vec3(sin(chance * 40.0), cos(chance * 23.0), sin(chance * 11.0 + 1.0)) + vec3(0.0, 0.01, 0.0));
		if (build < 1.0) {
			// Its turn comes with its height; it spirals in and clicks home a little oversize.
			float u = clamp((build * 1.62 - clamp(mid.y / 7.4, 0.0, 1.0) * 0.8 - chance * 0.18) / 0.64, 0.0, 1.0);
			float left = (1.0 - u) * (1.0 - u);
			float ang = left * (3.4 + chance * 1.6);
			float wide = 1.0 + left * (1.6 + chance * 1.4);
			vec2 h = mid.xz * wide + left * vec2(sin(chance * 31.0), cos(chance * 31.0)) * 1.3;
			vec3 at = vec3(h.x * cos(ang) - h.y * sin(ang), mid.y * mix(1.0, 0.55 + chance * 0.3, left), h.x * sin(ang) + h.y * cos(ang));
			float size = smoothstep(0.0, 0.3, u) * (1.0 + 0.28 * sin(clamp((u - 0.7) / 0.3, 0.0, 1.0) * 3.14159));
			mat3 spin = wg_turn(axis, left * 7.0);
			grown = min(size, 1.0);
			q = at + spin * (q - mid) * size;
			n = spin * n;
		} else {
			// From the crest down, each piece lifts away, tumbling, and is gone.
			float u = clamp(((build - 1.0) * 1.7 - (1.0 - clamp(mid.y / 7.4, 0.0, 1.0)) * 0.5 - chance * 0.25) / 0.95, 0.0, 1.0);
			vec3 off = vec3(mid.x, 0.0, mid.z) * u * (0.9 + chance) + vec3(sin(age * 2.0 + chance * 20.0) * 0.5 * u, u * u * (1.6 + 2.6 * chance), cos(age * 1.7 + chance * 17.0) * 0.5 * u);
			mat3 spin = wg_turn(axis, u * (2.0 + 4.0 * chance));
			grown = 1.0 - u * u;
			q = mid + off + spin * (q - mid) * (1.0 - u * u) * (u > 0.0 ? 0.96 : 1.0);
			n = spin * n;
		}
	}
	p = q;
	n = normalize(n);
	return grown;
}
