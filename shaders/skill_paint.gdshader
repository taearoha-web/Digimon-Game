shader_type spatial;
// Painted toon shapes of the class skills (combat/skill_art/_paint.gd): blade crescents, flames,
// comic hit stars, crests, feathers, leaves, bolts, dust clouds and ground prints. Every shape is a
// stack of flat colours in one mesh (dark ink first, light last), alpha blended so it keeps its
// colour over sunlit grass and glows as well at night: one mesh or one MultiMesh, one draw.
// Vertex data: COLOR the paint (sRGB, alpha), UV.x the way along the stroke (sweep), UV.y the height
// (what licks and sways). INSTANCE_CUSTOM (MultiMesh): x start delay, y seed, z size factor (0: 1).
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
uniform float fade = 1.0;
uniform float age = 0.0;
uniform float life = 1.0;
// 0 as placed, 1 upright and turned to the camera, 2 facing the camera.
uniform int face = 0;
// With face 2: the card's +Y follows its own direction of flight (streaks, feathers, shards).
uniform bool align = false;
// Drawn on along UV.x in `sweep` seconds; the start is wiped away `tail` sweeps behind the head.
uniform float sweep = 0.0;
uniform float tail = 0.0;
// Seconds to pop in (with a small overshoot), the last share of its life spent shrinking away.
uniform float pop = 0.0;
uniform float shrink = 0.0;
uniform vec2 grow = vec2(1.0, 1.0);
// Flight: a throw along the piece's +Y that slows down, a drift, gravity, a sway, a roll.
uniform float burst = 0.0;
uniform float brake = 3.5;
uniform vec3 drift = vec3(0.0);
uniform float gravity = 0.0;
uniform float sway = 0.0;
uniform float roll = 0.0;
uniform float scatter = 0.0;
uniform float turn = 0.0;
uniform float lick = 0.0;
// Metres the piece is drawn nearer to the camera, so a body does not swallow the mark on it.
uniform float near = 0.0;
// How much of the light colours is added as light instead of covering.
uniform float glow = 0.0;
uniform float gain = 1.0;
uniform vec4 tint : source_color = vec4(1.0);
varying float v_lt;
varying vec3 v_col;

void vertex() {
	float lt = age - INSTANCE_CUSTOM.x;
	float seed = INSTANCE_CUSTOM.y;
	v_lt = lt;
	v_col = pow(COLOR.rgb, vec3(1.6)) * tint.rgb * gain;
	float k = clamp(lt / max(life, 0.001), 0.0, 1.0);
	float t = max(lt, 0.0);
	float s = step(0.0, lt) * step(lt, life) * (INSTANCE_CUSTOM.z > 0.001 ? INSTANCE_CUSTOM.z : 1.0);
	if (pop > 0.0) {
		float p = clamp(lt / pop, 0.0, 1.0);
		s *= p * (1.0 + 0.55 * sin(p * 3.14159));
	}
	if (shrink > 0.0) {
		s *= 1.0 - smoothstep(1.0 - shrink, 1.0, k);
	}
	s *= mix(grow.x, grow.y, 1.0 - (1.0 - k) * (1.0 - k));
	vec3 q = VERTEX;
	if (lick != 0.0) {
		q.x += sin(age * 10.0 + seed * 20.0 - UV.y * 4.5) * lick * UV.y * UV.y;
		q.y *= 1.0 + 0.45 * lick * sin(age * 14.0 + seed * 31.0);
	}
	vec3 pos = MODEL_MATRIX[3].xyz;
	vec3 dir = normalize(MODEL_MATRIX[1].xyz);
	float flown = (1.0 - exp(-t * brake)) / brake;
	pos += dir * burst * flown + drift * t - vec3(0.0, 0.5 * gravity * t * t, 0.0);
	pos += vec3(sin(t * 2.6 + seed * 6.28), 0.0, cos(t * 2.1 + seed * 9.4)) * sway * min(t, 1.0);
	vec3 size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vec3 cx = MODEL_MATRIX[0].xyz;
	vec3 cy = MODEL_MATRIX[1].xyz;
	vec3 cz = MODEL_MATRIX[2].xyz;
	float a = turn + roll * t + scatter * (seed - 0.5) * 6.2832;
	if (face == 1) {
		vec3 eye = CAMERA_POSITION_WORLD - pos;
		vec2 f = normalize(eye.xz + vec2(0.0001, 0.0));
		cx = vec3(f.y, 0.0, -f.x) * size.x;
		cy = vec3(0.0, size.y, 0.0);
		cz = vec3(f.x, 0.0, f.y) * size.z;
	} else if (face == 2) {
		vec3 r = normalize(INV_VIEW_MATRIX[0].xyz);
		vec3 u = normalize(INV_VIEW_MATRIX[1].xyz);
		if (align) {
			vec3 v = dir * burst * exp(-t * brake) + drift - vec3(0.0, gravity * t, 0.0);
			vec2 d = vec2(dot(v, r), dot(v, u));
			d = length(d) > 0.001 ? normalize(d) : vec2(0.0, 1.0);
			vec3 up = r * d.x + u * d.y;
			r = r * d.y - u * d.x;
			u = up;
		}
		cx = r * size.x;
		cy = u * size.y;
		cz = normalize(INV_VIEW_MATRIX[2].xyz) * size.z;
	}
	if (near != 0.0) {
		vec3 eye = CAMERA_POSITION_WORLD - pos;
		pos += normalize(eye) * min(near, length(eye) * 0.5);
	}
	float c = cos(a);
	float n = sin(a);
	if (face == 0) {
		// As placed: it turns in its own plane (a ground print or a ring stood upright, both lie on XZ).
		q = vec3(q.x * c + q.z * n, q.y, q.z * c - q.x * n);
	} else {
		q = vec3(q.x * c - q.y * n, q.x * n + q.y * c, q.z);
	}
	VERTEX = q * s;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(cx, 0.0), vec4(cy, 0.0), vec4(cz, 0.0), vec4(pos, 1.0));
}

void fragment() {
	float a = COLOR.a * fade;
	if (sweep > 0.0) {
		float behind = v_lt / sweep - UV.x;
		a *= smoothstep(0.0, 0.04, behind);
		if (tail > 0.0) {
			a *= 1.0 - smoothstep(tail - 0.12, tail, behind);
		}
	}
	if (a < 0.004) {
		discard;
	}
	float light = smoothstep(0.35, 0.95, dot(v_col, vec3(0.4, 0.45, 0.15))) * glow;
	ALBEDO = v_col * a;
	ALPHA = a * (1.0 - light);
}
