class_name DrakeModel
extends RefCounted
## มังกรน้อยเพลิง's body (MountVisual.build): a chubby baby fire dragon. The barrel and the
## neck are one skin laid round a curved spine (BODY), the tail another (TAIL), each split
## into a red back and a cream belly of soft plates; the head is a round skull with the snout
## and the cheeks melted into it (_skull). The saddle, the collar and the marks are laid on
## those same skins (_pt), so they follow every curve. Faces +Z, feet on y = 0.

const X := Vector3.RIGHT
const Y := Vector3.UP
const FWD := Vector3.BACK

# Where MountVisual hangs the moving parts.
const HEAD_AT := Vector3(0, 1.765, 0.93)
const TAIL_AT := Vector3(0, 0.96, -0.9)
const FRONT_HIP := Vector3(0.3, 0.66, 0.4)
const HIND_HIP := Vector3(0.33, 0.68, -0.5)
const SEAT := Vector3(0, 1.5, -0.12)
const WING_AT := Vector3(0.2, 1.27, -0.6)

# Palette: coral to warm orange, a crimson back, a cream-gold belly, golden horns.
const CRIMSON := Color("9c1b2d")
const CORAL := Color("dc4530")
const ORANGE := Color("ec6a35")
const CREAM := Color("f0cc8c")
const CREAM_LOW := Color("e3a75c")
const GROOVE := Color("c47a3c")
const HORN_LOW := Color("8c4c1c")
const HORN := Color("d08c2c")
const HORN_TIP := Color("f0cd80")
const SPIKE_LOW := Color("d5561e")
const SPIKE_TIP := Color("f0ae3c")
const CLAW := Color("dcc493")
const WEB_ROOT := Color("d44822")
const WEB_MID := Color("ea7c2c")
const WEB_EDGE := Color("f2b944")
const BONE := Color("a82230")
const GOLD := Color("c98e30")
const GOLD_HI := Color("e8bd60")
const GOLD_LOW := Color("925c1c")
const BLACK := Color("241a22")
const BLACK_TOP := Color("4a3640")
const LEATHER := Color("4a2a20")
const LEATHER_TOP := Color("74432e")
const LEATHER_LOW := Color("2e1914")
const CLOTH := Color("a3152e")
const CLOTH_TOP := Color("c4243a")
const CLOTH_LOW := Color("7c0f28")
const FIRE_RED := Color("fb4316")
const FIRE_ORANGE := Color("ff8a1c")
const FIRE_YELLOW := Color("ffd03a")
const FIRE_CORE := Color("fff7cf")

## The body's spine from the rump to the neck's top (inside the head):
## [t, z, y, half width, up, down, the belly's half angle in degrees].
const BODY := [
	[0.0, -0.98, 0.96, 0.225, 0.225, 0.225, 30.0],
	[0.06, -0.86, 0.95, 0.31, 0.285, 0.31, 35.0],
	[0.15, -0.7, 0.935, 0.425, 0.37, 0.415, 42.0],
	[0.28, -0.46, 0.92, 0.51, 0.435, 0.485, 48.0],
	[0.42, -0.18, 0.92, 0.53, 0.45, 0.505, 50.0],
	[0.56, 0.1, 0.94, 0.525, 0.45, 0.515, 52.0],
	[0.68, 0.34, 1.0, 0.485, 0.415, 0.505, 54.0],
	[0.79, 0.55, 1.15, 0.4, 0.33, 0.435, 56.0],
	[0.9, 0.71, 1.355, 0.33, 0.27, 0.34, 58.0],
	[1.0, 0.81, 1.56, 0.295, 0.25, 0.29, 58.0],
]
## The tail's from the tip to its round root (tail space):
## [t, x, y, z, half width, half height, the belly's half angle].
const TAIL := [
	[0.0, -0.03, 0.62, -1.05, 0.03, 0.03, 30.0],
	[0.1, 0.0, 0.52, -1.08, 0.055, 0.055, 34.0],
	[0.25, 0.05, 0.31, -1.07, 0.085, 0.09, 38.0],
	[0.42, 0.09, 0.08, -0.93, 0.118, 0.125, 40.0],
	[0.6, 0.07, -0.07, -0.68, 0.155, 0.16, 38.0],
	[0.78, 0.03, -0.08, -0.38, 0.195, 0.195, 34.0],
	[0.92, 0.0, -0.02, -0.1, 0.235, 0.23, 31.0],
	[0.96, 0.0, 0.0, 0.02, 0.24, 0.235, 30.0],
	[1.0, 0.0, 0.0, 0.2, 0.1, 0.1, 30.0],
]
## The legs from inside the body to the sole: [y, z, half width, front, back].
const LEG_FRONT := [
	[0.2, 0.0, 0.04, 0.04, 0.04],
	[0.15, 0.0, 0.13, 0.13, 0.13],
	[0.02, 0.0, 0.185, 0.19, 0.19],
	[-0.14, 0.0, 0.18, 0.185, 0.185],
	[-0.3, 0.0, 0.152, 0.155, 0.155],
	[-0.42, 0.0, 0.142, 0.155, 0.148],
	[-0.53, 0.015, 0.176, 0.215, 0.168],
	[-0.61, 0.025, 0.194, 0.24, 0.178],
	[-0.65, 0.025, 0.182, 0.225, 0.165],
	[-0.66, 0.02, 0.02, 0.02, 0.02],
]
const LEG_HIND := [
	[0.27, 0.0, 0.05, 0.06, 0.06],
	[0.22, 0.0, 0.13, 0.16, 0.16],
	[0.08, 0.0, 0.195, 0.255, 0.255],
	[-0.08, 0.0, 0.205, 0.27, 0.26],
	[-0.24, 0.0, 0.185, 0.225, 0.22],
	[-0.42, -0.01, 0.15, 0.165, 0.165],
	[-0.54, 0.005, 0.18, 0.222, 0.175],
	[-0.63, 0.015, 0.2, 0.25, 0.185],
	[-0.67, 0.015, 0.188, 0.235, 0.17],
	[-0.68, 0.01, 0.02, 0.02, 0.02],
]

static var _body_skin: Array = []
static var _tail_skin: Array = []
static var _flame_paint: ShaderMaterial


