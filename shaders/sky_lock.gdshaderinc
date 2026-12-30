// What the shaders of ล็อกเป้าจากฟ้า share (combat/chatur_ult/_sky_lock.gd): its clock, its
// marks and its paint. Every piece is placed on the GPU from these few numbers, so a whole
// salvo is one draw and one set of uniforms a frame.
// Seconds after the release.
uniform float now = 0.0;
// 1, going to 0 when the cast is cut short.
uniform float shut = 1.0;
// Each mark: the point aimed at (world) and the size of its sight.
uniform vec4 marks[12];
// Each mark: x the ground's height, y the body's radius, z when its sight comes up, w when it breaks.
uniform vec4 feet[12];
uniform vec4 lime : source_color = vec4(0.69, 1.0, 0.16, 1.0);
uniform vec4 pale : source_color = vec4(0.97, 1.0, 0.86, 1.0);
uniform vec4 teal : source_color = vec4(0.1, 0.42, 0.44, 1.0);
uniform vec4 deep : source_color = vec4(0.02, 0.13, 0.17, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.76, 0.2, 1.0);
uniform vec4 bronze : source_color = vec4(0.55, 0.26, 0.05, 1.0);
// The storm's cloud, in shadow, in the light, on top; the smoke, in shadow, in the light. (Paler than they show:
// the picture's tone curve, SkyArt, takes the middle tones down.)
uniform vec4 murk : source_color = vec4(0.3, 0.4, 0.47, 1.0);
uniform vec4 slate : source_color = vec4(0.57, 0.67, 0.72, 1.0);
uniform vec4 mist : source_color = vec4(0.94, 0.99, 1.0, 1.0);
uniform vec4 soot : source_color = vec4(0.6, 0.64, 0.66, 1.0);
uniform vec4 smoke : source_color = vec4(0.82, 0.83, 0.82, 1.0);
uniform vec4 red : source_color = vec4(1.0, 0.2, 0.08, 1.0);
// Behind the eye: a piece whose vertices are all put here (view space) draws nothing. Not
// POSITION: a shader that writes that once has to write it for every vertex.
const vec3 NOWHERE = vec3(0.0, 0.0, 50.0);

float hash1(float x) { return fract(sin(x * 12.9898 + 4.1) * 43758.5453); }

// A ball (unit v) that rolls and bulges like a puff.
float puff(vec3 v, float seed, float t) {
	return 1.0 + 0.16 * sin(v.x * 4.3 + seed * 31.0 + t * 1.7) * sin(v.y * 5.1 + seed * 17.0) + 0.09 * sin(v.z * 6.7 + v.x * 3.1 - t * 2.3 + seed * 9.0);
}

// Two steps of light on a turned surface, the sun high on the left (view space normal).
float bands(vec3 n, mat4 view) {
	float lit = dot(n, normalize((view * vec4(-0.35, 0.85, 0.4, 0.0)).xyz)) * 0.5 + 0.5;
	return smoothstep(0.42, 0.5, lit) * 0.6 + smoothstep(0.76, 0.84, lit) * 0.4;
}
