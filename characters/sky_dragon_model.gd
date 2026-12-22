class_name SkyDragonModel
extends RefCounted
## มังกรฟ้าเทพ's body (MountVisual.build): a young jade dragon gliding over little clouds.
## The long body is CelestialDragon's "mount" mesh, laid on its spline and rippled by the
## isle dragons' vertex shader. The head and the four paws are sculpted here as rigid
## pieces, so that the dragon can look round, blink and paddle; they wear the same shader
## on a straight spline (skin()), so their paint is the body's own. The saddle and the
## clouds are MountSculpt's usual paint. Faces +Z; the numbers are world metres.

## Mesh metres of the spline's dragon to world metres, and how high it floats.
const SCALE := 0.44
const FLOAT := 0.5
## Where along the body the head turns (mesh metres behind the nose).
const HEAD_S := 2.07

# Skin (the shader brightens its paint by a tenth and more, so these are a little deep).
const JADE := Color("36d49a")
const JADE_HI := Color("52dca8")
const JADE_LOW := Color("22b896")
const MINT := Color("9ae6c6")
const CREAM := Color("fbeccb")
const PEARL := Color("e2ebe6")
const TIP := Color("58d2c4")
const GOLD := Color("eab53c")
const GOLD_HI := Color("ffe08a")
const GOLD_LOW := Color("c27a1c")
const PINK := Color("ff9db4")
const INK := Color("0d4a46")
# Eyes: sapphire, lit from below.
const LASH := Color("14243c")
const IRIS := Color("1c4fa8")
const IRIS_LOW := Color("6ff2f2")
# Saddle: deep teal, cream and gold.
const TEAL := Color("12707c")
const TEAL_HI := Color("1d8f96")
const TEAL_LOW := Color("0b4c5c")
const LEATHER := Color("cdb084")
const LEATHER_LOW := Color("a98c62")
const S_GOLD := Color("d9982a")
const S_GOLD_HI := Color("e2ae50")
const S_GOLD_LOW := Color("a5641b")

## Up and down the muzzle from the head's centre line (rad).
const MUZZLE := -0.27
## Half the smile's width (rad).
const SMILE := 0.4
const SEAT_Z := -1.01

static var _skin: ShaderMaterial


static func build(v: MountVisual) -> void:
	var dragon := CelestialDragon.body("mount")
	dragon.scale = Vector3.ONE * SCALE
	dragon.position.y = FLOAT
	dragon.set_meta("unmerged", true)
	v.body.add_child(dragon)
	v._dragon = dragon.material_override as ShaderMaterial
	# The head, on the end of the neck.
	v.head = MeshKit.pivot(v.body, "Head", spine(HEAD_S) + Vector3(0, 0.07, 0.02))
	_skinned(v, v.head, "sky_dragon/head", _head)
	var open := v.sculpt(v.head, "sky_dragon/eyes", _eyes, true)
	var shut := v.sculpt(v.head, "sky_dragon/eyes_shut", _eyes_shut, true)
	v.blinks(open, shut)
	for side: float in [-1.0, 1.0]:
		var root := MeshKit.pivot(v.head, "WhiskerRoot", point(0.45 * side, -0.21, -0.02))
		var whisker := _skinned(v, root, "sky_dragon/whisker", _whisker, true)
		whisker.scale.x *= side
		v._sway.append([root, 1.4 + side, 1.3])
	# Paws paddle gently; they hang on the body (which bobs), not on the ground.
	for spec: Array in [[CelestialDragon.MOUNT_LEGS[0], 1.0, 0.0], [CelestialDragon.MOUNT_LEGS[0], -1.0, 0.7], [CelestialDragon.MOUNT_LEGS[1], 1.0, PI], [CelestialDragon.MOUNT_LEGS[1], -1.0, PI + 0.7]]:
		var s := float(spec[0])
		var side := float(spec[1])
		var r := CelestialDragon.mount_girth(s) * SCALE
		var leg := MeshKit.pivot(v.body, "Leg%d" % v.legs.size(), spine(s) + Vector3(side * r * 0.56, -r * 0.42, 0))
		v.legs.append(leg)
		v._leg_phase.append(float(spec[2]))
		v._leg_swing.append(0.32)
		var front := s < 7.0
		var limb := _skinned(v, leg, "sky_dragon/leg_front" if front else "sky_dragon/leg_hind", _leg.bind(front))
		limb.scale.x *= side
	v.sculpt(v.body, "sky_dragon/saddle", _saddle)
	v.seat = MeshKit.pivot(v.body, "Seat", back_at(SEAT_Z, 90.0, 1.0) + Vector3(0, 0.02, 0))
	v.sculpt(v, "sky_dragon/clouds", _clouds, true)


