shader_type spatial;
// The one cut that ends หงส์เพลิงหมื่นดาบ (combat/chatur_ult/_phoenix_stage.gd), over everything on
// the field: a line of fire drawn across the whole picture at once, which then parts in two along
// its length and burns out. "dusk": the dark over the field while the phoenix flies, drawn before
// all its fire, so that the fire is what is bright.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_mix, shadows_disabled, fog_disabled;
#include "phoenix_heat.gdshaderinc"
uniform bool dusk = false;
uniform float fade = 1.0;
uniform float clock = 0.0;
// How far the line is drawn (0..1 from the left), how far its two halves have parted (metres),
// how far they have burnt out.
uniform float drawn = 0.0;
uniform float gap = 0.0;
uniform float spent = 0.0;
// Half its length and half the height of the band it is drawn on, metres.
uniform vec2 half_size = vec2(26.0, 2.6);
varying vec2 at;

void vertex() {
	at = UV * 2.0 - 1.0;
	if (dusk) {
		POSITION = vec4(at, 1.0, 1.0);
	} else {
		vec3 right = INV_VIEW_MATRIX[0].xyz;
		vec3 c = right * at.x * half_size.x + INV_VIEW_MATRIX[1].xyz * at.y * half_size.y;
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + c, 1.0));
	}
}

void fragment() {
	vec3 col;
	float a;
	if (dusk) {
		float r = length(at * vec2(0.92, 1.0) - vec2(0.0, 0.05));
		col = vec3(0.13, 0.03, 0.05);
		a = fade * mix(0.3, 0.66, smoothstep(0.25, 1.25, r));
	} else {
		vec2 p = at * half_size;
		float along = at.x * 0.5 + 0.5;
		// Its head runs ahead of it, thin as a needle; its ends taper out of the picture.
		float head = drawn * 1.12 - along;
		float body = smoothstep(0.0, 0.1, head) * (1.0 - smoothstep(0.72, 1.0, abs(at.x)));
		float open = gap * (1.0 - pow(abs(at.x), 1.6) * 0.85);
		float worn = grain(vec2(p.x * 0.55 - clock * 3.0, 2.0));
		float d = abs(p.y) - open;
		float w = max(fwidth(p.y), 0.001);
		float thick = body * (1.0 - spent);
		// The edges: a white-hot thread, gold, then flames that stream off it and tear.
		float full = 1.0 + 0.9 * (1.0 - smoothstep(0.0, 0.35, gap)) * (1.0 - abs(at.x));
		float thread = 1.0 - smoothstep(0.045 * thick * full, 0.045 * thick * full + w, abs(d));
		float blaze = 1.0 - smoothstep(0.13 * thick * full, 0.13 * thick * full + w, abs(d));
		float out_d = max(d, -d * 2.2);
		float lick = grain(vec2(p.x * 0.9 - clock * 9.0, p.y * 2.2 - sign(p.y) * clock * 3.0)) * 0.6 + grain(vec2(p.x * 2.3 - clock * 15.0, p.y * 5.0 + 4.0)) * 0.4;
		float reach = (0.16 + 0.85 * smoothstep(0.0, 0.5, gap) + worn * (0.1 + 0.3 * smoothstep(0.0, 0.3, gap))) * thick;
		float f = lick * 1.15 - out_d / max(reach, 0.02) * 0.95 + 0.18;
		float fw = fwidth(f);
		float fire = smoothstep(0.1, 0.1 + fw, f) * step(0.02, thick);
		col = mix(crimson.rgb, scarlet.rgb, smoothstep(0.22, 0.22 + fw, f));
		col = mix(col, flame.rgb, smoothstep(0.48, 0.48 + fw, f));
		a = fire * 0.95;
		// Between the two halves the field lies dark for a moment.
		float inside = smoothstep(0.0, w, -d) * step(0.01, open) * body * (1.0 - smoothstep(0.35, 1.0, spent));
		col = mix(mix(night.rgb * 0.5, crimson.rgb, 0.35 * (1.0 - smoothstep(0.0, 0.6, -d))), col, clamp(a + 1.0 - inside, 0.0, 1.0));
		a = max(a, inside * 0.62);
		col = mix(col, gold.rgb, blaze);
		col = mix(col, pale.rgb, thread);
		a = max(a, max(blaze, thread) * step(0.02, thick));
		a *= fade;
	}
	if (a < 0.012) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
