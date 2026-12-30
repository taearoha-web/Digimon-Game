shader_type spatial;
// The two golden swan harps of สายพิณตัดฟ้า (combat/chatur_ult/_sky_harp.gd), one mesh: carved
// gold with bright edges, rose light in its inlays, and the pools of light they rise out of.
// COLOR.r tone, COLOR.g the part (in eighths), COLOR.a opacity, CUSTOM0.y a phase; UV as the
// dragon's Clay lays it. WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
uniform vec4 deep : source_color = vec4(0.40, 0.12, 0.22, 1.0);
uniform vec4 amber : source_color = vec4(0.93, 0.60, 0.15, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.86, 0.36, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.97, 0.80, 1.0);
uniform vec4 rose : source_color = vec4(1.0, 0.42, 0.72, 1.0);
uniform vec4 blush : source_color = vec4(1.0, 0.82, 0.93, 1.0);
// x how far it has risen (0..1), y the clock, z how hard it rings, w how much has gone to light.
uniform vec4 now = vec4(1.0, 0.0, 0.0, 0.0);
// How much further out than sculpted the two stand.
uniform float apart = 0.0;
// How bright the rose light burns.
uniform float lamp = 0.6;
const float TALL = 8.4;
varying flat float part;
varying float high;
varying float phase;
varying vec3 spot;

