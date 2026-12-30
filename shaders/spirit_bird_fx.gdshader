shader_type spatial;
// What the spirit birds leave in the air (combat/chatur_ult/_spirit_flock.gd), six faces of one
// program, one draw each. Mixed, not added: it must read on a sunlit meadow.
//   mode 0  a streak behind a bird. The instance's matrix is not a place but the four points of
//           a curve (its columns), so a streak bends as its bird flew: VERTEX.z runs along it
//           (0 its tail end, 1 at the bird), VERTEX.x is its side. custom: strength, half width
//   mode 1  the mark of a strike, facing the camera: three claws and a spark
//   mode 2  a loose feather: thrown out along the instance's own Y, slowing, then rocking down;
//           custom.w 1 it is drawn in to "pull" instead (the wind-up)
//   mode 3  a bird's shadow on the ground. custom: strength, how spread its wings are
//   mode 5  the great hawk's landing: a ring of feather ends that runs out over the ground
//   mode 4  a bowstring: from limb tip to limb tip through the nock, "draw" 0 at rest .. 1 drawn
// custom of 1 and 2: when it starts, how long it lasts, its seed.
// WebGL2 / Compatibility safe: no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform int mode = 0;
uniform float age = 0.0;
uniform float fade = 1.0;
uniform vec3 pull = vec3(0.0);
uniform float draw = 0.0;
uniform float life = 1.0;
uniform vec4 deep : source_color = vec4(0.0, 0.2, 0.12, 1.0);
uniform vec4 leaf : source_color = vec4(0.02, 0.6, 0.3, 1.0);
uniform vec4 mint : source_color = vec4(0.5, 1.0, 0.66, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.76, 0.2, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.99, 0.84, 1.0);
varying vec4 v_k;
varying vec2 v_uv;

vec3 spin(vec3 v, vec3 axis, float a) {
	return v * cos(a) + cross(axis, v) * sin(a) + axis * dot(axis, v) * (1.0 - cos(a));
}

