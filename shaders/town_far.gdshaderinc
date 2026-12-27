// What stands far beyond the town (hills, mountains, islands, clouds) reaches past the
// camera's far plane (260 m, on phones too): anything farther than most of it is drawn on
// the same line of sight, but nearer, so it is never cut off and still lies behind what is
// closer. `at` a world position; returns the one to draw it at.
vec3 bring_near(vec3 at, vec3 eye, mat4 projection) {
	if (projection[3][3] > 0.5) {
		return at;
	}
	// (either way round the depth runs)
	float far = abs(projection[3][2]) / max(abs(abs(projection[2][2]) - 1.0), 0.00001);
	vec3 off = at - eye;
	float d = length(off);
	float reach = far * 0.86;
	if (d <= reach) {
		return at;
	}
	return eye + off * (reach + far * 0.12 * (1.0 - exp((reach - d) / (far * 0.6)))) / d;
}
