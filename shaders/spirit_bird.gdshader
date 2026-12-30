shader_type spatial;
// The spirit birds of ฝูงนกล่าเหยื่อ (combat/chatur_ult/_spirit_bird.gd): emerald glass feathers
// with bright gold edges, a gold wing bone, a lit eye. One mesh posed by four numbers, so a
// flock is one MultiMesh and the great hawk the same creature, sculpted finer.
// The four (INSTANCE_CUSTOM of a flock's bird, the uniforms of a lone one):
//   x beat: the wings, -1 down .. 1 up       y fold: 0 spread .. 1 the stoop
//   z claw: 0 tucked .. 1 struck out         w light: 0 a bird .. 1 all light .. 2 gone
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;
uniform float beat = 0.0;
uniform float fold = 0.0;
uniform float claw = 0.0;
uniform float light = 0.0;
uniform float fade = 1.0;
// The head's own turn (the great hawk looks down at its prey while it rears).
uniform float nod = 0.0;
uniform float glass : hint_range(0.0, 1.0) = 0.08;
// The barbs of the feathers and the scales of the body: only the great hawk is near enough.
uniform float fine = 0.0;
// The great hawk comes apart (0 whole .. 1 nothing left): in shreds with a dark edge, no haze.
uniform float torn = 0.0;
uniform vec4 deep : source_color = vec4(0.0, 0.16, 0.1, 1.0);
uniform vec4 leaf : source_color = vec4(0.02, 0.52, 0.27, 1.0);
uniform vec4 mint : source_color = vec4(0.42, 0.98, 0.62, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.74, 0.16, 1.0);
uniform vec4 ink : source_color = vec4(0.0, 0.2, 0.14, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.98, 0.8, 1.0);
varying float v_light;
varying float v_gone;
varying flat float part;
varying vec3 v_rest;

const vec3 SHOULDER = vec3(0.07, 0.055, -0.13);
const vec3 WRIST = vec3(0.45, 0.075, -0.27);

vec2 turn(vec2 v, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(v.x * c - v.y * s, v.x * s + v.y * c);
}

// About Y, a quarter turn takes +Z to +X (x, z).
vec2 yaw(vec2 v, float a) {
	return turn(v, -a);
}

void vertex() {
	vec4 p = INSTANCE_CUSTOM + vec4(beat, fold, claw, light);
	float up = p.x;
	float shut = clamp(p.y, 0.0, 1.0);
	float grab = clamp(p.z, 0.0, 1.0);
	v_light = clamp(p.w, 0.0, 1.0);
	v_gone = clamp(p.w - 1.0, 0.0, 1.0);
	part = floor(COLOR.g * 8.0 + 0.5);
	vec3 v = VERTEX;
	v_rest = VERTEX;
	vec3 n = NORMAL;
	float bone = CUSTOM0.w;
	float side = v.x < 0.0 ? -1.0 : 1.0;
	if (bone > 0.5 && bone < 3.5) {
		// The feather turns about its root: together in the fold, wider when the bird brakes.
		float open = bone > 2.5 ? shut - grab * 0.45 : shut;
		vec2 root = CUSTOM0.xy;
		v.xz = root + yaw(v.xz - root, CUSTOM0.z * open * (bone > 2.5 ? -1.0 : 1.0));
		if (abs(root.x) > 0.001) {
			side = sign(root.x);
		}
	}
	if (bone > 0.5 && bone < 2.5) {
		vec3 wrist = vec3(WRIST.x * side, WRIST.yz);
		vec3 shoulder = vec3(SHOULDER.x * side, SHOULDER.yz);
		if (bone > 1.5) {
			vec3 q = v - wrist;
			// The primaries bend up at their ends under the air.
			float far = length(q.xz);
			q.y += far * far * (0.16 + 0.2 * max(-up, 0.0)) * (1.0 - shut);
			// The hand swings back along the body; it lags behind the arm in the beat.
			q.xz = yaw(q.xz, -2.05 * shut * side);
			float a = side * (up * 0.42 - 0.05) * (1.0 - shut * 0.9);
			q.xy = turn(q.xy, a);
			n.xy = turn(n.xy, a);
			v = wrist + q;
		}
		vec3 q = v - shoulder;
		// The arm comes in and forward, the wrists beside the head.
		q.xz = yaw(q.xz, 0.5 * shut * side);
		q.x *= 1.0 - 0.45 * shut;
		float a = side * mix(0.13 + up * 0.62, -0.12, shut);
		q.xy = turn(q.xy, a);
		n.xy = turn(n.xy, a);
		v = shoulder + q;
	} else if (bone > 3.5 && bone < 4.5) {
		// The legs: tucked back under the tail, swung forward for the strike.
		vec2 hip = vec2(-0.055, 0.1);
		float a = (grab - 1.0) * 2.05;
		vec2 q = (v.yz - hip) * mix(0.72, 1.6, grab);
		v.yz = hip + turn(q, a);
		n.yz = turn(n.yz, a);
	}
	if (bone > 4.5) {
		vec2 neck = vec2(0.03, -0.3);
		v.yz = neck + turn(v.yz - neck, nod);
		n.yz = turn(n.yz, nod);
	}
	if (part > 4.5) {
		// The dark line: the same shape a little larger, set back from the eye.
		vec3 eye = (CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz) * mat3(MODEL_MATRIX) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz);
		v -= normalize(eye - v) * 0.13;
	}
	VERTEX = v * (1.0 + v_gone * 0.12);
	NORMAL = n;
}

