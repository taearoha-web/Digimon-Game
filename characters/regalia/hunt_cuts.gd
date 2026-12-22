extends RefCounted
## Shapes shared by the hunters' regalia and arms (archer, assassin, gunslinger), on top of
## Tailor: feathers, bevelled blades, elliptical bands and rows of hanging pieces. All draw
## into StarGearArt's builder. Rows of colour run from the root to the tip.

const LEATHER := Color("7a4a2c")
## The trim metal of the ten plain tiers (warmer and calmer than the shared table, so the
## cloth, the leather and one metal stay a set).
const METALS := [Color("a8794c"), Color("a9b2bd"), Color("d3dae2"), Color("e2b45a"), Color("f0bd4e"), Color("d9dcf0"), Color("c8d2f2"), Color("e0ab4c"), Color("ffc46a"), Color("f2c45e")]
const GOLD := Color("f7c64c")
const IVORY := Color("fff6dc")


## 0..11 up the ladder: how many layers a piece has. Lv.1-19 0, -39 1, -69 2, -100 3,
## then the stars 4-7 (the divine edition stands beside ★200), 8 the set, 9 the sky and
## the dragon, 10 heaven, 11 the Chatur.
static func grade(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return [0, 0, 1, 1, 2, 2, 2, 3, 3, 3][clampi(rank - Regalia.PLAIN, 0, 9)]
	return [4, 5, 6, 7, 8, 9, 10, 11, 7, 9][rank]


## The family's palette completed: every key a cut may ask for, whatever the family.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var out := p.duplicate()
	if rank == Regalia.CHATUR:
		out["metal"] = GOLD
		out["edge"] = IVORY
		out["cloth"] = p.main
		out["dark"] = (p.deep as Color).darkened(0.35)
		out["gem"] = p.glow
	elif rank >= Regalia.PLAIN:
		var t := clampi(rank - Regalia.PLAIN, 0, 9)
		out["metal"] = METALS[t]
		out["edge"] = (METALS[t] as Color).lightened(0.5)
	out["leather"] = LEATHER.lerp(out.cloth, 0.25)
	out["glow"] = p.get("glow", out.gem)
	out["light"] = (out.cloth as Color).lightened(0.3)
	out["deep"] = (out.cloth as Color).darkened(0.35)
	return out


## Facing [param yaw] degrees round the body (0 the front, 90 the left side), leaning
## [param lean] degrees: a piece that hangs leans its hem outward.
static func facing(yaw: float, lean := 0.0, roll := 0.0) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(yaw)) * Basis(Vector3.RIGHT, -deg_to_rad(lean)) * Basis(Vector3.BACK, deg_to_rad(roll))


## A point on an upright ellipse.
static func round_at(yaw: float, r: Vector2, y: float) -> Vector3:
	var a := deg_to_rad(yaw)
	return Vector3(sin(a) * r.x, y, cos(a) * r.y)


## Turns a hanging basis over, so that the piece stands up, still facing the same way.
static func standing(basis: Basis) -> Basis:
	return Basis(-basis.x, -basis.y, basis.z)


## One feather (or leaf) hanging from [param at]: a creased blade with a coloured rim.
## [param bend] bows its tip out along +z, [param sway] sideways.
static func quill(b: Dictionary, at: Vector3, basis: Basis, length: float, width: float, ramp: Array, rim: Variant = null, bend := 0.0, sway := 0.0, glow := false, rows := 6) -> void:
	const WIDE := [0.3, 0.72, 0.95, 1.0, 0.86, 0.55, 0.0]
	var pts := []
	var cols := []
	for i in rows + 1:
		var u := float(i) / rows
		var f := u * 6.0
		var k := mini(int(f), 5)
		var half := lerpf(WIDE[k], WIDE[k + 1], f - k) * width * 0.5
		var out := bend * u * u
		var side := sway * u * u
		var fill := Tailor.shade(ramp, u)
		var trim: Color = rim if rim is Color else fill.darkened(0.12)
		var line := []
		for x in [-1.0, -0.74, 0.0, 0.74, 1.0]:
			line.append(at + basis * Vector3(x * half + side, -length * u, out + width * 0.13 * (1.0 - absf(x)) * sin(PI * minf(0.15 + u, 1.0))))
		pts.append(line)
		cols.append([trim, fill.darkened(0.1), fill.lightened(0.1), fill, trim])
	Tailor.sheet(b, pts, cols, at + basis * Vector3(0, -length * 0.45, -1.0), glow)


