shader_type spatial;
// The ground under the golden hand of ฝ่ามือสวรรค์ (combat/chatur_ult/_heaven_palm.gd), one flat
// card: its shadow as it comes down, the circle it will press, then the bent-in print of the
// palm with its sun and its lines glowing and cooling, the cracks that run out of it and the
// ring the last burst sends along the ground.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D ornament : filter_linear_mipmap, repeat_disable;
// Half the card's width, the circle's radius (metres).
uniform float size = 15.0;
uniform float reach = 12.0;
// Where the print lies: x metres to a unit of the hand, y the wrist's distance towards the camera.
uniform vec2 lay = vec2(8.0, -13.6);
// How far to its side the print and the hand above lie.
uniform vec2 aside = vec2(0.0);
// The hand above: x its scale now, y its wrist now, z how high it is, w how dark its shadow.
uniform vec4 above = vec4(8.0, -13.6, 10.0, 0.0);
// 0 open .. 1 closed to a fist: the shadow's shape.
uniform float closed = 0.0;
// The print: x bent in, y how hot, z how far the cracks have run, w its lines gone hot by the second press.
uniform vec4 mark = vec4(0.0);
// The gold light that falls through the clouds, the circle's line.
uniform vec2 light = vec2(0.0);
// The burst's ring: x its radius, y its strength; z the middle it runs from (towards the camera).
uniform vec3 ring = vec3(0.0);
// How dark the field grows outside the circle, in the light of dusk.
uniform float dusk = 0.0;
uniform float fade = 1.0;
uniform float age = 0.0;
uniform vec4 soil : source_color = vec4(0.20, 0.10, 0.04, 1.0);
uniform vec4 ember : source_color = vec4(0.86, 0.27, 0.03, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.74, 0.22, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.96, 0.78, 1.0);
const vec2 LO = vec2(-1.36, -0.30);
const vec2 SPAN = vec2(2.56, 3.20);
const vec2 PALM = vec2(-0.005, 0.625);
varying vec2 at;

void vertex() {
	at = VERTEX.xz * size;
	VERTEX.xz *= size;
}

