shader_type spatial;
// The thunder rockets of ล็อกเป้าจากฟ้า and the two guns they leave from: painted metal in two
// steps of light, a hot nose, lit bands, a tail of lightning. A salvo is one MultiMesh: an
// instance's matrix is not a place but its flight (from, by way of, to; start, seconds, size),
// INSTANCE_CUSTOM = the mark it falls on (-1: none, "to" is a place), a seed, how wide it
// corkscrews and how often. The rocket and its tail are laid along that flight here.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "sky_lock.gdshaderinc"
// 0 a salvo, 1 a gun.
uniform int mode = 0;
// 1: the great rockets of the last blow.
uniform float great = 0.0;
// How long the tail hangs behind a rocket, in seconds.
uniform float tail = 0.16;
varying flat float role;
varying vec2 uv;
varying float strength;

const float HULL = 0.0;
const float TRIM = 1.0;
const float LIT = 2.0;
const float NOSE = 3.0;
const float FLAME = 4.0;
const float TAIL = 5.0;
const float SPARK = 6.0;
const float RING = 7.0;

vec3 way(float e, vec3 a, vec3 b, vec3 c, vec4 how) {
	vec3 q = mix(mix(a, b, e), mix(b, c, e), e);
	if (how.z > 0.001) {
		vec3 d = normalize(c - a);
		vec3 u = normalize(cross(d, vec3(0.31, 0.62, 0.72)));
		float g = (e * how.w + how.y) * 6.2832;
		q += (u * cos(g) + cross(d, u) * sin(g)) * how.z * sin(clamp(e, 0.0, 1.0) * 3.1416);
	}
	return q;
}

// It gathers speed as it goes.
float along(float p) {
	p = clamp(p, 0.0, 1.0);
	return mix(p, p * p, 0.55);
}

void vertex() {
	role = floor(UV2.x + 0.5);
	uv = UV;
	strength = 1.0;
	if (mode == 1) {
		vec3 v = VERTEX;
		if (role > RING - 0.5) {
			// Rings of electricity run up the barrel (UV2.y: which one).
			float run = fract(now * 1.7 + UV2.y);
			v.yz *= 1.0 + 0.1 * sin(now * 40.0 + UV.x * 25.0) + 0.22 * run;
			v += vec3(mix(0.36, 1.5, run), 0.08, 0.0);
			strength = smoothstep(0.0, 0.12, run) * (1.0 - smoothstep(0.85, 1.0, run));
		}
		VERTEX = (MODELVIEW_MATRIX * vec4(v, 1.0)).xyz;
		NORMAL = normalize(mat3(MODELVIEW_MATRIX) * NORMAL);
	} else {
		vec3 from = MODEL_MATRIX[0].xyz;
		vec3 by = MODEL_MATRIX[1].xyz;
		vec3 to = MODEL_MATRIX[2].xyz;
		float start = MODEL_MATRIX[3].x;
		float flight = MODEL_MATRIX[3].y;
		float size = MODEL_MATRIX[3].z;
		vec4 how = INSTANCE_CUSTOM;
		bool dead = false;
		if (how.x > -0.5) {
			int i = int(how.x + 0.5);
			to += marks[i].xyz;
			// Nothing leaves the cloud for a mark already gone.
			dead = feet[i].w < start;
		}
		float gone = now - start;
		bool trailing = role > TAIL - 0.5;
		if (dead || gone < 0.0 || gone > flight + tail || (!trailing && gone > flight)) {
			VERTEX = NOWHERE;
		} else if (trailing) {
			float lag = UV.y;
			float p = (gone - lag * tail) / flight;
			float e = along(p);
			vec3 c = way(e, from, by, to, how);
			vec3 dir = normalize(way(min(e + 0.02, 1.02), from, by, to, how) - way(e - 0.02, from, by, to, how));
			vec3 eye = normalize(CAMERA_POSITION_WORLD - c);
			vec3 side = normalize(cross(dir, eye));
			c -= dir * size * 0.9 * step(p, 1.0) * (1.0 - lag);
			float w = size * (role > SPARK - 0.5 ? 0.1 : 0.27 * (1.0 - lag * 0.75));
			if (role > SPARK - 0.5) {
				// The fork: it jumps to a new shape a few times in its flight.
				float n = floor(UV.y * 11.0 + 0.5);
				float j = hash1(n * 3.1 + how.y * 17.0 + floor(now * 22.0) * 1.7) - 0.5;
				c += side * j * size * 0.95 * smoothstep(0.0, 0.25, lag);
			}
			strength = 1.0 - smoothstep(0.35, 1.0, lag);
			strength *= 1.0 - smoothstep(flight, flight + tail, gone) * 0.6;
			if (p < 0.0) {
				w = 0.0;
			}
			VERTEX = (VIEW_MATRIX * vec4(c + side * VERTEX.x * w, 1.0)).xyz;
			NORMAL = vec3(0.0, 0.0, 1.0);
		} else {
			float e = along(gone / flight);
			vec3 c = way(e, from, by, to, how);
			vec3 dir = normalize(way(e + 0.015, from, by, to, how) - way(e - 0.015, from, by, to, how));
			vec3 side = normalize(cross(dir, vec3(0.05, 0.02, 1.0)));
			vec3 up = cross(side, dir);
			float roll = now * 5.0 + how.y * 6.2832;
			vec3 v = VERTEX;
			vec3 n = NORMAL;
			v.xy = vec2(v.x * cos(roll) - v.y * sin(roll), v.x * sin(roll) + v.y * cos(roll));
			n.xy = vec2(n.x * cos(roll) - n.y * sin(roll), n.x * sin(roll) + n.y * cos(roll));
			if (role > FLAME - 0.5) {
				v.z = 1.0 + (v.z - 1.0) * (0.8 + 0.35 * sin(now * 70.0 + how.y * 40.0));
			}
			// It shoots out of the cloud and into it, not out of thin air.
			size *= smoothstep(0.0, 0.05, gone) * (how.x < -0.5 ? 1.0 - smoothstep(flight - 0.06, flight, gone) : 1.0);
			VERTEX = (VIEW_MATRIX * vec4(c + (side * v.x + up * v.y - dir * v.z) * size, 1.0)).xyz;
			NORMAL = normalize((VIEW_MATRIX * vec4(side * n.x + up * n.y - dir * n.z, 0.0)).xyz);
		}
	}
}