## The body's paint for a rigid piece: the dragon shader laid on a straight spline, so a
## mesh comes out where it was sculpted (mirrored in x, which _skinned turns back).
static func skin() -> ShaderMaterial:
	if _skin == null:
		_skin = CelestialDragon.material("mount")
		var pts := PackedVector3Array()
		for i in CelestialDragon.MAX_PTS:
			pts.append(Vector3(0, 0, 17.5 - 0.5 * float(i)))
		_skin.set_shader_parameter("pts", pts)
		_skin.set_shader_parameter("count", CelestialDragon.MAX_PTS)
		_skin.set_shader_parameter("spacing", 0.5)
		_skin.set_shader_parameter("head", 17.5)
		_skin.set_shader_parameter("wave_amp", 0.0)
	return _skin


static func _skinned(v: MountVisual, parent: Node3D, key: String, draw: Callable, detail := false) -> MeshInstance3D:
	var mi := v.sculpt(parent, key, draw, false, detail)
	mi.material_override = skin()
	mi.scale.x = -1.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## The body's centre line `s` mesh metres behind the nose, in the mount's space.
static func spine(s: float) -> Vector3:
	var pose := CelestialDragon.pose("mount")
	var pts: PackedVector3Array = pose.pts
	var at := clampf((float(pose.head) - s) / float(pose.spacing), 0.0, float(int(pose.count) - 1))
	var i := mini(int(at), int(pose.count) - 2)
	return pts[i].lerp(pts[i + 1], at - float(i)) * SCALE + Vector3.UP * FLOAT


## The body's ring near `z` on the back: [centre, its up, its radius], square to the spline
## as the shader lays it.
static func ring(z: float) -> Array:
	var s := float(CelestialDragon.pose("mount").seat_s) + (SEAT_Z - z) / SCALE
	var along := (spine(s - 0.3) - spine(s + 0.3)).normalized()
	return [spine(s), along.cross(Vector3.RIGHT).normalized(), CelestialDragon.mount_girth(s) * SCALE]


## A point over the back near `z`, `deg` round it (90 the spine, 0 the left flank), `k` of
## the girth out (`high`: another `k` for the way up).
static func back_at(z: float, deg: float, k: float, high := 0.0) -> Vector3:
	var at := ring(z)
	var a := deg_to_rad(deg)
	return (at[0] as Vector3) + (Vector3.RIGHT * cos(a) * k + (at[1] as Vector3) * sin(a) * (high if high > 0.0 else k)) * float(at[2])


# ---------------------------------------------------------------------------
# The head: one skin, a ball pushed out into a muzzle and cheeks
# ---------------------------------------------------------------------------

## The way out of the head's centre at `az` (rad, + to the left) and `el` (rad, up).
static func dir(az: float, el: float) -> Vector3:
	return Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el))


## How far out the skin lies along `d`.
static func reach(d: Vector3) -> float:
	var ax := absf(d.x)
	var high := 0.47 if d.y > 0.0 else 0.42
	var r := 1.0 / sqrt(ax * ax / 0.26 + d.y * d.y / (high * high) + d.z * d.z / 0.2116)
	if d.z > 0.0:
		# The muzzle: short, broad and round.
		var a := atan2(ax, d.z) / 0.57
		var e := (asin(clampf(d.y, -1.0, 1.0)) - MUZZLE) / 0.42
		var q := sqrt(a * a + e * e)
		if q < 1.0:
			r += 0.21 * (1.0 - smoothstep(0.1, 1.0, q))
	# Plump cheeks.
	return r + 0.045 * exp(-(1.0 - (ax * 0.72 - d.y * 0.38 + d.z * 0.58)) * 12.0)


static func point(az: float, el: float, lift := 0.0) -> Vector3:
	var d := dir(az, el)
	return d * (reach(d) + lift)


## The mouth's line at `az`: a gentle smile.
static func _mouth(az: float) -> float:
	var t := az / SMILE
	return -0.43 + 0.14 * t * t


static func _face_tone(d: Vector3) -> Color:
	var el := asin(clampf(d.y, -1.0, 1.0))
	var az := absf(atan2(d.x, d.z))
	# Jade above, paler on the brow and the bridge of the nose.
	var tone := JADE_LOW.lerp(JADE, smoothstep(-0.5, 0.1, el)).lerp(JADE_HI, smoothstep(0.4, 1.1, el) * 0.7)
	var snout := (1.0 - smoothstep(0.1, 0.62, az)) * (1.0 - smoothstep(-0.3, 0.12, el))
	tone = tone.lerp(MINT, snout * 0.75)
	# Cream under the mouth and the jaw.
	var line := _mouth(az) if az < SMILE else lerpf(-0.29, -0.62, smoothstep(SMILE, 1.0, az))
	var soft := lerpf(0.05, 0.13, smoothstep(SMILE, 1.0, az))
	return tone.lerp(CREAM, 1.0 - smoothstep(line - soft, line + soft, el))


