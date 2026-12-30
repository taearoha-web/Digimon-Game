shader_type spatial;
// The floor of วิหารศักดิ์สิทธิ์ (combat/star_art/_sanctum_kit.gd): the light of a rose window
// lying on the grass. A garland of gilded feathers is its rim (where a friend must stand
// inside), twelve panes of faint coloured light its rose, a gilded seal the Priest's place.
// Every two seconds a breath of light runs from the seal to the rim. One card, one draw.
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 ink : source_color = vec4(0.40, 0.20, 0.05, 1.0);
uniform vec4 amber : source_color = vec4(0.80, 0.45, 0.10, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.78, 0.30, 1.0);
uniform vec4 ivory : source_color = vec4(1.0, 0.95, 0.80, 1.0);
uniform vec4 rose : source_color = vec4(1.0, 0.74, 0.70, 1.0);
uniform vec4 azure : source_color = vec4(0.70, 0.89, 1.0, 1.0);
uniform vec4 mint : source_color = vec4(0.72, 0.98, 0.80, 1.0);
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
// The ring's radius in metres, the card's half size in rings.
uniform float metres = 8.0;
uniform float span = 1.12;
// How much of it is written (0..1, round the circle), the Priest's own seal alone.
uniform float drawn = 1.0;
uniform float core = 1.0;
// Seconds between two healing breaths (0: none yet), when the pillar strikes the ground, when
// the last crest leaves.
uniform float beats = 0.0;
uniform float land = 0.0;
uniform float last = 99.0;
uniform float jolt_at = -9.0;
uniform vec2 jolt = vec2(0.0);
const float TURN = 6.2831853;

vec4 lay(vec4 under, vec3 c, float a) {
	a = clamp(a, 0.0, 1.0);
	float out_a = a + under.a * (1.0 - a);
	return vec4(mix(under.rgb, c, out_a > 0.0 ? a / out_a : 0.0), out_a);
}

