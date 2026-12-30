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
//   they fly out eight ways, turn and curve home (beat.w), locked as a full moon overhead.
uniform float clock = 0.0;
uniform float lead = 1.5;
uniform vec4 beat = vec4(5.72, 6.14, 6.5, 7.6);
// The clock of each cut of the dance.
uniform float cuts[5];
// How far the last cut flies.
uniform float reach = 12.0;
// How high the last moon stands (as high as the picture has room for).
uniform float head_up = 5.6;
// The unit direction from the caster to the camera.
uniform vec3 eye = vec3(0.0, 0.73, 0.68);
// 0..1, grows with every cut that lands.
uniform float heat = 0.0;
uniform float fade = 1.0;

const float FULL = 6.28318531;
const float OUT_FOR = 0.38;
const float CIRCLE = 2.7;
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
	if (t > beat.z) return vec3(0.0, head_up, 0.0);
	vec2 back = -normalize(eye.xz + vec2(0.0001));
	return vec3(back.x * 0.8, BACK_UP, back.y * 0.8);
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
	float a = slot;
	float u = clamp((t - beat.z) / OUT_FOR, 0.0, 1.0);
	float v = clamp((t - beat.z - OUT_FOR) / (beat.w - beat.z - OUT_FOR), 0.0, 1.0);
	float ease = v * v * (3.0 - 2.0 * v);
	a += 0.3 * u * u + 1.35 * ease;
	float r = mix(CIRCLE, reach, 1.0 - (1.0 - u) * (1.0 - u)) * (1.0 - ease);
	vec2 out_ = vec2(cos(a), sin(a));
	c = vec3(out_.x * r, LEVEL + (head_up - LEVEL) * v * v + 0.8 * sin(v * 3.1416), out_.y * r);
	// The round edge leads: outwards, then home.
	float back_ = smoothstep(-0.12, 0.3, t - beat.z - OUT_FOR) * 2.7;
	vec2 way = out_ * cos(back_) + vec2(-out_.y, out_.x) * sin(back_);
	float dock = smoothstep(0.72, 1.0, v);
	c = mix(c, home, dock);
	x = normalize(mix(vec3(way.x, 0.0, way.y), home_x, dock) + e2 * 0.02);
	z = normalize(mix(vec3(0.0, 1.0, 0.0), eye, 0.5 + 0.5 * dock));
	z = normalize(z - x * dot(z, x));
}

// 0 while blade b is part of a moon, 1 while it is on its own way.
float loose(float b, float t) {
	float from = leaves(b);
	return smoothstep(from, from + 0.5, t) * (1.0 - smoothstep(beat.w - 0.35, beat.w, t));
}

// Its size: small enough in a moon that the eight make up the disc.
float grown(float b, float t) {
	return 0.78 + 0.22 * loose(b, t);
}

// How much of blade b is there: it takes shape on the full moon, and melts into the last one.
float there(float t) {
	return smoothstep(-lead * 0.66, -lead * 0.54, t) * (1.0 - smoothstep(beat.w + 0.12, beat.w + 0.4, t));
}
