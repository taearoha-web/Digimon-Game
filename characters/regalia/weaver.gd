extends RefCounted
## Shapes the robed classes share (mage, summoner, moon goddess), on top of Tailor: open-front
## robe skirts, mantles, hoops, faceted stars and crescents, crystals, flames, fur and veils.
## Everything draws into StarGearArt's builder. Angles in degrees round +y, 0 is the front.

const IDENTITY := Basis.IDENTITY


static func turned(deg: float, tilt := 0.0) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(deg)) * Basis(Vector3.RIGHT, deg_to_rad(tilt))


## A cloth round the body from [param from] to [param to] degrees: a robe's skirt (open in
## front), a mantle, a collar. [param r] (x, z) at the top, [param wide] (x, z) at the hem.
## [param hem]: "flat", "points" (one a fold), "waves"; [param rise] shortens the two front
## edges, [param rim] trims hem and edges.
static func robe(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, wide: Vector2, length: float, from: float, to: float, folds: int, ramp: Array, rim: Variant = null, hem := "flat", rise := 0.0, deep := 0.006, trim := 0.12, rows := 4, bow := 0.75, glow := false) -> void:
	# Two strips a pleat for the cloth, four for the trim that draws the hem's curve.
	var n := folds * 2
	var fine := folds * 4
	var tucked := 0.965 if rim is Color and hem != "flat" else 1.0
	var spot := func(u: float, x: float, lift: float) -> Vector3:
		var a := deg_to_rad(lerpf(from, to, x))
		var wave := cos(TAU * folds * x)
		var long := 1.0
		match hem:
			"points": long = 1.0 - 0.17 * absf(sin(PI * folds * x + PI * 0.5))
			"waves": long = 1.0 - 0.05 * wave
		long -= rise * pow(absf(x * 2.0 - 1.0), 2.5)
		var g := pow(u, bow)
		var out := wave * deep * (0.15 + u) + lift
		return at + basis * Vector3(sin(a) * (lerpf(r.x, wide.x, g) + out), -length * long * u, cos(a) * (lerpf(r.y, wide.y, g) + out))
	var pts := []
	var cols := []
	for i in rows + 1:
		var u := float(i) / rows
		var line := []
		var tint := []
		for j in n + 1:
			line.append(spot.call(u * tucked, float(j) / n, 0.0))
			tint.append(Tailor.shade(ramp, u).darkened(0.09 - 0.09 * cos(TAU * folds * float(j) / n)))
		pts.append(line)
		cols.append(tint)
	var inside := at - basis * Vector3(0, length * 0.3, 0)
	Tailor.sheet(b, pts, cols, inside, glow)
	if rim is Color:
		var strip := [[], []]
		var rims := [[], []]
		var parts := fine if hem != "flat" else n
		for j in parts + 1:
			strip[0].append(spot.call(1.0 - trim, float(j) / parts, 0.0035))
			strip[1].append(spot.call(1.015, float(j) / parts, 0.0035))
			rims[0].append((rim as Color).darkened(0.06))
			rims[1].append(rim)
		Tailor.sheet(b, strip, rims, inside)
		if to - from < 350.0:
			for e in 2:
				var j0 := 0.0 if e == 0 else 1.0
				var j1 := absf(j0 - 1.0 / n)
				var edge := []
				var tint := []
				for i in rows + 1:
					var u := float(i) / rows
					var a: Vector3 = spot.call(u, j0, 0.003)
					var c: Vector3 = spot.call(u, j1, 0.003)
					edge.append([a, a.lerp(c, clampf(length * trim / maxf(a.distance_to(c), 0.0001), 0.12, 0.8))])
					tint.append([rim, (rim as Color).darkened(0.06)])
				Tailor.sheet(b, edge, tint, inside)


## A ring of oval section round the basis' y axis: belts, collars, halos, orbits.
## [param r] its radii (x, z), [param tube] half its thickness (out, up).
static func hoop(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, tube: Vector2, color: Color, from := 0.0, to := 360.0, glow := false, steps := 24, sides := 4, taper := false) -> void:
	if maxf(tube.x, tube.y) < 0.0065:
		sides = 3
	var pts := []
	var cols := []
	for i in steps + 1:
		var u := float(i) / steps
		var a := deg_to_rad(lerpf(from, to, u))
		var s := maxf(0.08, sin(PI * u)) if taper else 1.0
		var line := []
		var tint := []
		for k in sides + 1:
			var q := TAU * k / sides + PI * 0.25
			var out := cos(q) * tube.x * s
			line.append(at + basis * Vector3(sin(a) * (r.x + out), sin(q) * tube.y * s, cos(a) * (r.y + out)))
			tint.append(color.lightened(0.14 * maxf(0.0, sin(q))).darkened(0.14 * maxf(0.0, -sin(q))))
		pts.append(line)
		cols.append(tint)
	for i in steps:
		var mid := Vector3.ZERO
		for k in sides:
			mid += pts[i][k] + pts[i + 1][k]
		Tailor.sheet(b, [pts[i], pts[i + 1]], [cols[i], cols[i + 1]], mid / (sides * 2.0), glow)


