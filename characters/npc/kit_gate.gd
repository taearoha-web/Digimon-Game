extends RefCounted
## What the keepers of the gates, the people of the ring and the townsfolk are cut from, on
## top of the outfits' own kits: where a hand is in a clip (so that a staff stands upright in
## it), gowns, aprons and cloaks that hug a chibi, hoods, hats, beards, little flowers, and
## the things people carry.
const C := preload("res://characters/regalia/court_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const R := preload("res://characters/regalia/robe_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const Fort := preload("res://characters/regalia/fort_kit.gd")
const Gown := preload("res://characters/regalia/parasol_regalia.gd")
const I := Basis.IDENTITY
## The middle of the trunk in the hips' and the chest's frame.
const HZ := -0.014
const CZ := -0.006

## How a hand is turned in the middle of a clip: clip -> [boys [right, left], girls [right, left]].
const HANDS := {
	"Idle": [[Quaternion(-0.109, -0.022, 0.751, 0.651), Quaternion(-0.103, 0.085, -0.749, 0.648)], [Quaternion(-0.028, -0.060, 0.822, 0.566), Quaternion(-0.089, 0.084, -0.825, 0.551)]],
	"Chibi_Wave": [[Quaternion(-0.070, 0.001, -0.020, 0.997), Quaternion(-0.687, -0.166, 0.687, 0.166)], [Quaternion(-0.070, 0.001, -0.020, 0.997), Quaternion(-0.694, -0.137, 0.694, 0.137)]],
	"Unarmed_Idle": [[Quaternion(-0.460, 0.649, 0.446, 0.411), Quaternion(0.550, 0.694, 0.322, -0.336)], [Quaternion(-0.339, 0.658, 0.517, 0.430), Quaternion(0.451, 0.748, 0.370, -0.315)]],
	"Blocking": [[Quaternion(-0.111, 0.012, 0.517, 0.849), Quaternion(0.335, 0.618, 0.636, -0.318)], [Quaternion(-0.045, -0.049, 0.610, 0.790), Quaternion(0.240, 0.649, 0.675, -0.257)]],
	"Spellcasting": [[Quaternion(-0.366, 0.348, 0.694, 0.513), Quaternion(-0.524, 0.177, -0.232, 0.800)], [Quaternion(-0.251, 0.345, 0.769, 0.475), Quaternion(-0.531, 0.131, -0.341, 0.765)]],
}


## The frame of what a hand holds while its owner stands in [param clip]: x to the figure's
## left, y up, z ahead, its origin in the closed hand ([param side] -1 the right, 1 the left).
static func hand(gender: int, clip: String, side: float) -> Transform3D:
	var q: Quaternion = HANDS[clip][gender][0 if side < 0.0 else 1]
	return Transform3D(Basis(q.normalized()).inverse(), Vector3(side * 0.016, -0.05, 0.008))


# --- Clothes ----------------------------------------------------------------------------------

## The upper body in one cloth, from the collar bones to the waist (the chest's frame).
static func bodice(b: Dictionary, ramp: Array, o := {}) -> void:
	var set := {"n": 16, "steps": 3}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.094, 0.072, 0.07, CZ), Vector4(0.05, 0.108, 0.1, CZ), Vector4(-0.02, 0.12, 0.116, CZ), Vector4(-0.13, 0.128, 0.128, CZ)], ramp, set)


## The rows of a skirt from the waist to [param low] (the hips' frame), [param wide] there.
static func fall(low: float, wide: float, top := 0.132, grow := 0.0) -> Array:
	return [Vector4(top, 0.112 + grow, 0.106 + grow, HZ), Vector4(0.07, 0.136 + grow, 0.13 + grow, HZ), Vector4(lerpf(0.07, low, 0.5), lerpf(0.136, wide, 0.6) + grow, lerpf(0.13, wide * 0.96, 0.6) + grow, HZ), Vector4(low, wide + grow, wide * 0.96 + grow, HZ)]


## A skirt or the lower half of a robe, open [param gap] degrees either side in front.
static func skirt(b: Dictionary, low: float, wide: float, ramp: Array, gap := 0.0, o := {}) -> void:
	var set := {"n": 24, "steps": 4, "folds": 7.0, "deep": 0.05}
	if gap > 0.0:
		set.merge({"from": gap, "to": 360.0 - gap})
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, fall(low, wide, float(o.get("top", 0.132)), float(o.get("grow", 0.0))), ramp, set)


