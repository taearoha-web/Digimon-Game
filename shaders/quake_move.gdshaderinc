// The clock and the motion shared by the three shaders of combat/ascend_ult/_quake_kit.gd:
// every piece of a burst sits in one mesh and moves in the vertex stage.
// Seconds since the burst, how long it stands in all and how long it takes to leave.
uniform float age = 0.0;
uniform float life = 2.0;
uniform float leave = 0.5;
const float FALL = 15.0;

// Vertex colours are written as they look on screen.
vec3 quake_lin(vec3 c) {
	return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878);
}

// A thrown stone t seconds after it left: up and down on its arc, one small hop, a short
// slide, still. xyz = where it is, w = for how long it has been turning.
vec4 quake_fly(vec3 from, vec3 vel, float t, float rest) {
	float hit = sqrt(max(vel.y * vel.y + 2.0 * FALL * (from.y - rest), 0.0));
	float t1 = (vel.y + hit) / FALL;
	float hop = hit * 0.28;
	float t2 = 2.0 * hop / FALL;
	float a = clamp(t, 0.0, t1);
	float b = clamp(t - t1, 0.0, t2);
	float c = 1.0 - exp(-max(t - t1 - t2, 0.0) * 7.0);
	vec3 p = from + vec3(vel.x, 0.0, vel.z) * (a + b * 0.4 + c * 0.03);
	p.y = t < t1 ? from.y + vel.y * a - 0.5 * FALL * a * a : rest + hop * b - 0.5 * FALL * b * b;
	return vec4(p, a + b * 0.5 + c * 0.04);
}

// How far a tall piece may stand (1 = whole): lower between the camera and the middle, gone
// right in front of the lens, so nothing of the burst ever covers the fight.
float quake_clear(vec3 foot, vec3 middle, vec3 cam) {
	vec2 c = cam.xz - middle.xz;
	vec2 p = foot.xz - middle.xz;
	float lp = length(p);
	float facing = dot(c, p) / max(length(c) * lp, 0.001);
	float low = smoothstep(0.05, 0.7, facing) * smoothstep(0.5, 2.5, lp);
	return (1.0 - 0.62 * low) * smoothstep(2.5, 6.0, distance(foot, cam));
}
