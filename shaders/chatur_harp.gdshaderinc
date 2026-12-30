// What the light of สายพิณตัดฟ้า shares (combat/chatur_ult/_sky_harp.gd). Each face lays its
// colours one over the other (sRGB, times their alpha) and is then mixed over the field, never
// added: a coloured line keeps its colour and its dark edge on sunlit grass.
const int STRINGS = 10;
const vec3 INK = vec3(0.30, 0.05, 0.20);
const vec3 PALE = vec3(1.0, 0.985, 0.93);

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

// Lays (c, a) over what is there.
vec4 over(vec4 under, vec3 c, float a) {
	return vec4(under.rgb * (1.0 - a) + c * a, under.a * (1.0 - a) + a);
}

// A line [w] metres to each side of 0, never thinner than a pixel ([px] metres).
float stroke(float d, float w, float px) {
	w = max(w, px * 0.6);
	return 1.0 - smoothstep(w - px * 0.5, w + px * 0.6, abs(d));
}
