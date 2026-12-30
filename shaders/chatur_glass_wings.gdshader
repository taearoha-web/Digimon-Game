shader_type spatial;
// One glass butterfly by itself (combat/chatur_ult/_butterfly_stage.gd): the immense wings
// behind the caster, their colours on the ground, the lone butterfly on the umbrella's tip.
// The wings draw themselves from the root out (the lead first, then the glass runs into it),
// let their panes go from the margin in, fill with light again, break, and their pieces
// rush together over the foes into the whole butterfly once more, which flies apart.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "chatur_glass.gdshaderinc"
uniform float fade = 1.0;
// How far the fore wings are raised, and the hind ones (radians).
uniform vec2 raised = vec2(0.0);
// How far out the lead has grown, and the glass (0 root .. 1.2 margin).
uniform float grown = 2.0;
uniform float poured = 2.0;
// How far in the panes have flown off (0 none .. 1.2 all), and how clear what is left is.
uniform float shed = 0.0;
uniform float glow = 0.0;
uniform float lead = 0.011;
uniform float gilt = 0.0;
// A gleam that runs across: where it is along the wing.
uniform float gleam = -1.0;
// Seconds since it broke (below 0: whole), when it is whole again, and where.
uniform float broken = -1.0;
uniform float again = 0.5;
uniform mat4 there = mat4(1.0);
// Above 0 this is not the wings but their colours on the ground, so much of them.
uniform float cast = 0.0;
uniform vec3 slope = vec3(0.0);
uniform float floor_y = 0.05;
varying vec3 v_local;
varying flat vec3 v_mid;
varying flat float v_half;
varying float v_far;
varying flat float v_glow;
varying float v_gone;
varying flat float v_glass;

