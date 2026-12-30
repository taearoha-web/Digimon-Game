shader_type spatial;
// The pillar of light of วิหารศักดิ์สิทธิ์ (combat/star_art/_sanctum_kit.gd): a slender core,
// two ribbons of holy script winding down round it, a wide veil of glass. One mesh, one draw:
// its far halves come first in the index order, then the core, then the near halves, which
// thin out in front of whoever stands inside. Mixed, never added: coloured light with edges
// that read on a sunlit meadow. The mesh is one metre round and one "sky" (the halo) high.
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 ivory : source_color = vec4(1.0, 0.93, 0.68, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.71, 0.20, 1.0);
uniform vec4 amber : source_color = vec4(0.70, 0.31, 0.04, 1.0);
uniform vec4 rose : source_color = vec4(0.97, 0.45, 0.42, 1.0);
uniform vec4 azure : source_color = vec4(0.36, 0.66, 1.0, 1.0);
uniform vec4 mint : source_color = vec4(0.62, 0.95, 0.72, 1.0);
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
// Metres up to the halo; the light's lower end (0 on the ground, 1 at the halo).
uniform float sky = 6.4;
uniform float foot = 0.0;
// How strongly a healing breath runs down it.
uniform float pulse = 0.0;
// A push on the clasps shakes a ring through the veil.
uniform float jolt_at = -9.0;
uniform vec2 jolt = vec2(0.0);
varying float v_h;
varying float v_part;
varying float v_near;
varying vec3 v_out;
varying float v_seed;
varying float v_delay;
varying vec3 v_at;
varying vec3 v_foot;
varying vec3 v_up;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	// COLOR.r: the part (0 veil, 1 core, 2 script, 3 a ray on a healed friend); COLOR.g: 1 the near half.
	v_part = floor(COLOR.r * 4.0 + 0.5);
	v_near = COLOR.g;
	v_h = UV.y;
	v_seed = INSTANCE_CUSTOM.y;
	v_delay = 0.0;
	vec3 radial = vec3(VERTEX.x, 0.0, VERTEX.z);
	if (v_part > 1.5 && v_part < 2.5) {
		// The script winds down: the whole spiral turns the way that lowers it.
		float turn = age * 0.55;
		float c = cos(turn);
		float s = sin(turn);
		VERTEX.xz = vec2(VERTEX.x * c - VERTEX.z * s, VERTEX.x * s + VERTEX.z * c);
		radial = vec3(VERTEX.x, 0.0, VERTEX.z);
	} else if (v_part > 2.5) {
		v_delay = INSTANCE_CUSTOM.x;
	}
	v_at = vec3(VERTEX.x, VERTEX.y * sky, VERTEX.z);
	v_foot = MODELVIEW_MATRIX[3].xyz;
	v_up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	v_out = (MODELVIEW_MATRIX * vec4(normalize(radial + vec3(0.00001, 0.0, 0.0)), 0.0)).xyz;
}

// How near this line of sight passes to the one who stands in the light (0..1: straight at him).
float at_him(vec3 dir) {
	vec3 up = normalize(v_up);
	float b = dot(dir, up);
	float s = clamp((b * dot(dir, v_foot) - dot(up, v_foot)) / max(1.0 - b * b, 0.02), 0.15, 1.6);
	vec3 p = v_foot + up * s;
	return 1.0 - smoothstep(0.35, 0.95, length(p - dir * dot(p, dir)));
}

