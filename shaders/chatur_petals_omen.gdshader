shader_type spatial;
// The wind-up of พายุกลีบโลหิต (combat/god_art/chatur_shadow_reaper.gd): petals like the
// storm's lift off the ground and wind upwards round the crouching assassin, closer and
// closer. One swarm of GodRangedKit: INSTANCE_CUSTOM x = its start, y = seed, z = how far
// out, w = 1 for the single great petal that falls past the face first.
render_mode unshaded, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
uniform vec4 ink : source_color = vec4(0.10, 0.025, 0.055, 1.0);
uniform vec4 wine : source_color = vec4(0.50, 0.02, 0.09, 1.0);
uniform vec4 blood : source_color = vec4(0.98, 0.09, 0.16, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.74, 0.62, 1.0);
uniform float age = 0.0;
uniform float fade = 1.0;
uniform float life = 1.5;
// Where the great petal falls: before the face, on the camera's side (from the feet).
uniform vec3 before = vec3(0.3, 0.0, 0.7);
varying vec2 at;
varying float red;
varying float lit;

void vertex() {
	float t = age - INSTANCE_CUSTOM.x;
	float seed = INSTANCE_CUSTOM.y;
	vec3 pos;
	vec3 along;
	vec3 face;
	float grow;
	if (INSTANCE_CUSTOM.w > 0.5) {
		// Rocking down like a leaf, laid flat at the end.
		float k = clamp(t / 1.05, 0.0, 1.0);
		float swing = sin(t * 6.0);
		pos = before + vec3(swing * 0.32, mix(3.5, 0.1, k) + 0.1 * abs(swing), 0.0);
		along = normalize(vec3(cos(t * 6.0) * 0.9, 0.35 * swing, 0.45));
		face = normalize(vec3(0.2 * swing, 1.0, 0.35));
		grow = 1.45 * smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(1.1, 1.35, t));
		red = 1.0;
	} else {
		float k = clamp(t / max(life - INSTANCE_CUSTOM.x, 0.1), 0.0, 1.0);
		float a = seed * 40.0 + k * k * 9.0 + t * 1.2;
		float r = mix(0.9 + 1.5 * INSTANCE_CUSTOM.z, 0.55, k * k);
		float h = 0.06 + pow(k, 1.6) * (0.5 + 2.0 * fract(seed * 9.1));
		pos = vec3(cos(a) * r, h, sin(a) * r);
		vec3 round_ = vec3(-sin(a), 0.0, cos(a));
		along = normalize(round_ + vec3(0.0, 0.15 + 0.6 * k, 0.0));
		face = normalize(vec3(0.0, 1.0, 0.0) + vec3(cos(a), 0.0, sin(a)) * 1.2 * k);
		grow = (0.36 + 0.4 * seed * seed) * smoothstep(0.0, 0.2, t);
		red = step(0.55, fract(seed * 7.3));
	}
	vec3 x = normalize(cross(along, face));
	vec3 z = cross(x, along);
	vec3 v = VERTEX * grow * fade;
	vec3 local = pos + x * v.x + along * v.y + z * v.z;
	vec3 n = normalize(x * NORMAL.x + along * NORMAL.y + z * NORMAL.z);
	lit = smoothstep(0.1, 0.2, abs(dot(n, normalize(vec3(-0.35, 0.8, 0.45)))));
	at = UV;
	VERTEX = (VIEW_MATRIX * MODEL_MATRIX * vec4(local, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec3 col = mix(ink.rgb * (0.6 + 0.8 * lit), wine.rgb, red * (0.45 + 0.55 * lit) + (1.0 - red) * lit * 0.3);
	float e = min(at.x, 1.0 - at.x) * 2.0;
	float w = max(fwidth(e), 0.001);
	float edge = 1.0 - smoothstep(0.2, 0.2 + w * 1.4, e - w * 0.45);
	ALBEDO = mix(col, mix(blood.rgb, hot.rgb, smoothstep(0.55, 1.0, at.y) * 0.55), edge);
}
