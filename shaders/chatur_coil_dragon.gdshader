shader_type spatial;
// The jade-gold guardian dragon of มังกรขดพิทักษ์ (combat/chatur_ult/_coil_dragon.gd): dark
// jade under rows of kite shields with gold rims, an ivory mane, gold antlers. One mesh, one
// draw; it writes depth, so its glass blends over the field and never over itself. Both sides
// are drawn: a scale that stands up shows its bronze back.
render_mode unshaded, cull_disabled, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
#include "chatur_coil.gdshaderinc"
#include "chatur_coil_paint.gdshaderinc"
uniform vec4 ivory : source_color = vec4(0.97, 0.98, 0.9, 1.0);
// How solid it is (1 whole), and how solid on the camera's side of the coil.
uniform float body = 1.0;
uniform float near_body = 1.0;
varying float along;
varying flat float part;
varying float front;
varying float up_by;

void vertex() {
	along = VERTEX.z;
	part = floor(COLOR.g * 8.0 + 0.5);
	VERTEX = lay(VERTEX, NORMAL, CUSTOM0, part > 4.5 && part < 5.5);
	vec2 eye = normalize(INV_VIEW_MATRIX[2].xz + vec2(0.0001));
	front = dot(VERTEX.xz, eye);
	up_by = VERTEX.y;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	vec3 sun = normalize((VIEW_MATRIX * vec4(-0.35, 0.85, 0.45, 0.0)).xyz);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.4, 0.48, lit) * 0.6 + smoothstep(0.78, 0.86, lit) * 0.4;
	float tone = COLOR.r;
	float a = COLOR.a;
	float rim = smoothstep(0.62, 0.86, 1.0 - facing);
	// Light running down the coil from the head.
	float pulse = smoothstep(0.86, 1.0, sin(along * 0.32 - now.y * 3.2)) * (0.35 + 0.65 * wall.w);
	vec3 col;
	if (part < 0.5) {
		// The skin under the scales, the belly's broad plates (UV.y 0.75 the belly's middle).
		float belly = 1.0 - smoothstep(0.15, 0.165, abs(UV.y - 0.75));
		float w = max(fwidth(UV.x), 0.0001);
		float d = abs(fract(UV.x + 0.5) - 0.5);
		float seam = (1.0 - smoothstep(0.05, 0.05 + w * 1.4, d)) * (1.0 - smoothstep(0.3, 0.7, w));
		vec3 plate = mix(mix(jade.rgb, mint.rgb, 0.55), ivory.rgb, 0.25 + 0.6 * band);
		plate = mix(plate, deep.rgb, seam * 0.8);
		float hem = smoothstep(0.12, 0.15, abs(UV.y - 0.75));
		plate = mix(plate, gold.rgb, hem * 0.9);
		col = mix(mix(ink.rgb, deep.rgb, band), plate, belly);
		rim *= 0.4;
	} else if (part < 1.5) {
		// The painted head and limbs.
		col = mix(mix(ink.rgb, deep.rgb, 0.65), jade.rgb, clamp(0.12 + tone * 0.35 + band * 0.7, 0.0, 1.0));
		col = mix(col, mint.rgb, smoothstep(0.62, 1.0, tone * (0.45 + 0.6 * band)) * 0.75);
		rim *= 0.7;
	} else if (part < 2.5) {
		// A lock of the mane, a fin: UV.x 0 on its edges, 1 on its spine; UV.y root to tip.
		float w = max(fwidth(UV.x), 0.0001);
		float edge = 1.0 - smoothstep(0.1, 0.1 + w * 1.2, UV.x - w * 0.6);
		float strand = smoothstep(0.42, 0.5, abs(fract(UV.x * 2.0) - 0.5)) * (1.0 - UV.y) * 0.4;
		float ramp = clamp(UV.y * 0.7 + tone * 0.45 + (band - 0.5) * 0.35, 0.0, 1.0);
		col = mix(mix(deep.rgb, jade.rgb, smoothstep(0.0, 0.18, ramp)), mint.rgb, smoothstep(0.12, 0.34, ramp));
		col = mix(col, ivory.rgb, smoothstep(0.3, 0.62, ramp));
		col = mix(col, mix(jade.rgb, mint.rgb, 0.5), strand);
		col = mix(col, metal(0.35 + 0.5 * lit), edge);
		rim = 0.0;
	} else if (part < 3.5) {
		// Gold: antlers, claws, brows.
		col = metal(clamp(lit * 0.75 + tone * 0.25, 0.0, 1.0));
		rim *= 0.5;
	} else if (part < 4.5) {
		// The eyes (tone 0 the pupil .. 0.5 the iris .. 1 the light in them), the whiskers.
		col = mix(ink.rgb * 0.5, gold.rgb, smoothstep(0.1, 0.3, tone));
		col = mix(col, pale.rgb, smoothstep(0.55, 0.8, tone));
		col = mix(col, vec3(1.0), smoothstep(0.9, 1.0, tone));
		rim = 0.0;
	} else if (part < 6.5) {
		// A kite shield: UV.x 0 on its edge .. 1 on its boss.
		float light = clamp(lit * 0.85 + (tone - 0.5) * 0.3, 0.0, 1.0);
		float trim;
		col = shield(UV.x, max(fwidth(UV.x), 0.0001), light, pulse, trim);
		col = FRONT_FACING ? col : mix(col * 0.62, bronze.rgb, 0.12);
		a = mix(a, 1.0, trim);
		rim *= 0.3;
	} else {
		// Teeth, the crown's gem.
		col = mix(mint.rgb, ivory.rgb, clamp(tone * 0.7 + band * 0.4, 0.0, 1.0));
	}
	col = mix(col, mix(mint.rgb, pale.rgb, 0.35), rim * 0.8);
	col = mix(col, mix(mint.rgb, pale.rgb, 0.5), wall.w * (0.03 + 0.25 * pulse));
	// Turning to light: it pales, then goes, the tail first.
	float gone = now.w * 1.6 - (1.0 - along / 80.0) * 0.6;
	col = mix(col, mix(mint.rgb, pale.rgb, 0.45), smoothstep(0.0, 0.45, gone) * 0.8);
	float solid = mix(body, near_body, smoothstep(-1.0, 4.5, front) * smoothstep(5.0, 9.0, along));
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0) * solid * (1.0 - smoothstep(0.25, 1.0, gone));
}
