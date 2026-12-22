// The shape of a cape's cloth (CapeArt), shared by the cloth itself (shaders/cape.gdshader)
// and by what is laid on it (shaders/enhance_cape_vein.gdshader: the veins of light of an
// enhanced cape), so both stand in the same place at every instant. A layer's mesh is only
// a UV grid (x across, y down); shape() places a UV point.

uniform float kind = 0.0;
uniform float top_y = 0.79;
uniform float back_z = -0.11;
uniform float behind = 0.0;
uniform float top_width = 0.4;
uniform float hem_width = 0.78;
uniform float cape_length = 0.76;
uniform float hem_curve = 0.06;
uniform float wrap = 0.12;
uniform float fold_depth = 0.05;
uniform float folds = 4.5;
uniform float phase = 0.0;
// How much of the flying stream this layer takes (the capelet sits closer).
uniform float stiff = 1.0;
uniform float billow = 0.15;
uniform float fold = 0.0;

// The cloth's clock: it ripples faster as it streams.
float cape_time() {
	return TIME * (1.6 + billow * 2.4);
}

// The cloth surface at a UV point, at time t.
vec3 shape(vec2 uv, float t) {
	float s = uv.x * 2.0 - 1.0;
	float v = uv.y;
	if (kind > 2.5) {
		// The mantra ring: an upright band (u around, v across) behind the shoulders,
		// turning slowly, tipping back as the robe streams and shrinking when stowed.
		float a = uv.x * 2.0 * PI + TIME * 0.35;
		float r = mix(top_width, hem_width, v) * (1.0 - fold * 0.7) * (1.0 + 0.03 * sin(TIME * 2.2));
		vec3 c = vec3(cos(a) * r, sin(a) * r, 0.0);
		float tip = billow * 0.5;
		c = vec3(c.x, c.y * cos(tip), -c.y * sin(tip));
		c.y += top_y - cape_length + 0.012 * sin(TIME * 1.3);
		c.z += back_z - behind;
		return c;
	}
	if (kind > 1.5) {
		// The collar: an arc behind the neck, flaring outwards as it rises.
		float a = s * 1.45;
		float rise = 1.0 - v;
		float r = mix(top_width, hem_width, rise * rise);
		vec3 c;
		c.x = sin(a) * r;
		c.z = back_z + 0.1 - cos(a) * r - rise * 0.03;
		c.y = top_y - 0.02 + rise * cape_length * (1.0 - fold * 0.6);
		return c;
	}
	// Stowed: the cloth rolls up towards the shoulders and draws in.
	// The normal is found from neighbours a step past the edges (v < 0 above the
	// shoulders): pow() of a negative number is NaN on Apple GPUs, and a NaN normal
	// broke whole frames on iPhones, so every base below is kept at or above zero.
	float vv = max(v, 0.0) * (1.0 - fold * 0.82);
	float flare = pow(vv, 0.8);
	float half_w = mix(top_width, hem_width, flare) * 0.5 * mix(1.0, 0.62, fold * v);
	float len = cape_length * (1.0 + hem_curve * (1.0 - s * s));
	vec3 p;
	p.x = s * half_w;
	p.y = top_y - vv * len;
	// Hugging the shoulders at the top, hanging clear of the back lower down.
	float hug = 1.0 - smoothstep(0.0, 0.5, vv);
	p.z = back_z - behind + s * s * wrap * hug - (1.0 - s * s) * 0.03 * hug - vv * 0.06 * cape_length;
	// Pleats, deeper towards the hem and swaying slowly.
	float depth = (0.003 + fold_depth * pow(smoothstep(0.08, 1.0, vv), 1.1)) * (1.0 - fold * 0.8);
	float sway = sin(t * 0.7 + vv * 2.4 + phase) * 0.45;
	float pleat = sin((s * 0.5 + 0.5) * folds * 2.0 * PI + sway);
	p.z -= depth * pleat;
	p.y += depth * 0.45 * pleat * smoothstep(0.7, 1.0, vv);
	// A ripple running down the cloth, stronger near the hem and when flying.
	float wave = sin(t * 2.0 - vv * 6.0 + s * 1.5) * 0.5 + sin(t * 3.1 - vv * 9.0 - s * 2.5) * 0.25;
	float reach = pow(vv, 1.4);
	p.z -= reach * (0.02 + billow * 0.06 * stiff) * wave * (1.0 - fold);
	p.x += reach * 0.012 * sin(t * 1.7 + vv * 4.0) * (1.0 - fold);
	// Streaming back and lifting while flying, the hem flaring wider.
	float stream = billow * (1.0 - fold) * stiff;
	// The long cape streams from below the capelet, so it never cuts through it.
	float from = kind < 0.5 ? clamp((vv - 0.2) / 0.8, 0.0, 1.0) : max(vv, 0.0);
	p.z -= stream * pow(from, 1.3) * len * 0.85;
	p.y += stream * pow(from, 2.0) * len * 0.45;
	p.x *= 1.0 + stream * vv * 0.3;
	return p;
}
