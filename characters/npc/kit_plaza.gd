extends RefCounted
## The dressing room of the plaza's and the lore's villagers (elder, healer, storage, reward,
## guide, pet, scholar, celestial_sage): soft hats, beards, spectacles, books and the hold
## of a hand, on top of the regalia kits. b is StarGearArt's builder, colours GearFinish's.
## Lengths are the chibi skeleton's (the hero is about 1 tall), frames ChibiGear's: x the
## villager's left, y up, z the front. These clothes are cut to the bodies as they are, so
## the regalia's SlimFit is not wanted: every part begins with [method cut_to_body].

const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const I := Basis.IDENTITY

## Where the world's up and front lie in a hand's frame while a clip plays, by gender:
## [right up, right front, left up, left front].
const HOLDS := {
	"Idle": [
		[Vector3(0.98, -0.15, 0.11), Vector3(-0.13, -0.18, 0.98), Vector3(-0.99, -0.14, 0.01), Vector3(0.04, -0.26, 0.96)],
		[Vector3(0.93, -0.35, -0.07), Vector3(0.02, -0.13, 0.99), Vector3(-0.92, -0.38, -0.04), Vector3(0.05, -0.24, 0.97)]],
	"Unarmed_Idle": [
		[Vector3(-0.23, 0.18, 0.96), Vector3(-0.94, 0.2, -0.27), Vector3(0.55, 0.19, 0.82), Vector3(0.82, 0.08, -0.57)],
		[Vector3(0.0, 0.24, 0.97), Vector3(-0.92, 0.39, -0.1), Vector3(0.44, 0.32, 0.84), Vector3(0.81, 0.27, -0.53)]],
	"2H_Melee_Idle": [
		[Vector3(0.83, 0.16, 0.53), Vector3(-0.45, 0.75, 0.49), Vector3(-0.07, -0.74, 0.66), Vector3(0.81, 0.35, 0.47)],
		[Vector3(0.94, -0.01, 0.35), Vector3(-0.19, 0.83, 0.52), Vector3(0.08, -0.74, 0.67), Vector3(0.68, 0.54, 0.5)]],
	"Chibi_Wave": [
		[Vector3(-0.04, 0.99, 0.13), Vector3(0.0, -0.13, 0.99), Vector3(0.42, -0.82, 0.38), Vector3(-0.89, -0.46, 0.0)],
		[Vector3(-0.04, 0.99, 0.13), Vector3(0.0, -0.13, 0.99), Vector3(0.35, -0.85, 0.39), Vector3(-0.92, -0.38, 0.0)]]}


## Clothes that are drawn at their true size: nothing takes them in.
static func cut_to_body(b: Dictionary) -> void:
	b.erase("worn")


## The world's own axes (x the villager's left, y up, z the front) in the frame of a hand
## while [param clip] plays: what is drawn with them stands upright in the fist.
static func upright(clip: String, gender: int, left := false) -> Basis:
	var q: Array = HOLDS[clip][gender]
	var y: Vector3 = (q[2 if left else 0] as Vector3).normalized()
	var z: Vector3 = q[3 if left else 1]
	z = (z - y * z.dot(y)).normalized()
	return Basis(y.cross(z).normalized(), y, z)


## The middle of the closed fist in its hand's frame.
static func fist(left := false) -> Vector3:
	return Vector3(0.034 if left else -0.034, -0.01, 0.0)


## The way of the upper arm: its frame's basis turned so that -y runs down the arm.
static func arm(side: float, out := 0.48) -> Basis:
	return Basis(Vector3.BACK, side * out)


# --- Cloth ---------------------------------------------------------------------------------

## court_kit's robe with a lining that keeps the cloth's own folds (the same cut, [param o]'s
## "inset" closer in): it never shows through where the cloth falls full. The cloth is seen
## from both sides, so only what opens to the eye needs one.
static func robe(b: Dictionary, at: Vector3, basis: Basis, rows: Array, ramp: Array, o := {}) -> void:
	var outer := o.duplicate()
	outer.erase("lining")
	C.robe(b, at, basis, rows, ramp, outer)
	if o.get("lining") is Color:
		var gap: float = o.get("inset", 0.005)
		var inner := outer.duplicate()
		for key in ["trim", "line", "side", "band"]:
			inner.erase(key)
		var tight := rows.map(func(q: Vector4) -> Vector4: return Vector4(q.x, q.y - gap, q.z - gap, q.w))
		C.robe(b, at, basis, tight, [(o.lining as Color).darkened(0.25), o.lining], inner)


