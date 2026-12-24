// The shrine's buildings, stones, trees and flowers (FoxShrineArt, FoxShrineKit): colours
// from the vertices, light from the zone's one moonlight, everything else worked out per
// vertex, so the pixel work is a stripe and an addition.
//   UV.x   0 matt · 1 lit paper · 2 foxfire · 3 gold leaf · 4 leaves (UV2 counts them)
//   UV.y   how freely it sways
//   UV2    stripes: x runs across them, y is their strength
//   awake  0 the fox sleeps under a silver moon .. 1 it is awake under a blood-red one
// SEE_THROUGH: what may stand between the game camera and the hero opens there.
uniform float awake = 0.0;
varying vec3 glow;
varying vec2 stripe;
varying float leafy;
#ifdef SEE_THROUGH
varying vec3 wpos;
#endif

void vertex() {
	float kind = UV.x;
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (UV.y > 0.0) {
		float gust = sin(TIME * 1.1 + at.x * 0.23 + at.z * 0.17) + 0.5 * sin(TIME * 2.7 + at.x * 0.9 + at.y * 0.8);
		VERTEX.x += gust * 0.05 * UV.y;
		VERTEX.z += cos(TIME * 0.9 + at.z * 0.31) * 0.035 * UV.y;
	}
	stripe = UV2;
	leafy = step(3.5, kind);
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	// The great moon behind the shrine edges everything with its light.
	vec3 face = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 eye = normalize(CAMERA_POSITION_WORLD - at);
	float edge = 1.0 - abs(dot(face, eye));
	float back = max(dot(face, vec3(0.0, 0.28, -0.96)), 0.0);
	vec3 moon = mix(vec3(0.55, 0.62, 1.0), vec3(1.0, 0.22, 0.08), awake);
	glow = moon * edge * edge * (0.10 + 0.55 * back);
	if (kind > 3.5) {
		// Leaves let the light through.
		glow += COLOR.rgb * (0.10 + 0.22 * edge);
	} else if (kind > 2.5) {
		glow += COLOR.rgb * (0.22 + 0.5 * pow(max(1.0 - abs(face.y - 0.55), 0.0), 6.0)) * mix(vec3(1.0), vec3(1.25, 0.7, 0.5), awake);
	} else if (kind > 1.5) {
		float beat = 0.88 + 0.12 * sin(TIME * 3.1 + at.x * 1.7 + at.z * 1.3);
		glow = mix(COLOR.rgb * 1.15, vec3(1.6, 0.42, 0.10), awake) * beat;
		COLOR.rgb *= 0.3;
	} else if (kind > 0.5) {
		float beat = 0.93 + 0.07 * sin(TIME * 2.3 + at.x * 0.7 + at.z * 0.9);
		glow = COLOR.rgb * mix(1.0, 1.25, awake) * beat;
		COLOR.rgb *= 0.35;
	}
#ifdef SEE_THROUGH
	wpos = at;
#endif
}

#ifdef SEE_THROUGH
bool between(vec3 eye, vec3 ahead, vec2 pixel) {
	if (ahead.y > -0.1) {
		return false;
	}
	float reach = (eye.y - 1.0) / -ahead.y;
	vec3 offset = wpos - eye;
	float along = dot(offset, ahead);
	if (along > reach - 1.2) {
		return false;
	}
	// A round view of the hero, and nothing at all right in front of the lens.
	float open = max(1.0 - smoothstep(2.6, 4.2, length(offset - ahead * along)), 1.0 - smoothstep(7.0, 12.0, along));
	float grain = fract(52.9829189 * fract(dot(floor(pixel), vec2(0.06711056, 0.00583715))));
	return open > grain;
}
#endif

void fragment() {
#ifdef SEE_THROUGH
	if (between(CAMERA_POSITION_WORLD, -INV_VIEW_MATRIX[2].xyz, FRAGCOORD.xy)) {
		discard;
	}
#endif
	float gap;
	if (leafy > 0.5) {
		// Leaf over leaf: pointed scales in columns, each a shade of its own.
		float column = floor(stripe.x);
		float down = stripe.y + 1.3 * abs(fract(stripe.x) - 0.5) + fract(sin(column * 12.9898) * 437.585);
		float shade = fract(sin(column * 78.233 + floor(down) * 37.719) * 143.758);
		gap = (0.74 + 0.40 * shade) * mix(0.70, 1.18, fract(down));
	} else {
		gap = 1.0 - stripe.y * smoothstep(0.26, 0.44, abs(fract(stripe.x) - 0.5));
	}
	ALBEDO = COLOR.rgb * gap;
	EMISSION = glow * gap;
	ROUGHNESS = 1.0;
}
