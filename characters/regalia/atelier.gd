extends RefCounted
## Shapes shared by the dark lord's, the boxer's and the engineer's regalia, on top of
## Tailor: elliptical cloth shells (bodices, belts, coat skirts, collars), rows of
## feathers or scales, bird and beast heads, gears and pipes. Preload it as Atelier.

const T := preload("res://characters/regalia/tailor.gd")


## How far up the whole ladder a rank stands: 0-9 the plain tiers, 10-13 the stars, 14
## the divine, 15 the ★250 set, 16 the ★300 arms, 17 the ★350, 18 the ★500, 19 Chatur.
static func stage(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return rank - Regalia.PLAIN
	return [10, 11, 12, 13, 15, 17, 18, 19, 14, 16][rank]


## A sector of a cloth tube round the y axis. [param profile] holds Vector3(half width,
## y, half depth) from the top down; [param from] and [param to] in degrees, 0 in front,
## 90 the basis' +x. [param rim] trims the hem and the open edges by [param edge],
## [param lining] colours its inner side. [param pleats] deep [param deep] fold the cloth
## towards the hem; [param teeth] cut the hem into points [param bite] deep.
static func shell(b: Dictionary, at: Vector3, basis: Basis, profile: Array, from: float, to: float, ramp: Array, rim: Variant = null, lining: Variant = null, n := 14, edge := 0.008, pleats := 0.0, deep := 0.0, teeth := 0, bite := 0.0, glow := false) -> void:
	var rows := profile.size()
	var spot := func(i: float, j: float, lift: float) -> Vector3:
		var k := clampi(int(i), 0, rows - 2)
		var q: Vector3 = (profile[k] as Vector3).lerp(profile[k + 1], i - k)
		var u := i / (rows - 1.0)
		var a := deg_to_rad(lerpf(from, to, j))
		var out := lift + deep * u * cos(TAU * pleats * j)
		var y := q.y
		if teeth > 0:
			y += bite * u * u * (1.0 - absf(sin(PI * teeth * j)))
		return at + basis * Vector3(sin(a) * (q.x + out), y, cos(a) * (q.z + out))
	var pts := []
	var cols := []
	for i in rows:
		var line := []
		var tint := []
		for j in n + 1:
			line.append(spot.call(i, float(j) / n, 0.0))
			tint.append(T.shade(ramp, float(i) / (rows - 1)).darkened(0.12 * (0.5 - 0.5 * cos(TAU * pleats * j / n)) if pleats > 0.0 else 0.0))
		pts.append(line)
		cols.append(tint)
	var mid := at + basis * Vector3(0, ((profile[0] as Vector3).y + (profile[-1] as Vector3).y) * 0.5, 0)
	T.sheet(b, pts, cols, mid, glow)
	if lining is Color:
		var inner := []
		var dye := []
		for i in rows:
			var line := []
			var tint := []
			for j in n + 1:
				line.append(spot.call(i, float(j) / n, -0.004))
				tint.append(lining)
			inner.append(line)
			dye.append(tint)
		T.sheet(b, inner, dye, mid)
	if rim is Color and edge > 0.0:
		var tall := absf((profile[-1] as Vector3).y - (profile[-2] as Vector3).y) + absf((profile[-1] as Vector3).x - (profile[-2] as Vector3).x) + 0.0001
		var up := clampf(edge / tall, 0.05, 1.0)
		var strip := [[], []]
		var tint := [[], []]
		for j in n + 1:
			strip[0].append(spot.call(rows - 1.0 - up, float(j) / n, 0.003))
			strip[1].append((spot.call(rows - 1.0, float(j) / n, 0.004) as Vector3) - basis.y * edge * 0.25)
			tint[0].append(rim)
			tint[1].append((rim as Color).lightened(0.1))
		T.sheet(b, strip, tint, mid)
		if absf(to - from) < 355.0:
			for s in 2:
				var lines := []
				var dyes := []
				for i in rows:
					var q: Vector3 = profile[i]
					var step := clampf(edge / maxf(deg_to_rad(absf(to - from)) * maxf(q.x, q.z), 0.001), 0.0, 0.4)
					lines.append([spot.call(i, 0.0 if s == 0 else 1.0 - step, 0.003), spot.call(i, step if s == 0 else 1.0, 0.003)])
					dyes.append([rim, rim])
				T.sheet(b, lines, dyes, mid)


## A closed band (belt, circlet, cuff) with a raised middle.
static func band(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, tall: float, color: Color, n := 16, thick := 0.006, glow := false) -> void:
	var y := tall * 0.5
	shell(b, at, basis, [Vector3(r.x, y, r.y), Vector3(r.x + thick, y * 0.55, r.y + thick), Vector3(r.x + thick, -y * 0.55, r.y + thick), Vector3(r.x, -y, r.y)], 0.0, 360.0, [color.lightened(0.12), color, color.darkened(0.05), color.darkened(0.2)], null, null, n, 0.0, 0.0, 0.0, 0, 0.0, glow)


## [param count] panels hanging side by side on an ellipse [param r] between two angles:
## a mantle of feathers, a row of scales, a pleated skirt of leaves.
static func fringe(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, from: float, to: float, count: int, length: float, width: float, tilt: float, ramp: Array, rim: Variant = null, shape := "leaf", edge := 0.004, rows := 4, kick := 0.01, swell := 0.0, glow := false) -> void:
	for k in count:
		var x := (float(k) + 0.5) / count
		var a := deg_to_rad(lerpf(from, to, x))
		var turn := basis * Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -tilt)
		var long := length * (1.0 + swell * sin(PI * x))
		T.panel(b, at + basis * Vector3(sin(a) * r.x, 0.002 * (k % 2), cos(a) * r.y), turn, long, width, ramp, rim, shape, kick, 0.14, 0.0, 0.0, edge, glow, rows)