## A soft hat's body, one skin round a line of rings: [param rings] of [middle, radius, lean
## (radians to the villager's left), colour, creases]. [param squash]: its depth to its width.
static func soft_hat(b: Dictionary, at: Vector3, basis: Basis, rings: Array, n := 20, squash := 0.96) -> void:
	var pts := []
	var cols := []
	var outs := []
	for i in rings.size():
		var ring: Array = rings[i]
		var lean := basis * Basis(Vector3.BACK, -float(ring[2]))
		var crease: float = ring[4] if ring.size() > 4 else 0.0
		var line := []
		var tint := []
		var out := []
		for k in n + 1:
			var a := TAU * k / n
			var fold := sin(a * 3.0 + i * 1.3)
			var d := lean * Vector3(sin(a), 0, cos(a) * squash)
			line.append(at + basis * (ring[0] as Vector3) + d * float(ring[1]) * (1.0 + crease * fold))
			tint.append((ring[3] as Color).darkened(clampf(-fold * crease * 1.6, 0.0, 0.3)))
			out.append(d + basis.y * 0.35)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	R.weave(b, pts, cols, outs, true)


## A leaf with a gold vein, growing up the basis' +y, seen from both sides.
static func leaf(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, ramp: Array, vein: Color, lean := 0.0, sway := 0.0) -> void:
	C.petal(b, at, basis, h, w, "leaf", ramp, null, {"both": true, "back": (ramp[-1] as Color).darkened(0.12), "rows": 4, "bulge": 0.16, "lean": lean, "sway": sway})
	K.piping(b, [at + basis * Vector3(0, h * 0.06, w * 0.12), at + basis * Vector3(sway * 0.25, h * 0.5, w * 0.19 + lean * 0.25), at + basis * Vector3(sway * 0.8, h * 0.9, w * 0.08 + lean * 0.81)], w * 0.045, vein, 3)


# --- Heads ---------------------------------------------------------------------------------

## A beard in one combed skin, from the jaw down (the head's frame). [param rows] from the
## cheeks to the tip: [y in the middle, how much higher at the sides, half width, z in the
## middle, how far back its sides lie]. [param teeth]: the locks it ends in, [param cut]
## how deep they part.
static func beard(b: Dictionary, rows: Array, hair: Color, shade: Color, teeth := 5, cut := 0.03, n := 20, comb := 0.006, sway := 0.0) -> void:
	var pts := []
	var cols := []
	var last := rows.size() - 1
	for i in rows.size():
		var q: Array = rows[i]
		var u := float(i) / last
		var line := []
		var tint := []
		for j in n + 1:
			var x := float(j) / n * 2.0 - 1.0
			var lock := absf(sin((x * 0.5 + 0.5) * PI * teeth))
			var deep := (1.0 - lock) * (0.25 + 0.75 * u)
			line.append(Vector3(x * float(q[2]) + sway * u * u, float(q[0]) + float(q[1]) * x * x + cut * (1.0 - lock) * u * u, float(q[3]) - float(q[4]) * x * x - comb * deep))
			tint.append(hair.lerp(shade, clampf(deep * 0.85 + 0.12 * absf(x), 0.0, 1.0)))
		pts.append(line)
		cols.append(tint)
	R.weave(b, pts, cols, Vector3.BACK)


## A tapering lock along [param points]: moustaches, bushy brows, curls.
static func tress(b: Dictionary, points: Array, thick: Array, hair: Color, tip: Color, steps := 3, sides := 6) -> void:
	var path := Tailor.curve(points, steps)
	var radii := []
	for i in path.size():
		var f := float(i) / (path.size() - 1) * (thick.size() - 1)
		var k := mini(int(f), thick.size() - 2)
		radii.append(lerpf(thick[k], thick[k + 1], f - k))
	R.tube(b, path, radii, [hair, hair, tip], sides)


## Round spectacles before the eyes (the head's frame): [param y] the eyes' height, [param x]
## half the way between them, [param z] how far out, [param r] a glass's radius.
static func glasses(b: Dictionary, y: float, x: float, z: float, r: float, thick: float, rim: Color, turn := 0.16, ear := Vector3(0.15, 0.085, 0.02)) -> void:
	for s: float in [-1.0, 1.0]:
		var face := Basis(Vector3.UP, s * turn)
		var hub := Vector3(s * x, y, z)
		C.hoop(b, hub, face, r, thick, rim, 0.0, 360.0, 14)
		K.piping(b, [hub + face * Vector3(s * r, r * 0.15, 0), Vector3(s * (x + r) * 1.08, y + r * 0.15, z * 0.72), Vector3(s * ear.x, ear.y, ear.z)], thick, rim, 3)
	K.piping(b, [Vector3(-x + r * 0.96, y + r * 0.2, z + 0.004), Vector3(0, y + r * 0.42, z + 0.008), Vector3(x - r * 0.96, y + r * 0.2, z + 0.004)], thick, rim, 3)


# --- What they carry -----------------------------------------------------------------------

