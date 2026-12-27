// A gate over the way opens where it would hide the hero (DecorKit.see_through): the
// pieces between the game camera and the spot it looks at, a round hole with a soft,
// dithered rim. The camera always looks at the hero, so no script has to say where.
bool hides_hero(vec3 view_pos, mat4 inv_view, vec2 pixel) {
	vec3 ahead = -inv_view[2].xyz;
	if (ahead.y > -0.14) {
		return false;
	}
	vec3 eye = inv_view[3].xyz;
	// The town's level camera looks at the hero's head (1.5 m), the steep one of the fields lower.
	float reach = (eye.y - (ahead.y > -0.45 ? 1.5 : 1.0)) / -ahead.y;
	vec3 offset = (inv_view * vec4(view_pos, 1.0)).xyz - eye;
	float along = dot(offset, ahead);
	if (along > reach - 0.7) {
		return false;
	}
	float open = 1.0 - smoothstep(1.0, 1.75, length(offset - ahead * along));
	float grain = fract(52.9829189 * fract(dot(floor(pixel), vec2(0.06711056, 0.00583715))));
	return open > grain;
}