## A small wing for a brooch, a buckle or an ankle: Tailor.wing with plainer feathers.
static func pinion(b: Dictionary, at: Vector3, basis: Basis, length: float, n: int, ramp: Array, from := 75.0, to := -10.0, rows := 3, rim: Variant = null) -> void:
	for k in n:
		var u := float(k) / maxi(n - 1, 1)
		var a := deg_to_rad(lerpf(from, to, u))
		var dir := Vector3(cos(a), sin(a), 0)
		var long := length * (1.0 - 0.5 * u)
		T.panel(b, at + basis * Vector3(0, -u * length * 0.12, u * length * 0.05), basis * Basis(Vector3(-dir.y, dir.x, 0), -dir, Vector3.BACK), long, long * 0.27, ramp, rim, "leaf", 0.0, 0.1, 0.0, 0.0, length * 0.016, false, rows)


## A smooth ball.
static func ball(b: Dictionary, at: Vector3, basis: Basis, r: Vector3, ramp: Array, glow := false, cols := 8, rows := 5) -> void:
	T.plate(b, at, basis, r, 180.0, 89.0, -89.0, ramp, null, 0.0, 0.0, 0.0, 0.0, glow, cols, rows)


## A toothed wheel facing the basis' +z, bevelled, with a dark hub and a glowing core.
static func gear(b: Dictionary, at: Vector3, basis: Basis, r: float, thick: float, teeth: int, color: Color, hub: Variant = null, core: Variant = null, hole := 0.0) -> void:
	var front := []
	var back := []
	var n := teeth * 4
	for k in n:
		var a := TAU * (k + 0.5) / n
		var out := r * (1.0 if k % 4 in [1, 2] else 0.8)
		var dir := basis * Vector3(sin(a), cos(a), 0)
		front.append(at + dir * out + basis.z * thick * 0.5)
		back.append(at + dir * out - basis.z * thick * 0.5)
	var light := color.lightened(0.14)
	var deep := color.darkened(0.25)
	for k in n:
		var j := (k + 1) % n
		var mid0 := at + ((front[k] as Vector3) - at) * 0.0 + basis * Vector3(sin(TAU * (k + 0.5) / n), cos(TAU * (k + 0.5) / n), 0) * r * maxf(hole, 0.55) + basis.z * thick * 0.62
		var mid1 := at + basis * Vector3(sin(TAU * (j + 0.5) / n), cos(TAU * (j + 0.5) / n), 0) * r * maxf(hole, 0.55) + basis.z * thick * 0.62
		T.sheet(b, [[front[k], front[j]], [mid0, mid1]], [[color, color], [light, light]], at - basis.z * r)
		T.sheet(b, [[front[k], front[j]], [back[k], back[j]]], [[deep, deep], [deep, deep]], at)
	if hole <= 0.0:
		var dye: Color = hub if hub is Color else color.darkened(0.3)
		var steps := 10 if r > 0.05 else 6
		for k in steps:
			var a0 := TAU * k / steps
			var a1 := TAU * (k + 1) / steps
			var d0 := basis * Vector3(sin(a0), cos(a0), 0)
			var d1 := basis * Vector3(sin(a1), cos(a1), 0)
			T.sheet(b, [[at + d0 * r * 0.58 + basis.z * thick * 0.58, at + d1 * r * 0.58 + basis.z * thick * 0.58], [at + d0 * r * 0.3 + basis.z * thick * 0.8, at + d1 * r * 0.3 + basis.z * thick * 0.8]], [[dye, dye], [dye.lightened(0.12), dye.lightened(0.12)]], at - basis.z * r)
			if core == null:
				T.sheet(b, [[at + d0 * r * 0.3 + basis.z * thick * 0.8, at + d1 * r * 0.3 + basis.z * thick * 0.8], [at + basis.z * thick, at + basis.z * thick]], [[light, light], [light, light]], at - basis.z * r)
	if core is Color:
		T.jewel(b, at + basis.z * thick * 0.6, basis, Vector3(r * 0.32, r * 0.32, thick * 0.7), core, color.lightened(0.2))


