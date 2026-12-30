shader_type spatial;
// The strings of สายพิณตัดฟ้า (combat/chatur_ult/_sky_harp.gd): nine across the whole field and
// the tuning string of the wind-up, one mesh, one draw. Each vertex is (which string, how far
// along it, which side); the shader lays it between its two pegs, humming; bent and let go
// when plucked; drawn back to one hand; broken into two curling ribbons.
// UV.x along (0..1), UV.y across (-1..1); UV2.x the string (+ 0.5 in its far half), UV2.y 1 on
// its light on the ground. WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "chatur_harp.gdshaderinc"
uniform vec3 pegs_a[10];
uniform vec3 pegs_b[10];
// x when it is strung, y when it is plucked, z where along it (0..1), w when it breaks.
uniform vec4 beats[10];
// xyz the pull before the pluck, w how it is strung (0 from a, 1 from b, 2 from its middle).
uniform vec4 pulls[10];
uniform vec3 hues[10];
// The clock, how far all are drawn back (0..1, below 0 past their rest), seconds since they
// were let go (-1 before), how much is left (1..0).
uniform vec4 now = vec4(0.0, 0.0, -1.0, 1.0);
// The hand they are drawn to.
uniform vec3 hand = vec3(0.0, 1.4, 0.0);
varying flat int which;
varying flat float ground;
varying float along;
varying float across;
varying float swing;
varying float torn;

vec3 lie(int i, float s, float far_half, out float tear) {
	vec3 a = pegs_a[i];
	vec3 b = pegs_b[i];
	vec4 beat = beats[i];
	vec3 p = mix(a, b, s);
	p.y -= 0.9 * s * (1.0 - s);
	float pick = clamp(beat.z, 0.08, 0.92);
	float tent = s < pick ? s / pick : (1.0 - s) / (1.0 - pick);
	float pulled = smoothstep(beat.y - 0.17, beat.y - 0.02, now.x) * step(now.x, beat.y);
	p += pulls[i].xyz * pulled * pow(tent, 1.25);
	if (abs(now.y) > 0.001) {
		vec3 h = hand + vec3(0.0, (float(i) - 4.0) * 0.07, 0.0);
		vec3 q = s < 0.5 ? mix(a, h, s * 2.0) : mix(h, b, s * 2.0 - 1.0);
		p = mix(p, q, now.y);
	}
	tear = 0.0;
	float t = now.x - beat.w;
	if (t > 0.0) {
		// Broken in the middle: each half flies back to its peg, its loose end curling.
		float e = 1.0 - pow(1.0 - clamp(t / 0.75, 0.0, 1.0), 2.4);
		vec3 peg = far_half > 0.5 ? b : a;
		float h = far_half > 0.5 ? (1.0 - s) * 2.0 : s * 2.0;
		p = mix(peg, p, 1.0 - 0.52 * e);
		float turn = h * 8.5 - t * 6.0 + float(i) * 1.9;
		float r = 1.15 * e * h * h;
		p += vec3(cos(turn) * 0.45, sin(turn), cos(turn * 0.8)) * r;
		p.y += (0.9 * e - 0.8 * t * t) * h;
		tear = clamp(t / 0.95, 0.0, 1.0);
	}
	return p;
}

