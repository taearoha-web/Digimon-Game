shader_type spatial;
// The small light of สายพิณตัดฟ้า (combat/chatur_ult/_sky_harp.gd), one MultiMesh of cards:
//   0 the cut on a struck body: a long bright line along the string that made it
//   1 the spark it throws: a note, sharp as a splinter
//   2 a petal of a string that broke      3 the knot of light that holds a string to its peg
//   4 splinters of light flying apart (a struck body, the hand that lets go)
// The instance's matrix is data: column 0 the line's half length and way (0) or the card's size
// (its length), column 1 how it flies (m/s), column 3 where. INSTANCE_CUSTOM: x when it is born,
// y its life, z its string (its fraction: a seed), w the kind. Folded away while not alive.
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "chatur_harp.gdshaderinc"
uniform vec3 hues[10];
uniform vec4 now = vec4(0.0, 0.0, -1.0, 1.0);
varying flat int kind;
varying flat int which;
varying flat float dice;
varying float life;
varying vec2 q;
varying flat float big;

void vertex() {
	kind = int(INSTANCE_CUSTOM.w + 0.5);
	which = int(floor(INSTANCE_CUSTOM.z + 0.001));
	dice = fract(INSTANCE_CUSTOM.z + 0.001);
	float t = now.x - INSTANCE_CUSTOM.x;
	life = t / max(INSTANCE_CUSTOM.y, 0.01);
	q = UV * 2.0 - 1.0;
	q.y = -q.y;
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 size = MODEL_MATRIX[0].xyz;
	vec3 fly = MODEL_MATRIX[1].xyz;
	big = length(size);
	vec3 v = vec3(0.0, 0.0, 10.0);
	if (t >= 0.0 && life < 1.0) {
		if (kind == 0) {
			vec3 c = (VIEW_MATRIX * vec4(at + fly * t, 1.0)).xyz;
			vec3 dir = (VIEW_MATRIX * vec4(size, 0.0)).xyz;
			vec3 side = normalize(cross(dir, -c));
			v = c + dir * q.x * (1.0 + 0.25 * life) + side * q.y * 0.42;
			v -= normalize(c) * 0.9;
		} else {
			float s = big;
			float slow = (1.0 - exp(-t * 3.2)) / 3.2;
			vec3 p = at + fly * slow;
			float a = 0.0;
			if (kind == 1) {
				p.y -= 1.6 * t * t;
				a = (dice - 0.5) * 0.9 + t * (dice - 0.5) * 2.0;
				s *= 0.55 + 0.45 * clamp(t / 0.06, 0.0, 1.0);
			} else if (kind == 2) {
				p += vec3(sin(t * 3.1 + dice * 40.0), 0.0, cos(t * 2.6 + dice * 31.0)) * 0.35 * min(t, 1.0);
				p.y -= 0.75 * t;
				a = dice * 6.28 + t * (2.0 + 3.0 * dice);
				q.y *= 1.0 / max(0.25, abs(cos(t * 4.0 + dice * 17.0)));
			} else if (kind == 3) {
				s *= 1.0 + 0.12 * sin(now.x * 9.0 + dice * 20.0);
			} else {
				a = dice * 6.28;
			}
			float ca = cos(a);
			float sa = sin(a);
			vec2 k = vec2(q.x, UV.y * -2.0 + 1.0);
			vec2 r = vec2(k.x * ca - k.y * sa, k.x * sa + k.y * ca) * s;
			v = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
			v.xy += r;
			v -= normalize(v) * (kind == 1 || kind == 4 ? 0.8 : 0.2);
		}
	}
	VERTEX = v;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

// How far p is from the segment a-b.
float seg(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	return length(p - a - ab * clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0));
}

