extends RefCounted
## What the market's and the guild quarter's folk are dressed with, on top of the court,
## robe and regal kits: clothes cut to the chibi body itself, sacks, scrolls, lanterns,
## books, braids and gloves, all in few triangles. b is StarGearArt's builder, colours are
## GearFinish's. Lengths are the bone frames' (1 is the hero's height).
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const I := Basis.IDENTITY
## How far the arms stand off the body, and what turns a frame's -y along the left one.
const ARM := 0.528

## The way the world stands in a hand's frame while a clip plays: [right, left]. What is
## drawn on it is upright and faces the way the villager does.
const HANDS := {
	"Chibi_Idle": [I, I],
	"Idle": [Basis(Vector3(-0.129, -0.973, -0.193), Vector3(0.982, -0.152, 0.109), Vector3(-0.135, -0.175, 0.975)), Basis(Vector3(-0.138, 0.954, 0.265), Vector3(-0.99, -0.144, 0.005), Vector3(0.043, -0.261, 0.964))],
	"2H_Melee_Idle": [Basis(Vector3(-0.314, -0.599, 0.736), Vector3(0.843, 0.18, 0.506), Vector3(-0.436, 0.78, 0.449)), Basis(Vector3(-0.543, 0.566, 0.62), Vector3(-0.053, -0.76, 0.647), Vector3(0.838, 0.319, 0.443))],
	"Unarmed_Idle": [Basis(Vector3(-0.239, -0.963, 0.122), Vector3(-0.231, 0.179, 0.956), Vector3(-0.943, 0.2, -0.265)), Basis(Vector3(-0.169, 0.979, -0.112), Vector3(0.545, 0.187, 0.817), Vector3(0.821, 0.077, -0.566))],
}

## Where the forearm runs from the hand, in the left hand's frame (the right's is its mirror).
const FOREARMS := {"Chibi_Idle": Vector3(-0.383, 0.922, -0.06), "Idle": Vector3(-0.88, -0.32, -0.36), "2H_Melee_Idle": Vector3(-0.92, -0.37, 0.1), "Unarmed_Idle": Vector3(-0.93, -0.3, 0.2)}


## Draws a worn piece as it is cut: these clothes are made to measure, SlimFit has nothing
## to take in.
static func fitted(b: Dictionary) -> void:
	b.erase("worn")


static func hand(clip: String, side: float) -> Basis:
	return (HANDS[clip][0 if side < 0.0 else 1] as Basis).orthonormalized()


static func forearm(clip: String, side: float) -> Vector3:
	return ((FOREARMS[clip] as Vector3) * Vector3(side, 1, 1)).normalized()


## The middle of the closed fist in its hand's frame.
static func grip(side: float) -> Vector3:
	return Vector3(side * 0.018, -0.032, 0.0)


# --- Shapes ---------------------------------------------------------------------------

