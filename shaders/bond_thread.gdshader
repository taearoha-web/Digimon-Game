shader_type spatial;
// พันธะเทวทูต's golden thread (AscendBuffsB.bond_threads): an arc of light from the Priest's
// halo to the halo of a member it binds. A solid golden cord with two finer strands wound
// round it, beats of light running from the Priest to the member, and a halo ring lying
// over each end. One shared mesh (AscendBuffsB._thread_mesh), one draw a thread; no script
// writes to the material, the thread's two ends are its node's transform:
//   origin  the Priest's end, basis Y  the vector to the member's end (so a thread that is
//   still reaching out is simply a shorter Y).
// Per vertex: VERTEX (0, t, 0); UV (side, t) on a strand, the quad's corner on a halo;
// UV2 (halo diameter in m, unused); COLOR (strand: 0 the cord, 0.5 a wound strand; the
// wound strand's phase 0..1; 1 on a halo; unused).
// The cord is nearly opaque gold (premultiplied alpha) so it holds by day; only its glow
// and the beats add light.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;

uniform vec4 color_a : source_color = vec4(1.0, 0.76, 0.18, 1.0);
uniform vec4 color_b : source_color = vec4(1.0, 0.97, 0.82, 1.0);
// The arc's rise at its middle: this share of the thread's length, up to arc_max metres.
uniform float arc = 0.16;
uniform float arc_max = 2.4;
uniform float width = 0.1;
uniform float energy = 1.15;
uniform float segs = 28.0;
// A beat of light every beat_gap metres, running at beat_speed m/s towards the member.
uniform float beat_gap = 5.0;
uniform float beat_speed = 6.5;

varying float v_side;
varying float v_light;
varying float v_hot;
varying float v_halo;
varying vec2 v_uv;

// How strongly a beat sits on the point [s] metres down the thread.
float beat_at(float s) {
	float x = fract((s - TIME * beat_speed) / beat_gap);
	float d = min(x, 1.0 - x) * beat_gap / 0.55;
	return exp(-d * d);
}

// The world point at [t] of the strand ([wound]: 0 the cord, 1 a wound strand at [phase]).
vec3 path(float t, vec3 a, vec3 d, float len, float wound, float phase) {
	vec3 p = a + d * t;
	p.y += min(len * arc, arc_max) * 4.0 * t * (1.0 - t);
	if (wound > 0.5) {
		vec3 dir = d / max(len, 0.0001);
		vec3 n1 = normalize(cross(dir, vec3(0.0, 1.0, 0.0)) + vec3(0.0002, 0.0, 0.0001));
		vec3 n2 = cross(dir, n1);
		float ang = t * len * 2.6 - TIME * 2.4 + phase * 6.2832;
		float rad = 0.15 * sin(3.14159 * clamp(t, 0.0, 1.0));
		p += (n1 * cos(ang) + n2 * sin(ang)) * rad;
	}
	return p;
}

