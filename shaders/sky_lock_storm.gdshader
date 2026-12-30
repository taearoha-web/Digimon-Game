shader_type spatial;
// The storm that swallows the rockets of ล็อกเป้าจากฟ้า: a bank of rolling puffs, dark in the
// belly and bright on top, each gathered from outside and grown in its turn, lit from within
// when the lightning runs; crooked bolts crawl over it. Solid (no blending), one draw.
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "sky_lock.gdshaderinc"
// When it gathers, when it blows away.
uniform float rise = 0.1;
uniform float leave = 3.1;
// How hard the lightning runs in it now (0..1).
uniform float flash = 0.0;
uniform vec4 spark : source_color = vec4(1.0, 1.0, 0.93, 1.0);
varying float glow;
varying flat float bolt;
varying vec2 uv;

void vertex() {
	// CUSTOM0: where the puff sits (or the bolt's node), its radius. UV2.x 1: a bolt. COLOR.r: its seed.
	float seed = COLOR.r;
	bolt = floor(UV2.x + 0.5);
	uv = UV;
	float come = clamp((now - rise - seed * 0.5) / 0.55, 0.0, 1.0);
	float go = clamp((now - leave - (1.0 - seed) * 0.25) / 0.6, 0.0, 1.0);
	float grown = 1.0 - pow(1.0 - come, 3.0);
	float left = (1.0 - go * go) * shut;
	vec3 c = CUSTOM0.xyz;
	// They wheel in from outside, and are torn outward at the end.
	c.x *= mix(1.9, 1.0, grown) + go * 0.7;
	c.y += (1.0 - grown) * 0.9 + sin(now * 1.3 + seed * 20.0) * 0.06;
	float lit = step(0.52, hash1(seed * 31.0 + floor(now * 13.0)));
	glow = flash * mix(0.25, 1.0, lit);
	vec3 v;
	bool hidden;
	if (bolt > 0.5) {
		float on = step(1.0 - flash * 0.8, hash1(seed * 57.0 + floor(now * 16.0))) * step(0.95, grown);
		v = c + VERTEX * on;
		hidden = on * left < 0.5;
	} else {
		v = c + VERTEX * CUSTOM0.w * grown * left * puff(VERTEX, seed, now);
		hidden = grown * left < 0.02;
	}
	VERTEX = hidden ? NOWHERE : (MODELVIEW_MATRIX * vec4(v, 1.0)).xyz;
	NORMAL = normalize(mat3(MODELVIEW_MATRIX) * NORMAL);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	if (bolt > 0.5) {
		ALBEDO = mix(lime.rgb, pale.rgb, 1.0 - smoothstep(0.3, 0.42, abs(uv.x)));
	} else {
		if (dot(n, VIEW) < 0.0) {
			n = -n;
		}
		float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
		// The light falls from the top of the picture, whichever way the camera looks: a soft
		// belly, a clear step to the lit crown.
		float up = n.y * 0.5 + 0.5;
		vec3 col = mix(murk.rgb, slate.rgb, smoothstep(0.2, 0.62, up));
		col = mix(col, mist.rgb, smoothstep(0.72, 0.8, up + n.x * -0.08) * 0.75);
		// Sheet lightning: a puff is lit from within, pale and electric at its heart (never a
		// green one: that reads as leaves).
		float in_ = glow * smoothstep(0.2, 0.95, facing) * (1.0 - 0.5 * smoothstep(0.6, 1.0, up));
		col = mix(col, spark.rgb, smoothstep(0.08, 0.75, in_));
		col = mix(col, murk.rgb * 0.7, smoothstep(0.72, 0.86, 1.0 - facing) * 0.45 * (1.0 - glow));
		ALBEDO = col;
	}
}