void fragment() {
	if (life < 0.0 || life >= 1.0) {
		discard;
	}
	vec3 hue = hues[which];
	vec4 o = vec4(0.0);
	float px = max(fwidth(q.x) + fwidth(q.y), 0.001) * 0.6;
	if (kind == 0) {
		float taper = max(1.0 - q.x * q.x, 0.0);
		float thin = taper * (1.0 - smoothstep(0.30, 1.0, life));
		// It is drawn from end to end at once, then thins to a hair.
		thin *= 1.0 - smoothstep(-0.1, 0.0, q.x + 1.0 - 2.1 * clamp(life / 0.16, 0.0, 1.0));
		float py = max(fwidth(q.y), 0.001);
		o = over(o, hue, exp(-q.y * q.y / (0.02 + 0.16 * thin)) * 0.6 * thin);
		o = over(o, INK, stroke(q.y, 0.33 * thin, py) * 0.45 * step(0.02, thin));
		o = over(o, hue, stroke(q.y, 0.27 * thin, py) * step(0.02, thin));
		o = over(o, PALE, stroke(q.y, 0.19 * thin, py) * step(0.02, thin));
	} else if (kind == 1) {
		// A note cut out of glass: a slanted lozenge, a straight stem, a flag like a blade.
		vec2 h = q - vec2(-0.30, -0.52);
		h = vec2(h.x * 0.92 + h.y * 0.39, -h.x * 0.39 + h.y * 0.92);
		float d = (abs(h.x) / 0.36 + abs(h.y) / 0.22 - 1.0) * 0.19;
		d = min(d, seg(q, vec2(-0.02, -0.42), vec2(-0.02, 0.80)) - 0.055);
		vec2 f = q - vec2(-0.02, 0.80);
		float blade = max(max(-f.x, f.y + f.x * 0.75), -(f.y + f.x * 1.75 - 0.0) - 0.42 * (1.0 - f.x * 1.2));
		d = min(d, max(blade, f.x - 0.62));
		float left = 1.0 - smoothstep(0.55, 1.0, life);
		o = over(o, hue, exp(-max(d, 0.0) * 9.0) * 0.35);
		o = over(o, INK, (1.0 - smoothstep(0.06, 0.06 + px, d)) * 0.8);
		o = over(o, mix(hue, PALE, 0.35), 1.0 - smoothstep(0.0, px, d));
		o = over(o, PALE, 1.0 - smoothstep(-0.06, -0.06 + px, d));
		o *= left;
	} else if (kind == 2) {
		// A petal: a drop with a notch.
		vec2 p = q;
		float wide = 0.52 * sqrt(max(0.0, 1.0 - p.y * p.y)) * (0.75 + 0.35 * p.y);
		float d = abs(p.x) - wide + 0.25 * smoothstep(0.75, 1.0, p.y) * (1.0 - abs(p.x) * 2.0);
		float in_it = 1.0 - smoothstep(-px, px, d);
		o = over(o, mix(hue, PALE, 0.25 + 0.4 * smoothstep(-1.0, 1.0, p.y)), in_it * 0.95);
		o = over(o, INK, in_it * smoothstep(-0.16, -0.02, d) * 0.35);
		o *= smoothstep(0.0, 0.1, life) * (1.0 - smoothstep(0.6, 1.0, life));
	} else if (kind == 4) {
		// Nine splinters, long and short and thin as needles, thrown out from the middle.
		float r = length(q);
		float k = atan(q.y, q.x) / 6.28318 * 9.0;
		float n = floor(k);
		float off = abs(fract(k) - 0.5) * 2.0;
		float long = 0.62 + 0.38 * fract(sin(n * 12.9 + dice * 78.0) * 437.5);
		float out_to = (1.0 - pow(1.0 - life, 3.0)) * long;
		float from = max(out_to - 0.80 * (1.0 - life * 0.6), 0.0);
		float along = clamp((r - from) / max(out_to - from, 0.001), 0.0, 1.0);
		float in_it = step(from, r) * step(r, out_to);
		float wide = 0.036 / max(big, 1.0) * (1.0 - life) * sin(pow(along, 0.6) * 3.14159) + 0.001;
		float d = off * r * 0.349;
		o = over(o, INK, stroke(d, wide + 0.016 / max(big, 1.0), px) * in_it * 0.4);
		o = over(o, mix(hue, PALE, 0.3), stroke(d, wide + 0.006 / max(big, 1.0), px) * in_it);
		o = over(o, PALE, stroke(d, wide * 0.70, px) * in_it);
		o *= 1.0 - smoothstep(0.5, 1.0, life);
	} else {
		// The knot: a bead of light in a ring of gold, four fine rays.
		float r = length(q);
		float rays = max(1.0 - abs(q.x) * 14.0, 0.0) * (1.0 - abs(q.y)) + max(1.0 - abs(q.y) * 14.0, 0.0) * (1.0 - abs(q.x));
		o = over(o, hue, exp(-r * r * 7.0) * 0.5);
		o = over(o, INK, stroke(r - 0.30, 0.07, px) * 0.6);
		o = over(o, vec3(1.0, 0.84, 0.42), stroke(r - 0.30, 0.045, px));
		o = over(o, PALE, clamp(rays, 0.0, 1.0) * 0.9);
		o = over(o, PALE, 1.0 - smoothstep(0.13, 0.13 + px, r));
		o *= smoothstep(0.0, 0.05, life) * (1.0 - smoothstep(0.94, 1.0, life));
	}
	o *= now.w;
	ALBEDO = to_linear(o.rgb / max(o.a, 0.001));
	ALPHA = o.a;
}
