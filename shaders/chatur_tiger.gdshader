shader_type spatial;
// The flame tiger of หมัดพันพยัคฆ์ (combat/chatur_ult/_tiger_kit.gd): its head, and the paws the
// punches throw. See-through amber fur under licking strokes of flame, stripes of dark ink that
// burn at their edges, a lit rim. One mesh, one draw: solid parts first in the index order,
// depth written, so the glassy fur blends over them and never over itself.
// swarm 1: a MultiMesh of paws. Each flies along its own +Z and lands at its origin;
// INSTANCE_CUSTOM: x when it is thrown (on "now.x"), y its seed, z how far it hooks sideways,
// w the metres it comes from.
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
// x the clock, y how wide the jaw is open, z how much of it has formed (0..1), w how much has
// burnt away.
uniform vec4 now = vec4(0.0, 0.0, 1.0, 0.0);
uniform vec4 deep : source_color = vec4(0.42, 0.07, 0.01, 1.0);
uniform vec4 fire : source_color = vec4(0.97, 0.36, 0.03, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.74, 0.2, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.96, 0.8, 1.0);
uniform vec4 ink : source_color = vec4(0.13, 0.03, 0.015, 1.0);
// How much of the fur one sees through.
uniform float glass : hint_range(0.0, 1.0) = 0.2;
// The flames behind the head reach this many times their length.
uniform float tail = 1.0;
uniform int swarm = 0;
uniform float flight = 0.12;
uniform float splash = 0.13;
varying flat float part;
varying float gone;
varying vec3 spot;

