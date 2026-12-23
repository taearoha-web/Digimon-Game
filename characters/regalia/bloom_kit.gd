extends RefCounted
## What the umbrella mage's wardrobe and umbrellas are trimmed with, cut with court_kit:
## blossoms, great bows, painted parasols, folding fans, strands of flowers, peacock
## feathers and breaking waves. b is StarGearArt's builder, colours are GearFinish's.

const C := preload("res://characters/regalia/court_kit.gd")


## Half a blossom petal: [how far out, half its width, how far its middle reaches].
const PETAL := [[0.1, 0.09, 0.1], [0.46, 0.4, 0.44], [0.84, 0.38, 0.76], [1.0, 0.15, 0.87]]
const SMALL := [[0.1, 0.09, 0.1], [0.66, 0.43, 0.6], [1.0, 0.17, 0.87]]

## An open blossom facing the basis' +z. [param ramp]: heart to tip.
## [param o]: n (petals), cup (how far they rise), trim (a gold edge peeping out behind),
## inner (the ramp of a second, smaller whorl), turn, small (true: cut for a tiny one).
static func blossom(b: Dictionary, at: Vector3, basis: Basis, r: float, ramp: Array, heart: Color, o := {}) -> void:
	var n: int = o.get("n", 5)
	var cup: float = o.get("cup", 0.26)
	var turn: float = o.get("turn", 0.0)
	var small: bool = o.get("small", r < 0.03)
	if o.get("trim") is Color:
		_whorl(b, at - basis.z * r * 0.05, basis, r * 1.13, [o.trim, o.trim], n, cup, turn, true)
	_whorl(b, at, basis, r, ramp, n, cup, turn, small)
	if o.get("inner") is Array:
		_whorl(b, at + basis.z * r * 0.12, basis, r * 0.66, o.inner, n, cup * 1.9, turn + PI / n, true)
	if small:
		C.turn(b, at + basis.z * r * 0.1, basis * Basis(Vector3.RIGHT, PI * 0.5), [Vector2(0.0, r * 0.16), Vector2(r * 0.22, 0.0)], [heart.lightened(0.12), heart], 5)
		return
	C.turn(b, at + basis.z * r * (0.1 if not o.has("inner") else 0.22), basis * Basis(Vector3.RIGHT, PI * 0.5), [Vector2(0.0, r * 0.17), Vector2(r * 0.15, r * 0.1), Vector2(r * 0.21, 0.0)], [heart.lightened(0.12), heart], 6)


static func _whorl(b: Dictionary, at: Vector3, basis: Basis, r: float, ramp: Array, n: int, cup: float, turn: float, small := false) -> void:
	var wide := 1.0 if n <= 5 else 5.4 / n
	for k in n:
		var face := basis * Basis(Vector3.BACK, turn + TAU * k / n)
		var pts := []
		var cols := []
		for row in (SMALL if small else PETAL):
			var u: float = row[0]
			var c := Tailor.shade(ramp, u)
			var z := cup * u * u
			pts.append([at + face * Vector3(-row[1] * wide, u, z) * r, at + face * Vector3(0, row[2], z - 0.09 * sin(PI * u)) * r, at + face * Vector3(row[1] * wide, u, z) * r])
			cols.append([c, c.darkened(0.1), c.darkened(0.03)])
		C.sheet(b, pts, cols, basis.z)


## A peony: four whorls of petals, dark at their hearts, closing over a gold one.
static func peony(b: Dictionary, at: Vector3, basis: Basis, r: float, ramp: Array, heart: Color, trim: Variant = null) -> void:
	if trim is Color:
		_whorl(b, at - basis.z * r * 0.05, basis, r * 1.06, [trim, trim], 7, 0.16, 0.0, true)
	for ring in 4:
		var u := ring / 3.0
		var tones := [Tailor.shade(ramp, 0.1 + 0.3 * u).darkened(0.34 - 0.1 * u), Tailor.shade(ramp, 0.15 + 0.45 * u), Tailor.shade(ramp, 0.4 + 0.6 * u)]
		_whorl(b, at + basis.z * r * (0.09 * ring), basis, r * (1.0 - 0.2 * ring), tones, [7, 6, 5, 4][ring], 0.16 + 0.34 * ring, 0.45 * ring, ring > 1)
	C.ball(b, at + basis.z * r * 0.38, r * 0.13, heart, 6)


