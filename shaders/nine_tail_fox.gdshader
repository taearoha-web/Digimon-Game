shader_type spatial;
// จิ้งจอกเก้าหาง (NineTailFox, NineTailFoxVisual): one code-built mesh posed here. The script
// hands over the bones (three rows each) and the nine tails' curves (seven points each); a
// vertex follows two bones (CUSTOM0.xyz) or lies along its tail (CUSTOM0.w = tail + 1: its
// VERTEX.z is the way along, xy the brush round it). CUSTOM1 shifts a vertex by a morph (the
// blink, the eyes' fire). UV2 = (paint, own light): 0 fur, 1 gold, 2 eye, 3 flame, 4 the
// mouth's inside, 5 plain. COLOR.a: 1 still, 0 sways.
// Its own toon light, so the fox reads the same under any sky; the rim is the moon's.
render_mode unshaded, cull_back, depth_draw_opaque, shadows_disabled;

const int TAIL_PTS = 7;
const float TAIL_LEN = 14.0;
uniform vec4 bones[57];
uniform vec4 tail_pts[63];
// Which way across each tail is its side (w: how hard it burns).
uniform vec4 tail_side[9];
uniform float breeze = 0.0;
uniform float blink = 0.0;
// The eyes' fire, the last rage, the power gathering in the mouth and the tails' ends.
uniform float blaze = 0.0;
uniform float rage = 0.0;
uniform float charge = 0.0;
uniform vec4 charge_color : source_color = vec4(1.0, 0.86, 0.55, 1.0);
uniform vec4 rim_color : source_color = vec4(0.72, 0.86, 1.0, 1.0);
uniform vec4 shade_color : source_color = vec4(0.78, 0.72, 0.9, 1.0);
uniform float rim = 0.55;
uniform float glow = 0.0;
uniform vec4 glow_color : source_color = vec4(1.0);
varying vec3 wn;
varying vec3 wp;
varying vec3 tone;
varying vec2 paint;
// Along the tail (0: not a tail) and round it.
varying vec2 way;