## A hoop standing in the basis' xy plane (its face to +z): a halo behind the head.
static func ring(b: Dictionary, at: Vector3, basis: Basis, r: float, thick: float, color: Color, glow := false, from := 0.0, to := 360.0, steps := 24, taper := false, deep := 0.6) -> void:
	hoop(b, at, basis * Basis(Vector3.RIGHT, PI * 0.5), Vector2(r, r), Vector2(thick, thick * deep), color, from, to, glow, steps, 4, taper)


static func _tri(b: Dictionary, a: Vector3, c: Vector3, d: Vector3, color: Color, inside: Vector3, glow: bool, tip: Variant = null) -> void:
	var normal := (c - a).cross(d - a)
	if normal.length_squared() < 1.0e-16:
		return
	normal = normal.normalized()
	var row := [a, d, c]
	if normal.dot((a + c + d) / 3.0 - inside) < 0.0:
		normal = -normal
		row = [a, c, d]
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	for v in row:
		st.set_color(tip if tip is Color and v == a else color)
		st.set_normal(normal)
		st.add_vertex(v)
	b[layer + "_count"] += 3


## A faceted star of [param n] points facing the basis' +z, both faces cut to a ridge.
## [param long] stretches every second point (a compass star with n = 8), [param tall] the
## one that points up.
static func star(b: Dictionary, at: Vector3, basis: Basis, r: float, n: int, color: Color, glow := false, inner := 0.42, deep := 0.2, long := 1.0, tall := 1.0) -> void:
	for k in n:
		var a := TAU * k / n
		var reach := r * (long if k % 2 == 0 else 1.0) * (tall if k == 0 else 1.0)
		var tip := at + basis * Vector3(sin(a), cos(a), 0) * reach
		for s: float in [-1.0, 1.0]:
			var q := a + s * PI / n
			var notch := at + basis * Vector3(sin(q), cos(q), 0) * r * inner
			for z: float in [-1.0, 1.0]:
				var top := at + basis * Vector3(0, 0, z * r * deep)
				var lit := color.lightened(0.22) if (s < 0.0) == (cos(a) > -0.2) else color.darkened(0.1)
				_tri(b, top, tip, notch, lit, at - basis * Vector3(0, 0, z * r), glow)


## A crescent facing the basis' +z, its horns [param open] degrees apart; it opens towards
## the basis' +y. [param wide] its waist as a part of [param r].
static func moon(b: Dictionary, at: Vector3, basis: Basis, r: float, wide: float, color: Color, glow := false, open := 100.0, deep := 0.14, edge: Variant = null, steps := 14) -> void:
	var span := deg_to_rad(360.0 - open)
	var out := []
	var ridge := []
	var inn := []
	for i in steps + 1:
		var u := float(i) / steps
		var a := PI + (u - 0.5) * span
		var w := r * wide * pow(sin(PI * clampf(u, 0.001, 0.999)), 0.75)
		var d := Vector3(sin(a), cos(a), 0)
		out.append(d * r)
		ridge.append([d * (r - w * 0.45), r * deep * (w / (r * wide))])
		inn.append(d * (r - w))
	for z: float in [-1.0, 1.0]:
		var pts := [[], [], []]
		var cols := [[], [], []]
		for i in steps + 1:
			pts[0].append(at + basis * out[i])
			pts[1].append(at + basis * ((ridge[i][0] as Vector3) + Vector3(0, 0, z * ridge[i][1])))
			pts[2].append(at + basis * inn[i])
			cols[0].append(edge if edge is Color else color.lightened(0.3))
			cols[1].append(color)
			cols[2].append(color.darkened(0.16))
		Tailor.sheet(b, [pts[0], pts[1]], [cols[0], cols[1]], at - basis * Vector3(0, 0, z * r), glow)
		Tailor.sheet(b, [pts[1], pts[2]], [cols[1], cols[2]], at - basis * Vector3(0, 0, z * r), glow)


