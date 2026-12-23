shader_type spatial;
// The golden spirit dragon of ดาบเหินฟ้า (combat/ascend_ult/_sky_dragon.gd): a see-through
// amber body under a net of bright scale lines, a lit rim on every edge, a solid mane, horns
// and plume. One mesh, one draw: its solid parts come first in the index order and it writes
// depth, so the glassy body blends over them and never over itself.
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
#include "ascend_sky_dragon.gdshaderinc"
uniform vec4 deep : source_color = vec4(0.36, 0.15, 0.03, 1.0);
uniform vec4 amber : source_color = vec4(0.94, 0.53, 0.09, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.81, 0.3, 1.0);
// The roots of the hair, the mouth's fire.
uniform vec4 ember : source_color = vec4(0.79, 0.33, 0.04, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.98, 0.84, 1.0);
// How much of the body one sees through.
uniform float glass : hint_range(0.0, 1.0) = 0.34;
varying float along;
varying flat float part;

const float NET = 16.0;

void vertex() {
	along = VERTEX.z;
	part = floor(COLOR.g * 8.0 + 0.5);
	VERTEX = lay(VERTEX, NORMAL, CUSTOM0);
}

// A line of "px" pixels where x crosses a whole number.
float line(float x, float px) {
	float w = max(fwidth(x), 0.0001);
	float d = abs(fract(x + 0.5) - 0.5) / w;
	return (1.0 - smoothstep(px - 0.5, px + 0.7, d)) * (1.0 - smoothstep(0.3, 0.62, w));
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	vec3 sun = normalize((VIEW_MATRIX * vec4(0.25, 0.9, 0.3, 0.0)).xyz);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.42, 0.5, lit) * 0.6 + smoothstep(0.76, 0.84, lit) * 0.4;
	float tone = COLOR.r;
	float rim = smoothstep(0.52, 0.8, 1.0 - facing);
	vec3 col;
	float a = COLOR.a;
	if (part < 0.5) {
		// The body: UV.x counts scales along it, UV.y goes round it (0.25 the back, 0.75 the belly).
		float u = UV.x;
		float w = UV.y * NET;
		float belly = 1.0 - smoothstep(0.085, 0.1, abs(UV.y - 0.75));
		float net = max(line((u + w) * 0.5, 0.75), line((u - w) * 0.5, 0.75)) * (1.0 - belly);
		net = max(net, belly * line(u * 0.75, 0.9));
		net = max(net, line((abs(UV.y - 0.75) - 0.092) * 6.0, 1.0) * step(abs(UV.y - 0.75), 0.15));
		// Each scale is darker under the one before it.
		float cell = fract((u + w) * 0.5) * fract((u - w) * 0.5);
		col = mix(deep.rgb, amber.rgb, clamp(tone * (0.35 + 0.5 * band) + cell * 0.35, 0.0, 1.0));
		col = mix(col, gold.rgb, belly * 0.22);
		// Light running down the body, neck to tail.
		float pulse = smoothstep(0.82, 1.0, sin(along * 0.7 - now.y * 13.0));
		col = mix(col, gold.rgb, pulse * 0.3);
		col = mix(col, mix(gold.rgb, pale.rgb, 0.4 + 0.5 * pulse), net * 0.95);
		a = mix(1.0 - glass, 0.96, max(net * 0.85, rim));
	} else if (part < 1.5) {
		// The face, the limbs: painted amber, two bands of light.
		col = mix(deep.rgb, amber.rgb, clamp(tone * 0.45 + band * 0.55, 0.0, 1.0));
		col = mix(col, gold.rgb, smoothstep(0.55, 1.0, tone * band) * 0.75);
		a = max(a, rim);
	} else if (part < 2.5) {
		// A lock of hair, a fin: UV.x 0 on its two edges, 1 on its spine; UV.y root to tip.
		float w = max(fwidth(UV.x), 0.0001);
		float edge = 1.0 - smoothstep(0.06, 0.06 + w * 1.1, UV.x - w * 0.9);
		float vein = smoothstep(0.86 - w * 0.5, 0.95, UV.x) * (1.0 - UV.y) * 0.5;
		float ramp = clamp(0.06 + UV.y * 0.55 + tone * 0.5 + (band - 0.5) * 0.24, 0.0, 1.0);
		col = mix(mix(ember.rgb, amber.rgb, smoothstep(0.0, 0.45, ramp)), gold.rgb, smoothstep(0.45, 1.0, ramp));
		col = mix(col, ember.rgb * 0.7, vein * 0.55);
		col = mix(col, mix(gold.rgb, pale.rgb, 0.55 + 0.45 * UV.y), edge);
		rim *= 0.35;
	} else if (part < 3.5) {
		// Horns, fangs, claws.
		col = mix(amber.rgb, pale.rgb, clamp(tone * 0.6 + band * 0.5, 0.0, 1.0));
	} else {
		// Pure light: the eyes, the whiskers, the lines of the face, the fire in its mouth
		// (tone 0: the pupil's dark).
		col = mix(deep.rgb * 0.45, ember.rgb * 1.5, smoothstep(0.0, 0.1, tone));
		col = mix(col, mix(gold.rgb, pale.rgb, tone), smoothstep(0.12, 0.3, tone));
		rim = 0.0;
	}
	col = mix(col, mix(gold.rgb, pale.rgb, 0.75), rim);
	// Turning to light: it pales, then goes, the nose first.
	float gone = now.w * 1.5 - along * 0.02;
	col = mix(col, mix(gold.rgb, pale.rgb, 0.5), smoothstep(0.0, 0.5, gone) * 0.6);
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0) * (1.0 - smoothstep(0.2, 1.0, gone));
}