## A soft box or bag round the basis' y axis: [param rows] of Vector4(y, half width, half
## depth, z of its middle) from the top down, [param square] 1 round .. 0.4 a pillow's
## corners. Rows of no width close it.
static func hull(b: Dictionary, at: Vector3, basis: Basis, rows: Array, ramp: Array, square := 0.6, n := 14, glow := false) -> void:
	var mid := ((rows[0] as Vector4).x + (rows[-1] as Vector4).x) * 0.5
	var pts := []
	var cols := []
	var outs := []
	for i in rows.size():
		var q: Vector4 = rows[i]
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for k in n + 1:
			var a := TAU * (k + 0.5) / n
			var s := sin(a)
			var c := cos(a)
			var v := Vector3(signf(s) * pow(absf(s), square) * q.y, q.x, signf(c) * pow(absf(c), square) * q.z + q.w)
			line.append(at + basis * v)
			out.append(basis * Vector3(v.x, v.y - mid, v.z - q.w + 0.0001 * c))
			tint.append(Tailor.shade(ramp, float(i) / (rows.size() - 1)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	C.sheet(b, pts, cols, outs, glow)


## Cloth round the body in upright stripes, a colour each in turn from [param tones]:
## [param rows] as C.robe's. [param o]: from, to, stripes, steps, folds, deep, drop and cut
## (as C.robe's), lining, dim.
static func striped(b: Dictionary, at: Vector3, basis: Basis, rows: Array, tones: Array, o := {}) -> void:
	var from: float = o.get("from", -180.0)
	var to: float = o.get("to", 180.0)
	var n: int = o.get("stripes", 16)
	var steps: int = o.get("steps", 4)
	var deep: float = o.get("deep", 0.0)
	var cutting: Variant = o.get("cut", "")
	var drop: float = o.get("drop", 0.0)
	var profile := C._profile(rows)
	var pts := []
	var cols := []
	var outs := []
	for i in steps + 1:
		var u := float(i) / steps
		var q := C._on(profile, u)
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		for k in n:
			for e in 3:
				var f := (k + e * 0.5) / n
				var a := deg_to_rad(lerpf(from, to, f))
				var wave := 1.0 + deep * (0.2 + 0.8 * u) * (1.0 if e == 1 else -0.6)
				line.append(at + basis * Vector3(sin(a) * q.y * wave, q.x - drop * u * u * C._hem(cutting, f, a, 0.0), cos(a) * q.z * wave + q.w))
				tint.append((tones[k % tones.size()] as Color).darkened(0.0 if e == 1 else 0.07))
				out.append(basis * Vector3(sin(a), 0.0, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	C.sheet(b, pts, cols, outs)
	if o.get("lining") is Color:
		var inner := []
		var dye := []
		var hint := []
		for i in [0, steps / 2, steps]:
			var p: PackedVector3Array = []
			var t: PackedColorArray = []
			var h: PackedVector3Array = []
			for k in range(0, n * 3, 3):
				p.append(pts[i][k] - (outs[i][k] as Vector3) * 0.006)
				h.append(-(outs[i][k] as Vector3))
				t.append(o.lining)
			p.append(pts[i][n * 3 - 1] - (outs[i][n * 3 - 1] as Vector3) * 0.006)
			h.append(-(outs[i][n * 3 - 1] as Vector3))
			t.append(o.lining)
			inner.append(p)
			dye.append(t)
			hint.append(h)
		C.sheet(b, inner, dye, hint)


## A sleeve down the upper arm of [param side]: [param rows] as C.robe's, y 0 the shoulder's
## joint, the elbow at about -0.18 (-0.14 on the two original bodies).
static func sleeve(b: Dictionary, side: float, rows: Array, ramp: Array, o := {}) -> void:
	var set := {"n": 12, "steps": 3}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, Basis(Vector3.BACK, side * ARM), rows, ramp, set)


## A glove over the whole hand (the hand's frame), its cuff running [param up] along the
## forearm of [param clip] and [param wide] at its mouth. [param fat]: 1 a gentleman's, 1.35
## a smith's.
static func glove(b: Dictionary, clip: String, side: float, cloth: Color, cuff: Color, trim: Variant = null, up := 0.03, wide := 0.044, fat := 1.0) -> void:
	var way := Basis(Vector3.BACK, side * ARM)
	hull(b, Vector3.ZERO, way, [Vector4(0.016, 0.02, 0.022, 0), Vector4(-0.012, 0.03 * fat, 0.035 * fat, 0), Vector4(-0.045, 0.033 * fat, 0.041 * fat, 0.002), Vector4(-0.07 * fat, 0.024 * fat, 0.03 * fat, 0.004), Vector4(-0.082 * fat, 0.0, 0.0, 0.004)], [cloth.darkened(0.06), cloth, cloth.lightened(0.05), cloth], 0.85, 9)
	R.tube(b, [way * Vector3(-side * 0.01, -0.01, 0.022 * fat), way * Vector3(-side * 0.018 * fat, -0.032, 0.038 * fat), way * Vector3(-side * 0.02 * fat, -0.05 * fat, 0.044 * fat), way * Vector3(-side * 0.02 * fat, -0.058 * fat, 0.044 * fat)], [0.013 * fat, 0.0145 * fat, 0.0115 * fat, 0.003], [cloth, cloth.lightened(0.05)], 5)
	var y := -forearm(clip, side)
	var x := y.cross(Vector3.BACK).normalized()
	var o := {"n": 10, "steps": 1, "lining": cuff.darkened(0.3)}
	if trim is Color:
		o.merge({"trim": trim, "band": 0.008})
	C.robe(b, Vector3.ZERO, Basis(x, y, x.cross(y)), [Vector4(0.012, 0.03 * fat, 0.033 * fat, 0), Vector4(-up, wide, wide * 1.04, 0)], [cuff, cuff], o)


## Small round beads or buttons on the points of [param line].
static func buttons(b: Dictionary, line: Array, r: float, color: Color, sides := 6) -> void:
	for v: Vector3 in line:
		R.ball(b, v, r, [color.lightened(0.18), color, color.darkened(0.12)], sides, 4)


## A chain or necklace of [param n] beads along [param path] (smoothed), every
## [param great]th one larger.
static func necklace(b: Dictionary, path: Array, n: int, r: float, tones: Array, great := 0, sides := 6) -> void:
	var line := Tailor.curve(path, 5)
	var run := [0.0]
	for i in range(1, line.size()):
		run.append(float(run[-1]) + (line[i] as Vector3).distance_to(line[i - 1]))
	var i := 0
	for k in n:
		var want: float = float(run[-1]) * (k + 0.5) / n
		while i < run.size() - 2 and float(run[i + 1]) < want:
			i += 1
		var at: Vector3 = (line[i] as Vector3).lerp(line[i + 1], (want - float(run[i])) / maxf(float(run[i + 1]) - float(run[i]), 1.0e-5))
		var tone: Color = tones[k % tones.size()]
		R.ball(b, at, r * (1.45 if great > 0 and k % great == great / 2 else 1.0), [tone.lightened(0.2), tone, tone.darkened(0.15)], sides, 4)


## A plait of three strands along [param path], [param r0] thick at its root and [param r1]
## at its tie, crossing [param turns] times; a ring of [param metal] and a tuft at its end.
static func braid(b: Dictionary, path: Array, turns: float, r0: float, r1: float, hair: Color, metal: Color, face := Vector3.BACK, tuft := 0.05) -> void:
	var line := Tailor.curve(path, 4)
	var last := line.size() - 1
	var n := int(turns * 5.0)
	for strand in 3:
		var run := []
		var radii := []
		for k in n + 1:
			var u := float(k) / n
			var i := mini(int(u * last), last - 1)
			var along: Vector3 = ((line[i + 1] as Vector3) - line[i]).normalized()
			var side := along.cross(face).normalized()
			var out := side.cross(along).normalized()
			var r := lerpf(r0, r1, u)
			var a := TAU * (turns * u * 0.5 + strand / 3.0)
			run.append((line[i] as Vector3).lerp(line[i + 1], u * last - i) + side * sin(a) * r * 0.72 + out * sin(a * 2.0) * r * 0.42)
			radii.append(r * 0.68)
		var tone := hair.lightened(0.05 * strand)
		R.tube(b, run, radii, [tone.darkened(0.06), tone, tone.lightened(0.05)], 5)
	var end: Vector3 = line[-1]
	var down: Vector3 = ((line[-1] as Vector3) - line[-2]).normalized()
	var turn := Basis(face.cross(-down).normalized(), -down, face).orthonormalized()
	C.turn(b, end, turn, [Vector2(r1 * 1.1, r1 * 0.7), Vector2(r1 * 1.45, 0.0), Vector2(r1 * 1.1, -r1 * 0.7)], [metal.lightened(0.15), metal, metal.darkened(0.12)], 7)
	if tuft > 0.0:
		C.turn(b, end, turn, [Vector2(r1 * 0.95, -r1 * 0.5), Vector2(r1 * 1.25, -tuft * 0.5), Vector2(0.0, -tuft)], [hair, hair, hair.lightened(0.12)], 6)


# --- Goods ----------------------------------------------------------------------------

## A rolled sheet of paper, cloth or bedding: a cylinder along [param dir] round
## [param at], the winding seen at its ends, ties of [param tie] round it.
static func bolt(b: Dictionary, at: Vector3, dir: Vector3, long: float, r: float, skin: Color, core: Color, tie: Variant = null, ties := [0.0], sides := 8) -> void:
	var y := dir.normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.8 else Vector3.UP).normalized()
	var turn := Basis(x, y, x.cross(y))
	var h := long * 0.5
	C.turn(b, at, turn, [Vector2(0.0, h * 0.96), Vector2(r * 0.42, h * 0.97), Vector2(r * 0.46, h * 0.97), Vector2(r * 0.9, h), Vector2(r, h - r * 0.2), Vector2(r, -h + r * 0.2), Vector2(r * 0.9, -h), Vector2(r * 0.46, -h * 0.97), Vector2(r * 0.42, -h * 0.97), Vector2(0.0, -h * 0.96)], [core.darkened(0.3), core.darkened(0.2), core, core, skin, skin, core, core, core.darkened(0.2), core.darkened(0.3)], sides)
	if tie is Color:
		for f: float in ties:
			C.circlet(b, at + turn.y * h * f, turn, Vector2(r, r) * 1.02, r * 0.16, tie, null, sides)


## A lantern hanging from [param at], [param s] high: a cap, a lit pane between four bars,
## a foot. Its light is on the glow surface.
static func lantern(b: Dictionary, at: Vector3, s: float, metal: Color, light: Color, basis := I) -> void:
	C.hoop(b, at + basis * Vector3(0, -s * 0.06, 0), basis, s * 0.09, s * 0.022, metal, 0.0, 360.0, 8)
	C.turn(b, at, basis, [Vector2(0.0, -s * 0.12), Vector2(s * 0.1, -s * 0.15), Vector2(s * 0.3, -s * 0.33), Vector2(s * 0.27, -s * 0.38), Vector2(s * 0.2, -s * 0.38)], [metal.lightened(0.2), metal, metal.lightened(0.1), metal.darkened(0.15), metal.darkened(0.2)], 6)
	Tailor.turn(b, at, basis, [Vector2(s * 0.19, -s * 0.38), Vector2(s * 0.22, -s * 0.6), Vector2(s * 0.18, -s * 0.84)], [light, light.lightened(0.55), light], 6, true)
	for k in 6:
		var a := TAU * k / 6.0
		var d := basis * Vector3(sin(a), 0, cos(a))
		Tailor.horn(b, [at + d * s * 0.215 - basis.y * s * 0.36, at + d * s * 0.24 - basis.y * s * 0.6, at + d * s * 0.205 - basis.y * s * 0.86], [s * 0.022, s * 0.022, s * 0.022], [metal, metal.darkened(0.1)], false, 3)
	C.turn(b, at, basis, [Vector2(s * 0.2, -s * 0.84), Vector2(s * 0.27, -s * 0.87), Vector2(s * 0.25, -s * 0.94), Vector2(s * 0.08, -s), Vector2(0.0, -s)], [metal, metal.lightened(0.1), metal, metal.darkened(0.2)], 6)


## A candle's flame, [param s] high, standing on [param at].
static func flame(b: Dictionary, at: Vector3, s: float, basis := I, core := Color("fff3b0"), rim := Color("ff9a2a")) -> void:
	Tailor.turn(b, at, basis, [Vector2(0.0, s), Vector2(s * 0.13, s * 0.6), Vector2(s * 0.24, s * 0.26), Vector2(s * 0.12, 0.02 * s), Vector2(0.0, 0.0)], [rim, core.lerp(rim, 0.45), core, core.lerp(rim, 0.3), rim], 6, true)


## A blob of sealing wax with its stamp, facing +z.
static func seal(b: Dictionary, at: Vector3, basis: Basis, r: float, wax: Color) -> void:
	var line := []
	for k in 9:
		var a := TAU * k / 9.0
		line.append(Vector2(sin(a), cos(a)) * r * (1.0 + 0.1 * sin(k * 2.7)))
	C.plaque(b, at, basis, line, wax, wax.darkened(0.12), r * 0.24, 0.74)


## An open book lying on [param at], the basis' y up out of its pages and z towards the
## reader's feet, [param w] wide open and [param h] high: covers, two bowed blocks of
## pages, lines of writing in [param ink], a ribbon.
static func book(b: Dictionary, at: Vector3, basis: Basis, w: float, h: float, cover: Color, paper: Color, ink: Color, metal: Color, ribbon: Variant = null) -> void:
	var half := w * 0.5
	for s: float in [-1.0, 1.0]:
		var skin := []
		var under := []
		var page := []
		var tone := []
		for z: float in [-0.5, 0.5]:
			skin.append([at + basis * Vector3(0, -h * 0.05, z * h * 1.08), at + basis * Vector3(s * half * 1.05, h * 0.07, z * h * 1.08)])
			under.append([cover, cover.lightened(0.08)])
			var line := []
			var tint := []
			for q in [[0.0, -0.02], [0.14, 0.1], [0.45, 0.15], [0.98, 0.1], [0.98, 0.05]]:
				line.append(at + basis * Vector3(s * half * float(q[0]), h * float(q[1]), z * h * 0.98))
				tint.append(paper.darkened(0.16 if q[0] == 0.0 else (0.12 if q[1] == 0.05 else 0.0)))
			page.append(line)
			tone.append(tint)
		C.sheet(b, skin, under, -basis.y)
		C.sheet(b, page, tone, basis.y)
		for z: float in [-1.0, 1.0]:
			C.sheet(b, [[at + basis * Vector3(0, -0.02 * h, z * h * 0.49), at + basis * Vector3(s * half * 0.45, h * 0.15, z * h * 0.49), at + basis * Vector3(s * half * 0.98, h * 0.1, z * h * 0.49)], [at + basis * Vector3(0, -0.05 * h, z * h * 0.49), at + basis * Vector3(s * half * 0.45, 0.01 * h, z * h * 0.49), at + basis * Vector3(s * half * 0.98, h * 0.05, z * h * 0.49)]], [[paper, paper, paper], [paper.darkened(0.2), paper.darkened(0.2), paper.darkened(0.2)]], basis.z * z)
			C.gem(b, at + basis * Vector3(s * half * 1.0, h * 0.075, z * h * 0.5), basis * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(h * 0.12, h * 0.12, h * 0.05), metal, null, "diamond", 4)
		for k in 4:
			var z := (-0.3 + 0.19 * k) * h
			var far := 0.84 if k != 3 else 0.6
			C.sheet(b, [[at + basis * Vector3(s * half * 0.2, h * 0.128, z - h * 0.018), at + basis * Vector3(s * half * 0.45, h * 0.164, z - h * 0.018), at + basis * Vector3(s * half * far, h * 0.125, z - h * 0.018)], [at + basis * Vector3(s * half * 0.2, h * 0.128, z + h * 0.018), at + basis * Vector3(s * half * 0.45, h * 0.164, z + h * 0.018), at + basis * Vector3(s * half * far, h * 0.125, z + h * 0.018)]], [[ink, ink, ink], [ink, ink, ink]], basis.y)
	if ribbon is Color:
		C.strip(b, [at + basis * Vector3(0, h * 0.04, -h * 0.3), at + basis * Vector3(0.0, h * 0.03, h * 0.5), at + basis * Vector3(h * 0.05, -h * 0.1, h * 0.62), at + basis * Vector3(h * 0.07, -h * 0.36, h * 0.6)], [basis.y, basis.y, basis.z, basis.z], h * 0.09, [ribbon, ribbon], {"end": "swallow", "tip": h * 0.05})


## A quill: a white feather standing up along [param dir] from its nib at [param at].
static func quill(b: Dictionary, at: Vector3, dir: Vector3, across: Vector3, long: float, wide: float, ramp: Array, metal: Color, curl := 0.12) -> void:
	var y := dir.normalized()
	var path := []
	for i in 8:
		var u := i / 7.0
		path.append(at + y * long * lerpf(0.24, 1.0, u - 0.12 * u * u) + across.normalized() * long * curl * u * u)
	S.plume(b, path, wide, ramp, across, (ramp[0] as Color).darkened(0.12), 10.0)
	Tailor.horn(b, [at, at + y * long * 0.07, at + y * long * 0.3], [0.0008, long * 0.017, long * 0.013], [metal.darkened(0.2), metal, metal], false, 4)