void vertex() {
	part = floor(COLOR.g * 8.0 + 0.5);
	phase = CUSTOM0.y;
	VERTEX.x += sign(VERTEX.x) * apart;
	high = 0.0;
	spot = VERTEX;
	if (abs(part - 5.0) > 0.5) {
		// It rings: a fast small shake, more at the head than at the foot.
		float loose = 0.012 + 0.012 * VERTEX.y;
		VERTEX.x += sin(now.y * 95.0 + VERTEX.y * 2.0) * loose * now.z;
		if (part > 1.5 && part < 2.5) {
			// Feathers breathe with it.
			float tip = UV.y * UV.y;
			VERTEX.y += sin(now.y * 3.0 + phase * 20.0) * 0.10 * tip + now.z * 0.25 * tip;
		}
		high = VERTEX.y;
		spot = VERTEX;
		VERTEX.y -= (1.0 - now.x) * TALL;
	}
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	vec3 sun = normalize((VIEW_MATRIX * vec4(-0.35, 0.85, 0.4, 0.0)).xyz);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.40, 0.47, lit) * 0.55 + smoothstep(0.74, 0.80, lit) * 0.45;
	float tone = COLOR.r;
	float rim = smoothstep(0.62, 0.86, 1.0 - facing);
	float a = COLOR.a;
	vec3 col;
	if (part < 0.5) {
		// The body: rows of small round feathers laid one over the other, towards the tail.
		vec2 g = vec2(UV.x * 1.9, UV.y * 13.0);
		float w = max(fwidth(g.x) + fwidth(g.y), 0.0001);
		float row = floor(g.x);
		vec2 c = vec2(fract(g.x), fract(g.y + 0.5 * mod(row, 2.0)) - 0.5);
		float bow = c.x - 0.42 * (1.0 - 4.0 * c.y * c.y);
		float lap = bow > 0.0 ? c.x - 0.42 * (1.0 - 4.0 * c.y * c.y) : bow + 1.0;
		float line = (1.0 - smoothstep(0.05, 0.05 + w, abs(bow))) * (1.0 - smoothstep(0.25, 0.6, w));
		col = mix(deep.rgb, amber.rgb, clamp(tone * 0.3 + band * 0.55 + lap * 0.30, 0.0, 1.0));
		col = mix(col, gold.rgb, clamp(smoothstep(0.35, 1.0, band) * 0.6 + lap * 0.35 * band, 0.0, 1.0));
		col = mix(col, pale.rgb, line * (0.35 + 0.5 * band));
	} else if (part < 1.5) {
		// Neck, head, mouldings: plain polished gold.
		col = mix(deep.rgb, amber.rgb, clamp(tone * 0.4 + band * 0.75, 0.0, 1.0));
		col = mix(col, gold.rgb, smoothstep(0.45, 0.9, band * (0.6 + 0.6 * tone)));
		col = mix(col, pale.rgb, smoothstep(0.90, 0.97, lit) * 0.8);
	} else if (part < 2.5) {
		// A feather, a flame of กนก: UV.x 0 on its edges, 1 on its spine; UV.y root to tip.
		float w = max(fwidth(UV.x), 0.0001);
		float edge = 1.0 - smoothstep(0.10, 0.10 + w * 1.2, UV.x - w * 0.6);
		float vein = smoothstep(0.90 - w, 0.97, UV.x) * (1.0 - UV.y);
		float ramp = clamp(UV.y * 0.80 + tone * 0.22 + (band - 0.45) * 0.42, 0.0, 1.0);
		col = mix(mix(deep.rgb, amber.rgb, smoothstep(0.05, 0.45, ramp)), gold.rgb, smoothstep(0.45, 0.9, ramp));
		col = mix(col, pale.rgb, smoothstep(0.90, 1.15, UV.y + 0.25 * band));
		col = mix(col, rose.rgb, vein * 0.8);
		col = mix(col, pale.rgb, edge);
		rim *= 0.3;
	} else if (part < 3.5) {
		// Ivory: the beak, the bridge.
		col = mix(amber.rgb, pale.rgb, clamp(tone * 0.6 + band * 0.6, 0.0, 1.0));
	} else if (part < 4.5) {
		// Rose light set in the gold: pale at its heart, a dark setting at tone 0.
		float beat = 0.5 + 0.5 * sin(now.y * 5.0 + phase * 25.0);
		col = mix(rose.rgb, blush.rgb, clamp(facing * lamp * 1.3 - 0.35 + beat * 0.12, 0.0, 1.0));
		col = mix(col, vec3(1.0), clamp(lamp - 0.75, 0.0, 1.0) * facing);
		col = mix(deep.rgb * 0.6, col, step(0.05, tone));
		rim = 0.0;
	} else if (part > 5.5) {
		// The soundboard: rose glass, a vine of gold let into it, light running up it when it rings.
		vec2 q = vec2((UV.x - 0.5) * 2.0, UV.y);
		float open = 0.62 * pow(sin(3.14159 * clamp(UV.y, 0.0, 1.0)), 0.55) * 2.0;
		float rim_near = 1.0 - smoothstep(0.0, 0.55, open - abs(q.x));
		float run = smoothstep(0.55, 1.0, sin(UV.y * 9.0 - now.y * 14.0)) * clamp(now.z * 1.6, 0.0, 1.0);
		col = mix(rose.rgb, deep.rgb, clamp(0.28 + rim_near * 0.62 - lamp * 0.25, 0.0, 1.0));
		col = mix(col, blush.rgb, clamp(run * 0.7 + (1.0 - abs(q.x)) * lamp * 0.32, 0.0, 1.0));
		float vine = q.x - 0.42 * open * sin(UV.y * 21.0);
		float w = max(fwidth(vine), 0.0001);
		float line = 1.0 - smoothstep(0.035, 0.035 + w * 1.3, abs(vine));
		// Leaves curl off it at every bend.
		float bend = fract(UV.y * 21.0 / 3.14159 - 0.5) - 0.5;
		float hand = sign(sin(UV.y * 21.0));
		vec2 leaf = vec2(q.x - hand * open * 0.30, bend * 0.55);
		float d = length(leaf) - 0.17;
		float ring = 1.0 - smoothstep(0.03, 0.03 + w * 1.3, abs(d + 0.05));
		col = mix(col, mix(gold.rgb, pale.rgb, 0.3 + run * 0.7), clamp(max(line, ring), 0.0, 1.0) * step(abs(q.x), open - 0.06));
		rim = 0.0;
	} else {
		// The pool of light it rises from (flat on the ground, UV 0..1).
		vec2 q = UV * 2.0 - 1.0;
		float r = length(q);
		float k = atan(q.y, q.x);
		// A bow of light under the bow of gold: strongest while it rises.
		float glow = pow(max(1.0 - r, 0.0), 1.5);
		float rays = 0.75 + 0.25 * sin(k * 9.0 + now.y * 2.0) * sin(k * 5.0 - now.y * 1.3);
		col = mix(rose.rgb, gold.rgb, clamp(glow * 1.6, 0.0, 1.0));
		col = mix(col, pale.rgb, smoothstep(0.55, 1.0, glow));
		a = clamp(glow * rays * mix(1.5, 0.55, smoothstep(0.6, 1.0, now.x)), 0.0, 0.85) * smoothstep(0.0, 0.12, now.x);
		a *= clamp(lamp, 0.0, 1.0) * (1.0 - now.w);
		ALBEDO = col;
		ALPHA = clamp(a, 0.0, 1.0);
		rim = -1.0;
	}
	if (rim > -0.5) {
		col = mix(col, mix(gold.rgb, pale.rgb, 0.7), rim * 0.9);
		// The glow of the ground on what is just out of it.
		float wet = 1.0 - smoothstep(0.0, 1.3, high - (1.0 - now.x) * TALL);
		col = mix(col, mix(rose.rgb, pale.rgb, 0.45), wet * 0.55 * step(now.x, 0.985));
		// Gone to light from the foot up: it breaks into round beads of gold that shrink away.
		float gone = clamp(now.w * 1.7 - clamp(high / 7.5, 0.0, 1.0) * 0.7, 0.0, 1.0);
		if (gone > 0.0) {
			float bead = length(fract(spot * 3.6) - 0.5);
			if (bead > 0.88 * (1.0 - gone) * (1.0 - gone * 0.3)) {
				discard;
			}
			col = mix(col, mix(gold.rgb, pale.rgb, 0.55), smoothstep(0.0, 0.35, gone) * 0.9);
		}
		ALBEDO = col;
		ALPHA = a * (1.0 - smoothstep(0.8, 1.0, gone));
	}
}