void vertex() {
	vec3 eye = INV_VIEW_MATRIX[3].xyz;
	vec3 at = vec3(0.0);
	v_uv = UV;
	v_k = INSTANCE_CUSTOM;
	if (mode == 0) {
		float t = VERTEX.z;
		float u = 1.0 - t;
		vec3 c = (MODEL_MATRIX * vec4(u * u * u, 3.0 * u * u * t, 3.0 * u * t * t, t * t * t)).xyz;
		vec3 d = (MODEL_MATRIX * vec4(-u * u, u * u - 2.0 * u * t, 2.0 * u * t - t * t, t * t)).xyz;
		vec3 side = cross(d, eye - c);
		side /= max(length(side), 0.0001);
		at = c + side * VERTEX.x * INSTANCE_CUSTOM.y * pow(t, 0.7);
		v_uv = vec2(VERTEX.x, t);
	} else if (mode == 1) {
		float k = clamp((age - INSTANCE_CUSTOM.x) / max(INSTANCE_CUSTOM.y, 0.01), 0.0, 1.0);
		float on = step(0.001, k) * step(k, 0.999);
		float size = length(MODEL_MATRIX[0].xyz) * on * (0.8 + 0.3 * k);
		vec2 q = VERTEX.xy;
		float a = INSTANCE_CUSTOM.z * 6.2832;
		q = vec2(q.x * cos(a) - q.y * sin(a), q.x * sin(a) + q.y * cos(a));
		at = MODEL_MATRIX[3].xyz + (INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y) * size;
		v_uv = VERTEX.xy;
		v_k = vec4(k, INSTANCE_CUSTOM.z, on, 0.0);
	} else if (mode == 2) {
		float lt = age - INSTANCE_CUSTOM.x;
		float lasts = max(INSTANCE_CUSTOM.y, 0.01);
		float k = clamp(lt / lasts, 0.0, 1.0);
		float on = step(0.0, lt) * step(k, 0.999);
		float seed = INSTANCE_CUSTOM.z;
		vec3 out_dir = MODEL_MATRIX[1].xyz;
		float size = length(MODEL_MATRIX[0].xyz);
		vec3 home = MODEL_MATRIX[3].xyz;
		vec3 v = VERTEX * size * (1.0 - smoothstep(0.72, 1.0, k));
		vec3 axis = normalize(vec3(sin(seed * 31.0), 0.35, cos(seed * 47.0)));
		if (INSTANCE_CUSTOM.w > 0.5) {
			// Round and in, quicker as it nears.
			float e = k * k * (1.6 - 0.6 * k);
			vec3 way = home - pull;
			float a = e * 3.4;
			way.xz = vec2(way.x * cos(a) - way.z * sin(a), way.x * sin(a) + way.z * cos(a));
			at = pull + way * (1.0 - e) + spin(v, axis, seed * 9.0 + e * 7.0) * (1.0 - 0.6 * e);
			on *= smoothstep(0.0, 0.2, k);
		} else {
			float t = max(lt, 0.0);
			float far = (1.0 - exp(-4.2 * t)) / 4.2;
			at = home + out_dir / max(size, 0.0001) * far * (3.0 + 9.0 * fract(seed * 7.3));
			float fall = max(t - 0.25, 0.0);
			at.y -= fall * fall * 1.3 / (1.0 + fall * 0.9);
			at += vec3(sin(t * 3.1 + seed * 40.0), 0.0, cos(t * 2.7 + seed * 23.0)) * 0.35 * smoothstep(0.2, 1.0, t);
			at.y = max(at.y, 0.12);
			at += spin(v, axis, seed * 20.0 + (1.0 - exp(-2.0 * t)) * 6.0 + sin(t * 3.1 + seed * 40.0) * 0.8);
		}
		v_k = vec4(k, COLOR.r + (fract(seed * 13.7) - 0.5) * 0.9, on, 0.0);
		if (on < 0.5) {
			at = home;
		}
	} else if (mode == 5) {
		at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	} else if (mode == 3) {
		at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		v_uv = VERTEX.xz;
	} else {
		// VERTEX.x -1..1 along the string, VERTEX.y its side.
		float s = abs(VERTEX.x);
		// (The limb's end, turned about the grip as the wind-up turns the limb.)
		vec3 tip = vec3(sign(VERTEX.x) * (2.62 - 0.06 * draw), -0.02 - 0.54 * draw, 0.0);
		vec3 nock = vec3(0.0, -0.1 - 1.5 * draw, 0.0);
		vec3 c = mix(nock, tip, s);
		vec3 across = normalize(cross(tip - nock, vec3(0.0, 0.0, 1.0)));
		at = (MODEL_MATRIX * vec4(c + across * VERTEX.y * 0.045, 1.0)).xyz;
		v_uv = vec2(VERTEX.y, s);
	}
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec3 col = mint.rgb;
	float a = 0.0;
	if (mode == 0) {
		float x = abs(v_uv.x);
		float body = 1.0 - smoothstep(0.5, 1.0, x);
		float core = 1.0 - smoothstep(0.12, 0.42, x);
		float t = v_uv.y;
		// Gold at the bird, emerald where it was.
		col = mix(leaf.rgb, mix(mint.rgb, gold.rgb, smoothstep(0.45, 1.0, t)), smoothstep(0.1, 0.65, t) * (1.0 - x * 0.45));
		col = mix(col, pale.rgb, core * smoothstep(0.35, 0.95, t));
		a = body * t * v_k.x;
	} else if (mode == 1) {
		float k = v_k.x;
		vec2 p = v_uv;
		float cut = 0.0;
		float glow = 0.0;
		float edge = 0.0;
		for (int i = -1; i <= 1; i++) {
			float o = float(i);
			// Each claw a bent, pointed gash, drawn from the top down.
			float y = p.y + o * 0.1;
			float x = p.x - o * 0.3 - (y * y - 0.3) * 0.28;
			float len = 0.82 - abs(o) * 0.16;
			float along = clamp(1.0 - abs(y) / len, 0.0, 1.0);
			float drawn = smoothstep(-1.0, -0.75, -y + mix(-1.9, 1.2, smoothstep(0.0, 0.3, k)));
			float w = 0.15 * pow(along, 0.6) * drawn * (1.0 - smoothstep(0.35, 1.0, k));
			cut = max(cut, 1.0 - smoothstep(w * 0.4, w * 0.58 + 0.001, abs(x)));
			edge = max(edge, (1.0 - smoothstep(w + 0.02, w + 0.04, abs(x))) * step(0.004, w));
			glow = max(glow, (1.0 - smoothstep(w * 0.85, w, abs(x))) * step(0.004, w));
		}
		float r = length(p);
		float star = max(0.0, 1.0 - abs(p.x * p.y) * 90.0 - r * 1.05) * (1.0 - smoothstep(0.1, 0.45, k));
		col = mix(mix(deep.rgb * 0.6, gold.rgb, glow), pale.rgb, max(cut, star));
		a = max(edge * 0.9, max(cut, star)) * v_k.z;
	} else if (mode == 2) {
		float w = max(fwidth(v_uv.x), 0.0001);
		float edge = 1.0 - smoothstep(0.16, 0.16 + w * 1.2, v_uv.x - w * 0.4);
		float quill = smoothstep(0.9 - w * 0.5, 0.97, v_uv.x);
		col = mix(leaf.rgb * 1.1, mint.rgb, smoothstep(0.1, 0.7, v_uv.y));
		col = mix(col, mix(gold.rgb, pale.rgb, smoothstep(0.4, 0.9, v_uv.y)), step(0.55, v_k.y));
		col = mix(mix(col, pale.rgb, quill * 0.7), deep.rgb * 0.5, edge);
		a = v_k.z;
	} else if (mode == 5) {
		// Two rows of feathers laid side by side round the ring, points outward; the row behind
		// is shorter, darker and shows between the others.
		float k = clamp(age / life, 0.0, 1.0);
		float r = length(v_uv);
		float turn = atan(v_uv.y, v_uv.x) / 6.2832 + 0.5;
		float back = 0.1 + 0.52 * (1.0 - pow(1.0 - k, 2.6));
		float px = max(fwidth(r), 0.0001);
		for (int row = 0; row < 2; row++) {
			float front = float(row);
			float len = (0.24 + 0.12 * k) * (0.84 + 0.16 * front);
			float u = clamp((r - back) / len, 0.0, 1.0);
			float x = abs(fract(turn * 22.0 + 0.5 * front + (r - back) * 1.4) - 0.5) * 2.0;
			// (A pixel, in the feather's own width.)
			float pw = px * 7.0 / max(r, 0.05);
			// (It leaves by growing thin, never by fading: no haze over the foes.)
			float w = pow(max(sin(3.1416 * pow(u, 0.62)), 0.0), 0.75) * 0.96 * (1.0 - smoothstep(0.5, 0.96, k));
			float shape = (1.0 - smoothstep(w - pw, w + pw, x)) * step(0.001, u) * step(u, 0.999) * step(0.012, w);
			float inner = 1.0 - smoothstep(w - 0.16 - pw * 2.0, w - 0.16 - pw * 0.5, x);
			vec3 c = mix(mix(mix(deep.rgb, leaf.rgb, smoothstep(0.0, 0.3, u)), mint.rgb, smoothstep(0.25, 0.5, u)), mix(gold.rgb, pale.rgb, smoothstep(0.7, 0.95, u)), smoothstep(0.42, 0.66, u));
			c = mix(c, pale.rgb, (1.0 - smoothstep(0.05, 0.05 + pw * 2.0, x)) * 0.8 * smoothstep(0.15, 0.4, u));
			c = mix(leaf.rgb * 0.75, c, 0.35 + 0.65 * front);
			c = mix(deep.rgb, c, inner);
			col = mix(col, c, shape);
			a = max(a, shape);
		}
	} else if (mode == 3) {
		// A bird as the ground sees it: the body, the wings swept back from it.
		vec2 p = v_uv;
		float x = abs(p.x);
		float body = 1.0 - smoothstep(0.35, 1.0, length(vec2(p.x / 0.16, p.y / 0.62)));
		float wing = (1.0 - smoothstep(0.03, 0.2, abs(p.y + 0.12 - x * 0.18))) * (1.0 - smoothstep(0.55, 0.95, x / max(v_k.y, 0.15)));
		col = deep.rgb * 0.5;
		a = max(body, wing) * v_k.x;
	} else {
		col = mix(pale.rgb, deep.rgb * 0.6, smoothstep(0.4, 0.6, abs(v_uv.x)));
		a = 1.0 - smoothstep(0.85, 1.0, abs(v_uv.x));
	}
	a *= fade;
	if (a < 0.004) {
		discard;
	}
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