## A closed skin over reach(), its rows gathered at the muzzle.
static func _skull(s: MountSculpt, rows := 25, sides := 32) -> void:
	var pole := dir(0.0, MUZZLE + 0.07)
	var up := pole.cross(Vector3.RIGHT)
	var base := s.verts.size()
	var n := sides + 1
	for i in rows + 1:
		var th := PI * pow(float(i) / float(rows), 1.25)
		for j in n:
			var a := TAU * float(j) / float(sides)
			var d := (pole * cos(th) + (Vector3.RIGHT * cos(a) + up * sin(a)) * sin(th)).normalized()
			s.verts.append(d * reach(d))
			s.cols.append(_face_tone(d))
	for i in rows + 1:
		for j in n:
			var p := s.verts[base + i * n + j]
			var ta := s.verts[base + i * n + (j + 1) % sides] - s.verts[base + i * n + (j - 1 + sides) % sides]
			var ts := s.verts[base + mini(i + 1, rows) * n + j] - s.verts[base + maxi(i - 1, 0) * n + j]
			var nn := ts.cross(ta)
			if i == 0 or i == rows:
				nn = p
			elif nn.dot(p) < 0.0:
				nn = -nn
			s.norms.append(nn.normalized())
	for i in rows:
		for j in sides:
			var a := base + i * n + j
			s.idx.append_array([a, a + n, a + 1, a + 1, a + n, a + n + 1])


## A patch lying on the skin (an iris, a blush): centred at `az`, `el`, half sizes `rx`,
## `ry` (rad), turned by `roll`, `lift` off the skin and `bulge` more at its middle.
## `fade`: its colour melts into the skin's towards the edge.
static func _patch(s: MountSculpt, az: float, el: float, rx: float, ry: float, lift: float, bulge: float, top: Color, low: Color, sides := 18, bands := 3, roll := 0.0, fade := false) -> void:
	var c := dir(az, el)
	var x := Vector3.UP.cross(c).normalized().rotated(c, roll)
	var y := c.cross(x)
	var base := s.verts.size()
	s.verts.append(c * (reach(c) + lift + bulge))
	s.norms.append(c)
	s.cols.append(top.lerp(low, 0.5))
	for b in range(1, bands + 1):
		var r := float(b) / float(bands)
		for j in sides:
			var a := TAU * float(j) / float(sides)
			var d := (c + x * cos(a) * rx * r + y * sin(a) * ry * r).normalized()
			s.verts.append(d * (reach(d) + lift + bulge * (1.0 - r * r)))
			s.norms.append(d)
			var tone := top.lerp(low, 0.5 - 0.5 * sin(a) * r)
			s.cols.append(tone.lerp(_face_tone(d), smoothstep(0.4, 1.0, r)) if fade else tone)
	for j in sides:
		s.idx.append_array([base, base + 1 + j, base + 1 + (j + 1) % sides])
	for b in bands - 1:
		for j in sides:
			var p := base + 1 + b * sides + j
			var q := base + 1 + b * sides + (j + 1) % sides
			s.idx.append_array([p, p + sides, q, q, p + sides, q + sides])


## A line drawn on the skin through [az, el] points, `radii` thick.
static func _stroke(s: MountSculpt, pts: Array, radii: Array, col: Color, lift := 0.004, sides := 6) -> void:
	var path := []
	for p: Vector2 in pts:
		path.append(point(p.x, p.y, lift))
	s.tube(path, radii, [col], sides, dir((pts[pts.size() / 2] as Vector2).x, (pts[pts.size() / 2] as Vector2).y))


