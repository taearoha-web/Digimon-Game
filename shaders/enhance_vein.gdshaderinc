// Shared by the veins of light of wing aura look F · ปีกประกายอัสนี (EnhanceFx._wing_sparks:
// shaders/enhance_wing_vein on feathers, enhance_cape_vein on a cape's cloth). Calm between
// surges: a thin, steady line; where the surge passes the line turns white-hot, widens and
// crackles (re-struck many times a second), a glow trailing behind it, and the vein's tip
// flashes as it arrives. A vein rises out of nothing over its first stretch (thin and dim
// where the veins of a wing set out close together) and on a pale surface it wears a thin
// dark hem, so its light reads on white. A mesh of strips, one per vein; per vertex: UV
// (side, t along the vein), COLOR (seed, the vein's place across the fan 0..1, free, tier:
// drawn while tier < density). amp and width are world units in the view plane (EnhanceFx
// scales them to the size of the wings they lie on).

uniform vec4 color_a : source_color = vec4(0.6, 0.85, 1.0, 1.0);
// The surge's own colour (the step's complementary colour from +13).
uniform vec4 color_b : source_color = vec4(0.6, 0.85, 1.0, 1.0);
uniform float density = 1.0;
// Surges a second, and how many are in flight at once (1 or 2).
uniform float rate = 0.5;
uniform float waves = 1.0;
// How far apart in time the first and the last vein of the fan are struck (of a surge's period).
uniform float sweep = 0.3;
// The vein's steady light between surges.
uniform float rest = 0.22;
uniform float energy = 1.5;
uniform float width = 0.02;
uniform float amp = 0.045;
uniform float segs = 10.0;
// The flash on a vein's tip as the surge arrives (0: none).
uniform float glint = 0.0;
// The dark hem round the vein's light on a pale surface: its colour, and how strong it is
// (0: none, on a dark or a deep-coloured surface).
uniform vec4 color_hem : source_color = vec4(0.4, 0.24, 0.04, 1.0);
uniform float hem = 0.0;

varying float v_side;
varying float v_light;
varying float v_head;

vec2 vein_hash(float n) {
	return fract(sin(vec2(n * 12.9898 + 1.3, n * 78.233 + 2.9)) * 43758.5453);
}

// How strongly the surge's head sits on point t of a vein at [clock] (0..1).
float vein_head(float t, float clock) {
	float best = 0.0;
	for (int w = 0; w < 2; w++) {
		if (float(w) >= waves) {
			break;
		}
		// From before the root to past the tip, then a pause.
		float p = fract(clock + float(w) * 0.5) * 2.2 - 0.25;
		float d = (t - p) / 0.15;
		best = max(best, exp(-d * d));
	}
	return best;
}

// The light the surge leaves behind its head, fading towards the root.
float vein_trail(float t, float clock) {
	float best = 0.0;
	for (int w = 0; w < 2; w++) {
		if (float(w) >= waves) {
			break;
		}
		float p = fract(clock + float(w) * 0.5) * 2.2 - 0.25;
		best = max(best, smoothstep(p - 0.55, p, t) * step(t, p) * smoothstep(1.6, 1.0, p));
	}
	return best;
}

// The crackle of point i this instant, in the view plane: only where the head is, growing
// over the vein's first stretch (its start pinned).
vec2 vein_crackle(float s, float i, float strike, float head) {
	vec2 j = vein_hash(s * 97.13 + i * 7.31 + strike * 1.737) * 2.0 - 1.0;
	return j * amp * head * smoothstep(0.0, 0.4, i / segs);
}

// A strip vertex in view space: [at] the vein's point, [before] and [after] the points a
// step back and a step on along it; [side_t] the vertex's UV, [tag] its COLOR. Returns the
// vertex's place; [lit] its light and how much of the surge's head it carries.
vec3 vein_vertex(vec3 at, vec3 before, vec3 after, vec2 side_t, vec4 tag, out vec2 lit) {
	float s = tag.r;
	float place = tag.g;
	float shown = step(tag.a, density - 0.001);
	float t = side_t.y;
	float i = floor(t * segs + 0.5);
	float clock = TIME * rate - place * sweep + s * 0.02;
	float strike = floor(TIME * 22.0);
	float h0 = vein_head(t, clock);
	at.xy += vein_crackle(s, i, strike, h0);
	before.xy += vein_crackle(s, i - 1.0, strike, vein_head(t - 1.0 / segs, clock));
	after.xy += vein_crackle(s, i + 1.0, strike, vein_head(t + 1.0 / segs, clock));
	vec2 along = after.xy - before.xy;
	along = length(along) > 0.00001 ? normalize(along) : vec2(0.0, 1.0);
	vec2 across = vec2(-along.y, along.x);
	// A fine line that swells where the surge is; both ends taper to a point, and it
	// rises slowly out of its first stretch.
	float rise = smoothstep(0.0, 0.25, t);
	float taper = (0.15 + 0.85 * rise) * smoothstep(0.0, 0.04, t) * (1.0 - 0.55 * smoothstep(0.6, 1.0, t));
	float tip = glint * smoothstep(0.8, 1.0, t) * vein_head(1.0, clock);
	at.xy += across * (side_t.x * 2.0 - 1.0) * width * (0.55 + 1.5 * h0 * rise + 1.6 * tip) * taper * shown;
	// The veins breathe a little; the surge and its trail on top, a flicker in the head.
	float breath = 0.8 + 0.2 * sin(TIME * 1.7 + place * 4.0);
	float flick = 0.8 + 0.2 * step(0.4, vein_hash(strike + s * 91.0).x);
	lit = vec2(shown * (0.3 + 0.7 * rise) * (rest * breath + vein_trail(t, clock) * 0.45 + h0 * flick + tip * 1.2), clamp(h0 + tip, 0.0, 1.0));
	return at;
}

// The vein's colour (premultiplied) and alpha across the strip.
vec4 vein_light(float side, float light, float head) {
	float d = abs(side * 2.0 - 1.0);
	float core = 1.0 - smoothstep(0.0, 0.26, d);
	float body = 1.0 - smoothstep(0.2, 0.62, d);
	float halo = 1.0 - smoothstep(0.05, 1.0, d);
	halo *= halo;
	vec3 tint = mix(color_a.rgb, color_b.rgb, head * 0.7);
	// White-hot only in the surge's heart; round it, and all along the resting vein, the
	// colour lies nearly solid, so it stands out from the feather whatever its paint.
	vec3 hot = mix(tint, vec3(1.0), 0.05 + 0.6 * head);
	float solid = clamp(body * light * 2.0, 0.0, 0.94);
	vec3 paint = mix(tint * halo * 0.6 * energy * light, tint, solid) + hot * core * head * energy * light * 0.5;
	vec4 glow = vec4(paint, clamp(solid + halo * 0.35 * light * (1.0 - solid), 0.0, 0.95));
	// Under the light on a pale surface: a wire in the vein's colour with a dark hem, a
	// little wider than the core, steady while the vein rests.
	float band = hem * (1.0 - smoothstep(0.5, 0.85, d)) * clamp(light * 3.0, 0.0, 0.9);
	vec3 wire = mix(color_hem.rgb, tint, core * 0.55);
	return vec4(glow.rgb + wire * band * (1.0 - glow.a), glow.a + band * (1.0 - glow.a));
}
