shader_type spatial;
// A thousand glass butterflies in one draw (combat/chatur_ult/_butterfly_stage.gd). Each leaves the
// pane of the great wings it was, joins the river, parts to its foe and sits there opening
// and closing its wings; those with no foe, and those whose foe fell, keep to the ring.
// They glow together, freeze with their wings wide at the click, and break: the pieces rush
// to the place in the great butterfly over the foes that they had in the wings.
//   the instance's place: its pane in the wings (world), its size half its span
//   INSTANCE_CUSTOM  x how far behind the river's head (0..1), y its dice, z its foe (-1 none),
//                    w its dice on the foe
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "chatur_glass.gdshaderinc"
#include "chatur_glass_river.gdshaderinc"
uniform float fade = 1.0;
// Each foe: its feet and half its width; its height, and when it fell (below 0: it stands).
uniform vec4 feet[12];
uniform vec4 stand[12];
uniform vec3 eye = vec3(0.0, 10.0, 10.0);
uniform float part_at = 2.0;
uniform float glow = 0.0;
// 1: wings spread and still (the click, and on every pulse).
uniform float hush = 0.0;
uniform float broken = -1.0;
uniform float again = 0.5;
uniform mat4 carry = mat4(1.0);
uniform vec3 middle = vec3(0.0);
uniform float lead = 0.02;
varying vec3 v_local;
varying flat vec3 v_mid;
varying flat float v_half;
varying flat float v_seed;
varying flat float v_glass;
varying flat vec3 v_tint;
// How wide they ride: the fine ones keep the middle, the small ones spray round them.
uniform float stray = 1.0;
// 1 for the small ones.
uniform float small = 0.0;
varying float v_glow;
varying float v_gone;

float hash(float x) {
	return fract(sin(x * 91.345 + 3.7) * 47453.5453);
}