## A belt round the waist: leather between two edges, with its buckle.
static func belt(b: Dictionary, y: float, tall: float, hide: Color, metal: Color, buckle := 0.03, grow := 0.0) -> void:
	C.circlet(b, Vector3(0, y, HZ), I, Vector2(0.134 + grow, 0.128 + grow), tall, metal, hide, 20)
	if buckle > 0.0:
		C.plaque(b, Vector3(0, y, 0.118 + grow), I, C.round_line(buckle * 1.15, buckle, 8), metal, hide, 0.007, 0.72)


## A cloak behind the arms down to [param low] (the chest's frame, part "back"), lined.
static func cloak(b: Dictionary, low: float, wide: float, ramp: Array, trim: Variant, lining: Color, o := {}) -> void:
	var half: float = o.get("half", 82.0)
	var set := {"from": 180.0 - half, "to": 180.0 + half, "n": 22, "steps": 5, "folds": 4.0, "deep": 0.06, "gather": 0.1, "trim": trim, "band": 0.011, "lining": lining, "inset": 0.012}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, cloak_rows(low, wide), ramp, set)


static func cloak_rows(low: float, wide: float) -> Array:
	return [Vector4(0.104, 0.088, 0.088, -0.02), Vector4(0.06, 0.136, 0.124, -0.02), Vector4(-0.05, 0.152, 0.146, -0.022), Vector4(lerpf(-0.05, low, 0.55), lerpf(0.152, wide, 0.55), lerpf(0.146, wide * 1.04, 0.55), -0.024), Vector4(low, wide, wide * 1.04, -0.03)]


## A cape collar over the shoulders to [param low] (the chest's frame).
static func mantle(b: Dictionary, low: float, wide: float, ramp: Array, trim: Variant, o := {}) -> void:
	var set := {"n": 24, "steps": 3, "trim": trim, "band": 0.009}
	set.merge(o, true)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.112, 0.074, 0.072, -0.008), Vector4(0.084, 0.118, 0.106, -0.008), Vector4(lerpf(0.084, low, 0.5), lerpf(0.118, wide, 0.72), lerpf(0.106, wide * 0.86, 0.72), -0.01), Vector4(low, wide, wide * 0.86, -0.012)], ramp, set)


## An apron: a panel hung before the skirt from the waist, bordered.
static func apron(b: Dictionary, long: float, width: float, cloth: Color, trim: Color, z := 0.128, o := {}) -> void:
	var set := {"trim": trim, "edge": 0.009, "bulge": 0.16, "cols": 4, "end": "round", "tip": 0.03}
	set.merge(o, true)
	C.strip(b, C.fall(Vector3(0, 0.105, z), I, long, 0.05, 0.0, 5), Vector3(0, 0.05, 1), func(u: float) -> float: return width * lerpf(0.78, 1.0, smoothstep(0.0, 0.4, u)), [cloth, cloth], set)


## A sleeve along the arm: [param rows] of [y, radius] from the shoulder down.
static func sleeve(b: Dictionary, side: float, rows: Array, ramp: Array, o := {}) -> void:
	var set := {"n": 14, "steps": 3}
	set.merge(o, true)
	Gown._sleeve(b, side, rows, ramp, set)


# --- The head -----------------------------------------------------------------------------------

