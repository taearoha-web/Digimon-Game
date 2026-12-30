// The windows in the war god through which the player sees the foes it covers: xy = the
// middle on the screen (0..1), z = the radius in screen heights, w = how open (0..1).
uniform vec4 windows[4];

float wg_window(vec2 at, vec2 view) {
	float open = 0.0;
	for (int i = 0; i < 4; i++) {
		if (windows[i].w > 0.0) {
			vec2 d = (at - windows[i].xy) * vec2(view.x / view.y, 1.0);
			open = max(open, windows[i].w * (1.0 - smoothstep(0.62, 1.0, length(d) / max(windows[i].z, 0.001))));
		}
	}
	return open;
}
