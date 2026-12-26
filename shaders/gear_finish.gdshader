shader_type spatial;
// Worn gear and weapons (StarGearArt._store): the vertex colour's alpha says what each part
// is made of (GearFinish), one material for a whole piece:
//   1.00 plain cloth, leather, wood     0.92 polished metal     0.84 satin, tone-on-tone weave
//   0.76 satin with the class's motif embroidered in thread     0.68 cut stone
//   0.60 mother-of-pearl     0.52 scales     0.44 feather and fur
// Metal is lit by a painted sky (dark ground, bright horizon, pale zenith) looked up by the
// world-space reflection, so gold turns with the camera like gold and needs no probe.
// WebGL2 / Compatibility safe: one small texture, no screen or depth reads.
render_mode cull_disabled, specular_disabled;
uniform sampler2D motif : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec3 thread = vec3(1.0, 0.80, 0.36);
uniform float tile = 6.5;    // motifs a metre of cloth
uniform float glint = 1.0;   // the slow light that runs over metal and stones (0: still)
// A wing's feathers are thin: the sun comes through them, so the side turned from it glows
// in the feather's own colour (a white one's in white_shade) instead of sinking to grey.
uniform float thin = 0.0;
uniform vec3 white_shade = vec3(1.0, 0.90, 0.76);
// A costume's tails, fins and long capes (CostumeArt) sway as costume.gdshaderinc's do: UV2.x
// how free a point is, UV2.y its piece's phase. Everything else has no UV2 and stands still.
uniform vec3 sway_amp = vec3(0.0);
uniform float sway_speed = 1.6;
uniform float sway_lag = 2.0;
varying vec3 v_at;

