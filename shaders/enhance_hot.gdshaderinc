// The outfit's glow colour burning hotter, [k] of the way to white; reds and oranges go by way
// of gold, like a flame (straight to white they turned pink).
vec3 e_hot(vec3 c, float k) {
	float warm = smoothstep(0.3, 0.75, c.r - c.b);
	return mix(c, mix(vec3(1.0, 0.99, 0.95), vec3(1.0, 0.8, 0.32), warm), k);
}