## A flat ring with [param teeth] facing the basis' +z (a halo of a gear, a cog crown).
static func cog_ring(b: Dictionary, at: Vector3, basis: Basis, r: float, wide: float, thick: float, teeth: int, tooth: float, color: Color, glow := false) -> void:
	var n := teeth * 4
	for k in n:
		var a0 := TAU * (k + 0.5) / n
		var a1 := TAU * (k + 1.5) / n
		var o0 := r + (tooth if k % 4 in [1, 2] else 0.0)
		var o1 := r + (tooth if (k + 1) % 4 in [1, 2] else 0.0)
		var d0 := basis * Vector3(sin(a0), cos(a0), 0)
		var d1 := basis * Vector3(sin(a1), cos(a1), 0)
		for s: float in [-1.0, 1.0]:
			var z := basis.z * thick * 0.5 * s
			T.sheet(b, [[at + d0 * o0 + z, at + d1 * o1 + z], [at + d0 * (r - wide) + z, at + d1 * (r - wide) + z]], [[color, color], [color.lightened(0.15), color.lightened(0.15)]], at - z * 40.0, glow)
		var zz := basis.z * thick * 0.5
		T.sheet(b, [[at + d0 * o0 + zz, at + d1 * o1 + zz], [at + d0 * o0 - zz, at + d1 * o1 - zz]], [[color.darkened(0.2), color.darkened(0.2)], [color.darkened(0.2), color.darkened(0.2)]], at, glow)