## A long cut crystal standing along the basis' +y from its foot at [param at].
static func crystal(b: Dictionary, at: Vector3, basis: Basis, w: float, h: float, color: Color, glow := true, sides := 6, high := 0.62) -> void:
	var foot := at
	var tip := at + basis * Vector3(0, h, 0)
	var mid := at + basis * Vector3(0, h * 0.5, 0)
	for k in sides:
		var a0 := TAU * k / sides
		var a1 := TAU * (k + 1) / sides
		var tone := color.lightened(0.35) if k % 3 == 0 else (color if k % 3 == 1 else color.darkened(0.16))
		var p0 := at + basis * Vector3(sin(a0) * w * 0.5, h * high, cos(a0) * w * 0.5)
		var p1 := at + basis * Vector3(sin(a1) * w * 0.5, h * high, cos(a1) * w * 0.5)
		_tri(b, tip, p0, p1, tone, mid, glow, color.lightened(0.6))
		_tri(b, foot, p0, p1, tone.darkened(0.12), mid, glow)


## A ball with a lit crown: the smaller, the fewer facets.
static func orb(b: Dictionary, at: Vector3, r: float, color: Color, glow := false, sides := 10) -> void:
	var rows := 5
	if sides <= 8:
		rows = 4
	if r < 0.02:
		rows = 3
		sides = mini(sides, 6)
	var profile := []
	for k in rows + 1:
		var a := PI * k / rows
		profile.append(Vector2(sin(a) * r, cos(a) * r))
	Tailor.turn(b, at, IDENTITY, profile, [color.lightened(0.5), color.lightened(0.15), color, color.darkened(0.22)], sides, glow)


## A flame standing on [param at] along the basis' +y, curled by [param sway]: an outer
## tongue and a bright heart.
static func flame(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, ramp: Array, sway := 0.0, glow := true, heart: Variant = null) -> void:
	var up := basis * Basis(Vector3.BACK, PI)
	Tailor.panel(b, at, up, h, w, ramp, null, "flame", 0.0, 0.18, 0.0, -sway, 0.0, glow, 6)
	if heart is Color:
		Tailor.panel(b, at + basis * Vector3(0, h * 0.04, w * 0.14), up, h * 0.6, w * 0.5, [heart, (ramp[-1] as Color).lerp(heart, 0.5)], null, "flame", 0.0, 0.2, 0.0, -sway * 0.45, 0.0, glow, 5)


## A row of fur: pointed tufts hanging round an arc, in two staggered rows.
static func fur(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, from: float, to: float, n: int, length: float, ramp: Array, tilt := -30.0, rows := 2) -> void:
	for row in rows:
		for k in n - row % 2:
			var deg := lerpf(from, to, (k + 0.5 + 0.5 * (row % 2)) / n)
			var a := deg_to_rad(deg)
			var out := basis * turned(deg, tilt - 10.0 * row)
			var arc := deg_to_rad(absf(to - from)) * (r.x + r.y) * 0.5 / n
			var long := length * (1.0 - 0.14 * ((k * 7 + row * 3) % 3)) * (1.0 - 0.18 * row)
			_tuft(b, at + basis * Vector3(sin(a) * r.x, length * 0.22 * row, cos(a) * r.y), out, long, arc * (0.92 if k % 2 == 0 else 0.84), ramp, arc * (0.3 if k % 2 == 0 else -0.3))


## One lock of fur: broad at the root, curling to a point.
static func _tuft(b: Dictionary, at: Vector3, basis: Basis, length: float, half: float, ramp: Array, sway: float) -> void:
	var pts := []
	var cols := []
	for i in 3:
		var u := i / 2.0
		var line := []
		var tint := []
		for x: float in [-1.0, 0.0, 1.0]:
			line.append(at + basis * Vector3(x * half * [0.8, 1.0, 0.0][i] + sway * u * u, -length * u, length * 0.1 * u + half * 0.55 * (1.0 - absf(x)) * (1.0 - u * 0.6)))
			tint.append(Tailor.shade(ramp, u).darkened(0.1 * absf(x)))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, at + basis * Vector3(0, -length * 0.4, -1.0))