## A hood over the hair (the head's frame), open round the face, its point falling behind.
## [param o]: size, tip (where the point ends), brim (how far it stands before the brow).
static func hood(b: Dictionary, cloth: Array, lining: Color, trim: Color, o := {}) -> void:
	var size: float = o.get("size", 1.0)
	var tip: Vector3 = o.get("tip", Vector3(0, 0.3, -0.36))
	var brim: float = o.get("brim", 0.125)
	# [z, half width, height over the middle, the middle's y, degrees each side it runs down]
	var rows := [[brim, 0.215, 0.232, 0.128, 142.0], [0.07, 0.24, 0.248, 0.132, 146.0], [-0.03, 0.252, 0.256, 0.134, 156.0], [-0.13, 0.236, 0.25, 0.13, 168.0], [-0.205, 0.172, 0.206, 0.14, 180.0], [-0.262, 0.088, 0.13, 0.19, 180.0]]
	var pts := []
	var cols := []
	var outs := []
	var n := 18
	for i in rows.size() + 1:
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var out: PackedVector3Array = []
		var r: Array = rows[mini(i, rows.size() - 1)]
		for k in n + 1:
			var x := float(k) / n * 2.0 - 1.0
			var a := deg_to_rad(x * float(r[4]))
			# The crown is drawn to a soft peak, the cheeks run in to the neck.
			var peak := 1.0 + 0.09 * exp(-pow(x * 5.0, 2.0))
			var v := Vector3(sin(a) * float(r[1]) * (1.0 - 0.16 * smoothstep(0.72, 1.0, absf(x))), float(r[3]) + cos(a) * float(r[2]) * peak, float(r[0]) + 0.03 * cos(a) * (1.0 if i < 2 else 0.0)) * size
			if i == rows.size():
				v = tip + (v - Vector3(0, float(r[3]), float(r[0])) * size) * 0.06
			line.append(v)
			tint.append(Tailor.shade(cloth, 0.5 + 0.5 * cos(a)).darkened(0.05 * i))
			out.append(Vector3(sin(a), cos(a), 0.25 if i == 0 else -0.12 * i))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	C.sheet(b, pts, cols, outs)
	var inner := []
	var dye := []
	var inward := []
	for i in 4:
		var line: PackedVector3Array = []
		var tint: PackedColorArray = []
		var hint: PackedVector3Array = []
		for k in n + 1:
			line.append((pts[i][k] as Vector3) - (outs[i][k] as Vector3).normalized() * 0.012)
			tint.append(lining.darkened(0.14 * i))
			hint.append(-(outs[i][k] as Vector3))
		inner.append(line)
		dye.append(tint)
		inward.append(hint)
	C.sheet(b, inner, dye, inward)
	var rim := []
	for k in n + 1:
		rim.append((pts[0][k] as Vector3) + Vector3(0, 0, 0.003))
	K.piping(b, rim, 0.0095 * size, trim, 5)


## A lock of beard, moustache or fringe hanging from [param at], its face to [param face].
static func lock(b: Dictionary, at: Vector3, face: Basis, long: float, wide: float, root: Color, tip: Color, o := {}) -> void:
	var set := {"rows": 4, "bulge": 0.26}
	set.merge(o, true)
	C.petal(b, at, C.down(face), long, wide, "leaf", [root, tip], null, set)


## A full beard along the jaw (the head's frame): [param long] at the chin, [param at] the
## chin's middle, [param r] the jaw's half width and depth; with its moustache.
static func beard(b: Dictionary, hair: Color, long: float, at := Vector3(0, 0.004, 0.1), r := Vector2(0.128, 0.1), moustache := 0.07) -> void:
	var light := hair.lightened(0.16)
	for ring in 2:
		var n: int = [9, 6][ring]
		for k in n:
			var x := (k + 0.5) / n * 2.0 - 1.0
			var a := x * 1.42
			var spot := Vector3(sin(a) * r.x, at.y + 0.044 * pow(absf(x), 1.6) + 0.018 * ring, at.z - r.y + cos(a) * r.y + 0.006 * ring)
			var far: float = long * lerpf(1.0, 0.42, pow(absf(x), 1.3)) * [1.0, 0.72][ring]
			lock(b, spot, Basis(Vector3.UP, a * 0.8) * Basis(Vector3.RIGHT, -0.22) * Basis(Vector3.BACK, -x * 0.16), far, 0.062, hair.darkened(0.06 * (k % 2)), light if (k + ring) % 2 == 0 else hair, {"lean": -0.02})
	if moustache > 0.0:
		for s: float in [-1.0, 1.0]:
			lock(b, Vector3(s * 0.004, at.y + 0.032, at.z + 0.022), Basis(Vector3.UP, s * 0.35) * Basis(Vector3.BACK, s * 1.12), moustache, moustache * 0.42, light, hair, {"rows": 3, "sway": -s * 0.012})


## Round spectacles before the eyes at [param eyes] (one side's middle).
static func spectacles(b: Dictionary, eyes: Vector3, r: float, wire: Color, glass: Variant = null) -> void:
	for s: float in [-1.0, 1.0]:
		var at := Vector3(eyes.x * s, eyes.y, eyes.z)
		var turn := Basis(Vector3.UP, s * 0.2)
		C.hoop(b, at, turn, r, r * 0.12, wire, 0.0, 360.0, 14)
		C.strip(b, [at + turn * Vector3(s * r, 0.004, 0), Vector3(s * 0.13, eyes.y + 0.006, 0.02)], Vector3(s, 0.3, 0.2), 0.008, [wire, wire], {"cols": 1})
	C.strip(b, [Vector3(-eyes.x + r, eyes.y + 0.004, eyes.z), Vector3(0, eyes.y + 0.012, eyes.z + 0.006), Vector3(eyes.x - r, eyes.y + 0.004, eyes.z)], Vector3(0, 0.4, 1), 0.007, [wire, wire], {"cols": 1})