## A bow tied in broad silk, facing the basis' +z, [param s] from its knot to the end of a
## loop: two loops to a side like a butterfly's wings, their dark insides, and its tails.
## [param o]: rise (how far the upper loops lift, radians), low (the lower pair's size), tails
## (their length), wide (their width), tail (their ramp), end, kick, gem [colour, setting].
static func bow(b: Dictionary, at: Vector3, basis: Basis, s: float, ramp: Array, inside: Color, trim: Color, o := {}) -> void:
	var tails: float = o.get("tails", 0.0)
	var rise: float = o.get("rise", 0.36)
	var low: float = o.get("low", 0.78)
	var edge := maxf(s * 0.05, 0.006)
	if tails > 0.0:
		var tail: Array = o.get("tail", ramp)
		for side: float in [-1.0, 1.0]:
			var turn := basis * Basis(Vector3.BACK, side * 0.2)
			var w: float = o.get("wide", s * 0.46)
			C.strip(b, C.fall(at + basis * Vector3(side * s * 0.1, 0, -0.004), turn, tails * (1.0 if side < 0.0 else 0.88), float(o.get("kick", 0.05)), side * 0.03, 5), basis.z, func(u: float) -> float: return w * lerpf(0.5, 1.0, smoothstep(0.0, 0.7, u)), tail, {"trim": trim, "edge": edge, "bulge": 0.16, "end": String(o.get("end", "swallow")), "tip": 0.05 if o.get("end", "swallow") == "point" else 0.035})
	for side: float in [-1.0, 1.0]:
		if low > 0.0:
			C.petal(b, at + basis * Vector3(side * s * 0.05, -s * 0.03, 0.0), basis * Basis(Vector3.BACK, -side * (PI * 0.5 + 0.5)) * Basis(Vector3.RIGHT, 0.1), s * low, s * low * 0.62, "heart", [ramp[0], ramp[-1]], trim, {"rows": 4, "bulge": 0.3, "edge": edge})
		var up := basis * Basis(Vector3.BACK, -side * (PI * 0.5 - rise)) * Basis(Vector3.RIGHT, 0.16)
		var foot := at + basis * Vector3(side * s * 0.05, s * 0.02, 0.008)
		C.petal(b, foot, up, s, s * 0.74, "heart", ramp, trim, {"rows": 5, "bulge": 0.3, "edge": edge})
		C.petal(b, foot + up * Vector3(0, s * 0.18, s * 0.2), up, s * 0.62, s * 0.36, "leaf", [inside, inside.lightened(0.1)], null, {"rows": 3, "bulge": 0.04})
	C.petal(b, at + basis * Vector3(0, -s * 0.17, s * 0.13), basis, s * 0.36, s * 0.3, "tongue", [ramp[0], ramp[-1]], trim, {"rows": 3, "bulge": 0.5, "edge": edge * 0.8})
	if o.get("gem") is Array:
		C.gem(b, at + basis * Vector3(0, 0, s * 0.27), basis, Vector3(s * 0.2, s * 0.24, s * 0.1), o.gem[0], o.gem[1])


## An open parasol, its rim in the basis' xz plane at [param at], its crown [param h] up +y:
## [param n] panels in the colours of [param silks] in turn, gold ribs, a hem of [param hem].
## [param o]: rim (how far the edge reaches out (+) or in (-) between the ribs), up (the rib
## ends' flick), curve (how round: 0.6 a cone .. 1.45 a dome), from, to (degrees), band (the
## hem's share of the radius), beads (a colour), rib (their width), across.
static func parasol(b: Dictionary, at: Vector3, basis: Basis, r: float, h: float, n: int, silks: Array, rib: Color, hem: Color, o := {}) -> void:
	var from: float = o.get("from", 0.0)
	var to: float = o.get("to", 360.0)
	var rim: float = o.get("rim", 0.1)
	var up: float = o.get("up", 0.0)
	var curve: float = o.get("curve", 1.3)
	var band: float = o.get("band", 0.12)
	var across: int = o.get("across", 4)
	var step := (to - from) / n
	var place := func(u: float, deg: float, f: float) -> Vector3:
		var a := deg_to_rad(deg)
		var out := sin(u * curve) / sin(curve) * (1.0 + rim * f * u * u)
		var y := h * (cos(u * curve) - cos(curve)) / (1.0 - cos(curve)) - r * 0.045 * f * sin(PI * minf(u, 1.0)) + up * r * pow(u, 4.0) * (1.0 - f)
		return at + basis * Vector3(sin(a) * r * out, y, cos(a) * r * out)
	for i in n:
		var silk: Color = silks[i % silks.size()]
		var pts := []
		var cols := []
		var outs := []
		for row in [[0.02, 0], [0.4, 0], [0.74, 0], [1.0 - band, 0], [1.0 - band, 1], [1.0 - band * 0.5, 2], [1.0, 1]]:
			var line: PackedVector3Array = []
			var tint: PackedColorArray = []
			var out: PackedVector3Array = []
			for j in across + 1:
				var x := float(j) / across
				var f := sin(PI * x)
				var deg := from + step * (i + x)
				line.append((place.call(row[0], deg, f) as Vector3) + basis.y * (0.0 if row[1] == 0 else r * 0.008 * row[1]))
				tint.append(silk.darkened(0.16 * (1.0 - float(row[0])) + 0.08 * (1.0 - f)) if row[1] == 0 else (hem.lightened(0.1) if row[1] == 2 else hem))
				out.append(basis * Vector3(sin(deg_to_rad(deg)), 0.9, cos(deg_to_rad(deg))))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		C.sheet(b, pts, cols, outs)
	var wide: float = o.get("rib", r * 0.045)
	for i in (n if to - from >= 359.0 else n + 1):
		var deg := from + step * i
		var path := []
		for u: float in [0.05, 0.4, 0.74, 1.02]:
			path.append((place.call(u, deg, 0.0) as Vector3) + basis.y * r * 0.018)
		C.strip(b, path, basis * Vector3(sin(deg_to_rad(deg)) * 0.6, 1.0, cos(deg_to_rad(deg)) * 0.6), wide, [rib, rib], {"bulge": 0.6})
		if o.get("beads") is Color:
			C.ball(b, place.call(1.04, deg, 0.0), r * 0.05, o.beads, 5)


