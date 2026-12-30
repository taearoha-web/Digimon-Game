// The body plan the giant raven's shaders share (combat/chatur_ult/_giant_raven.gd): one
// mesh facing +Z, wings spread along X in its rest pose, carried by a few bones (three rows
// of a matrix each). COLOR: bone a, bone b (of 255), the weight of b, the part. UV: across a
// feather and along it. CUSTOM0: the quill's foot and the angle it turns by as the fan shuts.
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
uniform vec4 bones[45];
// x: how far the fans are shut, y / z: how the left and right wing's feathers bend, w: clock.
uniform vec4 now = vec4(0.0);
// The air rushing past, in the bird's own space (what is loose streams along it).
uniform vec3 wind = vec3(0.0, 0.0, -1.0);

float hash1(float n) { return fract(sin(n * 91.3458) * 47453.5453); }
float hash2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), u.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm2(vec2 p) { return noise2(p) * 0.62 + noise2(p * 2.3 + 5.1) * 0.38; }

vec3 bone_point(int i, vec3 p) {
	vec4 q = vec4(p, 1.0);
	return vec3(dot(bones[i * 3], q), dot(bones[i * 3 + 1], q), dot(bones[i * 3 + 2], q));
}
vec3 bone_turn(int i, vec3 n) {
	return vec3(dot(bones[i * 3].xyz, n), dot(bones[i * 3 + 1].xyz, n), dot(bones[i * 3 + 2].xyz, n));
}

// Shuts the fan, bends the feather, then carries it with its bones.
void carry(inout vec3 p, inout vec3 n, vec4 col, vec4 quill, float along, float seed, float loose) {
	int a = int(col.r * 255.0 + 0.5);
	int b = int(col.g * 255.0 + 0.5);
	float side = p.x < 0.0 ? -1.0 : 1.0;
	if (abs(quill.w) > 0.001) {
		float g = -quill.w * now.x;
		float cg = cos(g);
		float sg = sin(g);
		vec2 h = p.xz - quill.xz;
		p.xz = quill.xz + vec2(cg * h.x + sg * h.y, -sg * h.x + cg * h.y);
	}
	float bend = side < 0.0 ? now.y : now.z;
	float reach = along * along;
	if (a >= 5 && a <= 10) {
		p.y += (bend + sin(now.w * 11.0 + seed * 40.0) * 0.045) * reach * loose;
	} else {
		p.y += sin(now.w * 7.0 + seed * 40.0) * 0.03 * reach * loose;
	}
	p = mix(bone_point(a, p), bone_point(b, p), col.b);
	n = normalize(mix(bone_turn(a, n), bone_turn(b, n), col.b));
}