static func build(v: MountVisual) -> void:
	var body := v.body
	v.sculpt(body, "drake/body", _body)
	v.sculpt(body, "drake/embers", _embers, true, true)
	v.seat = MeshKit.pivot(body, "Seat", SEAT)
	# The head, its ear fins and the eyes.
	v.head = MeshKit.pivot(body, "Head", HEAD_AT)
	v.sculpt(v.head, "drake/head", _head)
	v.blinks(v.sculpt(v.head, "drake/eyes", _eyes, true), v.sculpt(v.head, "drake/eyes_shut", _eyes_shut, true))
	var ears := MeshKit.pivot(v.head, "Ears", EARS_AT)
	v.sculpt(ears, "drake/ears", _ears)
	v._sway.append([ears, 0.6, 1.5])
	# The wings, behind the rider. Each half turns about its own z axis: the inner one is
	# swept back at the shoulder, the outer one folds along the finger it hangs from.
	for side: float in [-1.0, 1.0]:
		var key := "l" if side > 0.0 else "r"
		var inner := MeshKit.pivot(body, "Wing", WING_AT * Vector3(side, 1, 1))
		v.sculpt(inner, "drake/wing_in_" + key, _wing_in.bind(side))
		v._wings.append([inner, side, 0.16])
		var outer := MeshKit.pivot(inner, "WingTip", _wing(WRIST, side))
		outer.basis = _fold(side)
		v.sculpt(outer, "drake/wing_out_" + key, _wing_out.bind(side))
		v._wings.append([outer, side, 0.0, 0.7, 0.9])
	v._wing_amp = 0.38
	for spec in [[FRONT_HIP, 0.0], [FRONT_HIP * Vector3(-1, 1, 1), 0.45], [HIND_HIP, PI], [HIND_HIP * Vector3(-1, 1, 1), PI + 0.45]]:
		var hind := (spec[0] as Vector3).z < 0.0
		v.sculpt(v._leg(spec[0], spec[1], 0.6), "drake/leg_hind" if hind else "drake/leg_front", _leg.bind(LEG_HIND if hind else LEG_FRONT))
	# The tail and its flame.
	v.tail = MeshKit.pivot(body, "Tail", TAIL_AT)
	v.sculpt(v.tail, "drake/tail", _tail)
	var fire := v.sculpt(v.tail, "drake/flame", _flame, true)
	fire.material_override = _flame_mat()
	fire.position = _spot(_tail_table(), 0.05).c
	v.flickers(fire)


## The flame's paint: its layers (the vertex alpha, 0 the outermost) are drawn as if each
## lay nearer the eye than the last, without moving on the screen, so the bright heart shows
## inside the red tongues from every side, like a drawn flame.
const FLAME_CODE := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform;
void vertex() {
	vec3 at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX = at * (1.0 - (COLOR.a * 0.5 - 0.2) / max(length(at), 1.0));
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec3 c = COLOR.rgb;
	ALBEDO = OUTPUT_IS_SRGB ? c : mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}
