shader_type spatial;
// The wind of the storm of blood petals (combat/chatur_ult/_blood_petals.gd): two bands of
// dark see-through silk in every stream, combed by fine red threads, with a clear edge, and
// the stream's shadow on the ground. One mesh, one draw. VERTEX: x across (-1..1), y the
// layer (0, 1 the bands, 2 the shadow), z the stream; UV: across, along (0 the stream's head).
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, skip_vertex_transform, shadows_disabled, fog_disabled;
#include "chatur_petals.gdshaderinc"
uniform vec4 ink : source_color = vec4(0.07, 0.01, 0.04, 1.0);
uniform vec4 blood : source_color = vec4(0.86, 0.05, 0.12, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.5, 0.42, 1.0);
uniform float broad = 2.0;
uniform float strength = 0.0;
varying vec2 at;
varying float layer;
varying float seed;

void vertex() {
	int k = int(VERTEX.z + 0.5);
	layer = VERTEX.y;
	at = UV;
	seed = float(k) * 3.7 + layer * 1.9;
	float p = heads[k] + 0.2 - UV.y * (tail + 0.6) - layer * 0.12 * step(layer, 1.5);
	vec3 c = stream(k, p);
	vec3 dir = stream(k, p + 0.06) - c;
	dir /= max(length(dir), 0.0001);
	vec3 side = cross(dir, vec3(0.0, 1.0, 0.0));
	side /= max(length(side), 0.05);
	vec3 top = cross(side, dir);
	float env = pow(sin(clamp(UV.y * 0.96 + 0.04, 0.0, 1.0) * 3.1416), 0.6);
	vec3 world;
	if (layer > 1.5) {
		// Along the longer way: where the path turns on its heel the strip must not fold.
		vec3 far = stream(k, p + 0.45) - stream(k, p - 0.45);
		vec2 flat_ = vec2(-far.z, far.x) / max(length(far.xz), 0.6);
		world = vec3(c.x, 0.05, c.z) + vec3(flat_.x, 0.0, flat_.y) * VERTEX.x * broad * 0.75 * env;
	} else {
		float tw = p * 0.9 + age * 0.9 + float(k) * 2.1 + layer * 0.55;
		float wide = broad * (layer < 0.5 ? 1.05 : 0.7) * env;
		world = c + (side * cos(tw) + top * sin(tw)) * VERTEX.x * wide;
		world.y = max(world.y, 0.08);
	}
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

float hash(float n) { return fract(sin(n * 12.9898) * 43758.5453); }

void fragment() {
	float x = abs(at.x - 0.5) * 2.0;
	float ends = smoothstep(0.0, 0.1, at.y) * (1.0 - smoothstep(0.55, 1.0, at.y));
	if (layer > 1.5) {
		ALBEDO = ink.rgb;
		ALPHA = (1.0 - smoothstep(0.2, 1.0, x)) * ends * 0.34 * strength;
	} else {
		// Threads running along the band, each at its own pace.
		float lane = at.x * 13.0 + seed;
		float id = floor(lane);
		float run = fract(at.y * (1.6 + hash(id + 3.0)) - age * (2.2 + 1.8 * hash(id)) + hash(id + 9.0));
		float thread = (1.0 - smoothstep(0.15, 0.5, abs(fract(lane) - 0.5))) * smoothstep(0.35, 0.95, run) * step(run, 0.985);
		float w = max(fwidth(x), 0.001);
		float edge = smoothstep(0.965 - w * 1.2, 0.975, x);
		vec3 col = mix(ink.rgb, blood.rgb, 0.12 + 0.75 * thread);
		col = mix(col, mix(blood.rgb, hot.rgb, 0.35), edge);
		ALBEDO = col;
		ALPHA = clamp((0.28 + 0.4 * thread + 0.42 * edge) * ends * strength, 0.0, 1.0);
	}
}