const vec2 HINGE = vec2(-0.3, -0.12);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.55);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	part = floor(COLOR.g * 8.0 + 0.5);
	vec4 move = CUSTOM0;
	float t = now.x;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	gone = now.w;
	if (move.w > 0.5) {
		float g = now.y * 0.92;
		vec2 h = v.yz - HINGE;
		float c = cos(g);
		float s = sin(g);
		v.yz = HINGE + vec2(c * h.x - s * h.y, s * h.x + c * h.y);
		n.yz = vec2(c * n.y - s * n.z, s * n.y + c * n.z);
	}
	float seed = float(swarm) * INSTANCE_CUSTOM.y * 9.0;
	v.x += sin(t * 17.0 + v.z * 2.6 + move.y + seed) * move.x;
	v.y += cos(t * 14.0 + v.z * 2.2 + move.y * 1.7 + seed) * move.x * 0.8;
	if (v.z < -0.7) {
		v.z = -0.7 + (v.z + 0.7) * tail;
	}
	spot = v;
	if (swarm == 1) {
		float lt = t - INSTANCE_CUSTOM.x;
		float p = clamp(lt / flight, 0.0, 1.0);
		float after = clamp((lt - flight) / splash, 0.0, 1.0);
		float along = p * p * (0.4 + 0.6 * p);
		// It swells out of nothing, stretches with its speed, flattens where it lands.
		float big = smoothstep(0.0, 0.45, p) * (1.0 + after * 0.35);
		v *= big;
		v.z *= (v.z < 0.0 ? 1.0 + 0.35 * p * (1.0 - after) : 1.0) * (1.0 - after * 0.55);
		float left = 1.0 - along;
		v.z -= left * INSTANCE_CUSTOM.w;
		v.x += INSTANCE_CUSTOM.z * sin(along * 3.14159) * 0.9;
		gone = after;
		if (lt < 0.0 || after >= 1.0) {
			v = vec3(0.0, -1000.0, 0.0);
		}
	}
	VERTEX = v;
	NORMAL = n;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	vec3 sun = normalize((VIEW_MATRIX * vec4(0.25, 0.9, 0.35, 0.0)).xyz);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.36, 0.46, lit) * 0.55 + smoothstep(0.72, 0.82, lit) * 0.45;
	float tone = COLOR.r;
	float rim = smoothstep(0.55, 0.82, 1.0 - facing);
	vec3 col;
	float a = COLOR.a;
	if (part < 0.5) {
		// Fur: strokes of flame lying back along it (UV.x metres along, UV.y once round).
		float row = noise(vec2(UV.y * 74.0, UV.x * 3.1 + now.x * 1.9));
		float lick = smoothstep(0.52, 0.66, row) - 0.75 * smoothstep(0.66, 0.92, row);
		float ramp = clamp(tone * 0.6 + band * 0.3 - 0.07 + (row - 0.5) * 0.2, 0.0, 1.0);
		col = mix(deep.rgb, fire.rgb, smoothstep(0.0, 0.42, ramp));
		col = mix(col, gold.rgb, smoothstep(0.42, 0.78, ramp));
		col = mix(col, pale.rgb, smoothstep(0.7, 0.86, ramp));
		col = mix(col, mix(gold.rgb, pale.rgb, tone), lick * 0.35);
		col = mix(col, pale.rgb, smoothstep(0.72, 0.98, tone) * (0.55 + 0.4 * band));
		a = mix(1.0 - glass, 1.0, max(max(lick * 0.6, rim), smoothstep(0.6, 0.9, tone)));
	} else if (part < 1.5) {
		// Skin and limbs: painted, two bands of light.
		float ramp = clamp(tone * 0.6 + band * 0.3 - 0.05, 0.0, 1.0);
		col = mix(mix(deep.rgb, fire.rgb, smoothstep(0.0, 0.45, ramp)), gold.rgb, smoothstep(0.42, 0.78, ramp));
		col = mix(col, pale.rgb, smoothstep(0.72, 0.88, ramp));
	} else if (part < 2.5) {
		// A flame: UV.x 0 on its two edges, 1 on its spine; UV.y root to tip.
		// Drawn in ink: a burnt line round it, a bright one inside that.
		float w = clamp(fwidth(UV.x), 0.0001, 0.13);
		float edge = 1.0 - smoothstep(0.17, 0.17 + w, UV.x - w * 0.7);
		float line = 1.0 - smoothstep(0.02, 0.02 + w, UV.x - w * 0.9);
		float ramp = clamp(UV.y * 0.68 + tone * 0.5 + (band - 0.5) * 0.24, 0.0, 1.0);
		col = mix(mix(deep.rgb * 1.3, fire.rgb, smoothstep(0.0, 0.34, ramp)), gold.rgb, smoothstep(0.42, 0.95, ramp));
		// A dark vein up its middle, a stripe across the longest.
		col = mix(col, deep.rgb, smoothstep(0.7, 0.95, UV.x) * (1.0 - UV.y) * 0.45);
		float bar = UV.y * 2.5 + UV.x * 0.22;
		float inked = smoothstep(0.62, 0.68, fract(bar)) * (1.0 - smoothstep(0.86, 0.94, fract(bar)));
		col = mix(col, ink.rgb, inked * step(tone, 0.3) * step(UV.y, 0.8) * step(0.12, UV.y));
		col = mix(col, mix(gold.rgb, pale.rgb, 0.1 + 0.6 * UV.y), edge * 0.9);
		col = mix(col, deep.rgb, line);
		rim = 0.0;
	} else if (part < 3.5) {
		// Fangs and claws.
		col = mix(gold.rgb, pale.rgb * 1.04, clamp(tone * 0.55 + band * 0.7, 0.0, 1.0));
		rim *= 0.4;
	} else if (part < 4.5) {
		// Pure light: eyes, whiskers, the fire in its throat (tone 0: a dark slit).
		col = mix(ink.rgb, fire.rgb, smoothstep(0.02, 0.3, tone));
		col = mix(col, gold.rgb, smoothstep(0.3, 0.6, tone));
		col = mix(col, pale.rgb, smoothstep(0.6, 1.0, tone));
		rim = 0.0;
	} else {
		// A stripe of ink: UV.x 0 on its edges, 1 along its middle; its edges smoulder.
		float w = max(fwidth(UV.x), 0.0001);
		float glow = 0.5 + 0.5 * sin(now.x * 9.0 - UV.y * 7.0 + spot.z * 4.0);
		float edge = 1.0 - smoothstep(0.16, 0.24 + w, UV.x);
		col = mix(ink.rgb, fire.rgb * (0.65 + 0.35 * glow), edge * 0.9);
		rim = 0.0;
	}
	col = mix(col, mix(gold.rgb, pale.rgb, 0.5), rim * 0.8);
	col = mix(col, deep.rgb, step(0.01, rim) * smoothstep(0.84, 0.93, 1.0 - facing));
	// It gathers out of licking fire, and burns away the same.
	float grain = noise(spot.xy * 5.0 + vec2(spot.z * 3.0, now.x * 2.0)) * 0.6 + noise(spot.zy * 11.0) * 0.4;
	float front = now.z * 1.5 - 0.25 - grain * 0.6 - clamp(0.35 - spot.z * 0.25, 0.0, 0.65);
	float left = 1.0 - gone * 1.35 + grain * 0.35;
	float cut = min(now.z >= 1.0 ? 1.0 : front, gone > 0.0 ? left - 0.25 : 1.0);
	if (cut < 0.0) {
		discard;
	}
	col = mix(mix(gold.rgb, pale.rgb, 0.6), col, smoothstep(0.0, 0.16, cut));
	col = mix(col, mix(gold.rgb, pale.rgb, 0.5), smoothstep(0.0, 0.7, gone) * 0.55);
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