"""


static func _flame_mat() -> ShaderMaterial:
	if _flame_paint == null:
		_flame_paint = ShaderMaterial.new()
		_flame_paint.shader = Shader.new()
		_flame_paint.shader.code = FLAME_CODE
	return _flame_paint


# ---------------------------------------------------------------------------
# Skins laid round a spine
# ---------------------------------------------------------------------------

const STEPS := 60


## The body's cross sections, sampled once.
static func _body_table() -> Array:
	if _body_skin.is_empty():
		_body_skin = _table(BODY, func(k: Array) -> Array: return [Vector3(0, k[2], k[1]), k[3], k[4], k[5], k[6]])
	return _body_skin


static func _tail_table() -> Array:
	if _tail_skin.is_empty():
		_tail_skin = _table(TAIL, func(k: Array) -> Array: return [Vector3(k[1], k[2], k[3]), k[4], k[5], k[5], k[6]])
	return _tail_skin


## STEPS + 1 cross sections {c: centre, w: up, r: (half width, up, down), e: belly's half
## angle} of a profile; `read` turns a row into [centre, width, up, down, belly].
static func _table(keys: Array, read: Callable) -> Array:
	var out := []
	for i in STEPS + 1:
		var k: Array = read.call(MountSculpt.sample(keys, float(i) / STEPS))
		out.append({"c": k[0], "r": Vector3(k[1], k[2], k[3]), "e": deg_to_rad(k[4])})
	for i in STEPS + 1:
		var along: Vector3 = (out[mini(i + 1, STEPS)].c - out[maxi(i - 1, 0)].c).normalized()
		out[i]["w"] = along.cross(X).normalized()
		out[i]["u"] = (out[i].w as Vector3).cross(along).normalized()
	return out


## The cross section at t (0-1) along a skin.
static func _spot(skin: Array, t: float) -> Dictionary:
	var f := clampf(t, 0.0, 1.0) * STEPS
	var i := mini(int(f), STEPS - 1)
	var a: Dictionary = skin[i]
	var b: Dictionary = skin[i + 1]
	f -= i
	return {"c": (a.c as Vector3).lerp(b.c, f), "w": (a.w as Vector3).lerp(b.w, f), "u": (a.u as Vector3).lerp(b.u, f),
		"r": (a.r as Vector3).lerp(b.r, f), "e": lerpf(a.e, b.e, f)}


## A point of a cross section at angle a (0 the +X side, PI/2 the spine), `lift` off the skin.
static func _round(k: Dictionary, a: float, lift := 0.0) -> Vector3:
	var r: Vector3 = k.r
	var ca := cos(a)
	var sa := sin(a)
	var ry := r.y if sa >= 0.0 else r.z
	return (k.c as Vector3) + (k.u as Vector3) * (r.x + lift) * ca + (k.w as Vector3) * (ry + lift) * sa


## The same on the body at t, the angle in degrees.
static func _pt(t: float, a: float, lift := 0.0) -> Vector3:
	return _round(_spot(_body_table(), t), deg_to_rad(a), lift)


## A sheet of points, `n` to a row, smooth across. Seen from its front the rows run away
## and the columns turn counterclockwise, as on a ring lofted along +Z.
static func _grid(s: MountSculpt, pts: PackedVector3Array, cols: PackedColorArray, n: int, closed := false) -> void:
	var base := s.verts.size()
	var rows := pts.size() / n
	s.verts.append_array(pts)
	s.cols.append_array(cols)
	for i in rows:
		var up := maxi(i - 1, 0) * n
		var down := mini(i + 1, rows - 1) * n
		for j in n:
			var jn := mini(j + 1, n - 1)
			var jp := maxi(j - 1, 0)
			if closed:
				jn = 1 if j == n - 1 else j + 1
				jp = n - 2 if j == 0 else j - 1
			var nn := (pts[i * n + jn] - pts[i * n + jp]).cross(pts[down + j] - pts[up + j])
			s.norms.append(nn.normalized())
	# A pole (a row shrunk to a point) faces the way the row beside it does on the whole.
	for i: int in [0, rows - 1]:
		if pts[i * n].is_equal_approx(pts[i * n + n / 2]) and pts[i * n].is_equal_approx(pts[i * n + n / 4]):
			var beside := base + (1 if i == 0 else rows - 2) * n
			var sum := Vector3.ZERO
			for j in n - 1:
				sum += s.norms[beside + j]
			for j in n:
				s.norms[base + i * n + j] = sum.normalized()
	for i in rows - 1:
		for j in n - 1:
			var a := base + i * n + j
			s.idx.append_array([a, a + n, a + 1, a + 1, a + n, a + n + 1])


## A tapering tube: radii[i] across `ref` and along it, tones[i] the colour (the last of
## each holds). Its outside is its front (the toon light and the flame's paint need that).
static func _tube(s: MountSculpt, path: Array, radii: Array, tones: Array, sides := 6, ref := Vector3.RIGHT) -> void:
	var rings := []
	var last := path.size() - 1
	for i in path.size():
		var t: Vector3 = ((path[mini(i + 1, last)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var u := t.cross(ref)
		if u.length_squared() < 0.0001:
			u = t.cross(Y if absf(t.y) < 0.9 else FWD)
		u = u.normalized()
		var r: Vector2 = radii[mini(i, radii.size() - 1)]
		rings.append({"c": path[i], "u": u * maxf(r.x, 0.0006), "w": t.cross(u) * maxf(r.y, 0.0006), "col": tones[mini(i, tones.size() - 1)]})
	s.loft(rings, sides)


## The red back over a skin from belly edge to belly edge, and the cream belly under it: a
## row of `plates` soft plates, each swelling between two grooves.
static func _hide(s: MountSculpt, skin: Array, rows: int, sides: int, plates: int, swell: float, belly_from := 0.0) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	for i in rows + 1:
		var k := _spot(skin, float(i) / rows)
		var e: float = k.e
		for j in sides + 1:
			var a := lerpf(-PI * 0.5 + e, PI * 1.5 - e, float(j) / sides)
			pts.append(_round(k, a))
			cols.append(_coat(sin(a)))
	_grid(s, pts, cols, sides + 1)
	pts = PackedVector3Array()
	cols = PackedColorArray()
	const ACROSS := 8
	const BEAT: Array[float] = [0.0, 0.16, 0.5, 0.84]
	for i in plates * 4 + 1:
		var f := BEAT[i % 4]
		var k := _spot(skin, lerpf(belly_from, 1.0, (float(i / 4) + f) / plates))
		var puff := sqrt(sin(PI * f))
		var e: float = k.e + 0.03
		for j in ACROSS + 1:
			var q := float(j) / ACROSS * 2.0 - 1.0
			var rim := 1.0 - pow(absf(q), 5.0)
			pts.append(_round(k, -PI * 0.5 + q * e, (0.35 + 0.65 * puff) * swell * rim - 0.002))
			cols.append(GROOVE.lerp(CREAM.lerp(CREAM_LOW, absf(q) * 0.55), puff))
	_grid(s, pts, cols, ACROSS + 1)


## The coat's colour by the height on the skin (-1 to 1): orange by the belly, coral flanks,
## a crimson back.
static func _coat(h: float) -> Color:
	if h < 0.1:
		return ORANGE.lerp(CORAL, smoothstep(-0.8, 0.1, h))
	return CORAL.lerp(CRIMSON, smoothstep(0.45, 0.98, h))


## A soft rounded spike standing on a spine, leaning along `back`.
static func _spike(s: MountSculpt, at: Vector3, up: Vector3, back: Vector3, size: float) -> void:
	var rings := []
	var thick := up.cross(back).normalized()
	for step: Array in [[-0.2, 0.48, 0.0], [0.2, 0.5, 0.0], [0.6, 0.36, 0.1], [0.92, 0.18, 0.3], [1.05, 0.01, 0.4]]:
		var h := float(step[0])
		var r := float(step[1]) * size
		rings.append({"c": at + up * h * size + back * float(step[2]) * size, "u": back * r, "w": thick * r * 0.62, "col": SPIKE_LOW.lerp(SPIKE_TIP, smoothstep(0.0, 0.9, h))})
	s.loft(rings, 8)


# ---------------------------------------------------------------------------
# Body
# ---------------------------------------------------------------------------
static func _body(s: MountSculpt) -> void:
	_hide(s, _body_table(), 38, 20, 14, 0.02)
	# Spikes down the neck and behind the saddle.
	for spec: Array in [[0.955, 0.11], [0.795, 0.12], [0.73, 0.105], [0.235, 0.13], [0.135, 0.145], [0.03, 0.14]]:
		var k := _spot(_body_table(), spec[0])
		var up: Vector3 = k.w
		_spike(s, _round(k, PI * 0.5, -0.01), up, up.cross(X).normalized(), spec[1])
	_saddle(s)
	_collar(s)


## The saddle: a crimson blanket with a round hem and gold piping, a flame on each side, a
## padded chocolate seat between a pommel and a cantle, the girth and the stirrups.
static func _saddle(s: MountSculpt) -> void:
	const T0 := 0.29
	const T1 := 0.655
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var hem := func(h: float) -> float: return 40.0 + 34.0 * pow(sin(PI * clampf(h, 0.0, 1.0)), 0.45)
	for i in 17:
		var h := float(i) / 16.0
		var k := _spot(_body_table(), lerpf(T0, T1, h))
		var a1: float = hem.call(h)
		for j in 17:
			var q := float(j) / 16.0 * 2.0 - 1.0
			pts.append(_round(k, deg_to_rad(90.0 + q * a1), 0.022))
			cols.append(CLOTH_TOP.lerp(CLOTH_LOW, pow(absf(q), 1.5)))
	_grid(s, pts, cols, 17)
	# The piping all the way round, and a thin second line inside it.
	for line: Array in [[1.0, 0.02, 0.02, 0.0, GOLD_HI], [0.86, 0.008, 0.026, 0.06, GOLD]]:
		var inset: float = line[3]
		for side: float in [-1.0, 1.0]:
			var flap := []
			for i in 25:
				var h := 0.5 - 0.5 * cos(PI * float(i) / 24.0)
				flap.append(_pt(lerpf(T0, T1, lerpf(inset, 1.0 - inset, h)), 90.0 - side * float(hem.call(h)) * float(line[0]), line[2]))
			_tube(s, flap, [Vector2(line[1], line[1])], [line[4]], 5, X * side + Y * 0.6)
		for t: float in [lerpf(T0, T1, line[3]), lerpf(T1, T0, line[3])]:
			var arc := []
			for i in 13:
				arc.append(_pt(t, 90.0 + lerpf(-1.0, 1.0, float(i) / 12.0) * 40.0 * float(line[0]), line[2]))
			_tube(s, arc, [Vector2(line[1], line[1])], [line[4]], 5, FWD)
	for side: float in [-1.0, 1.0]:
		_motif(s, side)
	_seat(s)
	# The girth.
	pts = PackedVector3Array()
	cols = PackedColorArray()
	for t: float in [0.545, 0.55, 0.59, 0.595]:
		var k := _spot(_body_table(), t)
		for j in 19:
			var a := lerpf(152.0, 388.0, float(j) / 18.0)
			pts.append(_round(k, deg_to_rad(a), 0.0 if t in [0.545, 0.595] else 0.03))
			cols.append(LEATHER)
	_grid(s, pts, cols, 19)
	for side: float in [-1.0, 1.0]:
		# The stirrup leather down the flank and a gold bow at its end.
		var path := []
		for i in 7:
			path.append(_pt(0.6, 90.0 - side * lerpf(38.0, 86.0, float(i) / 6.0), 0.05))
		var foot: Vector3 = path[6]
		_tube(s, path, [Vector2(0.032, 0.012)], [LEATHER_TOP, LEATHER], 6, X * side)
		var bow := []
		for i in 13:
			var a := TAU * float(i) / 12.0
			bow.append(foot + Vector3(side * 0.012, -0.075 + cos(a) * 0.08, sin(a) * 0.075))
		_tube(s, bow, [Vector2(0.015, 0.015)], [GOLD_HI, GOLD], 5, X)


## A gold flame embroidered on the blanket's flap: three tongues and a red heart.
static func _motif(s: MountSculpt, side: float) -> void:
	for tongue: Array in [[0.0, 24.0, 0.05, 0.0], [-0.045, 15.0, 0.034, -0.02], [0.045, 15.0, 0.034, 0.02]]:
		var path := []
		var radii := []
		for i in 8:
			var h := float(i) / 7.0
			var t := 0.4 + float(tongue[0]) * sqrt(h) + float(tongue[3]) * h * h + sin(h * PI * 1.5) * 0.006
			path.append(_pt(t, 90.0 - side * (65.0 - float(tongue[1]) * h), 0.028))
			radii.append(Vector2(float(tongue[2]) * pow(sin(PI * (0.2 + 0.8 * h)), 0.8) + 0.001, 0.01))
		_tube(s, path, radii, [GOLD, GOLD_HI], 6, X * side + Y * 0.6)
	var heart := []
	for i in 5:
		heart.append(_pt(0.4, 90.0 - side * (63.0 - 10.0 * float(i) / 4.0), 0.034))
	_tube(s, heart, [Vector2(0.012, 0.01), Vector2(0.026, 0.012), Vector2(0.022, 0.012), Vector2(0.012, 0.01), Vector2.ZERO], [Color("ff5a26")], 6, X * side + Y * 0.6)


## The padded seat: low in the middle, rising to a rounded pommel and a high cantle.
static func _seat(s: MountSculpt) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	const PAD := [[0.325, 0.0, 26.0], [0.33, 0.1, 30.0], [0.345, 0.155, 33.0], [0.365, 0.15, 36.0], [0.385, 0.1, 39.0], [0.42, 0.068, 42.0], [0.47, 0.06, 43.0], [0.52, 0.066, 41.0], [0.555, 0.09, 36.0], [0.575, 0.12, 31.0], [0.595, 0.12, 27.0], [0.61, 0.07, 24.0], [0.612, 0.0, 22.0]]
	for row: Array in PAD:
		var k := _spot(_body_table(), row[0])
		for j in 13:
			var q := float(j) / 12.0 * 2.0 - 1.0
			var roll := pow(maxf(1.0 - pow(absf(q), 4.0), 0.0), 0.5)
			pts.append(_round(k, deg_to_rad(90.0 + q * float(row[2])), 0.02 + float(row[1]) * roll))
			cols.append(LEATHER_TOP.lerp(LEATHER_LOW, pow(absf(q), 2.0)))
	_grid(s, pts, cols, 13)
	# Gold piping over the cantle and the pommel, a knob on the pommel.
	for spec: Array in [[0.347, 0.16, 33.0], [0.585, 0.128, 28.0]]:
		var arc := []
		for i in 13:
			var q := float(i) / 12.0 * 2.0 - 1.0
			arc.append(_pt(spec[0], 90.0 + q * float(spec[2]), 0.024 + float(spec[1]) * pow(maxf(1.0 - pow(absf(q), 4.0), 0.0), 0.5)))
		_tube(s, arc, [Vector2(0.014, 0.014)], [GOLD_HI], 6, FWD)
	s.blob(_pt(0.59, 90.0, 0.17), X * 0.045, Y * 0.045, FWD * 0.045, GOLD_HI, GOLD, 10, 5)


const COLLAR := 0.865


## The collar: black between two gold rims, gold studs, a flame-shaped gem in a gold mount.
static func _collar(s: MountSculpt) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	for step: Array in [[-0.034, 0.0], [-0.03, 0.034], [0.03, 0.034], [0.034, 0.0]]:
		for j in 25:
			var a := TAU * float(j) / 24.0
			pts.append(_collar_pt(a, step[0], step[1]))
			cols.append(BLACK.lerp(BLACK_TOP, maxf(sin(a), 0.0)))
	_grid(s, pts, cols, 25, true)
	for edge: float in [-0.032, 0.032]:
		var rim := []
		for j in 25:
			rim.append(_collar_pt(TAU * float(j) / 24.0, edge, 0.03))
		_tube(s, rim, [Vector2(0.015, 0.015)], [GOLD_HI if edge > 0.0 else GOLD], 6, _spot(_body_table(), COLLAR).w)
	for j in 12:
		if j == 9:
			continue
		var a := TAU * float(j) / 12.0
		var at := _collar_pt(a, 0.0, 0.034)
		var out := (at - _collar_pt(a, 0.0, -0.1)).normalized()
		s.dome(at, out, Y, 0.017, 0.017, 0.014, GOLD_HI, GOLD, 8, 2)
	# The gem's mount.
	var g := _gem()
	s.dome(g.c, g.n, g.up, 0.095, 0.115, 0.022, GOLD_HI, GOLD_LOW, 16, 2)


## A point of the collar at angle a, `along` the neck and `lift` off it.
static func _collar_pt(a: float, along: float, lift: float) -> Vector3:
	# It hangs a little lower at the throat.
	return _round(_spot(_body_table(), COLLAR - 0.02 * maxf(-sin(a), 0.0) + along), a, lift)


## Where the collar's gem lies: {c, n, up}.
static func _gem() -> Dictionary:
	var up := (_collar_pt(-PI * 0.5, 0.04, 0.0) - _collar_pt(-PI * 0.5, -0.04, 0.0)).normalized()
	var n := X.cross(up).normalized()
	if n.z < 0.0:
		n = -n
	return {"c": _collar_pt(-PI * 0.5, -0.03, 0.045), "n": n, "up": up}


## The glowing marks: ember scales on the shoulders and the haunches, the collar's gem.
static func _embers(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		for spec: Array in [[0.735, 58.0, 0.034], [0.71, 74.0, 0.042], [0.76, 78.0, 0.034], [0.735, 94.0, 0.03], [0.2, 52.0, 0.036], [0.165, 68.0, 0.042], [0.225, 71.0, 0.032], [0.125, 82.0, 0.03]]:
			var a := 90.0 - side * float(spec[1])
			var at := _pt(spec[0], a, 0.001)
			var n := (at - _pt(spec[0], a, -0.1)).normalized()
			var r := float(spec[2]) * 1.2
			s.dome(at, n, Y, r, r * 1.25, r * 0.3, FIRE_ORANGE, FIRE_RED, 10, 2)
			s.dome(at + n * r * 0.12 - Y * r * 0.15, n, Y, r * 0.6, r * 0.75, r * 0.3, FIRE_CORE, FIRE_YELLOW, 8, 2)
	var g := _gem()
	var n: Vector3 = g.n
	var up: Vector3 = g.up
	for layer: Array in [[1.0, 0.012, FIRE_ORANGE, FIRE_RED], [0.55, 0.03, FIRE_CORE, FIRE_YELLOW]]:
		var k: float = layer[0]
		var path := []
		var radii := []
		var tones := []
		for i in 8:
			var h := float(i) / 7.0
			path.append((g.c as Vector3) + n * float(layer[1]) + up * (-0.075 + 0.19 * h) * k + X * sin(h * PI * 1.6) * 0.012 * k)
			radii.append(Vector2(0.064 * k * pow(sin(PI * pow(h, 0.6)), 0.8), 0.02))
			tones.append((layer[2] as Color).lerp(layer[3], 1.0 - h))
		_tube(s, path, radii, tones, 8, n)


# ---------------------------------------------------------------------------
# Head
# ---------------------------------------------------------------------------
const SKULL := Vector3(0.51, 0.455, 0.45)
## What is melted into the skull: [centre, half axes, softness].
const LOBES := [
	[Vector3(0, -0.155, 0.33), Vector3(0.265, 0.18, 0.27), 0.09],
	[Vector3(0.26, -0.17, 0.12), Vector3(0.27, 0.23, 0.26), 0.1],
	[Vector3(-0.26, -0.17, 0.12), Vector3(0.27, 0.23, 0.26), 0.1],
]


## The head's skin in direction d from its centre.
static func _skull(d: Vector3, lift := 0.0) -> Vector3:
	d = d.normalized()
	var r := 1.0 / (d / SKULL).length()
	for lobe: Array in LOBES:
		var ax: Vector3 = lobe[1]
		var p: Vector3 = d / ax
		var q: Vector3 = (lobe[0] as Vector3) / ax
		var pp := p.dot(p)
		var pq := p.dot(q)
		var disc := pq * pq - pp * (q.dot(q) - 1.0)
		if disc <= 0.0:
			continue
		var r2 := (pq + sqrt(disc)) / pp
		var soft: float = lobe[2]
		var h := maxf(soft - absf(r - r2), 0.0) / soft
		r = maxf(r, r2) + h * h * soft * 0.25
	return d * (r + lift)


## Which way the head's skin faces in direction d.
static func _skull_n(d: Vector3) -> Vector3:
	d = d.normalized()
	var a := d.cross(Y).normalized() * 0.06
	var b := a.cross(d).normalized() * 0.06
	var n := (_skull(d + a) - _skull(d - a)).cross(_skull(d + b) - _skull(d - b)).normalized()
	return n if n.dot(d) > 0.0 else -n


## A direction from the azimuth (degrees from straight ahead towards +X) and the height.
static func _dir(az: float, el: float) -> Vector3:
	var e := deg_to_rad(el)
	var a := deg_to_rad(az)
	return Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))


## The mouth and the chin below it: q across (-1 to 1 between the corners), r down (0 the
## mouth's line, 1 the throat).
static func _jaw(q: float, r: float) -> Vector3:
	var el := deg_to_rad(lerpf(-31.0 + 13.0 * q * q, -120.0, r))
	return Vector3(q * 0.56, sin(el), cos(el))


static func _head(s: MountSculpt) -> void:
	const ROWS := 24
	const SIDES := 34
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	for i in ROWS + 1:
		# From the back of the skull to the nose, closer together at the snout.
		var th := PI * (1.0 - pow(float(i) / ROWS, 0.85))
		for j in SIDES + 1:
			var a := TAU * float(j) / SIDES
			var d := Vector3(sin(th) * cos(a), sin(th) * sin(a), cos(th))
			pts.append(_skull(d))
			# Crimson runs over the crown, narrowing to the brow; the snout is lighter.
			var crown := smoothstep(0.35, 0.95, d.y - maxf(d.z, 0.0) * 0.25 + maxf(-d.z, 0.0) * 0.45)
			var tone := CORAL.lerp(ORANGE, clampf(smoothstep(0.2, -0.5, d.y) * 0.8 + smoothstep(0.8, 1.0, d.z) * 0.5, 0.0, 1.0))
			cols.append(tone.lerp(CRIMSON, crown))
	_grid(s, pts, cols, SIDES + 1, true)
	# The cream chin, from the smile to the throat.
	pts = PackedVector3Array()
	cols = PackedColorArray()
	for i in 11:
		var r := pow(maxf(float(i - 1) / 9.0, 0.0), 1.7)
		for j in 15:
			# The outermost row and columns tuck the rim in under the skin.
			var q := clampf(float(j - 1) / 12.0 * 2.0 - 1.0, -1.0, 1.0)
			var tuck := i == 0 or j == 0 or j == 14
			# Narrower than the smile at its top, flaring into round jowls.
			var flare := 0.42 + 0.68 * sqrt(minf(r * 2.4, 1.0))
			pts.append(_skull(_jaw(q * flare, r), -0.03 if tuck else 0.015 + 0.01 * (1.0 - pow(absf(q), 4.0)) * smoothstep(0.0, 0.2, r)))
			cols.append(CREAM.lerp(CREAM_LOW, clampf(r * 0.9 + absf(q) * 0.3, 0.0, 1.0)))
	_grid(s, pts, cols, 15)
	# The smile, turned up at its corners, and one little tooth.
	var smile := []
	var lips := []
	for i in 19:
		var q := float(i) / 18.0 * 2.0 - 1.0
		smile.append(_skull(_jaw(q * 1.05, 0.0), 0.014))
		lips.append(Vector2.ONE * 0.012 * sqrt(1.02 - pow(absf(q), 4.0)))
	_tube(s, smile, lips, [Color("6e1420")], 6, FWD)
	var tooth := _jaw(0.5, 0.0)
	var tooth_n := _skull_n(tooth)
	var from := _skull(tooth, 0.018)
	_tube(s, [from + Y * 0.008, from - Y * 0.022 + tooth_n * 0.008, from - Y * 0.05 + tooth_n * 0.004], [Vector2(0.024, 0.014), Vector2(0.019, 0.013), Vector2(0.002, 0.002)], [CLAW], 8, tooth_n)
	for side: float in [-1.0, 1.0]:
		# A nostril and the blush.
		var nose := _dir(side * 10.0, -8.0)
		s.dome(_skull(nose, 0.001), _skull_n(nose), Y, 0.02, 0.014, 0.004, Color("7a1420"), Color("7a1420"), 10, 2)
		var cheek := _dir(side * 52.0, -17.0)
		_decal(s, cheek, Vector2.ZERO, Vector2(0.075, 0.048), 0.004, 0.008, Color("e0686c"), Color("e0686c"), 16, 2)
		_horn(s, side)
	# Little spikes over the crown.
	for spec: Array in [[62.0, 0.085], [92.0, 0.11], [124.0, 0.12], [156.0, 0.115]]:
		var d := _dir(0.0, spec[0])
		var n := _skull_n(d)
		_spike(s, _skull(d, -0.012), n, n.cross(X).normalized(), spec[1])


## A stubby horn curving back and up, ringed, dark gold at its root.
static func _horn(s: MountSculpt, side: float) -> void:
	var root := _skull(Vector3(side * 0.56, 0.8, -0.26), -0.03)
	var rings := []
	for i in 17:
		var h := float(i) / 16.0
		var c := root + Vector3(side * (0.24 * h - 0.17 * h * h), 0.21 * h + 0.07 * h * h, -0.2 * h + 0.07 * h * h)
		var t := Vector3(side * (0.24 - 0.34 * h), 0.21 + 0.14 * h, -0.2 + 0.14 * h).normalized()
		var r := 0.09 * pow(1.0 - h, 0.6) * (1.0 + 0.055 * cos(h * TAU * 4.0)) + 0.002
		var u := t.cross(FWD).normalized()
		rings.append({"c": c, "u": u * r, "w": t.cross(u) * r, "col": HORN_LOW.lerp(HORN, smoothstep(0.0, 0.35, h)).lerp(HORN_TIP, smoothstep(0.5, 1.0, h))})
	s.loft(rings, 10)


## A lens laid on the head's skin, its middle `off` from the direction d (across, up), half
## sizes `r`: its rim lies `lift` off the skin, its middle `bulge` more. It follows the face
## where a flat one would sink into the cheek.
static func _decal(s: MountSculpt, d: Vector3, off: Vector2, r: Vector2, lift: float, bulge: float, top: Color, low: Color, sides := 20, bands := 3) -> void:
	var c := _skull(d)
	var n := _skull_n(d)
	var x := Y.cross(n).normalized()
	var y := n.cross(x).normalized()
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	for i in bands + 1:
		var k := 1.0 - float(i) / bands
		for j in sides + 1:
			var a := TAU * float(j) / sides
			var at := c + x * (off.x + cos(a) * r.x * k) + y * (off.y + sin(a) * r.y * k)
			pts.append(_skull(at) + n * (lift + bulge * (1.0 - k * k)))
			cols.append(top.lerp(low, 0.5 - 0.5 * sin(a) * k))
			if i == bands:
				# The middle is one point.
				for m in sides:
					pts.append(pts[pts.size() - 1])
					cols.append(cols[cols.size() - 1])
				break
	_grid(s, pts, cols, sides + 1, true)


const EYE := Vector2(0.148, 0.18)
const LASH := Color("35101c")


static func _eye_dir(side: float) -> Vector3:
	return _dir(side * 36.5, 9.0)


## Huge glossy eyes: a dark lash rim, a ruby iris glowing amber below, a round pupil and
## three lights, all toward the same side.
static func _eyes(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var d := _eye_dir(side)
		_decal(s, d, Vector2.ZERO, EYE, 0.012, 0.018, LASH, LASH)
		_decal(s, d, Vector2(0, -0.014), EYE * Vector2(0.86, 0.87), 0.026, 0.014, Color("c40f30"), Color("ff8a2c"))
		_decal(s, d, Vector2(0, -0.075), EYE * Vector2(0.58, 0.36), 0.039, 0.005, Color("ff8a2a"), Color("ffdb70"), 16, 2)
		_decal(s, d, Vector2(0, 0.012), EYE * Vector2(0.45, 0.5), 0.047, 0.004, Color("2a0914"), Color("5e1020"), 16, 2)
		_decal(s, d, Vector2(0.046, 0.078), EYE * Vector2(0.34, 0.31), 0.055, 0.004, Color.WHITE, Color.WHITE, 14, 2)
		_decal(s, d, Vector2(-0.05, -0.066), EYE * Vector2(0.17, 0.15), 0.055, 0.004, Color.WHITE, Color.WHITE, 10, 2)


static func _eyes_shut(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var d := _eye_dir(side)
		s.eye_shut(_skull(d, 0.004), _skull_n(d), Y, 0.16, LASH, 0.84)


const EARS_AT := Vector3(0, 0.0, -0.1)


## Both ear fins (one mesh: they twitch together): a fan of rays with a scalloped web.
static func _ears(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var root := _skull(Vector3(side * 0.95, 0.06, -0.3), -0.03) - EARS_AT
		var out := Vector3(side * 0.82, 0, -0.57)
		var tips := []
		for spec: Array in [[62.0, 0.3], [34.0, 0.38], [6.0, 0.36], [-24.0, 0.25]]:
			var a := deg_to_rad(spec[0])
			tips.append(root + (out * cos(a) + Y * sin(a)) * float(spec[1]))
		_webs(s, root, tips, out.cross(Y) * 0.03, 0.2)
		for tip: Vector3 in tips:
			_tube(s, [root, root.lerp(tip, 0.5), root.lerp(tip, 1.03)], [Vector2(0.03, 0.03), Vector2(0.018, 0.018), Vector2(0.004, 0.004)], [BONE, CORAL, WEB_MID], 6, out.cross(Y))


## Webs between fingers spread from one root: orange to a yellow edge, scalloped between
## the tips by `scoop`, billowing by `bulge`.
static func _webs(s: MountSculpt, root: Vector3, tips: Array, bulge: Vector3, scoop: float) -> void:
	for f in tips.size() - 1:
		var a: Vector3 = tips[f] - root
		var b: Vector3 = tips[f + 1] - root
		var pts := PackedVector3Array()
		var cols := PackedColorArray()
		for i in 7:
			var r := float(i) / 6.0
			for j in 9:
				var q := float(j) / 8.0
				var arch := sin(PI * q)
				# A round between the two tips, not the chord.
				var ray := a.lerp(b, q).normalized() * lerpf(a.length(), b.length(), q)
				pts.append(root + ray * r * (1.0 - scoop * pow(arch, 0.8) * r) + bulge * arch * r)
				cols.append(_web_tone(r))
		_grid(s, pts, cols, 9)


static func _web_tone(r: float) -> Color:
	return WEB_ROOT.lerp(WEB_MID, smoothstep(0.1, 0.6, r)).lerp(WEB_EDGE, smoothstep(0.6, 1.0, r))


# ---------------------------------------------------------------------------
# Wings: the arm and the web to the body (inner), three fingers and their webs (outer)
# ---------------------------------------------------------------------------

# Points on the wing's plane: x out from the shoulder, y up the plane.
const ELBOW := Vector2(0.2, 0.27)
const WRIST := Vector2(0.44, 0.42)
const TIPS: Array[Vector2] = [Vector2(1.02, 0.5), Vector2(0.98, 0.1), Vector2(0.7, -0.16)]
const ARMPIT := Vector2(0.03, -0.12)


## A wing point (from the shoulder): the plane sweeps back and leans over the back, so that
## it shows from behind, from above and from the side.
static func _wing(p: Vector2, side: float) -> Vector3:
	return Vector3(side * p.x * 1.02, p.y * 0.93, -p.x * 0.4 + p.y * 0.4)


static func _wing_n(side: float) -> Vector3:
	return Vector3(side * 1.02, 0, -0.4).cross(Vector3(0, 0.93, 0.4)).normalized()


## The outer half's frame: its z axis runs along the finger both halves share.
static func _fold(side: float) -> Basis:
	var z := (_wing(WRIST, side) - _wing(TIPS[2], side)).normalized()
	return Basis.from_euler(Vector3(-asin(z.y), atan2(z.x, z.z), 0.0))


static func _wing_in(s: MountSculpt, side: float) -> void:
	var n := _wing_n(side)
	# The web between the arm and the hem from the body to the last finger's tip.
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	for i in 9:
		var r := float(i) / 8.0
		for j in 13:
			var q := float(j) / 12.0
			var arm := Vector2.ZERO.lerp(ELBOW, q / 0.45) if q < 0.45 else ELBOW.lerp(WRIST, (q - 0.45) / 0.55)
			var hem := ARMPIT.lerp(TIPS[2], q)
			# Two scallops.
			hem += Vector2(-0.1, 1.0) * 0.075 * pow(absf(sin(PI * q * 2.0)), 0.8)
			pts.append(_wing(arm.lerp(hem, r), side) + n * 0.05 * sin(PI * q) * r * side)
			cols.append(_web_tone(r * lerpf(0.75, 1.0, q)))
	_grid(s, pts, cols, 13)
	# The arm: a plump shoulder, the elbow, the wrist and its thumb claw.
	var arm := []
	var radii := []
	for i in 13:
		var h := float(i) / 12.0
		var a := Vector2(-0.06, -0.07).bezier_interpolate(Vector2(0.06, 0.28), Vector2(0.24, 0.34), WRIST, h)
		arm.append(_wing(a, side))
		radii.append(Vector2.ONE * lerpf(0.085, 0.044, smoothstep(0.0, 0.8, h)))
	_tube(s, arm, radii, [CRIMSON, CRIMSON, CRIMSON, BONE], 8, n)
	var wrist := _wing(WRIST, side)
	s.blob(wrist, X * 0.052, Y * 0.052, FWD * 0.052, BONE, BONE, 8, 5)
	_tube(s, [wrist, wrist + Vector3(side * 0.005, 0.08, 0.02), wrist + Vector3(side * 0.045, 0.15, 0.03)], [Vector2(0.034, 0.034), Vector2(0.026, 0.026), Vector2(0.002, 0.002)], [HORN, HORN, HORN_TIP], 8, n)
	_finger(s, wrist, _wing(TIPS[2], side), n)
	# A rib of the inner web, from the elbow to the point between its scallops.
	_finger(s, _wing(ELBOW, side), _wing(ARMPIT.lerp(TIPS[2], 0.5), side) + n * 0.05 * side, n, 0.7)


static func _finger(s: MountSculpt, from: Vector3, to: Vector3, n: Vector3, k := 1.0) -> void:
	_tube(s, [from, from.lerp(to, 0.35), from.lerp(to, 0.8), from.lerp(to, 1.04)], [Vector2.ONE * 0.034 * k, Vector2.ONE * 0.024 * k, Vector2.ONE * 0.016 * k, Vector2.ONE * 0.003], [BONE, BONE, CORAL, HORN_TIP], 6, n)


static func _wing_out(s: MountSculpt, side: float) -> void:
	var into := _fold(side).inverse()
	var wrist := _wing(WRIST, side)
	var n := into * _wing_n(side)
	var tips := []
	for tip in TIPS:
		tips.append(into * (_wing(tip, side) - wrist))
	_webs(s, Vector3.ZERO, tips, n * 0.05 * side, 0.2)
	for f in 2:
		_finger(s, Vector3.ZERO, tips[f], n, 1.15 - f * 0.15)


# ---------------------------------------------------------------------------
# Legs
# ---------------------------------------------------------------------------
static func _leg(s: MountSculpt, keys: Array) -> void:
	var top := float(keys[0][0])
	var sole := float(keys[keys.size() - 1][0])
	var rings := []
	for i in 19:
		var y := lerpf(top, sole, 1.0 - pow(1.0 - float(i) / 18.0, 1.25))
		var k := MountSculpt.sample(keys, y)
		# Toned like the flank it swings against.
		rings.append({"c": Vector3(0, y, k[1]), "u": X * float(k[2]), "w": FWD * float(k[3]), "w2": FWD * float(k[4]),
			"col": _coat((y - 0.24) / 0.49)})
	s.loft(rings, 14)
	# Three round toes, each with a cream claw.
	var foot := MountSculpt.sample(keys, sole + 0.06)
	for toe in 3:
		var a := (toe - 1) * 0.62
		var out := Vector3(sin(a), 0, cos(a))
		var at := Vector3(out.x * float(foot[2]) * 0.95, sole + 0.07, float(foot[1]) + out.z * float(foot[3]) * 0.86)
		s.blob(at, out.cross(Y) * -0.076, Y * 0.069, out * 0.085, ORANGE, ORANGE, 8, 5)
		_tube(s, [at + out * 0.05 + Y * 0.004, at + out * 0.09 - Y * 0.004, at + out * 0.116 - Y * 0.022, at + out * 0.124 - Y * 0.04], [Vector2(0.04, 0.036), Vector2(0.036, 0.032), Vector2(0.022, 0.02), Vector2(0.004, 0.004)], [CLAW], 6, Y)


# ---------------------------------------------------------------------------
# Tail
# ---------------------------------------------------------------------------
static func _tail(s: MountSculpt) -> void:
	var skin := _tail_table()
	_hide(s, skin, 32, 14, 11, 0.012, 0.02)
	for spec: Array in [[0.86, 0.13], [0.74, 0.12], [0.62, 0.11], [0.5, 0.1], [0.385, 0.088], [0.28, 0.076], [0.18, 0.062]]:
		var k := _spot(skin, spec[0])
		var up: Vector3 = k.w
		_spike(s, _round(k, PI * 0.5, -0.008), up, up.cross(X).normalized(), spec[1])


## The flame at the tail's tip, four layers (see FLAME_CODE): each a teardrop with a
## swaying point and tongues licking up round it.
static func _flame(s: MountSculpt) -> void:
	# [colour, half width, height, tongues, their reach, turn]
	const LAYERS := [
		[FIRE_RED, 0.225, 0.84, 6, 1.0, 0.0],
		[FIRE_ORANGE, 0.18, 0.66, 5, 0.8, 0.3],
		[FIRE_YELLOW, 0.13, 0.47, 4, 0.56, 0.1],
		[FIRE_CORE, 0.075, 0.28, 0, 0.0, 0.0],
	]
	for l in LAYERS.size():
		var layer: Array = LAYERS[l]
		var tone := Color(layer[0], float(l) / (LAYERS.size() - 1))
		var wide: float = layer[1]
		var tall: float = layer[2]
		var path := []
		var radii := []
		for i in 13:
			var h := float(i) / 12.0
			path.append(Vector3(sin(h * PI * 1.6) * 0.06, -0.04 + tall * h, -0.05 * h + sin(h * PI * 1.3) * 0.06))
			radii.append(Vector2.ONE * wide * pow(sin(PI * pow(h, 0.55)), 0.85) * (1.0 - h * 0.25))
		_tube(s, path, radii, [tone], 12, X)
		var count: int = layer[3]
		for f in count:
			var a := TAU * (float(f) + float(layer[5])) / count
			var out := Vector3(cos(a), 0, sin(a))
			var reach := float(layer[4]) * (1.0 if f % 2 == 0 else 0.72)
			path = []
			radii = []
			for i in 8:
				var h := float(i) / 7.0
				path.append(out * wide * (0.3 + 0.95 * sin(h * PI * 0.6)) + Y * (0.03 + 0.5 * reach * h) + out.cross(Y) * 0.07 * h * h)
				radii.append(Vector2.ONE * 0.42 * wide * pow(1.0 - h, 0.7) * (0.6 + 0.4 * smoothstep(0.0, 0.3, h)))
			_tube(s, path, radii, [tone], 6, out)