static func _head(s: MountSculpt) -> void:
	_skull(s)
	# The smile, a dimple at each corner.
	var line := []
	var thick := []
	for i in 15:
		var t := float(i) / 7.0 - 1.0
		line.append(Vector2(SMILE * t, _mouth(SMILE * t)))
		thick.append(Vector2.ONE * (0.004 + 0.007 * sqrt(maxf(1.0 - t * t * 0.9, 0.0))))
	_stroke(s, line, thick, INK)
	for side: float in [-1.0, 1.0]:
		# Nostrils, and a blush fading into each cheek.
		_patch(s, side * 0.15, -0.13, 0.03, 0.02, 0.003, 0.003, INK, INK, 10, 1, side * -0.5)
		_patch(s, side * 0.96, -0.26, 0.17, 0.12, 0.004, 0.004, PINK, PINK, 18, 3, 0.0, true)
		_ear(s, side)
		_antler(s, side)
		# A brow like a little pearl puff over each eye, raised in wonder.
		var brow := []
		var thick_brow := []
		for i in 7:
			var u := float(i) / 6.0
			brow.append(Vector2(side * (0.36 + 0.3 * u), 0.56 + 0.09 * sin(u * PI) - 0.05 * u))
			thick_brow.append(Vector2(0.03, 0.026) * (sin(PI * (0.12 + 0.8 * u)) + 0.02))
		_stroke(s, brow, thick_brow, PEARL, 0.006, 8)
	_mane(s)


## A leaf of an ear, pink inside, held out and a little back.
static func _ear(s: MountSculpt, side: float) -> void:
	var from := point(side * 1.35, 0.3, -0.06)
	var along := Vector3(side * 0.82, 0.48, -0.4).normalized()
	var face := Vector3(side * 0.25, 0.1, 1.0)
	face = (face - along * face.dot(along)).normalized()
	var across := face.cross(along).normalized()
	for inner in [false, true]:
		var rings := []
		for i in 11:
			var h := float(i) / 10.0
			var wide := 0.112 * pow(sin(PI * clampf(0.12 + 0.88 * pow(h, 0.8), 0.0, 1.0)), 0.8) + 0.002
			var c := from + along * 0.5 * h + Vector3.UP * (0.07 * sin(h * PI) - 0.05 * h * h)
			if inner:
				c += face * 0.024
				wide *= 0.62
				rings.append({"c": c, "u": across * wide, "w": face * 0.014 * sin(PI * clampf(h * 1.1, 0.05, 1.0)), "col": Color("f59db0").lerp(Color("ffc9d2"), h)})
			else:
				rings.append({"c": c, "u": across * wide, "w": face * (0.028 * sin(PI * (0.15 + 0.82 * h)) + 0.001), "top": JADE_HI, "mid": JADE, "low": JADE_LOW})
		s.loft(rings, 8)


## A smooth gold antler sweeping up and back, two round-tipped tines.
static func _antler(s: MountSculpt, side: float) -> void:
	var root := point(side * 0.95, 0.92, -0.05)
	var elbow := root + Vector3(side * 0.22, 0.14, -0.04)
	var end := root + Vector3(side * 0.23, 0.36, -0.26)
	_beam(s, root, elbow, end, 0.058, 0.032, 11)
	var fork := root.lerp(elbow, 0.38).lerp(elbow.lerp(end, 0.38), 0.38)
	_beam(s, fork, fork + Vector3(side * 0.02, 0.09, 0.07), fork + Vector3(side * 0.01, 0.19, 0.06), 0.042, 0.028, 6)
	var second := root.lerp(elbow, 0.62).lerp(elbow.lerp(end, 0.62), 0.62)
	_beam(s, second, second + Vector3(side * 0.09, 0.02, 0.0), second + Vector3(side * 0.13, 0.13, -0.02), 0.037, 0.025, 6)


static func _beam(s: MountSculpt, a: Vector3, m: Vector3, c: Vector3, r0: float, r1: float, steps: int) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in steps + 1:
		var u := float(i) / float(steps)
		path.append(a.lerp(m, u).lerp(m.lerp(c, u), u))
		radii.append(Vector2.ONE * lerpf(r0, r1, u))
		tones.append(GOLD_LOW.lerp(GOLD, smoothstep(0.0, 0.45, u)).lerp(GOLD_HI, smoothstep(0.55, 1.0, u)))
	# A round end.
	var t := (c - m).normalized()
	for k: Array in [[0.55, 0.84], [0.88, 0.48], [1.0, 0.06]]:
		path.append(c + t * r1 * float(k[0]))
		radii.append(Vector2.ONE * r1 * float(k[1]))
		tones.append(GOLD_HI)
	s.tube(path, radii, tones, 7, Vector3(0.3, 0.1, 1.0).normalized())


