// The leaded glass of ผีเสื้อแก้วพันตัว (combat/chatur_ult/_glass_butterfly.gd): what every piece of
// it is painted with. One pane: deep at its lead, clear in the middle, lighter towards the
// sky, a slanted glint, a lit edge when it is seen askance; the lead is a thin dark gold line
// that keeps a pixel's width from afar and gives way where the pane itself is only pixels.
const vec3 GOLD_DARK = vec3(0.13, 0.05, 0.008);
const vec3 GOLD = vec3(0.72, 0.38, 0.06);
const vec3 GOLD_PALE = vec3(1.0, 0.8, 0.36);
const vec3 FROST = vec3(0.62, 0.92, 1.0);

// The wings' four colours, laid end to end (0..1 goes round once).
const vec3 TEAL = vec3(0.005, 0.64, 0.51);
const vec3 SAPPHIRE = vec3(0.01, 0.09, 0.75);
const vec3 VIOLET = vec3(0.25, 0.034, 0.85);
const vec3 ROSE = vec3(0.87, 0.042, 0.26);

vec3 palette(float h) {
	h = fract(h) * 4.0;
	vec3 c = mix(TEAL, SAPPHIRE, clamp(h, 0.0, 1.0));
	c = mix(c, VIOLET, clamp(h - 1.0, 0.0, 1.0));
	c = mix(c, ROSE, clamp(h - 2.0, 0.0, 1.0));
	return mix(c, TEAL, clamp(h - 3.0, 0.0, 1.0));
}

// tint the glass, d the way to the lead, half_ the pane's half width (both in the mesh's
// metres), off the place in the pane (-1..1), n and view in view space, glow 0 calm .. 1
// burning (2: about to break), seed the pane's dice, lead the line's width, gilt how pale its
// gold is (0 old .. 1 bright: what is small and far reads by its rim).
vec4 glaze(vec3 tint, float d, float half_, vec2 off, vec3 n, vec3 view, vec3 sun, float glow, float seed, float lead, float gilt) {
	float w = max(fwidth(d), 0.00001);
	float thick = max(lead, w * 0.8);
	float small = smoothstep(0.3, 0.85, thick / max(half_, 0.0001));
	float line = (1.0 - smoothstep(thick - w * 0.6, thick + w * 0.6, d)) * (1.0 - small);
	float deep = mix(smoothstep(thick, thick + half_ * 0.5, d), 0.75, small);
	float facing = dot(n, view);
	n *= sign(facing);
	facing = abs(facing);
	vec3 pale = mix(tint, vec3(1.0), 0.5);
	vec3 col = mix(tint * 0.36, tint, deep);
	// The sky in the upper half of the pane.
	float sky = clamp(0.5 + 0.5 * dot(off, vec2(-0.4, 0.92)), 0.0, 1.0);
	col = mix(col, pale, smoothstep(0.55, 1.05, sky) * deep * 0.55);
	// Two slanted bars of light, as on a painted window.
	float slant = dot(off, vec2(0.86, 0.5)) + (seed - 0.5) * 0.7;
	float glint = (1.0 - smoothstep(0.1, 0.16, abs(slant))) + 0.7 * (1.0 - smoothstep(0.03, 0.07, abs(slant - 0.32)));
	glint *= step(0.5, fract(seed * 13.7)) * deep * (1.0 - small);
	// The sun, caught by the panes that happen to face it.
	float spark = smoothstep(0.86, 0.95, dot(reflect(-sun, n), view));
	float rim = pow(1.0 - facing, 3.0);
	col = mix(col, FROST, clamp(glint * 0.5 + rim * 0.45, 0.0, 0.85));
	col = mix(col, mix(tint, vec3(1.0), 0.72), spark * (0.3 + 0.35 * deep));
	col = mix(col, pale, clamp(glow * 0.42, 0.0, 0.7) * deep);
	col += tint * glow * 0.45;
	vec3 metal = mix(GOLD_DARK, GOLD, smoothstep(0.1, 0.75, d / thick));
	metal = mix(metal, GOLD_PALE, clamp(gilt + spark * 0.6 + glow * 0.45, 0.0, 1.0));
	col = mix(col, metal, line);
	// Dark glass is dense, clear glass is clear.
	float dense = 1.0 - smoothstep(0.02, 0.2, dot(tint, vec3(0.34)));
	float a = mix(0.94, mix(0.7, 0.92, dense), deep) + glint * 0.2 + spark * 0.25 + rim * 0.2 + glow * 0.12;
	return vec4(col, clamp(max(a, line), 0.0, 1.0));
}

// Head, thorax, belly: night-dark lacquer with a rim of sky, gold rings.
vec3 lacquer(vec3 tint, vec3 n, vec3 view, vec3 sun, float glow) {
	float lit = dot(n, sun) * 0.5 + 0.5;
	vec3 col = tint * (0.5 + 1.1 * smoothstep(0.4, 0.75, lit));
	col = mix(col, FROST, pow(1.0 - abs(dot(n, view)), 3.0) * 0.6);
	return mix(col, GOLD_PALE, clamp(glow * 0.25, 0.0, 0.5));
}

mat3 about(vec3 axis, float a) {
	float c = cos(a);
	float s = sin(a);
	vec3 k = axis * (1.0 - c);
	return mat3(vec3(c, axis.z * s, -axis.y * s) + k * axis.x, vec3(-axis.z * s, c, axis.x * s) + k * axis.y, vec3(axis.y * s, -axis.x * s, c) + k * axis.z);
}

// A wing beats round the body's axis: which (-2..2), raised by a radians.
void beat(float which, float a, inout vec3 p, inout vec3 n) {
	float s = sin(a * sign(which));
	float c = cos(a);
	p = vec3(p.x * c - p.z * s, p.y, p.x * s + p.z * c);
	n = vec3(n.x * c - n.z * s, n.y, n.x * s + n.z * c);
}