void fragment() {
	float breath = beats > 0.0 ? (age >= last ? age - last : mod(age, beats)) : 9.0;
	float struck = beats > 0.0 && age >= land ? age - land : 9.0;
	vec2 p = (UV * 2.0 - 1.0) * span;
	p.y = -p.y;
	float r = length(p);
	float a = atan(p.y, p.x);
	float w = max(length(vec2(dFdx(r), dFdy(r))), 0.0005);
	vec4 c = vec4(ivory.rgb, 0.0);
	// Light lying inside the ring, more of it towards the rim.
	float inside = 1.0 - smoothstep(0.96, 0.975, r);
	c = lay(c, mix(gold.rgb, ivory.rgb, 0.72), inside * (0.16 + 0.12 * smoothstep(0.55, 0.98, r)));
	// The rose: twelve pointed panes, a roundel between each two.
	float n = a / TURN * 12.0;
	float da = (fract(n) - 0.5) / 12.0 * TURN;
	float pane = mod(floor(n), 3.0);
	vec2 q = vec2(r * cos(da), r * sin(da));
	// A pointed arch: narrow at the seal, widest at three quarters, a point near the rim.
	float t = clamp((q.x - 0.26) / 0.56, 0.0, 1.0);
	float wide = 0.150 * pow(t, 0.75) * pow(1.0 - t, 0.42) * 1.9;
	float d = wide - abs(q.y);
	float in_pane = step(0.26, q.x) * step(q.x, 0.82);
	vec3 glass = pane < 0.5 ? mix(gold.rgb, ivory.rgb, 0.5) : (pane < 1.5 ? rose.rgb : azure.rgb);
	c = lay(c, glass, in_pane * smoothstep(0.0, w * 1.5, d) * (0.40 + 0.22 * smoothstep(0.1, 0.9, t) + 0.09 * step(0.0, q.y)));
	float lead = (1.0 - smoothstep(0.0035 + w * 0.3, 0.0035 + w * 1.3, abs(d))) * in_pane;
	c = lay(c, amber.rgb, lead * 0.55);
	float inner = (1.0 - smoothstep(0.002, 0.002 + w, abs(d - 0.020))) * in_pane * step(0.02, d + 0.01);
	c = lay(c, ivory.rgb, inner * 0.42);
	float da2 = (fract(n + 0.5) - 0.5) / 12.0 * TURN;
	vec2 q2 = vec2(r * cos(da2), r * sin(da2)) - vec2(0.80, 0.0);
	float rd = length(q2);
	c = lay(c, mint.rgb, (1.0 - smoothstep(0.050, 0.050 + w, rd)) * 0.34);
	c = lay(c, amber.rgb, (1.0 - smoothstep(0.003 + w * 0.3, 0.003 + w * 1.3, abs(rd - 0.053))) * 0.7);
	c = lay(c, ivory.rgb, (1.0 - smoothstep(0.014, 0.014 + w, rd)) * 0.75);
	// The rim: a gold line, then a garland of feathers.
	c = lay(c, gold.rgb, 1.0 - smoothstep(0.004 + w * 0.2, 0.004 + w * 1.2, abs(r - 0.915)));
	float g = a / TURN * 44.0;
	for (int i = 1; i >= 0; i--) {
		// Each lies along the ring; its tip covers the root of the one before it.
		float u = (fract(g) + float(i)) / 1.36;
		float v = (r - 0.962) / 0.046 + mix(0.55, -0.62, u) + 0.35 * sin(u * 3.1);
		float hw = 0.95 * pow(clamp(u + 0.02, 0.0, 1.0), 0.42) * pow(clamp(1.0 - u, 0.0, 1.0), 0.55);
		float wv = min(w / 0.046, 0.5);
		float on = step(u, 1.0);
		float leaf = on * (1.0 - smoothstep(hw, hw + wv, abs(v)));
		c = lay(c, ink.rgb, on * (1.0 - smoothstep(hw + 0.09, hw + 0.09 + wv, abs(v))) * 0.62);
		float barb = smoothstep(0.45, 0.75, fract((u - abs(v) * 0.10) * 9.0)) * (1.0 - smoothstep(0.08, 0.3, w / 0.050));
		vec3 plume = mix(mix(gold.rgb, ivory.rgb, 0.60 + 0.40 * step(0.0, v)), amber.rgb, barb * 0.22);
		plume = mix(plume, gold.rgb, 1.0 - smoothstep(0.0, 0.32, u));
		c = lay(c, plume, leaf);
		c = lay(c, amber.rgb, leaf * (1.0 - smoothstep(0.07, 0.07 + wv, abs(v))) * step(u, 0.90) * 0.95);
	}
	// The breath: a scalloped crest running to the rim, soft light behind it.
	float x = clamp(breath / 1.15, 0.0, 1.0);
	float crest = mix(0.14, 1.0, 1.0 - (1.0 - x) * (1.0 - x)) + 0.012 * abs(sin(a * 12.0)) * (1.0 - x);
	float left = (1.0 - smoothstep(0.55, 1.0, x)) * step(breath, 1.15);
	float behind = crest - r;
	c = lay(c, mix(mint.rgb, ivory.rgb, 0.35), step(0.0, behind) * exp(-behind * 6.0) * 0.62 * left);
	c = lay(c, ivory.rgb, (1.0 - smoothstep(0.010 + w * 0.3, 0.010 + w * 1.5, abs(behind))) * 0.95 * left);
	c = lay(c, amber.rgb, (1.0 - smoothstep(0.0, 0.004 + w * 1.2, abs(behind + 0.013 + w))) * 0.45 * left);
	// The blow of the landing: a hard ring of light, wide and short.
	float b = clamp(struck / 0.55, 0.0, 1.0);
	float hit = mix(0.10, 0.62, 1.0 - pow(1.0 - b, 3.0));
	c = lay(c, gold.rgb, (1.0 - smoothstep(0.0, 0.10 * (1.0 - b) + 0.01, abs(r - hit))) * (1.0 - b) * step(struck, 0.55) * 0.9);
	// Written round the circle as he prays.
	float turned = fract(a / TURN + 0.75);
	c.a *= max(1.0 - smoothstep(drawn - 0.03, drawn, turned), step(0.999, drawn));
	// The Priest's seal: gilded, four sockets for the clasps, a star between them.
	float m = r * metres;
	float wm = w * metres;
	float seal = (1.0 - smoothstep(2.0, 2.0 + wm, m)) * core;
	vec4 k = vec4(amber.rgb, 0.0);
	k = lay(k, ink.rgb, 1.0 - smoothstep(2.0, 2.0 + wm, m));
	k = lay(k, mix(gold.rgb, amber.rgb, smoothstep(0.7, 1.9, m)), 1.0 - smoothstep(1.92, 1.92 + wm, m));
	float line_ = 1.0 - smoothstep(0.02 + wm * 0.2, 0.02 + wm * 1.2, abs(m - 1.76));
	line_ = max(line_, 1.0 - smoothstep(0.02 + wm * 0.2, 0.02 + wm * 1.2, abs(m - 1.22)));
	float beads = a / TURN * 32.0;
	vec2 bead = vec2((fract(beads) - 0.5) / 32.0 * TURN * 1.49, m - 1.49);
	line_ = max(line_, 1.0 - smoothstep(0.07, 0.07 + wm, length(bead)));
	float eight = cos((fract(a / TURN * 8.0) - 0.5) / 8.0 * TURN);
	float star = m * eight;
	float point_ = 0.52 + 0.64 * pow(abs(fract(a / TURN * 8.0) - 0.5) * 2.0, 1.6);
	k = lay(k, ivory.rgb, (1.0 - smoothstep(0.0, wm, m - point_)) * 0.85);
	k = lay(k, amber.rgb, (1.0 - smoothstep(0.02, 0.02 + wm, abs(m - point_))) * 0.9);
	k = lay(k, ivory.rgb, line_ * 0.95);
	float lit = exp(-struck * 5.0) + exp(-breath * 3.5) * 0.35;
	float jt = age - jolt_at;
	vec2 dir = m > 0.01 ? p / r : vec2(0.0);
	lit += step(0.0, jt) * exp(-jt * 5.0) * 0.4 * max(dot(dir, vec2(-jolt.x, jolt.y)), 0.0);
	k.rgb = mix(k.rgb, ivory.rgb, clamp(lit * 0.8, 0.0, 0.85));
	c = lay(c, k.rgb, seal * k.a);
	c.a *= fade;
	if (c.a < 0.004) {
		discard;
	}
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