## A thin ring (torus-like, square cut) lying in the basis' xz plane, for halos.
static func halo(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, thick: float, color: Color, glow := true, n := 24) -> void:
	for ring in 2:
		var line := [[], []]
		var tint := [[], []]
		for k in n + 1:
			var a := TAU * k / n
			var d := Vector3(sin(a) * r.x, 0, cos(a) * r.y)
			var o := Vector3(sin(a), 0, cos(a)) * thick
			if ring == 0:
				line[0].append(at + basis * (d + o * 0.5 + Vector3(0, thick * 0.5, 0)))
				line[1].append(at + basis * (d + o * 0.5 - Vector3(0, thick * 0.5, 0)))
			else:
				line[0].append(at + basis * (d + o * 0.5))
				line[1].append(at + basis * (d - o * 0.9))
			tint[0].append(color.lightened(0.2))
			tint[1].append(color)
		T.sheet(b, line, tint, at - basis.y * (r.x if ring == 1 else 0.0), glow)


## A raven's head looking along the basis' +z, [param s] long from nape to brow.
static func raven(b: Dictionary, at: Vector3, basis: Basis, s: float, plume: Array, beak: Color, eye: Color, crest := 3) -> void:
	ball(b, at, basis, Vector3(0.36, 0.38, 0.5) * s, plume, false, 8, 5)
	var path := T.curve([Vector3(0, 0.05, 0.36), Vector3(0, 0.08, 0.7), Vector3(0, -0.02, 0.98), Vector3(0, -0.24, 1.12)], 2)
	for i in path.size():
		path[i] = at + basis * ((path[i] as Vector3) * s)
	T.horn(b, path, [0.22 * s, 0.21 * s, 0.17 * s, 0.13 * s, 0.09 * s, 0.05 * s, 0.0], [beak.darkened(0.1), beak, beak.lightened(0.25)], false, 6)
	for side: float in [-1.0, 1.0]:
		T.jewel(b, at + basis * (Vector3(side * 0.3, 0.12, 0.26) * s), basis * Basis(Vector3.UP, side * 1.05), Vector3(0.1, 0.075, 0.06) * s, eye)
	for k in crest:
		var x := (k - (crest - 1) * 0.5)
		T.panel(b, at + basis * (Vector3(x * 0.16, 0.3, -0.1) * s), basis * Basis(Vector3.BACK, -x * 0.35) * Basis(Vector3.RIGHT, 2.25), s * (0.85 - 0.12 * absf(x)), s * 0.26, plume, null, "leaf", 0.0, 0.12, 0.0, 0.0, 0.0, false, 4)


## A flame of metal or cloth standing on [param root]: a panel turned upward, facing
## [param yaw] (radians, 0 the basis' +z), leaning out by [param lean]; [param curl]
## bends its tip further out (negative: back in).
static func flame(b: Dictionary, root: Vector3, basis: Basis, yaw: float, lean: float, long: float, width: float, ramp: Array, rim: Variant = null, curl := 0.0, sway := 0.0, shape := "flame", glow := false, rows := 5, edge := 0.005) -> void:
	T.panel(b, root, basis * Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI + lean) * Basis(Vector3.UP, PI), long, width, ramp, rim, shape, curl, 0.16, 0.0 if rows < 5 else long * 0.04, sway, edge, glow, rows)


## A rope of two strands along [param path] (closed when [param ring]).
static func rope(b: Dictionary, path: Array, r: float, one: Color, two: Color, sides := 6) -> void:
	var radii := []
	var ramp := []
	for i in path.size():
		radii.append(r * (1.0 if i % 2 == 0 else 0.86))
		ramp.append(one if i % 2 == 0 else two)
	T.horn(b, path, radii, ramp, false, sides)


## The points of an ellipse in the basis' xz plane, closed.
static func loop(at: Vector3, basis: Basis, r: Vector2, n: int, from := 0.0, to := 360.0) -> Array:
	var out := []
	for k in n + 1:
		var a := deg_to_rad(lerpf(from, to, float(k) / n))
		out.append(at + basis * Vector3(sin(a) * r.x, 0, cos(a) * r.y))
	return out