vec3 bone_at(int b, vec4 p) {
	return vec3(dot(bones[b * 3], p), dot(bones[b * 3 + 1], p), dot(bones[b * 3 + 2], p));
}

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	tone = pow(COLOR.rgb, vec3(2.2));
	paint = UV2;
	way = vec2(0.0);
	float loose = 1.0 - COLOR.a;
	float morph = CUSTOM1.w;
	if (morph > 1.5) p += CUSTOM1.xyz * (1.0 - blaze);
	else if (morph > 0.5) p += CUSTOM1.xyz * blink;
	int t = int(CUSTOM0.w + 0.5) - 1;
	if (t >= 0) {
		way = vec2(max(p.z, 0.001), atan(p.y, p.x));
		float hot = max(rage, tail_side[t].w);
		float lick = sin(breeze * 7.0 + p.z * 1.4 + way.y * 3.0 + float(t)) * 0.5 + 0.5;
		// The burning end flickers; in the last rage the whole brush stands on end.
		p.xy *= 1.0 + loose * 0.22 * (lick - 0.4) + rage * 0.1 * lick * smoothstep(1.0, 5.0, p.z);
		p.z += loose * (lick * 0.7 + hot * 0.9 * lick);
		float x = clamp(p.z / TAIL_LEN, 0.0, 1.0) * float(TAIL_PTS - 1);
		int k = min(int(x), TAIL_PTS - 2);
		float f = x - float(k);
		int o = t * TAIL_PTS;
		vec4 a = tail_pts[o + max(k - 1, 0)];
		vec4 b = tail_pts[o + k];
		vec4 c = tail_pts[o + k + 1];
		vec4 d = tail_pts[o + min(k + 2, TAIL_PTS - 1)];
		vec4 at = 0.5 * (2.0 * b + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f);
		vec3 dir = normalize(((c - a) + (2.0 * a - 5.0 * b + 4.0 * c - d) * 2.0 * f + (3.0 * b - a - 3.0 * c + d) * 3.0 * f * f).xyz + vec3(0.0, 0.0001, 0.0));
		vec3 side = tail_side[t].xyz;
		side = normalize(side - dir * dot(side, dir));
		vec3 up = cross(dir, side);
		p = at.xyz + (side * p.x + up * p.y) * at.w + dir * max(p.z - TAIL_LEN, 0.0);
		n = side * n.x + up * n.y + dir * n.z;
	} else {
		float w = breeze * 2.1 + p.y * 0.9 + p.x * 0.7;
		p += vec3(sin(w) * 0.2, sin(w * 0.8 + 1.0) * 0.12, sin(w * 1.2 + p.x) * 0.16) * loose;
		if (morph > 1.5) p.y += sin(breeze * 11.0 + p.x * 3.0) * 0.18 * loose * blaze;
		int i = int(CUSTOM0.x + 0.5);
		int j = int(CUSTOM0.y + 0.5);
		vec4 q = vec4(p, 1.0);
		vec4 m = vec4(n, 0.0);
		p = mix(bone_at(i, q), bone_at(j, q), CUSTOM0.z);
		n = mix(bone_at(i, m), bone_at(j, m), CUSTOM0.z);
	}
	VERTEX = p;
	NORMAL = normalize(n);
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 base = tone;
	vec3 nn = normalize(wn);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float l = dot(nn, normalize(vec3(0.2, 0.95, 0.1) + v * 0.6)) * 0.5 + 0.5;
	float lit = smoothstep(0.36, 0.66, l);
	vec3 shade = pow(shade_color.rgb, vec3(1.0));
	vec3 col = mix(base * shade, base, lit);
	col += base * smoothstep(0.86, 0.97, l) * 0.06;
	float edge = pow(1.0 - clamp(dot(nn, v), 0.0, 1.0), 3.0);
	int kind = int(paint.x + 0.5);
	float own = paint.y;
	if (kind == 1) {
		// Gold: a dark band under a bright one.
		float g = nn.y * 0.6 + dot(nn, v) * 0.55;
		col = mix(base * vec3(0.62, 0.42, 0.3), base, smoothstep(0.12, 0.42, g));
		col = mix(col, vec3(1.0, 0.95, 0.72), smoothstep(0.78, 0.95, g) * 0.7);
	} else if (kind == 0) {
		col = mix(col, rim_color.rgb, edge * rim);
	}
	col = mix(col, base * 1.12, own);
	if (kind == 2) {
		col = mix(base * 1.15, vec3(1.0, 0.72, 0.3), blaze * 0.35);
		col = mix(col, col * vec3(1.25, 0.55, 0.4) + vec3(0.1, 0.0, 0.0), rage * 0.7);
	} else if (kind == 4) {
		col = mix(col, charge_color.rgb * 1.3, charge);
	} else if (kind == 3) {
		float t = breeze;
		float a = way.y;
		float s = way.x;
		float f = sin(a * 3.0 + s * 1.7 - t * 6.0) * sin(a * 2.0 - s * 1.1 - t * 4.1 + 1.0) * 0.5 + 0.5;
		col = mix(col * vec3(0.95, 0.75, 0.7), col + vec3(0.12, 0.07, 0.02), f);
		col = mix(col, vec3(1.0, 0.9, 0.62), charge * smoothstep(8.5, 12.0, s) * 0.75);
		col = mix(col, rim_color.rgb, edge * rim * 0.35);
	}
	if (way.x > 0.0 && rage > 0.0) {
		// The last rage: crimson fire licks down every tail from its tip.
		float a = way.y;
		float s = way.x;
		float f = sin(a * 3.0 + s * 1.25 + breeze * 5.0) * sin(a * 2.0 - s * 0.8 + breeze * 3.3 + 1.0) * 0.5 + 0.5;
		float lick = smoothstep(0.25, 0.75, f + s * 0.05 - 0.1);
		vec3 fire = mix(vec3(0.42, 0.005, 0.02), vec3(1.0, 0.13, 0.03), lick);
		fire = mix(fire, vec3(1.0, 0.62, 0.16), smoothstep(0.82, 1.0, f) * 0.8 + smoothstep(11.0, 14.0, s) * 0.6);
		col = mix(col, fire, rage * smoothstep(0.5, 4.5, s) * (0.45 + 0.55 * lick));
	} else if (rage > 0.0 && kind == 0) {
		col = mix(col, vec3(1.0, 0.12, 0.05), edge * rage * 0.8);
	}
	ALBEDO = mix(col, glow_color.rgb, glow);
}
