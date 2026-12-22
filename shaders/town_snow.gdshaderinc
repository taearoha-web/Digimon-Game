// Snow lying in the village during the Christmas festival (ChristmasTown, Christmas.snow_cover).
// One world-space field (ts_field, 0..1, soft blobs with ragged edges) decides where snow
// lies: everything whose field value is below the global `snow_line` is white. The line
// only rises with the festival, so a patch that has appeared stays and the town fills in
// gradually. ChristmasTown turns the town's cover fraction into the line (the field's
// quantile, measured with the same field in GDScript) and sets it to 0 when the town goes:
// every other place draws as before (one uniform branch).
// The ground (japan_paving), the batched buildings' tops (toon_surface: roofs, walls,
// lanterns, fences), the trees' and bushes' crowns (foliage) and rocks (rock) use it.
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
	vec3 rim = vec3(0.60, 0.70, 0.88);
	vec3 white = vec3(0.79, 0.85, 0.95);
	vec3 c = mix(rim, white, smoothstep(0.0, 0.05, d));
	return mix(c * vec3(0.84, 0.89, 0.97), c, mottle);
}
