shader_type spatial;
// The halo round the golden spirit dragon (combat/ascend_ult/_sky_dragon.gd), and the sparks
// it sheds: the far side of a sleeve a little wider than the body, so the light only shows
// past the body's edge, strongest there and gone at its own. Mixed, not added: it must read
// on a sunlit meadow too. The sparks (UV2.x > 0) hang where the dragon passed and go out.
render_mode unshaded, cull_front, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "ascend_sky_dragon.gdshaderinc"
uniform vec4 glow : source_color = vec4(1.0, 0.68, 0.16, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.9, 0.5, 1.0);
uniform float strength = 0.8;
varying float along;
varying vec2 spark;

void vertex() {
	along = VERTEX.z;
	spark = vec2(0.0);
	if (UV2.x > 0.0) {
		// VERTEX: x across, y up from the path, z where on the path it was shed; UV: its corner.
		float passed = now.x - VERTEX.z;
		float life = clamp((passed - 3.0) / (UV2.x * 22.0), 0.0, 1.0);
		vec3 c;
		vec3 dir;
		vec3 up;
		path_at(VERTEX.z, c, dir, up);
		vec3 side = normalize(cross(dir, up));
		c += (side * VERTEX.x + up * VERTEX.y) * (1.0 + life * 1.1) - vec3(0.0, 1.6, 0.0) * life * life;
		float size = UV2.y * step(3.0, passed) * smoothstep(0.0, 0.08, life) * (1.0 - life);
		vec3 right = INV_VIEW_MATRIX[0].xyz;
		vec3 top = INV_VIEW_MATRIX[1].xyz;
		vec2 k = (UV - 0.5) * 2.0;
		VERTEX = c + (right * k.x * 0.5 + top * k.y) * size;
		NORMAL = vec3(0.0, 1.0, 0.0);
		spark = vec2(1.0, life);
	} else {
		VERTEX = lay(VERTEX, NORMAL, CUSTOM0);
	}
}

void fragment() {
	float left = 1.0 - smoothstep(0.0, 0.6, now.w);
	if (spark.x > 0.5) {
		vec2 k = abs(UV - 0.5) * 2.0;
		float d = k.x + k.y;
		float a = 1.0 - smoothstep(0.75, 1.0, d);
		ALBEDO = mix(glow.rgb, hot.rgb, 1.0 - smoothstep(0.2, 0.8, d));
		ALPHA = a * left;
	} else {
		float f = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
		float a = smoothstep(0.0, 0.85, f);
		a *= a * a;
		ALBEDO = mix(glow.rgb, hot.rgb, a * 0.3);
		ALPHA = a * strength * left;
	}
}