## The mane: three rows of fluffy pearl locks round the back of the head, the front row
## a ruff that frames the cheeks, and a forelock curling back between the antlers.
static func _mane(s: MountSculpt) -> void:
	for row in 3:
		var count: int = [13, 9, 7][row]
		var th: float = [1.7, 2.0, 2.4][row]
		for k in count:
			var a := lerpf(-0.7, PI + 0.7, float(k) / float(count - 1))
			var out := Vector3(cos(a), sin(a), 0)
			var d := (out * sin(th) + Vector3.BACK * cos(th)).normalized()
			var big := 1.0 - 0.16 * float((k + row) % 2)
			# The locks under the chin stay short.
			big *= lerpf(0.7, 1.0, smoothstep(-0.6, 0.2, out.y))
			var way := out * (1.0 - 0.15 * float(row)) + Vector3(0, 0, -0.3 - 0.2 * float(row))
			CelestialDragon.lock(s, d * reach(d) * 0.88, way, out * -1.45 + Vector3(0, -0.4, -0.95), out * 0.85 + Vector3(0, 0.12, 0.05), 0.46 * big, Vector2(0.08, [0.125, 0.15, 0.17][row]) * big, PEARL, TIP, out.cross(Vector3.BACK))
	for k in 3:
		var x := 0.075 * float(k - 1)
		CelestialDragon.lock(s, point(x * 2.0, 1.0, -0.05), Vector3(x * 1.6, 1.0, 0.5), Vector3(x * 1.8, -0.5, -1.3), Vector3(0, 0.1, 0.1), 0.36 if k == 1 else 0.27, Vector2(0.065, 0.075), PEARL, TIP, Vector3.RIGHT)


## A long whisker (the left one, from its root): out, down and up again like a brush stroke.
static func _whisker(s: MountSculpt) -> void:
	var path := []
	var radii := []
	var tones := []
	for i in 17:
		var u := float(i) / 16.0
		path.append(Vector3(0.62 * sin(u * 1.75), -0.17 * sin(u * 3.6) + 0.16 * u * u * u, -0.46 * u * u + 0.05 * sin(u * PI)))
		radii.append(Vector2.ONE * (0.021 * pow(1.0 - u, 0.7) + 0.0035))
		tones.append(GOLD.lerp(GOLD_HI, u))
	s.tube(path, radii, tones, 7, Vector3(0.2, 1.0, 0.3).normalized())


## Where the left eye sits (azimuth, elevation).
const EYE := Vector2(0.62, 0.07)


