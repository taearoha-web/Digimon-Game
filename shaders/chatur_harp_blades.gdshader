shader_type spatial;
// The crescents of sound the plucked strings of สายพิณตัดฟ้า let fly (one for each string: a
// blade as long as the field, thin at its ends), and the wall of the last chord: nine lines of
// sound standing one over the other, that leaves the hand both ways. One mesh, one draw.
// UV.x along (0..1), UV.y from its tail (0) to its edge (1), the wall's foot (0) to its top (1);
// UV2.x which blade, 20 and 21 the wall. WebGL2 / Compatibility safe.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "chatur_harp.gdshaderinc"
uniform vec3 pegs_a[10];
uniform vec3 pegs_b[10];
// xyz the way the blade flies, w when it leaves its string.
uniform vec4 flights[10];
// Where along the string it was plucked, the height it cuts at.
uniform vec2 marks[10];
uniform vec3 hues[10];
uniform vec4 now = vec4(0.0, 0.0, -1.0, 1.0);
uniform vec3 hand = vec3(0.0, 1.4, 0.0);
// The wall: half its width, its height, how far it goes.
uniform vec3 wall = vec3(11.0, 5.0, 12.0);
const float LAST = 0.46;
varying flat int which;
varying float along;
varying float edge;
varying float life;
varying float reach;

void vertex() {
	int i = int(UV2.x + 0.5);
	which = i;
	along = UV.x;
	edge = UV.y;
	life = -1.0;
	reach = 0.0;
	vec3 p = vec3(0.0, -50.0, 0.0);
	if (i >= 20) {
		float t = now.z;
		float k = t / 0.62;
		if (t >= 0.0 && k < 1.0) {
			life = k;
			float e = 1.0 - pow(1.0 - k, 1.7);
			float x = UV.x * 2.0 - 1.0;
			float sgn = i == 20 ? -1.0 : 1.0;
			float tall = wall.y * (0.35 + 0.65 * smoothstep(0.0, 0.25, k)) * (1.0 - 0.42 * x * x);
			float gone = wall.z * e * (i == 20 ? 1.0 : 0.72);
			p = vec3(x * wall.x, 0.05 + UV.y * tall, hand.z + sgn * (gone - 3.4 * x * x * min(1.0, k * 4.0) + UV.y * UV.y * 0.9));
		}
	} else {
		float t = now.x - flights[i].w;
		float k = t / LAST;
		if (t >= 0.0 && k < 1.0) {
			life = k;
			float e = 1.0 - pow(1.0 - k, 1.9);
			vec3 way = flights[i].xyz;
			float s0 = marks[i].x;
			// Its belly is where the string was plucked, its horns stay long.
			float x = UV.x < s0 ? (UV.x - s0) / s0 : (UV.x - s0) / (1.0 - s0);
			x = mix(UV.x * 2.0 - 1.0, x, 0.35);
			p = mix(pegs_a[i], pegs_b[i], UV.x) + way * e;
			// It dives to the height of the bodies it cuts.
			p.y = mix(p.y, marks[i].y, smoothstep(0.0, 0.35, k));
			vec3 ahead = normalize(vec3(way.x, 0.0, way.z));
			p += ahead * (0.6 + 2.6 * e) * (1.0 - x * x);
			float wide = (0.9 + 2.3 * e) * max(1.0 - x * x, 0.0);
			p -= ahead * wide * (1.0 - UV.y);
			p.y += (1.0 - UV.y) * wide * 0.12;
			reach = abs(UV.x - s0) - t * 9.0;
		}
	}
	if (life < 0.0) {
		// Nothing of it now: folded into one point.
		p = vec3(0.0, -50.0, 0.0);
	}
	VERTEX = (MODELVIEW_MATRIX * vec4(p, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	if (life < 0.0) {
		discard;
	}
	vec4 o = vec4(0.0);
	float px = max(fwidth(edge), 0.0005);
	if (which >= 20) {
		float left = 1.0 - smoothstep(0.55, 1.0, life);
		float x = along * 2.0 - 1.0;
		float side = 1.0 - smoothstep(0.82, 1.0, abs(x));
		float row = edge * 9.0;
		int j = int(clamp(floor(row), 0.0, 8.0));
		vec3 hue = hues[j];
		vec3 next = hues[min(j + 1, 8)];
		// The air between the lines takes their colours.
		o = over(o, mix(hue, next, fract(row)), 0.34 * (1.0 - 0.55 * edge));
		float w = px * 9.0;
		float f = fract(row) - 0.5 - 0.075 * sin(along * 3.14159 * (7.0 + float(j) * 2.0)) * sin(now.x * 46.0 + float(j) * 1.3);
		o = over(o, hue, exp(-f * f / 0.05) * 0.5);
		o = over(o, INK, stroke(f, 0.15, w) * 0.6);
		o = over(o, mix(hue, PALE, 0.55), stroke(f, 0.09, w));
		// Where it cuts the ground.
		o = over(o, PALE, (1.0 - smoothstep(0.02, 0.045, edge)) * 0.95);
		o *= left * side;
	} else {
		if (reach > 0.0) {
			discard;
		}
		vec3 hue = hues[which];
		float left = 1.0 - smoothstep(0.55, 1.0, life);
		// The echo behind the edge: thinning colour with finer lines in it, like a ringing string.
		float body = edge * edge;
		o = over(o, hue, body * 0.78);
		o = over(o, mix(hue, PALE, 0.55), smoothstep(0.70, 0.93, edge) * 0.65);
		float echo = stroke(edge - 0.40, 0.006, px) * 0.45 + stroke(edge - 0.62, 0.010, px) * 0.6 + stroke(edge - 0.79, 0.014, px) * 0.75;
		o = over(o, mix(hue, PALE, 0.5), clamp(echo, 0.0, 1.0));
		// The edge itself: white, with ink behind and before it.
		o = over(o, INK, smoothstep(0.885 - px, 0.885, edge) * 0.7);
		o = over(o, PALE, smoothstep(0.905 - px, 0.905, edge) * (1.0 - smoothstep(0.985 - px, 0.985, edge)));
		o *= left * smoothstep(0.0, 0.06, along) * smoothstep(0.0, 0.06, 1.0 - along);
	}
	o *= now.w;
	ALBEDO = to_linear(o.rgb / max(o.a, 0.001));
	ALPHA = o.a;
}