## A ribbon through [param path] (points), [param width] wide at its root and [param foot]
## at its end, lying across [param side]; [param rim] edges it.
static func ribbon(b: Dictionary, path: Array, side: Vector3, width: float, foot: float, ramp: Array, rim: Variant = null, glow := false) -> void:
	var pts := []
	var cols := []
	var rims := [[], []]
	var tint := [[], []]
	var n := path.size() - 1
	var out := side.normalized()
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = (path[mini(i + 1, n)] - path[maxi(i - 1, 0)]).normalized()
		var x := (out - along * out.dot(along)).normalized()
		var w := lerpf(width, foot, u) * 0.5
		var line := []
		var tone := []
		for q: float in [-1.0, 0.0, 1.0]:
			line.append(path[i] + x * w * q + x.cross(along) * w * 0.22 * (1.0 - absf(q)))
			tone.append(Tailor.shade(ramp, u).darkened(0.08 * absf(q)))
		pts.append(line)
		cols.append(tone)
		for e in 2:
			var q := -1.0 if e == 0 else 1.0
			rims[e].append([path[i] + x * w * q, path[i] + x * (w * 1.0 + maxf(width, foot) * 0.09) * q])
			tint[e].append([rim, rim])
	var middle: Vector3 = path[n / 2]
	var back: Vector3 = (path[1] - path[0]).cross(out).normalized()
	Tailor.sheet(b, pts, cols, middle + back * 2.0, glow)
	if rim is Color:
		for e in 2:
			Tailor.sheet(b, rims[e], tint[e], middle + back * 2.0, glow)


## An orbit: a thin hoop with [param n] beads riding on it.
static func orbit(b: Dictionary, at: Vector3, basis: Basis, r: float, thick: float, color: Color, beads: Array, size: float, turn := 0.0, glow := true) -> void:
	hoop(b, at, basis, Vector2(r, r), Vector2(thick, thick), color, 0.0, 360.0, glow, 24, 4)
	for k in beads.size():
		var a := deg_to_rad(turn) + TAU * k / beads.size()
		orb(b, at + basis * Vector3(sin(a) * r, 0, cos(a) * r), size * (1.0 if k % 2 == 0 else 0.7), beads[k], true, 7)


## How far up the ladder a rank stands, 0 to 11: Lv.1-30, 40-60, 70-90, 100, ★50, ★100, ★150,
## ★200 (and เทพ), ★250, ★350, ★500, Chatur. Each step puts a layer on.
static func grade(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return [0, 0, 0, 1, 1, 1, 2, 2, 2, 3][clampi(rank - Regalia.PLAIN, 0, 9)]
	return [4, 5, 6, 7, 8, 9, 10, 11, 7, 9][rank]


## Metals of the plain tiers that sit with their cloths.
const METALS := [Color("b98a52"), Color("b9c2cc"), Color("d9b25c"), Color("d8c078"), Color("f0c866"), Color("f2d488"), Color("d8e0f4"), Color("f0c45c"), Color("ffc56a"), Color("ffd668")]


## The family's palette in the class's own hand: main (the cloth), deep (its shadow, capes),
## pale (linings), metal, edge, gem, glow. [param own]: {tint, deep, pale, heaven, jade...}.
static func dress(p: Dictionary, rank: int, own: Dictionary) -> Dictionary:
	var cloth: Color = p.cloth
	var metal: Color = p.metal
	var out := {"rank": rank, "g": grade(rank), "gem": p.get("gem", p.get("glow", Color.WHITE)), "glow": p.get("glow", p.get("gem", Color.WHITE))}
	if rank >= Regalia.PLAIN:
		var t := rank - Regalia.PLAIN
		metal = METALS[t]
		out.main = cloth.lerp(own.tint, own.get("plain", 0.4))
		out.deep = cloth.lerp(own.deep, 0.62)
		out.pale = cloth.lerp(own.pale, 0.72)
		if t == 9:
			out.main = (own.tint as Color).lerp(cloth, 0.12)
	elif rank == Regalia.HEAVEN:
		out.main = own.get("heaven", Color("fffaf0"))
		out.deep = own.tint
		out.pale = own.pale
	elif rank == Regalia.CHATUR:
		metal = own.get("royal", Color("ffcf55"))
		out.main = own.chatur
		out.deep = own.abyss
		out.pale = Color("fbf6ff")
		out.gem = own.get("star", p.glow)
	elif rank in [Regalia.SET, Regalia.SKY]:
		out.main = cloth
		out.deep = p.dark
		out.pale = (p.edge as Color).lerp(own.pale, 0.35)
	else:
		out.main = cloth.lerp(own.tint, own.get("star_mix", 0.4))
		out.deep = (p.dark as Color).lerp(own.deep, 0.5)
		out.pale = (p.edge as Color).lerp(own.pale, 0.45)
	out.metal = metal
	out.edge = metal.lightened(0.45)
	out.dark = (out.deep as Color).darkened(0.35)
	return out
