// The dance of the crescents (combat/chatur_ult/_crescent_dance.gd): where each of the eight
// blades is at a moment, shared by the shaders that draw them (steel, ribbons of light,
// shadows). Nothing is kept from frame to frame: a blade's place is a function of the clock, so
// its ribbon is the same function a little earlier. Metres from the caster's feet, not turned.
//
// The acts, by the clock (seconds after the release; the wind-up runs from -lead to 0):
//   a full moon behind the back parts into eight blades, one after another;
//   two rings of four turn against each other, each leaning its own way, breathing in and out,
//   faster and faster (to beat.x);
//   they close to one great circle (beat.y) that holds for a heartbeat (to beat.z);
//   the circle rises, turns its face to the camera and the blades click home, one after
//   another, as the rim of a great moon (beat.w);
//   it hangs over her head, drops flat (from fall.x) and breaks on the ground (fall.y): the
//   blades fly out eight ways along it.
uniform float clock = 0.0;
uniform float lead = 1.5;
uniform vec4 beat = vec4(5.72, 6.14, 6.3, 7.0);
uniform vec2 fall = vec2(7.34, 7.6);
// The clock of each cut of the dance.
uniform float cuts[5];
// How far the last cut flies.
uniform float reach = 12.0;
// How high the last moon stands and how great it is (as the picture has room for).
uniform float head_up = 4.4;
uniform float great = 3.4;
// The unit direction from the caster to the camera.
uniform vec3 eye = vec3(0.0, 0.73, 0.68);
// 0..1, grows with every cut that lands.
uniform float heat = 0.0;
uniform float fade = 1.0;

const float FULL = 6.28318531;
const float CIRCLE = 2.7;
// The great circle out to the blades' round edges.
const float OUTER = 3.48;
const float LEVEL = 1.2;
// The moon behind the back; the discs' radius.
const float BACK_UP = 2.5;
const float DISC = 1.75;

float turned_to(float t) {
	return 1.45 * t + 0.25 * t * t;
}

// Radians a ring has turned: ever faster, then easing to a stop as the circle closes.
float turned(float t) {
	if (t < beat.x) return turned_to(t);
	float whole = beat.y - beat.x;
	float u = clamp((t - beat.x) / whole, 0.0, 1.0);
	return turned_to(beat.x) + (1.45 + 0.5 * beat.x) * whole * (u - 0.5 * u * u);
}

// When blade b leaves the moon behind the back.
float leaves(float b) {
	return lead * (-0.24 + 0.05 * b);
}

vec3 moon_at(float t) {
	vec2 back = -normalize(eye.xz + vec2(0.0001));
	return vec3(back.x * 0.8, BACK_UP, back.y * 0.8);
}

// The great circle from its rise to its fall: its middle, and the axes of its disc, across the
// picture and down it. It lies flat, turns up to face the camera, and comes down flat again.
void wheel(float t, out vec3 c, out vec3 e1, out vec3 down) {
	float up = smoothstep(beat.z, beat.w - 0.08, t);
	float k = clamp((t - fall.x) / (fall.y - fall.x), 0.0, 1.0);
	e1 = normalize(cross(vec3(0.0, 1.0, 0.0), eye));
	float tip = acos(clamp(eye.y, 0.0, 1.0)) * up * (1.0 - smoothstep(0.0, 0.95, k));
	down = cross(e1, vec3(0.0, 1.0, 0.0)) * cos(tip) - vec3(0.0, sin(tip), 0.0);
	float high = LEVEL + (head_up - LEVEL) * up + 0.35 * smoothstep(beat.w + 0.04, fall.x, t);
	c = vec3(0.0, mix(high, 0.12, k * k), 0.0);
}

// When blade b clicks home as the great moon's rim.
float home_at(float b) {
	return beat.w - 0.28 + 0.038 * b;
}