void vertex() {
	float seed = INSTANCE_CUSTOM.y;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 start = MODEL_MATRIX[3].xyz;
	v_local = VERTEX;
	v_mid = CUSTOM0.xyz;
	v_half = CUSTOM0.w;
	v_seed = fract(UV2.y + seed);
	v_glass = COLOR.a;
	// The pane keeps its light and shade; the hue is the river's where this one rides.
	float light = clamp(dot(COLOR.rgb, vec3(0.25, 0.5, 0.25)) * 2.6, 0.0, 1.0);
	vec3 hue = palette(hue_at(INSTANCE_CUSTOM.x) + 0.16 * (INSTANCE_CUSTOM.w - 0.5));
	v_tint = mix(COLOR.rgb, hue * mix(1.0, 1.7, light) + vec3(0.06 + 0.34 * light * light), 0.72 * COLOR.a);
	float d1 = hash(seed + 0.11);
	float d2 = hash(seed + 0.37);
	float d3 = hash(seed + 0.73);
	vec3 dice = vec3(d1, d2, d3) - 0.5;
	float a = head - INSTANCE_CUSTOM.x * lag;
	vec3 dir;
	vec3 across;
	vec3 stream = river(max(a, -0.4), dir, across);
	vec3 lift = normalize(cross(across, dir));
	// Its lane in the ribbon: most ride near the middle.
	float lane = (d1 + d2 - 1.0) * stray;
	float flown = step(-1.1, a);
	stream += across * lane + lift * (d3 - 0.5) * 0.5 * stray;
	stream.y += 0.12 * sin(age * 7.0 + seed * 40.0);
	float e = smoothstep(-1.1, 0.5, a);
	vec3 p = mix(start, stream, e);
	p.y += 1.3 * e * (1.0 - e) * (0.4 + d2);
	vec3 nose = normalize(mix(stream - start + vec3(0.0001), dir * 4.0, e));
	vec3 to_eye = normalize(eye - p);
	vec3 back = normalize(vec3(0.0, 0.75, 0.0) + to_eye * 0.7 + lift * 0.35 + dice * 0.6);
	float speed = 1.0;
	// To the foe it was sent to.
	float sat = 0.0;
	float grow_on = 1.0;
	int foe = int(floor(INSTANCE_CUSTOM.z + 0.5));
	if (foe >= 0) {
		vec4 f = feet[foe];
		vec4 s = stand[foe];
		float s1 = INSTANCE_CUSTOM.w;
		float s2 = hash(s1 + 0.5);
		float up = mix(0.16, 1.02, s2);
		float turn = atan(eye.x - f.x, eye.z - f.z) + (s1 - 0.5) * 4.0;
		float bulge = sqrt(max(1.0 - pow((up - 0.48) / 0.62, 2.0), 0.0));
		vec3 skin = vec3(sin(turn), 0.0, cos(turn));
		vec3 seat = f.xyz + skin * (f.w * (0.3 + 0.72 * bulge) + 0.08) + vec3(0.0, up * s.x, 0.0);
		float t = clamp((age - part_at - 0.4 * d2) / 0.6, 0.0, 1.0);
		t = t * t * (3.0 - 2.0 * t);
		if (s.y >= 0.0) {
			t *= 1.0 - smoothstep(s.y, s.y + 0.7, age);
		}
		vec3 go = seat - p;
		vec3 face = normalize(skin + vec3(0.0, 0.25 + 1.5 * (up - 0.5), 0.0));
		float turned = (hash(s1 + 0.9) - 0.5) * 2.2;
		vec3 rise = normalize(vec3(0.0, 1.0, 0.0) - face * face.y);
		vec3 crawl = normalize(rise * cos(turned) + cross(face, rise) * sin(turned));
		p = mix(p, seat, t);
		p.y += 2.6 * t * (1.0 - t);
		nose = normalize(mix(mix(nose, normalize(go + vec3(0.0001)), smoothstep(0.0, 0.25, t)), crawl, smoothstep(0.7, 1.0, t)));
		back = normalize(mix(back, face, smoothstep(0.55, 1.0, t)));
		sat = smoothstep(0.8, 1.0, t);
	}
	// The wings: quick strokes on the way, a slow breath where it sits, wide when all are hushed.
	float phase = seed * 60.0;
	float stroke = 0.3 + 0.85 * sin(age * 24.0 + phase);
	float breath = 0.62 + 0.45 * sin(age * 2.6 + phase);
	float raised = mix(mix(stroke, breath, sat), 0.12, hush);
	grow_on = 1.0 + 0.3 * sat;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	vec3 m = CUSTOM0.xyz;
	vec3 mn = vec3(0.0);
	float which = UV2.x;
	if (which != 0.0) {
		float w = raised - (abs(which) > 1.5 ? 0.14 : 0.0);
		beat(which, w, m, mn);
		beat(which, w, v, n);
	}
	vec3 bx = normalize(cross(nose, back));
	vec3 bz = cross(bx, nose);
	mat3 stance = mat3(bx, nose, bz);
	float grow = size * grow_on * flown * mix(0.5, 1.0, smoothstep(-1.1, -0.4, a));
	vec3 o = stance * v * grow;
	vec3 c = stance * m * grow;
	n = stance * n;
	v_glow = glow;
	v_gone = 0.0;
	if (broken >= 0.0) {
		// Those on a foe break into their four wings and are gone in its flower of blades; those
		// in the ring become one blade each and rush to the great one, the small ones twinkle out.
		bool sat_ = foe >= 0;
		float s4 = sat_ ? 0.31 * (which + 2.0) : 0.5;
		c = vec3(0.0);
		if (sat_ && which != 0.0) {
			vec3 wing = vec3(sign(which) * 0.45, abs(which) > 1.5 ? -0.25 : 0.32, 0.0);
			beat(which, raised, wing, mn);
			c = stance * wing * grow;
		}
		vec3 pd = vec3(hash(s4 + seed), hash(s4 + d1 + 0.2), hash(s4 + d2 + 0.4)) - 0.5;
		vec3 out_dir = normalize(c * 2.0 + pd * 0.5 + back * 0.4 + vec3(0.0, 0.12, 0.0));
		float out_ = 1.0 - exp(-broken * 11.0);
		vec3 at = p + c + out_dir * out_ * (sat_ ? 0.6 + 1.2 * d3 : 0.3);
		float rush = clamp((broken - again * (0.3 + 0.22 * (pd.x + 0.5))) / (again * 0.5), 0.0, 1.0);
		rush = rush * rush;
		vec3 goal = (carry * vec4(start, 1.0)).xyz;
		at = mix(at, goal, rush);
		at.y += 3.2 * rush * (1.0 - rush) * d2;
		mat3 tumble = about(normalize(pd + vec3(0.001, 0.002, 0.003)), broken * 11.0 * (0.4 + d1) * (sat_ ? 1.0 : 0.3));
		vec3 rest = tumble * (o - c);
		n = tumble * n;
		vec3 fly = normalize(mix(out_dir, normalize(goal - p + vec3(0.0001)), sat_ ? step(0.02, rush) : out_));
		float along = dot(rest, fly);
		vec3 thin = rest - fly * along;
		rest = mix(rest, fly * along * (sat_ ? 2.0 : 2.6) + thin * (sat_ ? 0.7 : 0.3), out_);
		o = rest * (1.0 - smoothstep(0.86, 1.0, rush)) * (1.0 - smoothstep(0.02, 0.22, broken) * (sat_ ? 1.0 : small));
		p = at;
		v_glow = mix(glow, 0.4, out_) + rush * 0.5;
		v_gone = step(again, broken);
	}
	vec3 world = p + o;
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 view = normalize(VIEW);
	vec3 sun = normalize((VIEW_MATRIX * vec4(-0.35, 0.72, 0.6, 0.0)).xyz);
	vec4 pane = vec4(lacquer(v_tint, n, view, sun, v_glow), 1.0);
	if (v_glass > 0.5) {
		pane = glaze(v_tint, UV.x, v_half, (v_local.xy - v_mid.xy) / max(v_half, 0.0001), n, view, sun, v_glow, v_seed, lead, 0.55);
	}
	float a = pane.a * fade * (1.0 - v_gone);
	if (a < 0.02) {
		discard;
	}
	ALBEDO = pane.rgb;
	ALPHA = clamp(a, 0.0, 1.0);
}