## An open book lying before the reader, its pages to the basis' +y, their heads to -z:
## [param w] a page's width, [param h] its height.
static func open_book(b: Dictionary, at: Vector3, basis: Basis, w: float, h: float, cover: Color, trim: Color, page: Color, ink: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var tilt := basis * Basis(Vector3.BACK, s * 0.2)
		# The boards, the block of pages, and the top page rolling over from the spine.
		C.tablet(b, at + tilt * Vector3(s * w * 0.52, -0.002, 0), tilt * Basis(Vector3.RIGHT, PI * 0.5), w * 1.08, h * 1.1, 0.006, [[0.0, 0.0, trim], [0.005, 0.004, cover]])
		var pts := []
		var cols := []
		for i in 5:
			var u := i / 4.0
			var y := 0.016 * sin(PI * minf(0.28 + u * 0.8, 1.0)) + 0.004
			pts.append([at + tilt * Vector3(s * w * u, y, -h * 0.5), at + tilt * Vector3(s * w * u, y, h * 0.5)])
			cols.append([page.darkened(0.16 * (1.0 - u) * (1.0 - u)), page.darkened(0.16 * (1.0 - u) * (1.0 - u))])
		pts.append([at + tilt * Vector3(s * w, 0.0, -h * 0.5), at + tilt * Vector3(s * w, 0.0, h * 0.5)])
		cols.append([page.darkened(0.2), page.darkened(0.2)])
		C.sheet(b, pts, cols, basis.y)
		for k in 4:
			var z := h * (-0.3 + 0.19 * k)
			C.sheet(b, [[at + tilt * Vector3(s * w * 0.2, 0.0215, z), at + tilt * Vector3(s * w * 0.2, 0.0215, z + h * 0.05)], [at + tilt * Vector3(s * w * (0.86 if k < 3 else 0.6), 0.0125, z), at + tilt * Vector3(s * w * (0.86 if k < 3 else 0.6), 0.0125, z + h * 0.05)]], [[ink, ink], [ink, ink]], basis.y)


## A shut book: its front board to the basis' +z, its spine to -x; [param size] wide, high,
## thick.
static func book(b: Dictionary, at: Vector3, basis: Basis, size: Vector3, cover: Color, trim: Color, page: Color) -> void:
	var w := size.x
	var h := size.y
	var t := size.z * 0.5
	for f: float in [1.0, -1.0]:
		var face := basis if f > 0.0 else basis * Basis(Vector3.UP, PI)
		C.tablet(b, at + face * Vector3(0, 0, t), face, w, h, 0.008, [[-0.001, -0.006, trim], [0.0, 0.002, trim], [0.007, 0.003, trim.lightened(0.1)], [0.007, 0.001, cover]])
		for c: Vector2 in ([Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)] if f > 0.0 else []):
			C.plaque(b, at + face * Vector3(c.x * w * 0.49, c.y * h * 0.49, t + 0.002), face * Basis(Vector3.BACK, atan2(c.y, c.x) - PI * 0.25), C.corner_line(w * 0.2), trim, null, 0.002)
	# The pages on three sides, the round spine on the fourth.
	var x := w * 0.46
	var y := h * 0.46
	C.sheet(b, [[at + basis * Vector3(-x, y, t), at + basis * Vector3(-x, y, -t)], [at + basis * Vector3(x, y, t), at + basis * Vector3(x, y, -t)]], [[page, page], [page, page]], basis.y)
	C.sheet(b, [[at + basis * Vector3(x, y, t), at + basis * Vector3(x, y, -t)], [at + basis * Vector3(x, -y, t), at + basis * Vector3(x, -y, -t)]], [[page, page.darkened(0.1)], [page, page.darkened(0.1)]], basis.x)
	C.sheet(b, [[at + basis * Vector3(-x, -y, t), at + basis * Vector3(-x, -y, -t)], [at + basis * Vector3(x, -y, t), at + basis * Vector3(x, -y, -t)]], [[page.darkened(0.2), page.darkened(0.2)], [page.darkened(0.2), page.darkened(0.2)]], -basis.y)
	var back := []
	var dye := []
	for k in 5:
		var a := PI * k / 4.0
		var d := basis * Vector3(-w * 0.5 - sin(a) * t * 0.6, 0, cos(a) * t * 1.05)
		back.append([at + d + basis.y * h * 0.5, at + d - basis.y * h * 0.5])
		dye.append([cover.darkened(0.1), cover.darkened(0.1)])
	C.sheet(b, back, dye, -basis.x)


## A paper scroll, rolled, along the basis' y: its ends show the turns of the paper.
static func rolled(b: Dictionary, at: Vector3, basis: Basis, long: float, r: float, paper: Color, band: Color) -> void:
	var h := long * 0.5
	R.lathe(b, at, basis, [[h - 0.004, 0.0, paper.darkened(0.35)], [h - 0.004, r * 0.45, paper.darkened(0.35)], [h, r * 0.5, paper.lightened(0.05)], [h, r, paper], [h * 0.2, r * 0.94, paper], [h * 0.2, r * 1.06, band], [-h * 0.2, r * 1.06, band], [-h * 0.2, r * 0.94, paper], [-h, r, paper.darkened(0.06)], [-h, 0.0, paper.darkened(0.25)]], 9)