void vertex() {
	if (UV2.x > 0.0) {
		float t = TIME * sway_speed + UV2.y;
		float f = UV2.x;
		VERTEX += vec3(sin(t - f * sway_lag), sin(t * 1.3 - f * sway_lag + 1.1), sin(t * 0.85 - f * sway_lag + 2.0)) * sway_amp * f * f;
	}
	v_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float is(float a, float b) {
	return clamp(1.0 - abs(a - b) * 25.0, 0.0, 1.0);
}

void fragment() {
	vec3 c = COLOR.rgb;
	float a = COLOR.a;
	vec3 n = normalize(NORMAL);
	if (thin > 0.0) {
		// The left wing is the right one's mesh mirrored and an outline may be wound either
		// way, so the engine's guess at the side seen turned half the feathers' normals away
		// from the eye: they were lit from behind (the grey ones). The side seen faces the eye.
		n *= sign(dot(n, VIEW) + 0.0001);
		NORMAL = n;
	}
	float ndv = clamp(dot(n, VIEW), 0.0, 1.0);
	float edge = 1.0 - ndv;
	vec3 lit = vec3(0.0);
	float metal = is(a, 0.92);
	float gem = is(a, 0.68);
	float pearl = is(a, 0.60);
	float silk = is(a, 0.84) + is(a, 0.76);
	float scale = is(a, 0.52);
	float down = is(a, 0.44);
	vec3 r = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, n);
	// A light crossing the whole figure now and then.
	float run = fract(dot(v_at, vec3(0.31, 0.42, 0.23)) - TIME * 0.17);
	run = smoothstep(0.93, 0.98, run) * (1.0 - smoothstep(0.98, 1.0, run)) * glint;
	if (metal > 0.0) {
		float sky = mix(0.50, 0.92, smoothstep(-0.75, 0.05, r.y));
		sky += 0.72 * smoothstep(0.02, 0.16, r.y) * (1.0 - smoothstep(0.18, 0.62, r.y));
		sky += 0.34 * smoothstep(0.55, 0.95, r.y);
		float sun = pow(clamp(dot(r, vec3(0.38, 0.72, 0.58)), 0.0, 1.0), 26.0);
		// Gold sinks to bronze in its shade, silver to blue steel.
		float white = min(c.r, min(c.g, c.b));
		vec3 deep = c * c * mix(vec3(1.02, 0.90, 0.86), vec3(0.42, 0.47, 0.60), smoothstep(0.35, 0.85, white));
		vec3 m = mix(deep, c, clamp(sky * 1.25 - 0.35, 0.0, 1.0)) * mix(0.82, 1.12, clamp(sky - 0.4, 0.0, 1.0));
		m = mix(m, vec3(1.0, 0.98, 0.93), clamp((sky - 1.18) * 0.75, 0.0, 0.55));
		c = mix(c, m, metal);
		lit += (sun * 0.75 + run * 0.7) * metal * mix(COLOR.rgb, vec3(1.0), 0.55);
	}
	if (silk > 0.0) {
		float weave = texture(motif, UV * tile).r;
		float gold = is(a, 0.76);
		// Satin: a broad band of light across the fold, a pale edge, a dark core.
		float band = smoothstep(0.25, 0.75, ndv) * (1.0 - smoothstep(0.80, 1.0, ndv));
		vec3 s = c * (0.86 + 0.26 * band) + (c * 0.55 + 0.10) * edge * edge * 0.75;
		s = mix(s, s * 1.22 + 0.035, weave * (1.0 - gold) * 0.8);
		float shine = 0.72 + 0.55 * smoothstep(0.0, 0.5, r.y);
		s = mix(s, thread * shine, weave * gold);
		c = mix(c, s, silk);
		lit += run * weave * gold * vec3(0.5, 0.42, 0.25) * silk;
	}
	if (gem > 0.0) {
		// Light gathers low in the stone, opposite a hard little window.
		float low = smoothstep(0.35, -0.65, r.y);
		float window = smoothstep(0.80, 0.90, dot(r, vec3(0.30, 0.80, 0.52)));
		vec3 g = c * (0.62 + 0.75 * low) + c * c * 0.35;
		c = mix(c, mix(g, vec3(1.0), window * 0.85), gem);
		lit += (COLOR.rgb * (0.30 + 0.45 * low) + run + window * 0.35) * gem;
	}
	if (pearl > 0.0) {
		vec3 hue = 0.5 + 0.5 * cos(6.2832 * (edge * 0.9 + r.y * 0.22 + vec3(0.0, 0.33, 0.67)));
		c = mix(c, c * (0.90 + 0.22 * smoothstep(-0.3, 0.7, r.y)) + (hue - 0.45) * 0.16, pearl);
		lit += edge * edge * hue * 0.14 * pearl;
	}
	if (scale > 0.0) {
		vec2 q = UV * vec2(34.0, 26.0);
		float row = floor(q.y);
		vec2 f = vec2(fract(q.x + 0.5 * mod(row, 2.0)) - 0.5, fract(q.y));
		float d = length(vec2(f.x, f.y - 0.1) * vec2(1.25, 0.95));
		float far = clamp(1.3 - length(fwidth(UV)) * 26.0, 0.0, 1.0);
		float lip = smoothstep(0.52, 0.70, d);
		vec3 k = mix(c * (1.24 - 0.55 * f.y), c * 0.52, lip);
		c = mix(c, mix(c, k, far) + 0.22 * c * smoothstep(0.0, 0.5, r.y), scale);
	}
	if (down > 0.0) {
		float far = clamp(1.3 - length(fwidth(UV)) * 60.0, 0.0, 1.0);
		float barb = abs(fract(UV.x * 60.0 + abs(UV.y) * 14.0) - 0.5) * 2.0;
		c = mix(c, c * mix(1.0, 0.84 + 0.3 * barb, far) + c * edge * edge * 0.3, down);
	}
	// A soft ink where the form turns away keeps pieces apart without an outline pass.
	c *= 1.0 - 0.34 * smoothstep(0.72, 1.0, edge) * (1.0 - pearl) * (1.0 - gem);
	ALBEDO = c;
	EMISSION = lit * 0.55;
	ROUGHNESS = 1.0;
}

// The engine's wrapped lambert at full roughness, and what comes through a feather.
void light() {
	float wrap = max(0.0, (dot(NORMAL, LIGHT) + 1.0) * 0.25);
	vec3 d = vec3(wrap);
	if (thin > 0.0) {
		vec3 own = ALBEDO / max(max(ALBEDO.r, max(ALBEDO.g, ALBEDO.b)), 0.02);
		own *= own;
		own = mix(own, white_shade, smoothstep(0.45, 0.95, min(own.r, min(own.g, own.b))));
		d += own * (0.5 - wrap) * thin;
	}
	DIFFUSE_LIGHT += d * ATTENUATION * LIGHT_COLOR / PI;
}