static func _eyes(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var az := EYE.x * side
		var el := EYE.y
		_patch(s, az, el, 0.265, 0.345, 0.004, 0.02, LASH, LASH.lerp(IRIS, 0.35), 26, 3)
		_patch(s, az, el - 0.018, 0.228, 0.3, 0.01, 0.022, IRIS.darkened(0.5), IRIS_LOW, 26, 4)
		_patch(s, az, el + 0.015, 0.115, 0.165, 0.018, 0.02, LASH, IRIS.darkened(0.3), 18, 2)
		# A bright crescent of light low in the iris, then the two highlights and a spark.
		_patch(s, az, el - 0.2, 0.13, 0.06, 0.022, 0.012, Color("a5fff4"), Color("eafffb"), 14, 2)
		_patch(s, az + 0.085, el + 0.14, 0.088, 0.105, 0.036, 0.008, Color.WHITE, Color.WHITE, 16, 2)
		_patch(s, az - 0.1, el - 0.1, 0.042, 0.048, 0.036, 0.006, Color.WHITE, Color.WHITE, 12, 1)
		_patch(s, az - 0.09, el + 0.19, 0.022, 0.026, 0.036, 0.004, Color("d9fbff"), Color("d9fbff"), 8, 1)
		# The upper lid's line, thicker outside, and three lashes.
		var lid := []
		var thick := []
		for i in 11:
			var t := float(i) / 10.0
			var a := lerpf(2.55, 0.25, t)
			lid.append(Vector2(az + side * 0.275 * cos(a) / cos(el), el + 0.352 * sin(a)))
			thick.append(Vector2.ONE * (0.004 + 0.012 * sin(PI * pow(t, 0.8) * 0.9)))
		_stroke(s, lid, thick, LASH, 0.008)
		for k in 3:
			var a := 0.95 - 0.36 * float(k)
			var c := Vector2(az + side * 0.27 * cos(a), el + 0.345 * sin(a))
			var out := Vector2(side * cos(a * 0.8), sin(a * 0.8) + 0.25)
			var tip := 0.15 - 0.02 * float(k)
			s.tube([point(c.x, c.y, 0.006), point(c.x + out.x * tip * 0.5, c.y + out.y * tip * 0.42, 0.016), point(c.x + out.x * tip, c.y + out.y * tip, 0.035)], [Vector2(0.015, 0.012), Vector2(0.011, 0.009), Vector2(0.001, 0.001)], [LASH], 6, dir(az, el))


## The eyes shut for a blink: two happy arcs with their lashes.
static func _eyes_shut(s: MountSculpt) -> void:
	for side: float in [-1.0, 1.0]:
		var arc := []
		var thick := []
		for i in 13:
			var t := float(i) / 6.0 - 1.0
			arc.append(Vector2(EYE.x * side + 0.25 * t, EYE.y + 0.05 - 0.16 * t * t))
			thick.append(Vector2.ONE * (0.004 + 0.013 * sqrt(maxf(1.0 - t * t * 0.9, 0.0))))
		_stroke(s, arc, thick, LASH, 0.008)
		for k in 2:
			var c := Vector2(EYE.x * side + side * (0.2 - 0.07 * float(k)), EYE.y - 0.05 + 0.05 * float(k))
			s.tube([point(c.x, c.y, 0.006), point(c.x + side * 0.12, c.y - 0.02 + 0.05 * float(k), 0.03)], [Vector2(0.012, 0.01), Vector2(0.001, 0.001)], [LASH], 6, dir(EYE.x * side, EYE.y))


# ---------------------------------------------------------------------------
# Paws
# ---------------------------------------------------------------------------

## A chubby leg (the left one) from its hip: a round thigh whose top sits inside the body,
## a soft ankle, a puff of pearl fur behind it, and a plump paw with three pearl claws. The
## front paws reach ahead, the hind ones trail.
static func _leg(s: MountSculpt, front: bool) -> void:
	var ahead := 0.13 if front else -0.1
	var keys := [[0.0, -0.06, 0.0, 0.01], [0.03, -0.04, 0.0, 0.09], [0.1, -0.01, 0.0, 0.16], [0.2, 0.03, 0.0, 0.198], [0.34, 0.06, -0.02, 0.18], [0.48, 0.085, 0.3, 0.135], [0.58, 0.09, 0.8, 0.12], [0.64, 0.09, 1.0, 0.09]]
	var path := []
	var radii := []
	var tones := []
	for i in 11:
		var k := MountSculpt.sample(keys, 0.64 * pow(float(i) / 10.0, 1.2))
		path.append(Vector3(float(k[1]), 0.12 - float(k[0]), float(k[2]) * ahead))
		radii.append(Vector2(float(k[3]) * 1.06, float(k[3])))
		tones.append(JADE.lerp(JADE_HI, float(i) / 10.0))
	s.tube(path, radii, tones, 12)
	var foot := Vector3(0.095, -0.5, ahead + 0.05)
	s.blob(foot, Vector3.RIGHT * 0.15, Vector3.UP * 0.105, Vector3.BACK * 0.185, JADE_HI, MINT, 12, 6)
	for k in 3:
		var x := 0.085 * float(k - 1)
		var toe := foot + Vector3(x, -0.022, 0.135 - 0.03 * absf(float(k - 1)))
		s.blob(toe, Vector3.RIGHT * 0.056, Vector3.UP * 0.062, Vector3.BACK * 0.07, MINT, MINT.lerp(PEARL, 0.5), 7, 4)
		s.tuft(toe + Vector3(0, -0.004, 0.045), Vector3(0, -0.1, 1.0), Vector3(0, -0.45, 0), 0.075, Vector2(0.026, 0.026), PEARL, Color("fffaf0"), Vector3.RIGHT, 3, 5)
	# The puff: two locks flying back from the ankle.
	for k in 2:
		var x := 0.09 * (float(k) - 0.4)
		CelestialDragon.lock(s, Vector3(0.085 + x, -0.3 - 0.03 * float(k), ahead * 0.3 - 0.07), Vector3(x * 1.5, -0.25, -0.85), Vector3(x, 0.75, 0.05), Vector3(0, 0.1, 0.15), 0.27 - 0.05 * float(k), Vector2(0.05, 0.06), PEARL, TIP, Vector3.RIGHT)


# ---------------------------------------------------------------------------
# Saddle
# ---------------------------------------------------------------------------

## How far down the flank the cloth hangs at `t` (-1 its back edge, 1 its front): degrees
## from the spine, the corners rounded.
static func _hang(t: float) -> float:
	return 34.0 + 40.0 * pow(maxf(1.0 - pow(absf(t), 4.0), 0.0), 0.5)


const CLOTH_BACK := -1.7
const CLOTH_FRONT := -0.62


static func _cloth(t: float, across: float, k: float) -> Vector3:
	return back_at(lerpf(CLOTH_BACK, CLOTH_FRONT, t * 0.5 + 0.5), 90.0 - across * _hang(t), k)


static func _saddle(s: MountSculpt) -> void:
	# The cloth, draped on the back.
	var rows := 14
	var cells := 18
	var base := s.verts.size()
	for i in rows + 1:
		var t := float(i) / float(rows) * 2.0 - 1.0
		for j in cells + 1:
			var u := float(j) / float(cells) * 2.0 - 1.0
			var p := _cloth(t, u, 1.03)
			s.verts.append(p)
			var a := deg_to_rad(90.0 - u * _hang(t))
			s.norms.append(Vector3.RIGHT * cos(a) + (ring(lerpf(CLOTH_BACK, CLOTH_FRONT, t * 0.5 + 0.5))[1] as Vector3) * sin(a))
			s.cols.append(TEAL_HI.lerp(TEAL, smoothstep(0.0, 0.5, absf(u))).lerp(TEAL_LOW, smoothstep(0.5, 1.0, absf(u)) * 0.6))
	for i in rows:
		for j in cells:
			var a := base + i * (cells + 1) + j
			s.idx.append_array([a, a + cells + 1, a + 1, a + 1, a + cells + 1, a + cells + 2])
	# Its hem: a gold cord outside, a cream band inside.
	for band: Array in [[1.0, 1.035, 0.02, 0.016, S_GOLD], [0.87, 1.034, 0.026, 0.006, LEATHER]]:
		var loop := []
		var inset := float(band[0])
		for i in 33:
			var a := TAU * float(i) / 32.0
			# A rounded square in the cloth's own (t, across).
			var c := cos(a)
			var n := sin(a)
			var q := pow(pow(absf(c), 6.0) + pow(absf(n), 6.0), -1.0 / 6.0)
			loop.append(_cloth(clampf(c * q, -1.0, 1.0) * inset, clampf(n * q, -1.0, 1.0) * inset, float(band[1])))
		s.tube(loop, [Vector2(float(band[2]), float(band[3]))], [band[4]], 5, Vector3(0.05, 1.0, 0.02).normalized())
	# Clouds in gold thread: one on each flap, one behind the cantle.
	for side: float in [-1.0, 1.0]:
		_scroll(s, func(p: Vector2) -> Vector3: return back_at(-1.12 + p.x, 90.0 - side * (58.0 - p.y * 110.0), 1.04), 1.0)
	_scroll(s, func(p: Vector2) -> Vector3: return back_at(-1.52 + p.y, 90.0 + p.x * 120.0, 1.04), 0.95)
	# The seat: a padded cream cushion between a pommel and a cantle.
	var rings := []
	var rails := [[], []]
	for step: Array in [[-1.37, 0.97, 0.99], [-1.35, 1.08, 1.2], [-1.29, 1.1, 1.3], [-1.23, 1.1, 1.24], [-1.14, 1.09, 1.12], [-1.0, 1.09, 1.08], [-0.88, 1.09, 1.1], [-0.8, 1.09, 1.18], [-0.75, 1.07, 1.22], [-0.7, 0.97, 0.99]]:
		var z := float(step[0])
		var at := ring(z)
		rings.append({"c": at[0], "u": Vector3.RIGHT * float(at[2]) * float(step[1]), "w": (at[1] as Vector3) * float(at[2]) * float(step[2]), "top": LEATHER, "mid": LEATHER_LOW, "low": LEATHER_LOW})
		if float(step[2]) > 1.0:
			for k in 2:
				(rails[k] as Array).append(back_at(z, [46.0, 134.0][k], float(step[1]), float(step[2])))
	s.loft(rings, 14, deg_to_rad(46.0), deg_to_rad(134.0))
	# Gold piping along its sides and over the cantle and the pommel.
	for rail: Array in rails:
		s.tube(rail, [Vector2(0.017, 0.017)], [S_GOLD], 6, Vector3.UP)
	for step: Array in [[-1.3, 1.1, 1.31, 0.024], [-0.755, 1.075, 1.23, 0.02]]:
		var arc := []
		for i in 13:
			arc.append(back_at(float(step[0]), lerpf(45.0, 135.0, float(i) / 12.0), float(step[1]), float(step[2])))
		s.tube(arc, [Vector2.ONE * float(step[3])], [S_GOLD_HI], 7, Vector3.BACK)
	# The pommel's pearl in its gold cup.
	var knob := back_at(-0.74, 90.0, 1.23)
	s.blob(knob + Vector3(0, 0.012, 0), Vector3.RIGHT * 0.05, Vector3.UP * 0.026, Vector3.BACK * 0.05, S_GOLD_HI, S_GOLD, 10, 5)
	s.blob(knob + Vector3(0, 0.055, 0), Vector3.RIGHT * 0.045, Vector3.UP * 0.045, Vector3.BACK * 0.045, Color("dff6f2"), Color("9fdcd8"), 12, 7)
	# The girth, under the belly.
	rings = []
	for z: float in [-1.06, -0.96]:
		var at := ring(z)
		rings.append({"c": at[0], "u": Vector3.RIGHT * float(at[2]) * 1.035, "w": (at[1] as Vector3) * float(at[2]) * 1.06, "col": TEAL_LOW})
	s.loft(rings, 20, deg_to_rad(160.0), deg_to_rad(380.0))
	# Stirrup leathers lying on the flanks, a gold bow at the end of each.
	for side: float in [-1.0, 1.0]:
		# They run down and forward, to where the rider's boot rests.
		var strap := []
		for i in 8:
			var h := float(i) / 7.0
			strap.append(back_at(lerpf(-0.96, -0.74, h), 90.0 - side * lerpf(44.0, 82.0, h), 1.065))
		s.tube(strap, [Vector2(0.03, 0.012)], [LEATHER, LEATHER, LEATHER_LOW], 6, (back_at(-0.85, 90.0 - side * 63.0, 1.0) - back_at(-0.85, 90.0, 0.0)).normalized())
		s.blob(strap[3], Vector3.RIGHT * 0.02, Vector3.UP * 0.036, Vector3.BACK * 0.036, S_GOLD_HI, S_GOLD, 8, 4)
		var foot: Vector3 = strap[7]
		var bow := []
		for i in 13:
			var a := TAU * float(i) / 12.0
			bow.append(foot + Vector3(side * 0.012, -0.075 + cos(a) * 0.085, sin(a) * 0.08))
		s.tube(bow, [Vector2(0.014, 0.018)], [S_GOLD_HI, S_GOLD, S_GOLD, S_GOLD_LOW, S_GOLD, S_GOLD_HI, S_GOLD], 5, Vector3.RIGHT)


## An auspicious cloud in gold thread: two curls meeting over a rounded foot. `at` lays the
## pattern's (x, y), about 0.2 wide, on the cloth.
static func _scroll(s: MountSculpt, at: Callable, size: float) -> void:
	for side: float in [-1.0, 1.0]:
		var path := []
		var radii := []
		for i in 15:
			var u := float(i) / 14.0
			var a := lerpf(-1.9, 7.2, u)
			var r := lerpf(0.075, 0.012, pow(u, 0.8))
			path.append(at.call(Vector2(side * (0.07 + cos(a) * r), sin(a) * r) * size))
			radii.append(Vector2.ONE * lerpf(0.012, 0.008, u))
		s.tube(path, radii, [S_GOLD_HI, S_GOLD], 4, ((at.call(Vector2.ZERO) as Vector3) - spine(7.4)).normalized())


# ---------------------------------------------------------------------------
# Clouds
# ---------------------------------------------------------------------------

## The little clouds it rides, shaded by hand in the glowing paint: warm white tops, blue
## and lilac underneath, so they stay soft in any light.
static func _clouds(s: MountSculpt) -> void:
	for cloud: Array in [[Vector3(0.02, 0.2, 1.0), 0.8, 1.0], [Vector3(0.1, 0.2, -0.55), 1.0, -1.0], [Vector3(-0.1, 0.2, -2.25), 0.9, 1.0], [Vector3(0.05, 0.24, -3.75), 0.66, -1.0]]:
		var at: Vector3 = cloud[0]
		var size := float(cloud[1])
		var flip := float(cloud[2])
		for puff: Array in [[0.0, 0.05, 0.0, 0.3], [0.32, -0.01, 0.06, 0.225], [-0.31, 0.0, -0.05, 0.235], [0.12, -0.02, 0.24, 0.19], [-0.53, -0.05, 0.05, 0.145]]:
			var r := float(puff[3]) * size
			_puff(s, at + Vector3(float(puff[0]) * flip, float(puff[1]), float(puff[2])) * size, r, at.y - 0.12 * size)


## One round of a cloud, flat below `floor_y`.
static func _puff(s: MountSculpt, c: Vector3, r: float, floor_y: float) -> void:
	var rings := []
	for i in 6:
		var phi := PI * float(i) / 5.5
		var y := maxf(c.y + cos(phi) * r * 0.86, floor_y - 0.02 * sin(phi))
		var h := cos(phi)
		var tone := Color("9db6ea").lerp(Color("cfe0fa"), smoothstep(-0.8, 0.0, h)).lerp(Color("fffaf0"), smoothstep(0.0, 0.8, h))
		rings.append({"c": Vector3(c.x, y, c.z), "u": Vector3.RIGHT * r * maxf(sin(phi), 0.02), "w": Vector3.BACK * r * maxf(sin(phi), 0.02), "col": tone})
	s.loft(rings, 14)