## A folding fan facing the basis' +z round [param at]: [param n] pleats of [param silks]
## between [param r0] and [param r1], from [param from] to [param to] degrees (0 up), its
## sticks and its hem. [param o]: fold (the pleats' depth), rim (each pleat's round), band,
## sticks (they run in to this radius), ramp (true: the silks are ramps), beads.
static func fan(b: Dictionary, at: Vector3, basis: Basis, r0: float, r1: float, from: float, to: float, n: int, silks: Array, stick: Color, hem: Color, o := {}) -> void:
	var fold: float = o.get("fold", 0.012)
	var rim: float = o.get("rim", 0.03)
	var band: float = o.get("band", 0.016)
	var inner: float = o.get("sticks", r0 * 0.35)
	var step := (to - from) / n
	var place := func(k: int, x: float, r: float) -> Vector3:
		var a := deg_to_rad(from + step * (k + x))
		var z := fold * ((x if k % 2 == 0 else 1.0 - x) - 0.5) * r / r1
		return at + basis * Vector3(sin(a) * r, cos(a) * r, z)
	for k in n:
		var silk: Variant = silks[k % silks.size()]
		var ramp: Array = silk if silk is Array else [(silk as Color).darkened(0.18), silk, silk]
		var pts := []
		var cols := []
		for row in [[0.0, 0], [0.5, 0], [1.0, 0], [1.0, 1], [1.0, 2]]:
			var line: PackedVector3Array = []
			var tint: PackedColorArray = []
			for j in 3:
				var x := j * 0.5
				var r := lerpf(r0, r1 - band, row[0]) + band * (0.0 if row[1] < 2 else 1.0) + rim * r1 * sin(PI * x) * (float(row[0]) * float(row[0]))
				line.append(place.call(k, x, r))
				tint.append(Tailor.shade(ramp, row[0]).darkened(0.0 if k % 2 == 0 else 0.08) if row[1] == 0 else hem.lightened(0.06 * (row[1] - 1)))
			pts.append(line)
			cols.append(tint)
		C.sheet(b, pts, cols, basis.z)
	for k in n + 1:
		var a := deg_to_rad(from + step * k)
		var d := basis * Vector3(sin(a), cos(a), 0)
		var side := basis * Vector3(cos(a), -sin(a), 0)
		var lift := basis.z * (fold * 0.5 + 0.003)
		var w := r1 * 0.013
		for face: float in [1.0, -1.0]:
			C.sheet(b, [[at + d * inner - side * w * 0.7 + lift * face, at + d * inner + side * w * 0.7 + lift * face], [at + d * (r1 + 0.004) - side * w + lift * face, at + d * (r1 + 0.004) + side * w + lift * face]], [[stick, stick], [stick.lightened(0.1), stick]], basis.z * face)
		if o.get("beads") is Color:
			C.ball(b, at + d * (r1 + 0.012), r1 * 0.03, o.beads, 5)