// Blade b's place at t: c its middle, x the way its round edge points, z the normal of its flat.
void pose(float b, float t, out vec3 c, out vec3 x, out vec3 z) {
	float k = mod(b, 2.0);
	float turn = 1.0 - 2.0 * k;
	float slot = floor(b * 0.5) * FULL * 0.25 + k * FULL * 0.125;
	// The disc a moon stands in, facing the camera.
	vec3 e1 = normalize(cross(vec3(0.0, 1.0, 0.0), eye));
	vec3 e2 = cross(eye, e1);
	float beta = b * FULL * 0.125 - t * 0.5;
	vec3 d = e1 * cos(beta) + e2 * sin(beta);
	float lean = beta + 0.5;
	vec3 home = moon_at(t) + d * 0.95;
	vec3 home_x = e1 * cos(lean) + e2 * sin(lean);

	if (t <= beat.z) {
		float a = slot + turn * (turned(t) - turned(beat.y));
		float swell = 0.0;
		float flip = 0.0;
		for (int i = 0; i < 5; i++) {
			float since = t - cuts[i];
			swell += exp(-since * since * 26.0);
			flip += smoothstep(-0.16, 0.3, since - 0.03 * b);
		}
		float r = 3.45 + 1.25 * sin(t * 1.35 + k * 3.1416 + 0.5) + 0.22 * sin(2.0 * a + t) + 0.3 * swell;
		vec2 out_ = vec2(cos(a), sin(a));
		vec2 along = vec2(-out_.y, out_.x) * turn;
		// Each ring is high on its own side, away from the camera and to its left or right.
		float high = atan(-eye.z, -eye.x) + turn * 1.3 * cos(t * 0.5);
		float lift = r * 0.22 * (1.0 + dot(out_, vec2(cos(high), sin(high))));
		float shut = smoothstep(beat.x, beat.y, t);
		r = mix(r, CIRCLE, shut);
		vec3 p = vec3(out_.x * r, LEVEL + lift * (1.0 - shut), out_.y * r);
		vec3 px = normalize(mix(vec3(along.x, 0.0, along.y), vec3(out_.x, 0.0, out_.y), shut));
		vec3 pz = normalize(eye + vec3(out_.x, 0.0, out_.y) * 0.35);
		// Out of the moon, one after another.
		float from = leaves(b);
		float w = smoothstep(from, from + 0.6, t);
		float arc = sin(w * 3.1416);
		c = mix(home, p, w) + vec3(along.x, 0.7, along.y) * arc * 1.1;
		x = normalize(mix(home_x, px, w) + e2 * 0.02);
		z = mix(eye, pz, w);
		z = normalize(z - x * dot(z, x));
		float roll = (0.35 * sin(t * 2.1 + b * 1.9) * (1.0 - shut) + flip * 3.1416) * w;
		z = z * cos(roll) + cross(x, z) * sin(roll);
		return;
	}
	vec3 down;
	wheel(t, c, e1, down);
	vec3 n = cross(down, e1);
	float s = mix(1.0, great / OUTER, smoothstep(beat.z, beat.w, t));
	float u = smoothstep(beat.z, beat.w - 0.1, t);
	// Counted from the camera's right, so that the blades stand in the moon's own seams.
	float a = slot + 0.75 * FULL * u - atan(e1.z, e1.x) * (1.0 - u);
	float shut = clamp((t - home_at(b)) / 0.07, 0.0, 1.0);
	float r = CIRCLE * s + 0.62 * smoothstep(beat.z, beat.z + 0.3, t) * (1.0 - shut * shut);
	// Broken on the ground, they fly.
	float f = clamp((t - fall.y) / 0.42, 0.0, 1.0);
	float go = 1.0 - pow(1.0 - f, 2.6);
	a += 0.22 * go;
	r = mix(r, reach, go);
	c.y += 0.75 * smoothstep(0.0, 0.2, f);
	vec3 way = e1 * cos(a) + down * sin(a);
	c += way * r;
	x = way;
	z = normalize(mix(normalize(eye + way * 0.35), mix(n, normalize(n + eye), smoothstep(0.0, 0.2, f)), smoothstep(beat.z, beat.z + 0.35, t)));
	z = normalize(z - x * dot(z, x));
}

// 0 while blade b is part of a moon, 1 while it is on its own way.
float loose(float b, float t) {
	float from = leaves(b);
	return smoothstep(from, from + 0.5, t) * (1.0 - smoothstep(beat.z, beat.z + 0.4, t));
}

// Its size: small enough in a moon that the eight make up the disc.
float grown(float b, float t) {
	if (t > beat.z) return mix(1.0, great / OUTER, smoothstep(beat.z, beat.w, t));
	return 0.78 + 0.22 * loose(b, t);
}

// How much of blade b is there: it takes shape on the full moon, and is spent at the end of
// its last flight.
float there(float t) {
	return smoothstep(-lead * 0.66, -lead * 0.54, t) * (1.0 - smoothstep(fall.y + 0.3, fall.y + 0.62, t));
}
