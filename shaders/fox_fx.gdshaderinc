// Shared by the shaders of the nine-tailed fox's moves (combat/fox_fx.gd): their clock, the
// noise picture (r soft clouds, g the distance to a crack, b fine veins) and their paint.
// Colours are written as they look: the Compatibility renderer shows an unshaded colour as it
// is, so a half-covering, pre-multiplied stroke keeps its colour on bright grass and at night.
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float age = 0.0;
// 1: what is vermilion burns crimson (the last rage).
uniform float hue = 0.0;
const float FULL = 6.2831853;

// Four flat bands from a flame's dark lip to its heart. tone: 0 vermilion and gold,
// 1 foxfire, 2 blood moon.
vec3 fox_ramp(float tone, float d) {
	vec3 lip = vec3(0.42, 0.03, 0.07);
	vec3 body = vec3(0.93, 0.23, 0.10);
	vec3 inner = vec3(1.0, 0.70, 0.24);
	vec3 heart = vec3(1.0, 0.97, 0.84);
	if (tone > 1.5 || (tone < 0.5 && hue > 0.5)) {
		lip = vec3(0.22, 0.0, 0.07);
		body = vec3(0.74, 0.03, 0.12);
		inner = vec3(1.0, 0.30, 0.20);
		heart = vec3(1.0, 0.88, 0.74);
	} else if (tone > 0.5) {
		lip = vec3(0.09, 0.16, 0.62);
		body = vec3(0.17, 0.55, 0.98);
		inner = vec3(0.56, 0.90, 1.0);
		heart = vec3(0.96, 1.0, 1.0);
	}
	vec3 c = mix(lip, body, smoothstep(0.08, 0.22, d));
	c = mix(c, inner, smoothstep(0.36, 0.50, d));
	return mix(c, heart, smoothstep(0.66, 0.82, d));
}