## A strand of [param n] flowers hanging from [param at] on a gold thread, smaller as they
## go, a drop at its end.
static func strand(b: Dictionary, at: Vector3, basis: Basis, length: float, n: int, r: float, tones: Array, heart: Color, drop: Variant = null, thread: Variant = null) -> void:
	var gold: Color = thread if thread is Color else heart
	StarGearArt._line(b, [at, at + basis * Vector3(0, -length * 0.5, 0.004), at + basis * Vector3(0, -length, 0)], 0.0028, gold)
	for k in n:
		var u := (k + 0.6) / float(n)
		blossom(b, at + basis * Vector3((0.12 if k % 2 == 0 else -0.12) * r, -length * u * 0.92, 0.006), basis * Basis(Vector3.BACK, 0.5 * k), r * (1.0 - 0.36 * u), tones[k % tones.size()], heart, {"small": true})
	if drop is Color:
		C.gem(b, at + basis * Vector3(0, -length - r * 0.55, 0), basis, Vector3(r * 0.62, r * 1.0, r * 0.4), drop, gold, "drop")


## A peacock's feather standing up the basis' +y: gold shaft, a broad eye near its tip.
static func eye(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, ramp: Array, trim: Color, ring: Color, pupil: Color, o := {}) -> void:
	var set := {"both": true, "back": ramp, "rows": 5, "edge": maxf(w * 0.07, 0.006), "bulge": 0.14}
	set.merge(o, true)
	C.petal(b, at, basis, h, w, "heart", ramp, trim, set)
	var lean: float = o.get("lean", 0.0)
	var mid := at + basis * Vector3(float(o.get("sway", 0.0)) * 0.5, h * 0.68, lean * 0.46 + w * 0.13)
	var turn := basis * Basis(Vector3.RIGHT, atan2(lean * 1.36, h))
	C.petal(b, mid - turn.y * w * 0.36, turn, w * 0.74, w * 0.62, "round", [ring, ring.lightened(0.15)], null, {"rows": 3, "bulge": 0.1})
	C.gem(b, mid + turn.z * w * 0.05, turn, Vector3(w * 0.32, w * 0.4, w * 0.16), pupil, trim, "drop", 6)


## A breaking wave in the basis' xy plane, its crest curling over towards +x * [param side]:
## bands of water, one inside the other, rimmed in [param trim].
static func wave(b: Dictionary, at: Vector3, basis: Basis, s: float, side: float, tones: Array, trim: Color, foam: Variant = null) -> void:
	var line := [Vector2(-0.42, -0.5), Vector2(-0.4, 0.05), Vector2(-0.16, 0.52), Vector2(0.24, 0.66), Vector2(0.52, 0.42), Vector2(0.46, 0.12), Vector2(0.22, 0.08), Vector2(0.18, 0.26)]
	for k in tones.size():
		var path := []
		var small := 1.0 - 0.27 * k
		for p: Vector2 in line:
			path.append(at + basis * Vector3(side * (p.x * small + 0.09 * k) * s, (p.y * small - 0.06 * k) * s, 0.006 * k))
		C.strip(b, Tailor.curve(path, 2), basis.z, func(u: float) -> float: return s * small * 0.38 * lerpf(1.0, 0.34, u), [(tones[k] as Color).darkened(0.12), tones[k], (tones[k] as Color).lightened(0.12)], {"trim": trim, "edge": s * 0.026, "bulge": 0.34, "end": "round", "tip": s * 0.04})
	if foam is Color:
		for q in [[-0.36, 0.5, 0.075], [-0.08, 0.78, 0.09], [0.32, 0.86, 0.07]]:
			C.ball(b, at + basis * Vector3(side * q[0] * s, q[1] * s, 0.0), q[2] * s, foam, 6)


## A crescent moon, its horns up, [param r] to the middle of its belly.
static func moon(b: Dictionary, at: Vector3, basis: Basis, r: float, metal: Color, belly := 0.2) -> void:
	var rows := [[], [], []]
	var tint := [[], [], []]
	for face: float in [1.0, -1.0]:
		for k in 15:
			var a := deg_to_rad(lerpf(-150.0, 150.0, k / 14.0))
			var d := basis * Vector3(sin(a), -cos(a), 0)
			var half := r * belly * pow(maxf(0.0, cos(a * 0.6)), 1.1) + r * 0.008
			var mid := at + d * (r - half)
			for e in 3:
				rows[e].append(mid + d * half * (e - 1) + basis.z * face * (half * 0.55 if e == 1 else 0.0))
				tint[e].append(metal.lightened(0.14) if e == 1 else metal)
		C.sheet(b, rows, tint, basis.z * face)
		rows = [[], [], []]
		tint = [[], [], []]
