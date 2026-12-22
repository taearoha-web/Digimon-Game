shader_type spatial;
// A running boost's little icon over a character's name (BoostIcons): a Santa gift box,
// a wrapped candy or a Halloween flask, one baked mesh in vertex colours. It turns slowly
// about its own upright axis and bobs, and stands in its slot of the row along the
// camera's right, so the row always reads across the screen whichever way the camera
// turns. All of it runs here on TIME: no script touches an icon while it shows.
// COLOR.a is the icon's phase (0..1), so icons side by side never move in step.
// A long icon (the candy) turns side-on to the camera instead and only sways (sway > 0),
// so it is never seen end-on. Its depth is drawn `pull` metres nearer the camera than it
// is, so its own character's wings, aura and the crowd around never swallow it (a wall
// farther in front still does), while its own parts still hide each other right.
render_mode cull_back, diffuse_lambert, specular_disabled, shadows_disabled;

// The icon's slot along the row (model units, the camera's right; 0 in the middle).
uniform float slot = 0.0;
// 0 holds it still (the lowest quality).
uniform float motion = 1.0;
uniform float spin_speed = 0.9;
// Radians it sways either way, side-on to the camera (0: it turns round and round).
uniform float sway = 0.0;
uniform float bob_speed = 1.9;
uniform float bob_height = 0.04;
// Its own glow (readable in full daylight) and a warm rim where it turns away.
uniform float glow = 0.24;
uniform vec4 rim_color : source_color = vec4(1.0, 0.93, 0.68, 1.0);
uniform float rim = 0.75;
// Metres nearer the camera its depth is tested at.
uniform float pull = 2.5;

void vertex() {
	float ph = COLOR.a * 6.2831853;
	// The camera's right, flattened, in this mesh's own space (rotation and even scale).
	vec3 right = vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z);
	right = length(right) > 0.0001 ? normalize(right) : vec3(1.0, 0.0, 0.0);
	right = normalize(transpose(mat3(MODEL_MATRIX)) * right);
	float a = (TIME * spin_speed + ph) * motion;
	if (sway > 0.0) {
		a = atan(-right.z, right.x) + sin(TIME * spin_speed * 1.4 + ph) * sway * motion;
	}
	float c = cos(a);
	float s = sin(a);
	mat3 turn = mat3(vec3(c, 0.0, -s), vec3(0.0, 1.0, 0.0), vec3(s, 0.0, c));
	VERTEX = turn * VERTEX;
	NORMAL = turn * NORMAL;
	VERTEX.y += sin(TIME * bob_speed + ph) * bob_height * motion;
	VERTEX += right * slot;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 clip = PROJECTION_MATRIX * view;
	float dist = length(view.xyz);
	float near = min(pull, max(0.0, dist - 0.6));
	vec4 nearer = PROJECTION_MATRIX * vec4(view.xyz * ((dist - near) / max(dist, 0.001)), 1.0);
	POSITION = vec4(clip.xy, nearer.z / nearer.w * clip.w, clip.w);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	EMISSION = COLOR.rgb * glow + rim_color.rgb * pow(1.0 - facing, 3.0) * rim;
}
