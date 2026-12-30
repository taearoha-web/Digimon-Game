shader_type spatial;
// The gunsights of ล็อกเป้าจากฟ้า: up to twelve in one draw (a MultiMesh; INSTANCE_CUSTOM.x is
// the mark). Each is a card cut into glass splinters, so it can break; a thread of light up
// to the sky; a ring on the ground. The sight snaps on (four brackets close, the ring brakes),
// turns from lime to red and gold, follows its foe, tightens before the great blow and breaks.
// Mixed, not added, and inked in dark teal: it has to read on a sunlit meadow.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "sky_lock.gdshaderinc"
// Seconds a sight takes to lock once it comes up; when the great rockets land.
uniform float snap = 0.26;
uniform float last = 3.0;
// How high the threads run.
uniform float sky = 12.0;
varying vec2 p;
varying flat float part;
varying float t;
varying float broken;
varying vec3 inside;
varying float thin;

void vertex() {
	int i = int(INSTANCE_CUSTOM.x + 0.5);
	vec4 m = marks[i];
	vec4 f = feet[i];
	t = now - f.z;
	broken = now - f.w;
	part = floor(UV2.x + 0.5);
	p = UV;
	inside = COLOR.rgb;
	thin = 1.0;
	if (t < 0.0 || broken > 0.4 || (part > 0.5 && broken > 0.12)) {
		VERTEX = NOWHERE;
	} else {
		vec3 right = INV_VIEW_MATRIX[0].xyz;
		vec3 at = (VIEW_MATRIX * vec4(m.xyz, 1.0)).xyz;
		float pixel = 2.0 * length(at) / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
		float arrive = clamp(t / 0.16, 0.0, 1.0);
		if (part < 0.5) {
			// In front of its foe, whatever its girth, and no bigger on the screen for it.
			float near = 1.0 - min((f.y + 0.7) / max(length(at), 1.0), 0.6);
			float tight = 1.0 - 0.16 * smoothstep(last - 0.5, last - 0.05, now);
			float size = m.w * mix(2.1, 1.0, 1.0 - pow(1.0 - arrive, 3.0)) * tight;
			vec2 q = VERTEX.xy;
			vec3 off = vec3(0.0);
			if (broken > 0.0) {
				vec2 c = CUSTOM0.xy;
				float r = CUSTOM0.z;
				vec2 l = q - c;
				float turn = broken * (4.0 + 9.0 * r) * (r > 0.5 ? 1.0 : -1.0);
				float flip = cos(broken * (7.0 + 11.0 * hash1(r * 7.0)));
				l = vec2(l.x * cos(turn) - l.y * sin(turn), l.x * sin(turn) + l.y * cos(turn));
				l.x *= flip;
				float gone = 1.0 - smoothstep(0.05, 0.4, broken);
				vec2 way = c / max(length(c), 0.2);
				q = c + way * (1.0 - exp(-broken * 5.0)) * (0.7 + 1.3 * r) + l * gone;
				q.y -= broken * broken * (3.0 + 3.0 * r);
			}
			VERTEX = at * near + vec3(q * size, 0.0) * near;
		} else if (part < 1.5) {
			// A thread of light, never thinner than two pixels.
			float up = smoothstep(snap * 0.5, snap * 1.6, t);
			float tall = max(sky - (m.y - f.x), 2.0);
			float y = m.w * 1.12 + VERTEX.y * tall * up;
			float w = max(0.05, pixel * 2.2) * mix(1.0, 0.4, VERTEX.y);
			thin = up;
			VERTEX = (VIEW_MATRIX * vec4(m.xyz + vec3(0.0, y, 0.0) + right * VERTEX.x * w, 1.0)).xyz;
		} else {
			float s = (f.y * 1.5 + 0.75) * mix(1.8, 1.0, 1.0 - pow(1.0 - arrive, 3.0));
			VERTEX = (VIEW_MATRIX * vec4(vec3(m.x, f.x + 0.12, m.z) + vec3(VERTEX.x, 0.0, VERTEX.y) * s, 1.0)).xyz;
		}
		NORMAL = vec3(0.0, 0.0, 1.0);
	}
}

float seg(vec2 q, vec2 a, vec2 b, float w) {
	vec2 d = b - a;
	return length(q - a - d * clamp(dot(q - a, d) / dot(d, d), 0.0, 1.0)) - w;
}

mat2 rot(float a) { return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))); }

