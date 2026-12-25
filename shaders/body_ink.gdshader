shader_type spatial;
// The ink outline round the heroes' sculpted bodies: the hull grown along its normals, its
// back faces drawn dark (as StorybookFinish.outline), and set back from the eye by a hair's
// breadth. The line round the body, the locks and the fingers stays; the specks where the
// hull came through the lips, the lids and the nostrils stay behind the skin.
render_mode unshaded, cull_front, shadows_disabled, skip_vertex_transform;

uniform vec4 color : source_color = vec4(0.188, 0.169, 0.275, 1.0);
uniform float width = 0.012;
uniform float behind = 0.012;  // in the body's own units (it stands one tall)

void vertex() {
	vec3 at = (MODELVIEW_MATRIX * vec4(VERTEX + normalize(NORMAL) * width, 1.0)).xyz;
	VERTEX = at * (1.0 + behind * length(MODEL_MATRIX[1].xyz) / max(length(at), 0.01));
	NORMAL = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	ALBEDO = color.rgb;
}
