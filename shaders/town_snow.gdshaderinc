// Snow lying in the town during the Christmas festival (ChristmasTown, Christmas.snow_cover).
// One world-space field (ts_field, 0..1, soft blobs with ragged edges) decides where snow
// lies: everything whose field value is below the global `snow_line` is white. The line
// only rises with the festival, so a patch that has appeared stays and the town fills in
// gradually. ChristmasTown turns the festival's cover into the line (the field's quantile,
// measured with the same field in GDScript; at full cover ChristmasTown.LIES of the open
// ground: a dusting, never a white town) and sets it to 0 when the town goes: every other
// place draws as before (one uniform branch).
// The town's ground (town_ground: its lawns, hardly its streets), what is built in it (town:
// caps along the roofs' ridges, patches on whatever is flat), the trees' and bushes' crowns
// (foliage), rocks (rock) and batched pieces (toon_surface) use it.
global uniform float snow_line;

float ts_hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float ts_value(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ts_hash(cell), ts_hash(cell + vec2(1.0, 0.0)), f.x),
		mix(ts_hash(cell + vec2(0.0, 1.0)), ts_hash(cell + vec2(1.0)), f.x), f.y);
}

// The field (ChristmasTown.snow_field is the same in GDScript).
float ts_field(vec2 xz) {
	return ts_value(xz * 0.09) * 0.55 + ts_value(xz * 0.23 + vec2(17.0, 5.0)) * 0.3 + ts_value(xz * 0.62 + vec2(41.0, 23.0)) * 0.15;
}

// A spot on a raised surface: its field position shifted by its height, so a roof's
// pattern does not repeat the ground's under it.
vec2 ts_lift(vec3 world) {
	return world.xz + world.y * vec2(0.71, -0.53);
}

// How white the snow at depth `d` (the line minus the field) is: bluish at a patch's thin
// rim, whiter inward, a soft mottle across it.
vec3 ts_color(vec2 xz, float d) {
	float mottle = ts_value(xz * 0.45 + vec2(7.0, 3.0));
	// Kept under full white, blue in its hollows: lamplight and shadows still show on it.
	vec3 rim = vec3(0.68, 0.77, 0.93);
	vec3 white = vec3(0.87, 0.91, 0.98);
	vec3 c = mix(rim, white, smoothstep(0.0, 0.05, d));
	return mix(c * vec3(0.88, 0.93, 0.99), c, mottle);
}

// How far the festival's snow has come, 0..1 (1: the line of ChristmasTown.LIES).
float ts_full() {
	return clamp((snow_line - 0.12) / 0.32, 0.0, 1.0);
}

// Crystals that catch the light one after another: 0, on a few spots a square metre up to
// 1. `px` is a pixel's size in metres; from afar they are gone, so nothing flickers.
float ts_glint(vec2 xz, float px) {
	vec2 g = xz * 5.0;
	float h = ts_hash(floor(g) + vec2(3.0, 11.0));
	vec2 f = fract(g) - 0.5 - (vec2(fract(h * 57.0), fract(h * 131.0)) - 0.5) * 0.6;
	float spark = smoothstep(0.17, 0.0, length(f)) * step(0.8, h);
	float turn = 0.5 + 0.5 * sin(TIME * (0.9 + h) + h * 911.0);
	turn *= turn;
	return spark * turn * turn * (1.0 - smoothstep(0.02, 0.07, px));
}
