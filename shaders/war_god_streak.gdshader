shader_type spatial;
// Light that flies off the war god's spears (_war_god_fx.gd meshes). UV.x runs round or
// across a strip, UV.y from its root (0) to its end (1); UV2.x the element (0 fire, 1 ice,
// 2 lightning, 3 light, 4 gold), UV2.y the strip's number. Alpha blended, clear edges.
//   mode 0  a spear of the element that shoots out of a thrust, its fire trailing after it
//   mode 1  spiral beams: drawn out from the root, then pulled in after themselves
//   mode 2  ribbons of a whirl: they open from the root and tear away
//   mode 3  arcs of lightning (instances: INSTANCE_CUSTOM.x their delay)
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/war_god_element.gdshaderinc"
uniform int mode = 0;
uniform float age = 0.0;
uniform float life = 1.0;
uniform float fade = 1.0;
uniform float seed = 0.0;
// 0..3 overrides the strip's own element; below 0: as built.
uniform float element = -1.0;
varying float v_el;
varying float v_no;
varying float v_lt;
varying vec2 v_at;

void vertex() {
	v_el = element < -0.5 ? UV2.x : element;
	v_no = UV2.y;
	v_lt = age - INSTANCE_CUSTOM.x;
	v_at = UV;
	if (mode == 0) {
		// The whole of it runs from the hand to the far end of its reach.
		float go = clamp(v_lt / max(life, 0.001) * 1.7, 0.0, 1.0);
		VERTEX.z = VERTEX.z * 0.56 + 0.44 * (1.0 - (1.0 - go) * (1.0 - go));
	}
	if (v_lt < 0.0) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	int e = int(v_el + 0.5);
	float k = clamp(v_lt / max(life, 0.001), 0.0, 1.0);
	float y = UV.y;
	float x = abs(UV.x - 0.5) * 2.0;
	float al = 0.0;
	float h = 0.0;
	if (mode == 0) {
		float n = noise(vec2((UV.x - 0.5) * 6.0 + v_no * 5.0 + seed, y * 9.0 + age * 16.0)) * 0.6 + noise(vec2((UV.x - 0.5) * 15.0 + seed, y * 21.0 + age * 25.0)) * 0.4;
		// The head: broad shoulders at 0.66, a long point; ice is cut straight, lightning
		// jagged, light slim with a cross.
		float up = clamp((y - 0.5) / 0.16, 0.0, 1.0);
		float down = clamp((1.0 - y) / 0.34, 0.0, 1.0);
		float w = (e == 1 ? up : up * up * (3.0 - 2.0 * up)) * (e == 1 ? min(down * 1.25, 1.0) : pow(down, 0.8)) * (e == 3 ? 0.62 : 0.86);
		if (e == 2) {
			w *= 0.66 + 0.5 * abs(fract(y * 11.0) - 0.5) * 2.0;
		} else if (e == 0) {
			w *= 0.86 + 0.4 * (n - 0.5);
		} else if (e == 3) {
			w = max(w, (1.0 - smoothstep(0.012, 0.03, abs(y - 0.6))) * 0.95);
		}
		float head = w - x;
		// Behind it the shaft and what it tears along.
		float tail = smoothstep(0.0, 0.5, y) * step(y, 0.62);
		float streak = tail * (0.5 + 0.34 * y) * (0.35 + n * 0.95) - x;
		float shaft = tail * 0.12 - x;
		float body = max(head, max(streak * 0.7, shaft));
		al = smoothstep(0.0, 0.035, body) * (1.0 - smoothstep(0.68, 1.0, k + (1.0 - y) * 0.22));
		h = head > 0.0 ? 0.1 + smoothstep(0.03, 0.12, head) * 0.4 + smoothstep(0.2, 0.42, head) * 0.5 : 0.22 + streak * 0.8 + (shaft > 0.0 ? 0.5 : 0.0) + (n - 0.5) * 0.3;
	} else if (mode == 1) {
		float tip = min(k * 3.2, 1.0);
		float tail = smoothstep(0.5, 1.0, k);
		float n = noise(vec2(UV.x * 3.0 + v_no * 5.0, y * 16.0 - age * 13.0));
		float edge = 1.0 - smoothstep(0.62, 0.8, x + (n - 0.5) * 0.5);
		al = edge * step(y, tip) * step(tail, y);
		h = 0.95 - x * 0.75 + (n - 0.5) * 0.5 + smoothstep(0.12, 0.0, tip - y) * 0.4;
	} else if (mode == 2) {
		float n = noise(vec2(UV.x * 3.0 + v_no * 3.7, y * 7.0 - age * 4.0)) * 0.62 + noise(vec2(UV.x * 7.0, y * 15.0 - age * 8.0 + v_no)) * 0.38;
		float tip = min(k * 3.0, 1.0);
		float body = n * 0.75 + 0.62 - x * x * 0.45 - y * 0.25 - k * 0.95;
		al = smoothstep(0.36, 0.41, body) * step(y, tip);
		h = clamp((body - 0.36) * 2.1, 0.0, 1.0);
	} else {
		float beat = floor(age * 18.0);
		float s = y * 8.0;
		float i0 = floor(s);
		float way = mix(hash(vec2(i0, beat + v_no * 3.0)), hash(vec2(i0 + 1.0, beat + v_no * 3.0)), fract(s)) - 0.5;
		float d = abs(UV.x - 0.5 - way * 0.66 * sin(y * 3.1416));
		al = (1.0 - smoothstep(0.07, 0.13, d)) * step(k, 0.999) * (1.0 - smoothstep(0.6, 1.0, k));
		h = 1.0 - smoothstep(0.03, 0.06, d) * 0.6;
		al *= step(0.2, hash(vec2(beat, v_no + seed)) + step(k, 0.35));
	}
	al *= fade * step(0.0, v_lt);
	if (al < 0.02) {
		discard;
	}
	ALBEDO = el_ramp(e, h);
	ALPHA = clamp(al, 0.0, 1.0) * 0.94;
}