## A hat: its crown a turned [param profile] (Vector2(radius, y) from the top down) and a brim
## [param reach] out, rising by [param rise] (Callables of the angle, 0 in front).
static func hat(b: Dictionary, at: Vector3, lean: Basis, profile: Array, cloth: Array, reach: Callable, rise: Callable, under: Color, trim: Color, n := 20) -> void:
	C.turn(b, at, lean, profile, cloth, n)
	var foot: Vector2 = profile[-1]
	C.brim(b, at + lean * Vector3(0, foot.y, 0), lean, Vector2(foot.x, foot.x), reach, rise, cloth[-1], under, trim, n)


# --- Little things ------------------------------------------------------------------------------

## A star of four points, flat, for skies on cloth.
static func spark(b: Dictionary, at: Vector3, face: Basis, r: float, color: Color, glow := true) -> void:
	var ring: PackedVector3Array = []
	var mid: PackedVector3Array = []
	var tint: PackedColorArray = []
	for k in 9:
		var a := TAU * k / 8.0
		ring.append(at + face * Vector3(sin(a), cos(a), 0) * r * (1.0 if k % 2 == 0 else 0.26))
		mid.append(at + face.z * r * 0.1)
		tint.append(color)
	C.sheet(b, [mid, ring], [tint, tint], face.z, glow)