void fragment() {
	vec3 n = normalize(NORMAL);
	if (dot(n, VIEW) < 0.0) {
		n = -n;
	}
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	float band = bands(n, VIEW_MATRIX);
	vec3 spark = mix(lime.rgb, gold.rgb, great);
	vec3 col;
	float a = 1.0;
	float rim = smoothstep(0.5, 0.78, 1.0 - facing);
	if (role < 0.5) {
		// The hull: dark teal, on a rocket a stripe of lightning winding round it.
		col = mix(deep.rgb, mix(teal.rgb, pale.rgb, 0.1), band);
		if (mode == 1) {
			col = mix(teal.rgb * 0.75, mix(teal.rgb, pale.rgb, 0.3), band);
		}
		float w = max(fwidth(uv.y * 2.2 + uv.x), 0.0001);
		float s = abs(fract(uv.y * 2.2 + uv.x) - 0.5);
		float stripe = mode == 1 ? 0.0 : 1.0 - smoothstep(0.1 - w, 0.1 + w, s);
		col = mix(col, mix(spark, pale.rgb, 0.25 * band), stripe * 0.95);
		col = mix(col, spark, rim * 0.85);
	} else if (role < 1.5) {
		col = mix(bronze.rgb, gold.rgb, clamp(band * 1.2, 0.0, 1.0));
		col = mix(col, pale.rgb, smoothstep(0.85, 1.0, band) * 0.65 + rim * 0.35);
	} else if (role < 2.5) {
		col = mix(spark, pale.rgb, 0.25 + 0.45 * band);
	} else if (role < 3.5) {
		vec3 hot = mix(lime.rgb, red.rgb, great);
		col = mix(pale.rgb, hot, smoothstep(0.35, 0.95, uv.y) * 0.75 + rim * 0.5);
	} else if (role < 4.5) {
		col = mix(pale.rgb, spark, smoothstep(0.1, 0.7, uv.y));
		a = 1.0 - smoothstep(0.55, 1.0, uv.y);
	} else if (role < 6.5) {
		// The tail: white at its heart, its colour, a halo.
		float x = abs(uv.x);
		float w = max(fwidth(uv.x), 0.0001);
		float core = 1.0 - smoothstep(0.3 - w, 0.3 + w, x);
		float body = 1.0 - smoothstep(0.62 - w, 0.62 + w, x);
		col = mix(spark, pale.rgb, core);
		a = max(body, (1.0 - smoothstep(0.55, 1.0, x)) * 0.55) * strength;
	} else {
		col = mix(lime.rgb, pale.rgb, 0.55);
		a = strength;
	}
	a *= shut;
	if (a < 0.03) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