void vertex() {
	v_mid = CUSTOM0.xyz;
	v_half = CUSTOM0.w;
	v_local = VERTEX;
	v_far = length(VERTEX.xy);
	v_glass = COLOR.a;
	v_glow = glow;
	v_gone = 0.0;
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	vec3 m = v_mid;
	float which = UV2.x;
	vec3 mn = vec3(0.0);
	float up = abs(which) > 1.5 ? raised.y : raised.x;
	if (which != 0.0) {
		beat(which, up, m, mn);
		beat(which, up, p, n);
	}
	vec3 at = (MODEL_MATRIX * vec4(p, 1.0)).xyz;
	n = normalize(mat3(MODEL_MATRIX) * n);
	if (broken >= 0.0) {
		float seed = UV2.y;
		vec3 dice = vec3(fract(seed * 37.1), fract(seed * 91.7), fract(seed * 53.3)) - 0.5;
		vec3 from = (MODEL_MATRIX * vec4(m, 1.0)).xyz;
		vec3 root = MODEL_MATRIX[3].xyz;
		vec3 flat_p = VERTEX;
		vec3 flat_m = v_mid;
		vec3 goal = (there * vec4(flat_m, 1.0)).xyz;
		vec3 heart = there[3].xyz;
		// Blown out from the root, the wave running to the margin...
		float t = broken - 0.1 * length(v_mid);
		float out_ = 1.0 - exp(-max(t, 0.0) * 9.0);
		vec3 dir = normalize(from - root + dice * 1.6);
		vec3 c = from + dir * out_ * (1.5 + dice.x);
		// ...then drawn together over the foes...
		float rush = clamp((broken - again * (0.3 + 0.14 * (dice.y + 0.5))) / (again * 0.52), 0.0, 1.0);
		rush = rush * rush * (3.0 - 2.0 * rush);
		c = mix(c, goal, rush);
		c.y += 1.6 * rush * (1.0 - rush) * 4.0 * (0.4 + dice.z);
		// ...whole for a breath, and flung apart.
		float b = max(broken - again, 0.0);
		vec3 away = normalize(goal - heart + dice * 1.2 + vec3(0.0, 0.12, 0.0));
		float flung = (1.0 - exp(-b * 5.5)) * (5.5 + 5.0 * (dice.x + 0.5));
		c += away * flung - vec3(0.0, 2.4, 0.0) * b * b;
		vec3 o = mix(at - from, (there * vec4(flat_p - flat_m, 0.0)).xyz, rush);
		float loose = out_ * (1.0 - smoothstep(0.75, 1.0, rush)) + min(b * 6.0, 1.0);
		vec3 axis = normalize(dice + vec3(0.001, 0.002, 0.003));
		mat3 tumble = about(axis, (broken * 9.0 * (0.5 + seed)) * loose);
		o = tumble * o;
		n = normalize(mix(n, normalize(mat3(there) * NORMAL), step(0.5, rush)));
		n = tumble * n;
		// A flying piece is a splinter: long the way it flies, thin across.
		vec3 way = b > 0.0 ? away : normalize(mix(dir, normalize(goal - from + vec3(0.0001)), step(0.05, rush)));
		float along = dot(o, way);
		o = mix(o, way * along * 1.9 + (o - way * along) * 0.5, clamp(loose, 0.0, 1.0));
		float shrink = 1.0 - smoothstep(0.3, 0.85, b + 0.2 * dice.z);
		at = c + o * shrink;
		v_glow += smoothstep(0.6, 1.0, rush) * (1.0 - smoothstep(0.0, 0.3, b)) * 1.1;
		v_gone = smoothstep(0.45, 0.85, b);
	}
	if (cast > 0.0) {
		at += slope * max(at.y - floor_y, 0.0);
		at.y = floor_y;
	}
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 view = normalize(VIEW);
	vec3 sun = normalize((VIEW_MATRIX * vec4(-0.35, 0.72, 0.6, 0.0)).xyz);
	vec3 col;
	float a;
	if (v_glass < 0.5) {
		col = lacquer(COLOR.rgb, n, view, sun, v_glow);
		a = 1.0 - smoothstep(grown - 0.1, grown, v_far);
	} else {
		vec2 off = (v_local.xy - v_mid.xy) / max(v_half, 0.0001);
		float seed = UV2.y;
		float w = max(fwidth(UV.x), 0.00001);
		float far_mid = length(v_mid.xy);
		// The gleam lights a pane as it goes by, a whole pane at a time.
		float g = v_glow + 1.2 * (1.0 - smoothstep(0.0, 0.16, abs(far_mid - gleam)));
		vec4 pane = glaze(COLOR.rgb, UV.x, v_half, off, n, view, sun, g, seed, lead, gilt);
		col = pane.rgb;
		a = pane.a;
		float thick = max(lead, w * 0.8);
		float line = 1.0 - smoothstep(thick - w * 0.6, thick + w * 0.6, UV.x);
		// Glass runs in after the lead; a pane that flew off leaves a breath of its colour.
		float full = 1.0 - smoothstep(poured - 0.16, poured, v_far + 0.1 * (seed - 0.5));
		float left = smoothstep(1.2 - shed, 1.32 - shed, far_mid + 0.24 * (seed - 0.5)) * step(0.001, shed);
		a *= mix(full * (1.0 - 0.84 * left), 1.0, line);
		a *= 1.0 - smoothstep(grown - 0.12, grown, v_far);
		col = mix(col, GOLD_PALE, line * smoothstep(grown - 0.3, grown - 0.1, v_far) * step(grown, 1.6));
		if (cast > 0.0) {
			// Light on the ground: only the glass, soft at its lead.
			col = mix(COLOR.rgb, vec3(1.0), 0.16) * (1.15 + 0.5 * g);
			a = smoothstep(0.0, v_half * 0.6, UV.x) * full * (1.0 - 0.8 * left) * cast * (0.75 + 0.4 * g);
		}
	}
	a *= fade * (1.0 - v_gone);
	if (a < 0.01) {
		discard;
	}
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