## A bevelled blade along [param path] (it lies across [param face]): [param left] and
## [param right] reach out from the path at each point, [param thick] is half its depth.
## Swords, claws, bow limbs, horns that are flat, inlays of light.
static func blade(b: Dictionary, path: Array, left: Array, right: Array, thick: float, core: Array, edge: Array, face := Vector3.BACK, glow := false) -> void:
	var rows := path.size()
	var ring := []
	for i in rows:
		var along: Vector3 = (path[mini(i + 1, rows - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := face.cross(along).normalized()
		var slim := minf(1.0, 0.25 + 2.0 * (left[i] + right[i]) / maxf(left.max() + right.max(), 0.0001))
		ring.append([path[i] + side * left[i], path[i] + face * thick * slim, path[i] - side * right[i], path[i] - face * thick * slim])
	for i in rows - 1:
		var u0 := float(i) / (rows - 1)
		var u1 := float(i + 1) / (rows - 1)
		var c := [Tailor.shade(edge, u0), Tailor.shade(core, u0), Tailor.shade(edge, u1), Tailor.shade(core, u1)]
		var inside: Vector3 = (path[i] + path[i + 1]) * 0.5
		for k in 4:
			var n := (k + 1) % 4
			var first := 0 if k % 2 == 0 else 1
			Tailor.sheet(b, [[ring[i][k], ring[i][n]], [ring[i + 1][k], ring[i + 1][n]]], [[c[first], c[1 - first]], [c[2 + first], c[3 - first]]], inside, glow)


## Widths along a blade: [param shape] holds them at even steps, read at [param n] points.
static func spread(shape: Array, n: int, size: float) -> Array:
	var out := []
	for i in n:
		var f := float(i) / (n - 1) * (shape.size() - 1)
		var k := mini(int(f), shape.size() - 2)
		out.append(lerpf(shape[k], shape[k + 1], f - k) * size)
	return out


## A band round an upright ellipse: [param rows] holds Vector2(reach beyond the radius, y)
## from the top down, [param cols] a colour a row. Belts, collars, cuffs, circlets.
static func band(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, rows: Array, cols: Array, from := -180.0, to := 180.0, n := 18, glow := false) -> void:
	var middle := 0.0
	for row in rows:
		middle += (row as Vector2).y / rows.size()
	for i in rows.size() - 1:
		var pts := [[], []]
		var tint := [[], []]
		for k in n + 1:
			var a := deg_to_rad(lerpf(from, to, float(k) / n))
			for e in 2:
				var row: Vector2 = rows[i + e]
				pts[e].append(at + basis * Vector3(sin(a) * (r.x + row.x), row.y, cos(a) * (r.y + row.x)))
				tint[e].append(cols[i + e])
		var lip: Vector2 = rows[i + 1] - rows[i]
		var y: float = ((rows[i] as Vector2).y + (rows[i + 1] as Vector2).y) * 0.5
		Tailor.sheet(b, pts, tint, at + basis * Vector3(0, y - signf(lip.x) * absf(lip.x) / maxf(absf(lip.y), 0.001) * r.x, 0), glow)


## A row of [param n] pieces hanging round the body from yaw [param from] to [param to].
## [param shape]: "quill" or one of Tailor.panel's.
static func skirt(b: Dictionary, from: float, to: float, n: int, r: Vector2, y: float, length: float, width: float, ramp: Array, rim: Variant, shape := "quill", lean := 10.0, kick := 0.03, longer := 0.0, edge := 0.005) -> void:
	for k in n:
		var u := float(k) / maxi(n - 1, 1)
		var yaw := lerpf(from, to, u)
		var long := length * (1.0 + longer * (1.0 - absf(u * 2.0 - 1.0)))
		var at := round_at(yaw, r, y)
		if shape == "quill":
			quill(b, at, facing(yaw, lean), long, width, ramp, rim, kick)
		else:
			Tailor.panel(b, at, facing(yaw, lean), long, width, ramp, rim, shape, kick, 0.12, 0.0, 0.0, edge, false, 6)


## A wing of feathers in two rows on a bone, spread from [param at] towards the basis' +x.
static func wing(b: Dictionary, at: Vector3, basis: Basis, length: float, n: int, ramp: Array, rim: Variant, bone: Color, from := 70.0, to := -20.0, small: Array = []) -> void:
	for row in (2 if n > 3 else 1):
		var count := n - row
		for k in count:
			var u := float(k) / maxi(count - 1, 1)
			var a := deg_to_rad(lerpf(from, to, u) - row * 6.0)
			var dir := Vector3(cos(a), sin(a), 0)
			var long := length * (1.0 - 0.52 * u) * (1.0 if row == 0 else 0.56)
			var turned := basis * Basis(Vector3(-dir.y, dir.x, 0), -dir, Vector3.BACK)
			quill(b, at + basis * Vector3(0.02 * length * k, -u * length * 0.16, (0.03 * u + 0.05 * row) * length), turned, long, long * (0.24 if row == 0 else 0.34), ramp if row == 0 or small.is_empty() else small, rim, 0.0, long * 0.06, false, 5)
	var tip := deg_to_rad(from)
	Tailor.horn(b, [at + basis * Vector3(-0.03, -0.12, 0.05) * length, at + basis * Vector3(0.05, 0.12, 0.08) * length, at + basis * (Vector3(cos(tip), sin(tip), 0.0) * 0.5 + Vector3(0.03, 0, 0.06)) * length], [length * 0.05, length * 0.062, length * 0.012], [bone, bone.lightened(0.2)], false, 5)


## A roll of cloth round an ellipse (a scarf, a cowl), a thicker pad towards [param heavy].
static func roll(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, thick: float, ramp: Array, heavy := 0.0, n := 14) -> void:
	for k in n:
		var pts := [[], []]
		var cols := [[], []]
		var mid := Vector3.ZERO
		for e in 2:
			var a := TAU * (k + e) / n
			var fat := thick * (1.0 + heavy * maxf(0.0, cos(a)))
			var hub := at + basis * Vector3(sin(a) * r.x, 0, cos(a) * r.y)
			mid += hub * 0.5
			for s in 7:
				var t := TAU * s / 6.0
				pts[e].append(hub + basis * Vector3(sin(a) * cos(t), sin(t) * 1.05, cos(a) * cos(t)) * fat)
				cols[e].append(Tailor.shade(ramp, 0.5 - 0.5 * sin(t)))
		Tailor.sheet(b, pts, cols, mid)


## A ribbon or scarf tail flying from [param at] along the basis' -y, waving [param waves] times.
static func ribbon(b: Dictionary, at: Vector3, basis: Basis, length: float, w0: float, w1: float, ramp: Array, rim: Variant = null, wave := 0.02, waves := 1.0, lift := 0.0, rows := 9) -> void:
	var pts := []
	var cols := []
	for i in rows + 1:
		var u := float(i) / rows
		var half := lerpf(w0, w1, u) * 0.5
		var out := sin(u * TAU * waves) * wave * (0.4 + u) + lift * u * u
		var fill := Tailor.shade(ramp, u)
		var trim: Color = rim if rim is Color else fill
		var foot := length * 0.1 if i == rows else 0.0
		pts.append([])
		for x in [-1.0, -0.8, 0.0, 0.8, 1.0]:
			pts[-1].append(at + basis * Vector3(x * half + sin(u * TAU * waves + 0.9) * wave * 0.6 * u, -length * u - foot * absf(x), out + (1.0 - x * x) * half * 0.12))
		cols.append([trim, fill, fill.lightened(0.07), fill, trim] if i < rows or not rim is Color else [trim, trim, trim, trim, trim])
	Tailor.sheet(b, pts, cols, at + basis * Vector3(0, -length * 0.5, -1.0))


## An orb with a bright heart.
static func orb(b: Dictionary, at: Vector3, r: float, color: Color, glow := true) -> void:
	Tailor.turn(b, at, Basis.IDENTITY, [Vector2(0.0, r), Vector2(r * 0.7, r * 0.7), Vector2(r, 0), Vector2(r * 0.7, -r * 0.7), Vector2(0.0, -r)], [color.lightened(0.5), color.lightened(0.2), color, color.darkened(0.1), color.darkened(0.2)], 6, glow)


## A hanging basis pointed along [param dir], its face to [param face].
static func aim(dir: Vector3, face := Vector3.BACK) -> Basis:
	var y := -dir.normalized()
	var x := y.cross(face).normalized()
	return Basis(x, y, x.cross(y))


## The hawk's head of the rangers, looking along the basis' +z: crown, hooked beak, brows
## swept back, eyes of light and [param crest] feathers behind.
static func hawk(b: Dictionary, at: Vector3, basis: Basis, s: float, head: Color, beak: Color, eye: Color, crest := 3, plume: Array = []) -> void:
	var on := func(x: float, y: float, z: float) -> Vector3: return at + basis * (Vector3(x, y, z) * s)
	Tailor.horn(b, [on.call(0, -0.08, -0.6), on.call(0, 0.02, -0.25), on.call(0, 0.04, 0.12), on.call(0, 0.0, 0.42)], [0.22 * s, 0.4 * s, 0.37 * s, 0.17 * s], [head.darkened(0.15), head, head.lightened(0.18)], false, 8)
	Tailor.horn(b, [on.call(0, 0.02, 0.3), on.call(0, 0.05, 0.56), on.call(0, -0.08, 0.78), on.call(0, -0.32, 0.82)], [0.23 * s, 0.17 * s, 0.09 * s, 0.0], [beak, beak.lightened(0.15), beak.darkened(0.1)], false, 6)
	for side: float in [-1.0, 1.0]:
		blade(b, [on.call(side * 0.13, 0.1, 0.5), on.call(side * 0.34, 0.2, 0.2), on.call(side * 0.42, 0.34, -0.3), on.call(side * 0.38, 0.52, -0.72)], [0.05 * s, 0.09 * s, 0.09 * s, 0.0], [0.05 * s, 0.07 * s, 0.05 * s, 0.0], 0.06 * s, [beak], [beak.darkened(0.2)], basis * Vector3(side, 0.3, 0.2).normalized())
		orb(b, on.call(side * 0.3, 0.05, 0.24), 0.085 * s, eye)
	var fan := plume if not plume.is_empty() else [head, head.lightened(0.25)]
	for k in crest:
		var u := float(k) - (crest - 1) * 0.5
		quill(b, on.call(u * 0.13, 0.28, -0.28), basis * aim(Vector3(u * 0.26, 0.62 - absf(u) * 0.1, -0.8), Vector3(0, 0.8, 0.62)), (1.1 - 0.12 * absf(u)) * s, 0.28 * s, fan, beak, -0.12 * s, 0.0, false, 5)


## A finger ring's hoop round the finger (X), its front to +Z.
static func finger(b: Dictionary, metal: Color) -> void:
	band(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.022, 0.022), [Vector2(0.0, 0.01), Vector2(0.007, 0.0), Vector2(0.0, -0.01)], [metal.lightened(0.3), metal, metal.darkened(0.2)], -180, 180, 10)


## Tailor.crown with half the triangles: the Chatur crowns stand two and three deep.
static func crown(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, tall_band: float, n: int, height: float, metal: Color, inlay: Color, from := -180.0, to := 180.0, lean := 0.02) -> void:
	band(b, at, basis, r, [Vector2(0.0, tall_band * 0.5), Vector2(0.006, 0.0), Vector2(0.0, -tall_band * 0.5)], [metal.lightened(0.25), metal, metal.darkened(0.15)], from, to, 14)
	for k in n:
		var a := deg_to_rad(lerpf(from, to, (k + 0.5) / n))
		var tall := height * (0.62 + 0.38 * cos(a))
		var root := at + basis * Vector3(sin(a) * r.x, tall_band * 0.4, cos(a) * r.y)
		var up := basis * Basis(Vector3.UP, a) * Basis(Vector3(-1, 0, 0), Vector3(0, -1, 0), Vector3.BACK)
		quill(b, root, up, tall, tall * 0.5, [metal, metal.lightened(0.15)], metal.lightened(0.35), lean, 0.0, false, 4)
		quill(b, root + up * Vector3(0, -tall * 0.1, tall * 0.07), up, tall * 0.62, tall * 0.24, [inlay, inlay.lightened(0.3)], inlay, lean * 0.6, 0.0, false, 3)