void fragment() {
	float facing = dot(normalize(v_out), normalize(VIEW));
	if (v_part < 2.5 && abs(v_part - 1.0) > 0.5 && (facing > 0.0) != (v_near > 0.5)) {
		discard;
	}
	float f = 1.0 - abs(facing);
	float y = v_h * sky;
	vec3 col;
	float a;
	// What hangs between the camera (it looks down on him) and the Priest thins out.
	float clear = v_near > 0.5 ? smoothstep(3.1, 4.3, y) : 1.0;
	// Down from the opened sky; above the halo it spreads and is gone.
	float above = 1.0 - smoothstep(1.12, 1.42, v_h);
	float end_ = v_h - foot;
	float shown = smoothstep(-0.004, 0.012, end_) * above;
	float tip = (1.0 - smoothstep(0.0, 0.10, end_)) * step(0.004, foot);
	if (v_part < 0.5) {
		// Long shafts of light falling down it, their sides clean.
		float n = noise(vec2(UV.x * 40.0, y * 0.16 + age * 0.9));
		float n2 = noise(vec2(UV.x * 20.0 + 7.0, y * 0.10 + age * 0.55));
		float streak = max(smoothstep(0.62, 0.66, n) * 0.7, smoothstep(0.62, 0.65, n2));
		float brim = max(smoothstep(0.55, 0.60, n) * (1.0 - smoothstep(0.62, 0.66, n)) * 0.7, smoothstep(0.56, 0.60, n2) * (1.0 - smoothstep(0.62, 0.65, n2)));
		float top = smoothstep(1.2, 5.6, y);
		// The side of the glass: gold, then a breath of rose and of sky, then a dark hem.
		float side = smoothstep(0.50, 0.72, f);
		float edge = smoothstep(0.88, 0.91, f);
		float hem = smoothstep(0.945, 0.975, f);
		vec3 tint = mix(rose.rgb, azure.rgb, smoothstep(0.25, 0.75, fract(UV.x * 2.0 + 0.12)));
		col = mix(gold.rgb, ivory.rgb, streak * 0.85);
		col = mix(col, mix(gold.rgb, amber.rgb, 0.55), brim * 0.6 * (1.0 - streak));
		col = mix(col, tint, side * (1.0 - edge) * 0.90 * (1.0 - streak * 0.35));
		col = mix(col, gold.rgb, edge * (1.0 - hem) * 0.6);
		col = mix(col, amber.rgb, hem * 0.9);
		a = mix(0.12, 0.46, top) + streak * mix(0.20, 0.40, top) * mix(0.35, 1.0, clear);
		a = mix(a, max(a, 0.66), side * (0.55 + 0.45 * edge));
		a = max(a * (v_near > 0.5 ? 1.0 : 0.85), hem * 0.92);
		// The breath: a band of light runs down to the ground.
		float run = 1.0 - fract(age * 0.5);
		float band = exp(-pow((v_h - run * 1.1) * 5.0, 2.0)) * pulse;
		col = mix(col, ivory.rgb, band * 0.8);
		a = max(a, band * 0.42 * mix(0.5, 1.0, side) * clear);
		float t = age - jolt_at;
		// A push strikes the glass: ripples run out over it from where it struck.
		if (t >= 0.0 && t < 0.8) {
			float far = distance(v_at, vec3(-jolt.x * 1.55, 1.1, -jolt.y * 1.55));
			float ran = far - 0.35 - t * 6.5;
			float wave = 1.0 - smoothstep(0.10, 0.16, abs(ran));
			wave = max(wave, (1.0 - smoothstep(0.06, 0.11, abs(ran + 0.55))) * 0.8);
			float lip = (1.0 - smoothstep(0.18, 0.24, abs(ran))) * (1.0 - wave);
			float left = (1.0 - smoothstep(0.25, 0.8, t));
			float heart = (1.0 - smoothstep(0.0, 1.1, far)) * (1.0 - smoothstep(0.0, 0.25, t));
			col = mix(col, amber.rgb, lip * left);
			col = mix(col, vec3(1.0, 0.98, 0.86), max(wave, heart) * left);
			a = max(a, max(max(wave, lip * 0.8), heart * 0.8) * left);
		}
	} else if (v_part < 1.5) {
		// The core: seen past him, and whole above his head.
		float body = 1.0 - smoothstep(0.35, 0.98, f);
		float n = noise(vec2(UV.x * 14.0, y * 0.22 + age * 1.6));
		col = mix(gold.rgb, ivory.rgb, smoothstep(0.30, 0.80, body + smoothstep(0.42, 0.58, n) * 0.55 - 0.3));
		a = body * (0.70 + 0.16 * n + 0.14 * pulse) * (facing > 0.0 ? smoothstep(2.4, 3.8, y) : smoothstep(1.2, 2.6, y) * 0.6 + 0.4);
		a *= mix(0.72, 1.0, smoothstep(0.0, 2.6, y));
	} else if (v_part < 2.5) {
		// The script: a gilded band, letters of light between two bright hems.
		float across = abs(UV.x - 0.5) * 2.0;
		float w = max(fwidth(UV.x) * 2.0, 0.001);
		float along = COLOR.b * 60.0 - age * 1.1;
		vec2 cell = vec2(floor(along), 1.0);
		vec2 q = vec2(fract(along) - 0.5, (UV.x - 0.5) * 2.0);
		float h1 = hash(cell);
		float h2 = hash(cell + 5.3);
		float ink = 0.0;
		ink = max(ink, step(abs(q.x + 0.18), 0.09) * step(abs(q.y), 0.55));
		ink = max(ink, step(0.35, h1) * step(abs(q.y - mix(-0.4, 0.4, h2)), 0.13) * step(abs(q.x), 0.28));
		ink = max(ink, step(h2, 0.6) * step(abs(length(q - vec2(0.08, 0.1 - 0.4 * h1)) - 0.24), 0.08));
		ink = max(ink, step(0.7, h1) * step(abs(q.x - 0.2), 0.08) * step(abs(q.y + 0.1), 0.5));
		float hem = smoothstep(0.74 - w, 0.74 + w, across);
		col = mix(mix(amber.rgb, gold.rgb, 0.45), ivory.rgb, max(ink * (1.0 - hem), hem));
		col = mix(col, amber.rgb * 0.75, smoothstep(0.93 - w, 0.93 + w, across));
		a = 0.92 * smoothstep(0.03, 0.12, v_h) * (1.0 - smoothstep(0.80, 0.98, v_h)) * mix(0.16, 1.0, clear);
		a *= v_near > 0.5 ? 1.0 : 0.62;
	} else {
		// Light rising on someone healed: a bright hoop climbs from feet to crown, shafts of
		// gold and mint stand below it.
		float lt = max(age - v_delay, 0.0);
		float hoop = mix(-0.05, 1.0, 1.0 - pow(1.0 - clamp(lt / (life * 0.72), 0.0, 1.0), 2.0));
		float below = step(v_h, hoop);
		float n = noise(vec2(UV.x * 22.0 + v_seed * 9.0, v_h * 1.6 - age * 2.4));
		float streak = smoothstep(0.55, 0.61, n);
		float gone = 1.0 - smoothstep(0.62, 1.0, lt / max(life, 0.01));
		float band = 1.0 - smoothstep(0.030, 0.048, abs(v_h - hoop));
		float lip = (1.0 - smoothstep(0.058, 0.076, abs(v_h - hoop))) * (1.0 - band);
		col = mix(mix(gold.rgb, mint.rgb, smoothstep(0.1, 0.7, v_h)), ivory.rgb, streak * 0.8);
		a = below * (0.34 + 0.42 * streak + 0.40 * smoothstep(0.60, 0.92, f)) * mix(0.55, 1.0, clamp(1.0 - (hoop - v_h) * 1.2, 0.0, 1.0));
		col = mix(col, amber.rgb, lip * 0.85);
		col = mix(col, mix(gold.rgb, ivory.rgb, 0.6), band);
		a = max(a, max(band, lip * 0.75)) * gone;
		shown = 1.0;
		tip = 0.0;
	}
	col = mix(col, ivory.rgb, tip);
	a = max(a, tip * 0.8 * (1.0 - smoothstep(0.9, 1.0, f)));
	if (v_part < 2.5 && v_near > 0.5) {
		a *= mix(1.0, 0.22, at_him(normalize(VERTEX)));
	}
	a *= shown * fade;
	if (a < 0.004) {
		discard;
	}
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