void vertex() {
	int i = int(floor(UV2.x + 0.01));
	float far_half = step(0.25, fract(UV2.x + 0.01));
	which = i;
	ground = UV2.y;
	along = UV.x;
	float tear;
	float none;
	vec3 p = lie(i, UV.x, far_half, tear);
	float d = 0.012;
	vec3 fore = lie(i, min(UV.x + d, 1.0), far_half, none);
	vec3 back = lie(i, max(UV.x - d, 0.0), far_half, none);
	torn = tear;
	float t = now.x - beats[i].y;
	float ring = t > 0.0 ? 0.62 * exp(-t * 3.6) : 0.0;
	if (now.z >= 0.0) {
		ring += 0.75 * exp(-now.z * 3.0);
	}
	swing = ring * sin(3.14159 * UV.x);
	float half_wide = 0.36 + swing + 0.10 * tear;
	if (ground > 0.5) {
		p.y = 0.07;
		fore.y = 0.07;
		back.y = 0.07;
		half_wide = 0.55;
	}
	vec3 v = (MODELVIEW_MATRIX * vec4(p, 1.0)).xyz;
	vec3 dir = (MODELVIEW_MATRIX * vec4(fore - back, 0.0)).xyz;
	vec3 side;
	if (ground > 0.5) {
		side = (MODELVIEW_MATRIX * vec4(normalize(cross(vec3(0.0, 1.0, 0.0), fore - back + vec3(0.0001, 0.0, 0.0))), 0.0)).xyz;
	} else {
		side = normalize(cross(dir, -v) + vec3(0.0, 0.00001, 0.0));
	}
	across = UV.y * half_wide;
	v += side * across;
	VERTEX = v;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec4 beat = beats[which];
	vec3 hue = hues[which];
	float s = along;
	// Strung: it shoots across behind a bright head.
	float mode = pulls[which].w;
	float way = mode < 0.5 ? s : (mode < 1.5 ? 1.0 - s : abs(s - 0.5) * 2.0);
	float head = clamp((now.x - beat.x) / 0.16, 0.0, 1.3);
	if (now.x < beat.x || way > head) {
		discard;
	}
	float tip = exp(-(head - way) * 14.0) * step(head, 1.29);
	float px = max(fwidth(across), 0.0005);
	float t = now.x - beat.y;
	float struck = step(0.0, t);
	// The flare that runs out of the plucked spot to both pegs.
	float run = abs(s - beat.z) - t * 7.0;
	float flare = struck * (1.0 - smoothstep(-0.30, 0.0, run) * step(0.0, run)) * exp(-t * 4.5);
	flare *= 1.0 - smoothstep(0.0, 0.05, run);
	float chord = now.z >= 0.0 ? exp(-now.z * 3.0) : 0.0;
	float held = max(now.y, 0.0);
	float lit = clamp(0.45 * struck + flare + chord + held * 0.7 + tip, 0.0, 1.6);
	vec4 o = vec4(0.0);
	if (ground > 0.5) {
		// Its light on the ground, and for a moment the cut it leaves there.
		float g = exp(-across * across / 0.045);
		o = over(o, hue, g * (0.16 + 0.22 * clamp(lit, 0.0, 1.0)));
		float scar = struck * (1.0 - smoothstep(0.25, 0.75, t)) * smoothstep(0.0, 0.06, -run);
		o = over(o, INK, stroke(across, 0.075 * scar, px) * scar * 0.55);
		o = over(o, mix(hue, PALE, 0.7), stroke(across, 0.035 * scar, px) * scar * 0.9);
		o *= smoothstep(0.0, 0.04, s) * smoothstep(0.0, 0.04, 1.0 - s) * (1.0 - smoothstep(0.0, 0.4, torn));
	} else {
		float d = across;
		// The haze round it.
		float haze = exp(-d * d / (0.018 + 0.020 * clamp(lit, 0.0, 1.0)));
		o = over(o, hue, haze * (0.34 + 0.36 * clamp(lit, 0.0, 1.0)));
		// While it swings it is a spindle of light: its two outer edges, its inner waves.
		if (swing > 0.03) {
			float inside = 1.0 - smoothstep(swing - px, swing + px, abs(d));
			o = over(o, mix(hue, PALE, 0.25), inside * 0.20);
			float wave = swing * (0.55 + 0.25 * sin(s * 3.14159 * 6.0));
			o = over(o, mix(hue, PALE, 0.45), stroke(abs(d) - wave, 0.0, px) * 0.45 * inside);
			o = over(o, INK, stroke(abs(d) - swing + px, px * 1.4, px) * 0.28);
			o = over(o, mix(hue, PALE, 0.4), stroke(abs(d) - swing + px * 1.5, 0.008, px) * 0.85);
		}
		// The string itself: a dark edge, its colour, a white heart. A fine standing wave runs on it.
		float hum = 0.035 * sin(s * 3.14159 * 11.0) * sin(now.x * 34.0 + float(which)) * (1.0 - held);
		d -= hum + swing * 0.4 * cos(t * 60.0);
		float w = 0.044 + 0.022 * clamp(lit, 0.0, 1.0) + 0.05 * tip + 0.10 * torn * (1.0 - torn);
		o = over(o, INK, stroke(d, w + 0.022, px) * 0.62);
		o = over(o, mix(mix(hue, PALE, 0.22), vec3(1.0, 0.86, 0.46), 0.22 * (1.0 - clamp(lit, 0.0, 1.0))), stroke(d, w, px));
		o = over(o, PALE, stroke(d, w * (0.42 + 0.26 * clamp(lit, 0.0, 1.0)), px * 0.8) * (0.80 + 0.20 * clamp(lit, 0.0, 1.0)));
		o = over(o, PALE, tip * exp(-across * across / 0.02) * 0.9);
		// Torn: it goes out in dashes, the loose end first.
		float dash = fract(s * 23.0 + float(which) * 0.37);
		o *= 1.0 - smoothstep(dash * 0.5, dash * 0.5 + 0.5, torn * 1.05);
	}
	o *= now.w;
	ALBEDO = to_linear(o.rgb / max(o.a, 0.001));
	ALPHA = o.a;
}