float line(float x, float px) {
	float w = max(fwidth(x), 0.0001);
	float d = abs(fract(x + 0.5) - 0.5) / w;
	return (1.0 - smoothstep(px - 0.5, px + 0.7, d)) * (1.0 - smoothstep(0.25, 0.5, w));
}

void fragment() {
	float shred = 1.0;
	if (torn > 0.0) {
		// From the wing tips in, along the feathers.
		float weave = 0.5 + 0.25 * sin(v_rest.x * 34.0 + v_rest.z * 9.0) + 0.25 * sin(v_rest.x * 13.0 - v_rest.z * 21.0);
		shred = weave * 0.55 + 0.45 * (1.0 - clamp(length(v_rest.xz) / 1.3, 0.0, 1.0)) - torn * 1.02;
		if (shred < 0.0) {
			discard;
		}
	}
	vec3 n = normalize(FRONT_FACING ? NORMAL : -NORMAL);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	vec3 sun = normalize((VIEW_MATRIX * vec4(0.25, 0.9, 0.3, 0.0)).xyz);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.38, 0.48, lit) * 0.6 + smoothstep(0.74, 0.84, lit) * 0.4;
	// Seen against the ground or the sky, its shaded side glows on.
	band = max(band, 0.6 - fine * 0.3);
	float tone = COLOR.r;
	vec3 col;
	float a = 1.0;
	float rim = smoothstep(0.55, 0.85, 1.0 - facing);
	if (part < 0.5) {
		// The body: rows of small feathers, gold at their ends (UV.x along it, UV.y round it).
		float u = UV.x * 1.5;
		float row = floor(u);
		float x = fract(UV.y * 14.0 + mod(row, 2.0) * 0.5) - 0.5;
		// Each one hangs over the next row: a rounded end, lit, its own shadow under it.
		float end = fract(u) - (0.42 + 0.5 * (1.0 - 4.0 * x * x));
		float net = (1.0 - smoothstep(0.5, 1.6, abs(end) / max(fwidth(u), 0.0001))) * fine;
		col = mix(deep.rgb, leaf.rgb, clamp(tone * 0.35 + band * 0.65, 0.0, 1.0));
		col = mix(col, mint.rgb, band * tone * 0.42);
		col = mix(col, col * 0.55, fine * smoothstep(0.35, 0.0, end) * step(0.0, end) * 0.8);
		col = mix(col, mix(gold.rgb, mint.rgb, 0.35), net * 0.7);
		a = mix(1.0 - glass, 1.0, max(net, rim));
		rim *= 0.9;
	} else if (part < 1.5) {
		col = mix(gold.rgb * 0.72, gold.rgb, band);
		col = mix(col, pale.rgb, smoothstep(0.55, 1.0, band * tone) * 0.75);
		rim *= 0.4;
	} else if (part < 2.5 && fine < 0.5) {
		// A small bird's feather, in flat clear bands: emerald to mint on the arm, the hand and
		// the tail through gold to light, the leading edge all gold.
		float ridge = smoothstep(0.0, 0.5, UV.x);
		col = mix(leaf.rgb * 1.1, mint.rgb, smoothstep(0.1, 0.6, UV.y));
		vec3 far = mix(mix(leaf.rgb * 1.25, gold.rgb, smoothstep(0.14, 0.34, UV.y)), pale.rgb, smoothstep(0.42, 0.8, UV.y));
		col = mix(col, far, step(0.5, tone));
		col = mix(col * 0.86, col, ridge);
		col = mix(col, mix(gold.rgb, pale.rgb, 0.25 * ridge), step(0.9, tone));
		rim = 0.0;
	} else if (part < 2.5) {
		// A feather: dark at its root, bright at its end, a line of gold round it.
		float w = max(fwidth(UV.x), 0.0001);
		// (Once the line is finer than a pixel it is only a tint.)
		float edge = (1.0 - smoothstep(0.1, 0.1 + w * 1.2, UV.x - w * 0.6)) * (1.0 - 0.6 * smoothstep(0.15, 0.4, w));
		float shaft = smoothstep(0.9 - w * 0.5, 0.97, UV.x) * fine;
		float ramp = clamp(UV.y * 0.85 + 0.1 + (tone - 0.5) * 0.75 + (band - 0.6) * 0.35, 0.0, 1.0);
		col = mix(mix(deep.rgb, leaf.rgb, smoothstep(0.0, 0.5, ramp)), mint.rgb, smoothstep(0.5, 1.0, ramp) * 0.85);
		col = mix(col, gold.rgb, smoothstep(0.82, 1.0, tone) * 0.8);
		float barb = line(UV.y * 26.0 - UV.x * 5.0, 0.4) * fine;
		col = mix(col, col * 0.62, barb * 0.6);
		col = mix(col, pale.rgb, shaft * 0.7);
		col = mix(col, pale.rgb, smoothstep(0.62, 0.95, UV.y) * smoothstep(0.42, 0.6, tone) * 0.7);
		col = mix(col, mix(gold.rgb, pale.rgb, 0.35 + 0.65 * UV.y), edge);
		a = mix(1.0 - glass * 1.6, 1.0, max(edge, 1.0 - UV.y));
		rim *= 0.25;
	} else if (part > 4.5) {
		col = ink.rgb;
		a = 1.0 - v_light;
		rim = 0.0;
	} else if (part < 3.5) {
		col = mix(gold.rgb * 0.8, mix(gold.rgb, pale.rgb, 0.7), clamp(tone * 0.4 + band * 0.7 - 0.1, 0.0, 1.0));
		rim *= 0.4;
	} else {
		// The eye: a dark socket, a lit almond, a slit.
		col = mix(deep.rgb * 0.25, gold.rgb * 1.05, smoothstep(0.1, 0.4, tone));
		col = mix(col, pale.rgb, smoothstep(0.75, 1.0, tone));
		rim = 0.0;
	}
	col = mix(col, mix(gold.rgb, pale.rgb, 0.7), rim);
	// (Light, but green and gold: it must not whiten the field.)
	vec3 shine = mix(mix(mint.rgb, gold.rgb, 0.45), pale.rgb, (0.2 + 0.45 * band) * (1.0 - 0.6 * fine));
	col = mix(col, shine, v_light * 0.85);
	col = mix(deep.rgb, col, smoothstep(0.03, 0.05, shred));
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0) * (1.0 - v_gone) * fade;
}