void fragment() {
	float px = max(fwidth(p.x) + fwidth(p.y), 0.0001) * 0.75;
	float locked = smoothstep(snap * 0.75, snap, t);
	float beat = locked * (0.5 + 0.5 * cos((t - snap) * 9.0)) * exp(-fract((t - snap) * 1.43) * 1.5);
	vec3 ring_c = mix(lime.rgb, gold.rgb, locked);
	vec3 claw_c = mix(pale.rgb, red.rgb, locked);
	vec3 heart_c = mix(lime.rgb, mix(red.rgb, pale.rgb, 0.35 + 0.65 * beat), locked);
	float a = 0.0;
	vec3 col = ring_c;
	if (part < 0.5) {
		float r = length(p);
		// The outer ring: three arcs, teeth on its rim; it spins up as it comes and brakes on the lock.
		float brake = 1.0 - exp(-t * 7.0);
		float spin = brake * 5.2 + t * 0.35 + smoothstep(last - 0.5, last, now) * 4.0;
		vec2 q = rot(spin) * p;
		float ang = atan(q.y, q.x);
		float third = (fract(ang / 6.2832 * 3.0) - 0.5) * 6.2832 / 3.0;
		float arc = max(abs(r - 0.86) - 0.055, (abs(third) - 0.86) * r);
		float tooth = (fract(ang / 6.2832 * 12.0) - 0.5) * 6.2832 / 12.0;
		float d_ring = min(arc, max(abs(r - 0.965) - 0.05, max(abs(tooth) * r - 0.035, (abs(third) - 0.8) * r)));
		// The inner ring of dashes, turning the other way.
		vec2 k = rot(-spin * 0.7) * p;
		float dash = (fract(atan(k.y, k.x) / 6.2832 * 18.0) - 0.5) * 6.2832 / 18.0;
		d_ring = min(d_ring, max(abs(r - 0.66) - 0.022, (abs(dash) - 0.1) * r));
		// Four brackets close on the lock, a little past their place and back.
		float shutting = clamp(t / snap, 0.0, 1.0);
		float open = 0.42 * (1.0 - shutting) * (1.0 - shutting) - 0.09 * sin(shutting * 3.1416) * step(0.5, shutting);
		vec2 b = abs(p) - vec2(0.98 + open);
		float d_claw = min(seg(b, vec2(0.0), vec2(-0.32, 0.0), 0.055), seg(b, vec2(0.0), vec2(0.0, -0.32), 0.055));
		// Hairs from the four sides, a diamond in the middle: an outline, filled by the lock.
		vec2 h = abs(p);
		float hair = min(max(h.y - 0.028, abs(h.x - 0.45) - 0.12), max(h.x - 0.028, abs(h.y - 0.45) - 0.12));
		d_claw = min(d_claw, hair);
		float gem = (h.x + h.y - 0.17) * 0.7071;
		float d_heart = mix(abs(gem) - 0.026, gem, locked);
		// The lock's flash: one ring thrown outward.
		float since = t - snap;
		float thrown = step(0.0, since) * (1.0 - smoothstep(0.0, 0.28, since));
		float d_flash = abs(r - 0.9 - since * 2.6) - 0.05 * thrown;
		float d = min(min(d_ring, d_claw), d_heart);
		float line = 1.0 - smoothstep(-px, px, d);
		float ink = 1.0 - smoothstep(-px, px, d - 0.05);
		col = d_ring < min(d_claw, d_heart) ? ring_c : (d_claw < d_heart ? claw_c : heart_c);
		// A white heart in every line, so that it shines without a bloom.
		col = mix(col, pale.rgb, (1.0 - smoothstep(-0.05, -0.012, d)) * 0.75 * (1.0 - locked * 0.3));
		col = mix(deep.rgb, col, line);
		a = max(line, ink * 0.82);
		float glass = (1.0 - smoothstep(0.8, 0.82, r)) * (0.05 + 0.1 * locked * beat);
		col = mix(mix(ring_c, red.rgb, locked * 0.5), col, clamp(a + 0.001, 0.0, 1.0));
		a = max(a, glass);
		float fl = (1.0 - smoothstep(-px, px, d_flash)) * thrown;
		col = mix(col, pale.rgb, fl);
		a = max(a, fl * thrown);
		if (broken > 0.0) {
			// Splinters of clear glass, their edges alight, what was drawn on them still there.
			float rim = 1.0 - smoothstep(0.015, 0.045, min(inside.x, min(inside.y, inside.z)));
			col = mix(mix(gold.rgb, col, line), pale.rgb, rim * 0.8);
			a = max(line, max(0.08, 0.6 * rim)) * (1.0 - smoothstep(0.12, 0.4, broken)) * (1.0 - step(1.25, r) * 0.8);
		}
	} else if (part < 1.5) {
		// Dashes of light running up the thread.
		float run = fract(p.y * 9.0 - now * 2.4);
		float on = 0.42 + 0.58 * smoothstep(0.45, 0.6, run);
		col = mix(ring_c, pale.rgb, 0.35 + 0.4 * on);
		a = on * (1.0 - p.y * 0.85) * mix(0.95, 0.7, locked) * thin;
		a *= 1.0 - 0.5 * smoothstep(snap + 0.4, snap + 1.0, t);
	} else {
		float r = length(p);
		float ang = atan(p.y, p.x) + now * 0.9;
		float q = (fract(ang / 6.2832 * 4.0) - 0.5) * 6.2832 / 4.0;
		// Four arcs and between them four arrows pointing in.
		float d = max(abs(r - 0.86) - 0.045, (0.24 - abs(q)) * r);
		vec2 v = vec2(abs(q) * r, r - 0.7);
		d = min(d, max(v.x * 0.9 - v.y * 0.62, abs(v.y - 0.11) - 0.13));
		float line = 1.0 - smoothstep(-px, px, d);
		float ink = 1.0 - smoothstep(-px, px, d - 0.05);
		col = mix(deep.rgb, mix(ring_c, pale.rgb, 0.12), line);
		a = max(line * 0.95, ink * 0.6);
	}
	a *= shut * (part > 0.5 ? 1.0 - smoothstep(0.0, 0.12, broken) : 1.0);
	if (a < 0.02) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