void vertex() {
	vec3 a = MODEL_MATRIX[3].xyz;
	vec3 d = MODEL_MATRIX[1].xyz;
	float len = length(d);
	v_halo = COLOR.b;
	v_uv = UV;
	if (COLOR.b > 0.5) {
		// A halo lying flat over the end at VERTEX.y, turning slowly, bobbing a little.
		float t = VERTEX.y;
		vec3 c = path(t, a, d, len, 0.0, 0.0);
		float size = UV2.x * (0.92 + 0.08 * sin(TIME * 2.1 + t * 3.0));
		c.xz += (UV - 0.5) * size;
		c.y += 0.03 * sin(TIME * 1.6 + t * 2.0);
		VERTEX = (VIEW_MATRIX * vec4(c, 1.0)).xyz;
		NORMAL = vec3(0.0, 0.0, 1.0);
		v_side = 0.0;
		// The beat arriving at this end lights its halo.
		v_hot = beat_at(t * len);
		v_light = smoothstep(0.0, 0.6, len);
	} else {
		float t = UV.y;
		float wound = step(0.25, COLOR.r);
		float dt = 1.0 / segs;
		vec3 v0 = (VIEW_MATRIX * vec4(path(t, a, d, len, wound, COLOR.g), 1.0)).xyz;
		vec3 va = (VIEW_MATRIX * vec4(path(t - dt, a, d, len, wound, COLOR.g), 1.0)).xyz;
		vec3 vb = (VIEW_MATRIX * vec4(path(t + dt, a, d, len, wound, COLOR.g), 1.0)).xyz;
		vec2 along = vb.xy - va.xy;
		along = length(along) > 0.00001 ? normalize(along) : vec2(0.0, 1.0);
		vec2 across = vec2(-along.y, along.x);
		float beat = beat_at(t * len);
		float ends = smoothstep(0.0, 0.05, t) * smoothstep(1.0, 0.95, t);
		float w = mix(width * (1.0 + 1.1 * beat), width * 0.42, wound);
		v0.xy += across * (UV.x * 2.0 - 1.0) * w * (0.35 + 0.65 * ends);
		VERTEX = v0;
		NORMAL = vec3(0.0, 0.0, 1.0);
		v_side = UV.x;
		v_hot = beat * (1.0 - wound);
		// The wound strands shimmer along their length; the cord is steady and the beats flare.
		float shimmer = 0.6 + 0.4 * sin(t * len * 5.0 - TIME * 6.0 + COLOR.g * 6.2832);
		v_light = mix(0.9 + 0.9 * beat, 0.62 * shimmer, wound) * (0.25 + 0.75 * ends);
	}
}

void fragment() {
	// A dark amber hem round the gold keeps the thread and its halos legible on snow and sky.
	vec3 hem = color_a.rgb * vec3(0.62, 0.36, 0.1);
	if (v_halo > 0.5) {
		vec2 q = (v_uv - 0.5) * 2.0;
		float r = length(q);
		float ang = atan(q.y, q.x) + TIME * 0.7;
		float ring = 1.0 - smoothstep(0.03, 0.12, abs(r - 0.74));
		float ring_core = 1.0 - smoothstep(0.0, 0.06, abs(r - 0.74));
		float inner = 1.0 - smoothstep(0.0, 0.05, abs(r - 0.5));
		// Twelve marks between the two rings, like a crown of small flames.
		float marks = pow(abs(cos(ang * 6.0)), 14.0) * smoothstep(0.5, 0.55, r) * smoothstep(0.74, 0.69, r);
		float glow = exp(-r * r * 2.4) * 0.2;
		float body = clamp(ring + inner * 0.8 + marks, 0.0, 1.0);
		float bright = clamp(ring_core + inner * 0.5 + marks * 0.7, 0.0, 1.0);
		if ((body + glow) * v_light <= 0.004 || r > 1.0) {
			discard;
		}
		vec3 tint = mix(color_a.rgb, color_b.rgb, 0.2 + 0.7 * v_hot);
		vec3 lit = mix(hem, tint * energy * (1.0 + 0.9 * v_hot), bright);
		ALBEDO = (lit * body + tint * glow * (1.0 + 2.0 * v_hot)) * v_light;
		ALPHA = clamp(body * 0.94 * v_light, 0.0, 0.94);
	} else {
		if (v_light <= 0.003) {
			discard;
		}
		float d = abs(v_side * 2.0 - 1.0);
		float body = 1.0 - smoothstep(0.34, 0.6, d);
		float core = 1.0 - smoothstep(0.0, 0.36, d);
		float halo = 1.0 - smoothstep(0.1, 1.0, d);
		halo *= halo;
		vec3 tint = mix(color_a.rgb, color_b.rgb, 0.1 + 0.75 * v_hot);
		vec3 hot = mix(tint, vec3(1.0), 0.12 + 0.6 * v_hot) * energy;
		float lum = min(v_light, 1.6);
		ALBEDO = (mix(hem, hot, core) * body + tint * halo * 0.4 * (1.0 + 1.5 * v_hot)) * lum;
		ALPHA = clamp(body * 0.95 * min(v_light, 1.0), 0.0, 0.95);
	}
}