## A small flower facing the basis' +z: [param n] round petals of one sheet and its heart.
static func daisy(b: Dictionary, at: Vector3, face: Basis, r: float, petal: Color, heart: Color, n := 5) -> void:
	var pts := [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var cols := [PackedColorArray(), PackedColorArray(), PackedColorArray()]
	for k in n * 3 + 1:
		# Every third point is the notch between two petals.
		var full := k % 3 != 0
		var a := TAU * (k + (0.0 if not full else (-0.18 if k % 3 == 1 else 0.18))) / (n * 3.0)
		var d := Vector3(sin(a), cos(a), 0)
		pts[0].append(at + face * (d * r * 0.2 + Vector3(0, 0, r * 0.04)))
		pts[1].append(at + face * (d * r * (0.78 if full else 0.6) + Vector3(0, 0, r * 0.2)))
		pts[2].append(at + face * (d * r * (1.0 if full else 0.56) + Vector3(0, 0, r * (0.16 if full else 0.2))))
		cols[0].append(petal.darkened(0.16))
		cols[1].append(petal)
		cols[2].append(petal.lightened(0.14))
	C.sheet(b, pts, cols, face.z)
	var dome := [PackedVector3Array(), PackedVector3Array()]
	var tone := [PackedColorArray(), PackedColorArray()]
	for k in 6:
		var a := TAU * k / 5.0
		dome[0].append(at + face.z * r * 0.3)
		dome[1].append(at + face * (Vector3(sin(a), cos(a), 0) * r * 0.26 + Vector3(0, 0, r * 0.1)))
		tone[0].append(heart.lightened(0.15))
		tone[1].append(heart)
	C.sheet(b, dome, tone, face.z)


## A leaf lying from [param at] along the basis' +y.
static func leaf(b: Dictionary, at: Vector3, face: Basis, long: float, wide: float, color: Color) -> void:
	C.petal(b, at, face, long, wide, "leaf", [color.darkened(0.12), color.lightened(0.1)], null, {"rows": 3, "bulge": -0.12})


## A tube through [param points], smoothed: shafts, cords, handles, boughs.
static func bough(b: Dictionary, points: Array, r0: float, r1: float, ramp: Array, steps := 3, sides := 6) -> Array:
	var path := Tailor.curve(points, steps)
	var radii := []
	for i in path.size():
		radii.append(lerpf(r0, r1, float(i) / (path.size() - 1)))
	K.tube(b, path, radii, ramp, sides)
	return path


## A rope's coil hanging from [param at]: [param n] loops [param r] wide.
static func coil(b: Dictionary, at: Vector3, face: Basis, r: float, n: int, thick: float, rope: Color) -> void:
	for k in n:
		C.hoop(b, at + face * Vector3(0.004 * (k % 2), -r - 0.006 * k, thick * 1.3 * k), face * Basis(Vector3.BACK, 0.12 * (k - 1)), r, thick, rope.darkened(0.08 * (k % 2)), 0.0, 360.0, 16, false, 1.25)
	C.circlet(b, at + face * Vector3(0, -0.004, thick * 1.3 * (n - 1) * 0.5), face * Basis(Vector3.RIGHT, PI * 0.5), Vector2(thick * 1.6, thick * 1.2), thick * 0.9, rope.darkened(0.2), null, 8)


## A basket [param r] wide and [param h] deep, its rim at [param at], a hoop over it.
static func basket(b: Dictionary, at: Vector3, basis: Basis, r: float, h: float, wicker: Color, hoop := 0.0) -> void:
	var dark := wicker.darkened(0.22)
	C.turn(b, at, basis, [Vector2(r * 0.9, -h * 0.1), Vector2(r, 0.0), Vector2(r * 1.07, -h * 0.05), Vector2(r * 1.0, -h * 0.17), Vector2(r * 0.97, -h * 0.18), Vector2(r * 0.93, -h * 0.4), Vector2(r * 0.95, -h * 0.42), Vector2(r * 0.86, -h * 0.68), Vector2(r * 0.88, -h * 0.7), Vector2(r * 0.72, -h), Vector2(0.0, -h)], [dark, wicker.lightened(0.15), wicker, dark, wicker, dark, wicker, dark, wicker, dark, dark], 12)
	if hoop > 0.0:
		var arc := []
		for k in 9:
			var a := PI * k / 8.0
			arc.append(at + basis * Vector3(cos(a) * r, sin(a) * hoop, 0))
		K.tube(b, arc, [r * 0.085], [wicker, dark, wicker], 5)


## A paned lantern hanging from [param at] by its ring, a flame of [param light] in it.
static func lantern(b: Dictionary, at: Vector3, basis: Basis, s: float, metal: Color, light: Color, fire := true) -> void:
	C.hoop(b, at + basis * Vector3(0, -s * 0.12, 0), basis, s * 0.12, s * 0.03, metal, 0.0, 360.0, 10)
	C.turn(b, at, basis, [Vector2(0.0, -s * 0.22), Vector2(s * 0.1, -s * 0.28), Vector2(s * 0.16, -s * 0.42), Vector2(s * 0.42, -s * 0.56), Vector2(s * 0.42, -s * 0.64), Vector2(s * 0.3, -s * 0.66)], [metal.lightened(0.15), metal, metal, metal.lightened(0.1), metal.darkened(0.2), metal.darkened(0.3)], 6)
	C.turn(b, at, basis, [Vector2(s * 0.3, -s * 1.3), Vector2(s * 0.36, -s * 1.34), Vector2(s * 0.36, -s * 1.42), Vector2(s * 0.12, -s * 1.5), Vector2(0.0, -s * 1.6)], [metal, metal.lightened(0.1), metal.darkened(0.1), metal, metal], 6)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		var out := Vector3(sin(a), 0, cos(a)) * s
		K.tube(b, [at + basis * (out * 0.34 + Vector3(0, -s * 0.62, 0)), at + basis * (out * 0.32 + Vector3(0, -s * 1.34, 0))], [s * 0.026], [metal, metal], 3)
	if fire:
		flame(b, at + basis * Vector3(0, -s * 1.3, 0), basis, s * 0.66, light)


## A flame standing on [param at], the same from every side.
static func flame(b: Dictionary, at: Vector3, basis: Basis, h: float, light: Color) -> void:
	var line := [Vector2(0.0, h), Vector2(h * 0.07, h * 0.78), Vector2(h * 0.17, h * 0.52), Vector2(h * 0.24, h * 0.26), Vector2(h * 0.15, h * 0.05), Vector2(0.0, 0.0)]
	Tailor.turn(b, at, basis, line, [light.darkened(0.1), light, light, light.lightened(0.35), light.lightened(0.6), light.lightened(0.6)], 6, true)


## Lozenges in the colours of [param tones] over a surface [param on] (Callable(u, v) -> point),
## [param nu] round and [param nv] down, their lit side away from [param middle] (Callable(v)).
static func lozenges(b: Dictionary, on: Callable, nu: int, nv: int, tones: Array, closed := true) -> void:
	for j in range(-1, nv):
		for i in nu + (0 if closed else 1):
			var mid := Vector2((i + (0.5 if j % 2 != 0 else 0.0)) / nu, (j + 1.0) / nv)
			var du := 0.5 / nu
			var dv := 1.0 / nv
			var top: Vector3 = on.call(mid.x, maxf(mid.y - dv, 0.0))
			var low: Vector3 = on.call(mid.x, minf(mid.y + dv, 1.0))
			var left: Vector3 = on.call(mid.x - du, clampf(mid.y, 0.0, 1.0))
			var right: Vector3 = on.call(mid.x + du, clampf(mid.y, 0.0, 1.0))
			var out: Vector3 = (right - left).cross(top - low)
			var tone: Color = tones[posmod(2 * i + j + 1, tones.size())]
			C.sheet(b, [[left, top], [low, right]], [[tone, tone.lightened(0.06)], [tone.darkened(0.08), tone]], out)


## The points of a robe's [param rows] between two angles, for patterns laid on it:
## Callable(u round, v down) -> point, [param lift] off the cloth.
static func on_robe(rows: Array, y0: float, y1: float, from: float, to: float, lift := 0.003) -> Callable:
	return func(u: float, v: float) -> Vector3: return C.lay(rows, lerpf(from, to, u), lerpf(y0, y1, v), 0.0, lift, 1)[0]


## The same along an arm's sleeve ([param rows] of [y, radius]).
static func on_sleeve(side: float, rows: Array, y0: float, y1: float, lift := 0.003) -> Callable:
	var line := []
	for r in rows:
		line.append(Vector4(r[0], r[1], float(r[1]) * 1.05, 0))
	var tilt := Basis(Vector3.BACK, side * 0.5)
	return func(u: float, v: float) -> Vector3: return Vector3(side * 0.004, 0.004, -0.02) + tilt * (C.lay(line, 360.0 * u, lerpf(y0, y1, v), 0.0, lift, 1)[0] as Vector3)


## A cap on the shoulder: plate or cloth, its foot bordered.
static func shoulder(b: Dictionary, side: float, r: Vector3, ramp: Array, trim: Variant, o := {}) -> void:
	C.cap(b, Vector3(side * 0.012, float(o.get("up", 0.0)), -0.016), Basis(Vector3.BACK, -side * float(o.get("lean", 0.3))) * Basis(Vector3.UP, side * PI * 0.5), r, float(o.get("lon", 112.0)), 88.0, float(o.get("low", -12.0)), ramp, trim, float(o.get("dip", 0.0)), o)


## A pouch on a belt, its flap buttoned, facing [param deg] round the waist.
static func pouch(b: Dictionary, deg: float, y: float, size: Vector2, hide: Color, metal: Color, out := 0.148) -> void:
	var a := deg_to_rad(deg)
	var face := Basis(Vector3.UP, a)
	var at := Vector3(sin(a) * out, y, cos(a) * out + HZ)
	C.robe(b, at, face, [Vector4(size.y * 0.5, size.x * 0.44, 0.016, 0), Vector4(size.y * 0.2, size.x * 0.52, 0.026, 0), Vector4(-size.y * 0.3, size.x * 0.54, 0.028, 0), Vector4(-size.y * 0.5, size.x * 0.3, 0.014, 0)], [hide, hide.darkened(0.2)], {"n": 10, "steps": 1})
	C.strip(b, [at + face * Vector3(0, size.y * 0.52, 0.004), at + face * Vector3(0, size.y * 0.3, 0.028), at + face * Vector3(0, -size.y * 0.06, 0.034)], face.z, size.x * 0.98, [hide.lightened(0.12), hide.lightened(0.06)], {"cols": 2, "end": "round", "tip": 0.012, "trim": hide.darkened(0.3), "edge": 0.004})
	C.ball(b, at + face * Vector3(0, -size.y * 0.06, 0.036), 0.0085, metal, 5)


## A plain shoe or boot over the foot in two colours.
static func shoe(b: Dictionary, side: float, hide: Color, trim: Color, o := {}) -> void:
	Fort.shoe(b, side, hide, hide.lightened(0.1), trim, o)


## A stocking's or a boot's top round the shin (the lower leg's frame), from [param top] down
## to [param low].
static func cuff(b: Dictionary, top: float, low: float, r: float, ramp: Array, trim: Variant, o := {}) -> void:
	var set := {"n": 14, "steps": 2, "trim": trim, "band": 0.008}
	set.merge(o, true)
	C.robe(b, Vector3(0, 0, -0.008), I, [Vector4(top, r * 0.98, r * 1.08, 0), Vector4(lerpf(top, low, 0.5), r, r * 1.1, 0), Vector4(low, r * 0.9, r, 0)], ramp, set)