float dice(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec4 ink(vec2 h) {
	vec2 uv = (h - LO) / SPAN;
	return texture(ornament, vec2(uv.x, 1.0 - uv.y));
}

vec3 hot(float x) {
	vec3 c = mix(ember.rgb * 0.35, ember.rgb, smoothstep(0.02, 0.30, x));
	c = mix(c, gold.rgb, smoothstep(0.28, 0.62, x));
	return mix(c, pale.rgb, smoothstep(0.62, 0.95, x));
}

void fragment() {
	vec3 col = vec3(0.0);
	float a = 0.0;
	float r = length(at);
	float inside = 1.0 - smoothstep(reach - 0.6, reach, r);
	// Dusk round about; the gold that falls through the torn clouds, and the circle's edge.
	float gloom = dusk * smoothstep(reach * 0.55, reach * 1.25, r) * (1.0 - smoothstep(size * 0.72, size, r));
	col = vec3(0.10, 0.035, 0.02) * gloom;
	a = gloom;
	float fall = light.x * (1.0 - smoothstep(reach * 0.35, reach, r)) * (0.75 + 0.25 * noise(at * 0.35 + vec2(age * 0.3)));
	col += gold.rgb * vec3(1.0, 0.72, 0.6) * fall * 0.17;
	float w = fwidth(r);
	float edge = 1.0 - smoothstep(0.05, 0.05 + w * 1.5, abs(r - reach + 0.1));
	float turn = atan(at.x, at.y);
	float tooth = 1.0 - smoothstep(0.0, w * 1.5, abs(r - reach + 0.55) - 0.16 * (0.5 + 0.5 * cos(turn * 48.0)));
	col += (gold.rgb * (edge + tooth * 0.45) + gold.rgb * smoothstep(reach - 2.4, reach, r) * inside * 0.22) * light.y * 0.8;
	// Its shadow: wide and soft while it is high.
	if (above.w > 0.001) {
		float far = clamp(above.z / 16.0, 0.0, 1.0);
		vec2 h = vec2(aside.y - at.x, at.y - above.y) / above.x;
		vec2 mid = vec2(0.0, 1.1);
		h = mid + (h - mid) / (1.0 + far * 0.35);
		float s = (ink(h).a - 0.5) * 0.72;
		float fist = 0.52 - length((h - vec2(0.0, 0.66)) / vec2(1.0, 1.15));
		s = mix(s, fist, closed);
		float soft = mix(0.035, 0.30, far);
		float dark = smoothstep(-soft, soft, s) * above.w;
		col = mix(col, soil.rgb * 0.35 * dark, dark);
		a = a + dark * (1.0 - a);
	}
	if (mark.x > 0.001) {
		vec2 h = vec2(aside.x - at.x, at.y - lay.y) / lay.x;
		vec4 t = ink(h);
		float s = (t.a - 0.5) * 0.72;
		float px = max(fwidth(s), 0.002);
		float print = smoothstep(-px, px, s + 0.01) * mark.x;
		// The bend: a lit lip outside, a dark wall inside on the side away from the light.
		vec2 g = vec2(ink(h + vec2(0.02, 0.0)).a - ink(h - vec2(0.02, 0.0)).a, ink(h + vec2(0.0, 0.02)).a - ink(h - vec2(0.0, 0.02)).a);
		g = normalize(g + vec2(0.0001)) * smoothstep(0.0, 0.02, length(g));
		float lean = dot(g, normalize(vec2(0.5, -0.85)));
		float grit = noise(at * 3.1) * 0.6 + noise(at * 7.3) * 0.4;
		float dent = print * (0.62 + 0.16 * grit);
		col = mix(col, soil.rgb * (0.75 + 0.5 * grit), dent);
		a = a + dent * (1.0 - a);
		float lip = exp(-pow((s + 0.030) / 0.028, 2.0)) * mark.x;
		vec3 clay = mix(soil.rgb * 1.2, vec3(0.93, 0.74, 0.45), clamp(0.5 - 0.6 * lean + 0.3 * grit, 0.0, 1.0));
		col = mix(col, clay, lip * 0.85);
		a = a + lip * 0.85 * (1.0 - a);
		float wall = exp(-pow((s - 0.030) / 0.030, 2.0)) * mark.x * clamp(0.55 - 0.6 * lean, 0.0, 1.0);
		col = mix(col, soil.rgb * 0.3, wall * 0.7);
		a = a + wall * 0.7 * (1.0 - a);
		// The cracks: out of the palm, jagged, thinning; and its own lines torn wide open.
		vec2 q = at - vec2(aside.x - PALM.x * lay.x, PALM.y * lay.x + lay.y);
		float qr = length(q);
		float qa = atan(q.x, q.y);
		float crack = 0.0;
		float glow = 0.0;
		for (int i = -1; i < 2; i++) {
			// The nearest three of fifteen.
			float k = mod(floor(qa / 0.41888 + 0.5) + float(i), 15.0);
			float base = k * 0.41888 + (dice(vec2(k, 3.7)) - 0.5) * 0.24;
			float turned = mod(qa - base + 3.14159, 6.28318) - 3.14159;
			float seg = qr * 0.75;
			float j = floor(seg);
			float side = (mix(dice(vec2(j, k * 3.1)), dice(vec2(j + 1.0, k * 3.1)), fract(seg)) - 0.5) * 1.5;
			float across = abs(turned * qr - side);
			float long = (7.0 + 7.5 * dice(vec2(k, 9.1))) * mark.z;
			float thin = 1.0 - smoothstep(0.0, 1.0, qr / max(long, 0.1));
			float wide = 0.19 * thin * (0.55 + 0.45 * dice(vec2(k, 1.3)));
			crack = max(crack, (1.0 - smoothstep(wide * 0.6, wide + 0.02, across)) * step(0.004, wide));
			glow = max(glow, exp(-across * 2.6) * thin);
		}
		float open = smoothstep(-0.03, 0.03, -s);
		crack *= open * smoothstep(0.0, 0.7, mark.x);
		glow *= open;
		col = mix(col, soil.rgb * 0.25, crack * 0.9);
		a = a + crack * 0.9 * (1.0 - a);
		float heat = mark.y;
		col += hot(heat * 0.85) * crack * heat * 0.9;
		col += ember.rgb * glow * heat * 0.35;
		// The palm's drawing: thin at the first press, torn wide at the second.
		float sunny = 1.0 - smoothstep(0.31, 0.35, length(h - PALM));
		float cut = 0.5 - 0.13 * mark.w * (1.0 - sunny) * (1.0 - smoothstep(1.0, 1.2, h.y));
		float lw = max(fwidth(t.b), 0.004);
		float line = smoothstep(cut - lw, cut + lw, t.b) * mark.x;
		float halo = smoothstep(0.02, 0.5, t.b) * mark.x;
		float beat = 0.88 + 0.12 * sin(age * 7.0 - length(h - PALM) * 8.0);
		float rim = exp(-pow((s - 0.012) / 0.016, 2.0)) * mark.x;
		float bed = smoothstep(0.0, 0.2, s) * mark.x;
		vec3 fire = hot(heat * (0.72 + 0.28 * sunny) * beat);
		col = mix(col, fire, max(line, rim * 0.8) * smoothstep(0.0, 0.16, heat));
		a = max(a, max(line, rim * 0.8) * smoothstep(0.0, 0.16, heat));
		col += ember.rgb * (halo * 0.55 + bed * 0.16 + exp(-abs(s) * 14.0) * 0.4 * mark.x) * heat;
	}
	if (ring.y > 0.001) {
		float d = length(at - vec2(0.0, ring.z)) ;
		float n = noise(vec2(turn * 4.0, age * 3.0)) - 0.5;
		float front = exp(-pow((d - ring.x + n * 0.5) / 0.34, 2.0));
		float wash = smoothstep(ring.x - 4.0, ring.x, d) * step(d, ring.x);
		col += (mix(gold.rgb, pale.rgb, 0.6) * front + gold.rgb * wash * 0.28) * ring.y;
		a = max(a, front * 0.5 * ring.y);
	}
	float out_ = 1.0 - smoothstep(size - 1.2, size, max(abs(at.x), abs(at.y)));
	a = clamp(a, 0.0, 1.0) * fade * out_;
	ALBEDO = col * fade * out_;
	ALPHA = a;
}
