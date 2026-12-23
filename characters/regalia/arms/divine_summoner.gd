extends RefCounted
## เทพ: the summoner's divine lantern and book of pacts, drawn in the finish of today's
## outfits after the models they were born as. The lantern: a crook of braided night blue, a
## rose pearl at its neck, a violet soul in a gilt lamp hung with paper charms, and the great
## butterfly, teal above and violet below, perched on the bend. The book: it stands open on
## those same wings before a ring of rose light, its writing aglow. (The hand at the origin,
## +Y up the shaft; the book's spine lies along the hand, its pages to +Z.)

const R := preload("res://characters/regalia/robe_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const Shaman := preload("res://characters/regalia/summoner_regalia.gd")
const L := preload("res://characters/regalia/arms/lantern_arms.gd")
const FACE := Basis.IDENTITY
const LAMP := L.LAMP
## Half the angle the book stands open.
const OPEN := 0.86


static func draw(root: Node3D, kind: String) -> bool:
	if kind not in ["lantern", "tome"]:
		return false
	var key := "arms_divine_%s_summoner" % kind
	if not StarGearArt._cache.has(key):
		var own := StarGearArt._builder()
		own["motif"] = "summoner"
		var q := {
			"g": Shaman.ORACLE,
			"metal": GearFinish.metal(Color("ecbc58")), "night": GearFinish.satin(Color("22308e")), "deep": GearFinish.satin(Color("141f66")),
			"white": GearFinish.pearl(Color("fdf9ff")), "second": GearFinish.satin(Color("c23a34")), "teal": GearFinish.satin(Color("12b4ae")), "sea": GearFinish.satin(Color("0a5f78")),
			"violet": GearFinish.satin(Color("a072ff")), "plum": GearFinish.satin(Color("5a2cc4")), "rose": GearFinish.gem(Color("ff62bc")), "soul": GearFinish.gem(Color("8a4dff")),
			"gem": GearFinish.gem(Color("8a4dff")), "gem2": GearFinish.gem(Color("ff62bc"))}
		if kind == "lantern":
			_lantern(own, q)
			var b := StarGearArt._builder()
			b["motif"] = "summoner"
			R.K.add(b, own, L.SWING)
			own = b
		else:
			_tome(own, q)
		StarGearArt._store(key, own)
	StarGearArt._attach(root, key)
	root.set_meta("star_gear", true)
	return true


# --- The butterfly ----------------------------------------------------------------------

const FORE := [Vector2(0.03, 0.18), Vector2(0.15, 0.45), Vector2(0.35, 0.68), Vector2(0.58, 0.79), Vector2(0.76, 0.72), Vector2(0.74, 0.53), Vector2(0.63, 0.38), Vector2(0.6, 0.23), Vector2(0.42, 0.1), Vector2(0.24, 0.04), Vector2(0.08, 0.0)]
const HIND := [Vector2(0.08, 0.04), Vector2(0.28, 0.05), Vector2(0.49, -0.01), Vector2(0.55, -0.16), Vector2(0.46, -0.27), Vector2(0.41, -0.36), Vector2(0.45, -0.62), Vector2(0.29, -0.43), Vector2(0.14, -0.31), Vector2(0.03, -0.1)]


## One side ([param s]) of the butterfly's wings from [param at], [param size] its reach, its
## face to the basis' +z: the fore wing of teal over the hind wing of violet, bordered in
## gold, veined and set with pearls along the edge. Both sides are drawn.
static func _wings(b: Dictionary, at: Vector3, basis: Basis, s: float, size: float, q: Dictionary, spots := true) -> void:
	for part in 2:
		var line: Array = HIND if part == 0 else FORE
		var deep: Color = q.plum if part == 0 else q.sea
		var lit: Color = q.violet if part == 0 else q.teal
		var root := Vector2(0.03, 0.0)
		for face: float in [1.0, -1.0]:
			var pts := []
			var cols := []
			for u: float in [0.0, 0.5, 0.87, 0.87, 1.0]:
				var row := []
				var tint := []
				var edge := cols.size() >= 3
				for k in line.size():
					var p := root.lerp(line[k], u)
					var lift := 0.05 * sin(PI * u) + (0.012 if edge and u < 1.0 else 0.0) * face
					row.append(at + basis * (Vector3(p.x * s, p.y, lift - 0.14 * p.x * p.x * (1.0 if part == 1 else 0.4) + (0.02 * part - 0.01)) * size))
					tint.append(q.metal if edge else (deep.lerp(lit, u * 1.15).lightened(0.3 * u * u) if k % 2 == 1 else deep.lerp(lit, u * 0.6)))
				pts.append(row)
				cols.append(tint)
			R.weave(b, pts, cols, basis.z * face)
	if spots:
		for face in 2:
			var turn := basis * Basis(Vector3.UP, PI * face)
			for p: Vector2 in [Vector2(0.58, 0.63), Vector2(0.45, 0.37), Vector2(0.4, -0.13)]:
				R.stone(b, at + basis * Vector3(p.x * s, p.y, 0.022 - 0.14 * p.x * p.x) * size + turn.z * size * 0.02, turn * R.spun((-30.0 if face == 0 else 30.0) * s), Vector3(0.09, 0.13, 0.03) * size, q.white if p.y > 0.0 else q.rose, null, "drop", 6)


## Its body: gold rings, a violet stone for the thorax, feelers that curl.
static func _body(b: Dictionary, at: Vector3, basis: Basis, size: float, q: Dictionary) -> void:
	R.lathe(b, at, basis, [[0.34 * size, 0.01, q.metal], [0.27 * size, 0.06 * size, q.metal], [0.2 * size, 0.035 * size, q.metal], [0.1 * size, 0.075 * size, q.metal], [0.0, 0.05 * size, q.metal], [-0.3 * size, 0.004, q.metal]], 7)
	for face in 2:
		var turn := basis * Basis(Vector3.UP, PI * face)
		R.stone(b, at + basis * Vector3(0, 0.1, 0) * size + turn.z * 0.055 * size, turn, Vector3(0.13, 0.17, 0.08) * size, q.rose, q.metal, "drop", 7)
	for s: float in [-1.0, 1.0]:
		var path := []
		for p in [Vector3(0.02, 0.3, 0), Vector3(0.09, 0.52, 0.02), Vector3(0.2, 0.66, 0.02), Vector3(0.27, 0.6, 0.02)]:
			path.append(at + basis * (Vector3(p.x * s, p.y, p.z) * size))
		R.tube(b, path, [0.018 * size, 0.014 * size, 0.013 * size, 0.026 * size], [q.metal, q.metal], 4)


# --- The lantern ------------------------------------------------------------------------

static func _lantern(b: Dictionary, q: Dictionary) -> void:
	_braid(b, q)
	# The bend: night blue wound with gold, leaves and two tines of the oracle's antlers.
	var hook := L._crook(b, 0.06, [q.night, q.night, q.metal], 0.0, 7)
	var thread := []
	var thin := []
	for i in hook.size():
		var a := 1.15 * i
		var w := lerpf(0.062, 0.02, pow(float(i) / (hook.size() - 1), 1.5))
		thread.append((hook[i] as Vector3) + Vector3(sin(a) * 0.7, sin(a) * 0.7, cos(a)) * w)
		thin.append(0.014)
	R.tube(b, thread, thin, [q.metal, q.metal], 3)
	for e in [[1, Vector3(0.75, 0.75, 0), 0.24], [10, Vector3(-0.7, 0.9, 0), 0.24]]:
		var at: Vector3 = hook[e[0]]
		var way := (e[1] as Vector3).normalized()
		var long: float = e[2]
		R.tube(b, Tailor.curve([at, at + way * long * 0.55, at + way * long * 0.85 + Vector3(-0.3 * signf(way.x), 0.5, 0) * long * 0.6], 2), [0.034, 0.034, 0.028, 0.018, 0.003], [q.metal, q.metal], 5)
	# The rose pearl at the neck, held in a flower.
	R.ball(b, Vector3(0, 1.2, 0), 0.1, [GearFinish.gem(Color("ff9ad8")), q.rose, GearFinish.gem(Color("d8308c"))], 9, 6)
	R.petals(b, Vector3(0, 1.1, 0), Vector2(0.04, 0.04), 6, 0.0, 360.0, 136.0, 0.19, 0.13, "round", q.metal, [q.rose, GearFinish.satin(Color("ffd6ee"))], 0.03, 0.2, 0.0, 2, 0.18, GearFinish.satin(Color("ff9ad0")))
	# The butterfly on the crown of the bend, its face the way the bearer looks.
	var perch := Vector3(-0.27, 1.62, 0)
	var ahead := Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0))
	_body(b, perch, ahead, 0.62, q)
	for s: float in [-1.0, 1.0]:
		_wings(b, perch, ahead * Basis(Vector3.UP, -s * 0.38), s, 0.74, q)
	# The teal halo above.
	Weaver.ring(b, perch + Vector3(0, 0.62, 0), Basis(Vector3(0, 0, 1), deg_to_rad(12.0)) * Basis(Vector3.RIGHT, PI * 0.5), 0.17, 0.016, Color("58fbe8"), true, 0.0, 360.0, 18)
	L._chain(b, q.metal, L.HOOK, 1)
	_lamp(b, q)


## The shaft: two cords braided round a gold thread, turned rings, a grip in red silk.
static func _braid(b: Dictionary, q: Dictionary) -> void:
	for part in [[-0.68, -0.23, 1.0], [0.23, 1.1, 2.2]]:
		var n := int(6.5 * float(part[2])) + 1
		for strand in 3:
			var path := []
			var radii := []
			for i in n + 1:
				var u := float(i) / n
				var a := TAU * (float(part[2]) * u + float([0.0, 0.5, 0.25][strand]))
				path.append(Vector3(sin(a), 0, cos(a)) * float([0.032, 0.032, 0.054][strand]) + Vector3(0, lerpf(part[0], part[1], u), 0))
				radii.append([0.038, 0.038, 0.013][strand])
			R.tube(b, path, radii, [[q.night, q.deep, q.metal][strand]], 3 if strand == 2 else 5)
	var w := 0.064
	var m: Color = q.metal
	R.lathe(b, Vector3.ZERO, FACE, [[0.26, w * 0.9, m], [0.24, w * 1.5, m], [0.2, w * 1.5, m], [0.17, w * 1.1, m], [0.17, w, q.second], [0.06, w * 1.14, q.second], [-0.06, w, q.second], [-0.17, w * 1.08, q.second], [-0.17, w * 1.1, m], [-0.2, w * 1.5, m], [-0.24, w * 1.5, m], [-0.26, w * 0.9, m]], 8)
	R.lathe(b, Vector3(0, 0.68, 0), FACE, [[0.045, w, m], [0.02, w * 1.5, m], [-0.02, w * 1.5, m], [-0.045, w, m]], 8)
	R.lathe(b, Vector3(0, 1.08, 0), FACE, [[0.05, 0.06, m], [0.02, 0.1, m], [-0.03, 0.1, m], [-0.08, 0.055, m]], 8)
	R.lathe(b, Vector3(0, -0.68, 0), FACE, [[0.05, 0.06, m], [0.02, 0.1, m], [-0.02, 0.1, m], [-0.07, 0.045, m]], 8)
	Weaver.crystal(b, Vector3(0, -0.72, 0), Basis(Vector3.BACK, PI), 0.1, 0.17, q.rose, false, 6, 0.3)


## A violet soul in a cage of gold under a swept roof, charms of white paper beneath.
static func _lamp(b: Dictionary, q: Dictionary) -> void:
	var m: Color = q.metal
	R.ball(b, LAMP, 0.185, [Color("e3ccff"), Color("a86bff"), Color("7a35f0")], 12, 7, FACE, 1.08, true)
	for face in 2:
		var turn := Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)) * Basis(Vector3.UP, PI * face)
		Weaver.star(b, LAMP + turn.z * 0.18, turn, 0.075, 4, m, false, 0.3, 0.3, 1.0, 1.5)
	L._cage(b, LAMP, 6, [Vector2(0.09, 0.24), Vector2(0.205, 0.16), Vector2(0.24, 0.0), Vector2(0.205, -0.16), Vector2(0.1, -0.25)], [0.012, 0.018, 0.024, 0.018, 0.012], 0.02, m)
	Weaver.ring(b, LAMP, Basis(Vector3.BACK, 0.35) * Basis(Vector3.RIGHT, PI * 0.5), 0.262, 0.012, m, false, 0.0, 360.0, 18)
	L._roof(b, LAMP + Vector3(0, 0.2, 0), 0.275, 0.12, 6, q.night, m)
	R.lathe(b, LAMP + Vector3(0, -0.24, 0), FACE, [[0.035, 0.12, m], [0.01, 0.17, m], [-0.02, 0.15, m], [-0.06, 0.06, m], [-0.1, 0.045, m], [-0.14, 0.003, m]], 8)
	for k in 3:
		var turn := R.turned(120.0 * k - 90.0)
		var from := LAMP + turn * Vector3(0, -0.25, 0.115)
		R.sash(b, [from, from + turn * Vector3(0.0, -0.13, 0.03), from + turn * Vector3(0.0, -0.26, 0.01)], turn.x, 0.085, [q.white, q.white], q.second, 1.15, turn.z)
		R.stone(b, from + turn * Vector3(0, -0.13, 0.04), turn, Vector3(0.035, 0.035, 0.012), q.rose, null, "oval", 5)
	for s: float in [-1.0, 1.0]:
		Shaman._bell(b, LAMP + Vector3(0, 0.2, s * 0.25), 0.075, q)


# --- The book ---------------------------------------------------------------------------

static func _tome(b: Dictionary, q: Dictionary) -> void:
	var m: Color = q.metal
	var c := Vector3(0, 0.06, 0.05)
	var w := 0.4
	var h := 0.54
	# The spine: a roll of night blue with raised bands and a rose at either end.
	R.lathe(b, c, FACE, [[h * 0.5 + 0.05, 0.004, m], [h * 0.5 + 0.02, 0.04, m], [h * 0.5, 0.056, m], [h * 0.5 - 0.03, 0.056, m], [h * 0.5 - 0.03, 0.048, q.night], [0.07, 0.048, q.night], [0.07, 0.058, m], [0.03, 0.058, m], [0.03, 0.048, q.night], [-0.03, 0.048, q.night], [-0.03, 0.058, m], [-0.07, 0.058, m], [-0.07, 0.048, q.night], [-h * 0.5 + 0.03, 0.048, q.night], [-h * 0.5 + 0.03, 0.056, m], [-h * 0.5, 0.056, m], [-h * 0.5 - 0.02, 0.04, m], [-h * 0.5 - 0.05, 0.004, m]], 8)
	for s: float in [-1.0, 1.0]:
		var out := Vector3(s * sin(OPEN), 0, cos(OPEN))
		var n := Vector3(s * cos(OPEN), 0, -sin(OPEN))
		var side := Basis(Vector3.UP.cross(n), Vector3.UP, n)
		var mid := c + out * (w * 0.5 + 0.03)
		_board(b, q, mid, side, w, h)
		# The wings the book is borne on, wider than its boards.
		_wings(b, c + out * 0.05 - n * 0.018 + Vector3(0, 0.03, 0), side * R.spun(-14.0 * s), -s, 0.78, q, false)
		_pages(b, q, c + out * 0.035 - n * 0.032, out, -n, w - 0.045, h - 0.07)
	# One leaf turning of itself.
	var turning := []
	var tint := []
	for v: float in [-1.0, 1.0]:
		var row := []
		var tone := []
		for k in 5:
			var u := k / 4.0
			row.append(c + Vector3(0.13 * sin(u * 2.4) - 0.02, v * (h * 0.5 - 0.05) + 0.05 * u * u, 0.04 + 0.33 * u))
			tone.append(Color("fff4dc").lerp(Color("ffd8f0"), u))
		turning.append(row)
		tint.append(tone)
	for face: float in [1.0, -1.0]:
		R.weave(b, turning, tint, Vector3(face, 0, 0))
	# The ring of rose light it opens before.
	for r: float in [0.44, 0.36]:
		Weaver.ring(b, c + Vector3(0, 0.0, 0.03), FACE, r, 0.013 if r > 0.4 else 0.009, Color("ff8ad6"), true, 0.0, 360.0, 24)
	for k in 8:
		var a := TAU * k / 8.0
		Weaver.star(b, c + Vector3(sin(a) * 0.4, cos(a) * 0.4, 0.03), R.spun(-45.0 * k), 0.034, 4, Color("ffc4ec"), true, 0.4, 0.3, 1.0, 1.0)
	# A ribbon of the oracle's red, a paper charm and a bell at its end.
	R.sash(b, Tailor.curve([c + Vector3(0.02, -h * 0.5, 0.02), c + Vector3(0.05, -h * 0.5 - 0.1, 0.05), c + Vector3(0.03, -h * 0.5 - 0.22, 0.02)], 2), Vector3.RIGHT, 0.055, [q.second, q.second], m, 1.3, Vector3(0, 0, 1))
	Shaman._bell(b, c + Vector3(0.03, -h * 0.5 - 0.21, 0.02), 0.075, q)


## A cover: night blue in a frame of gold, gold corners, a flower of the oracle's about a
## violet stone in a ring of teal light.
static func _board(b: Dictionary, q: Dictionary, mid: Vector3, side: Basis, w: float, h: float) -> void:
	var m: Color = q.metal
	var yaw := Vector3(0, rad_to_deg(atan2(side.z.x, side.z.z)), 0)
	StarGearArt._part(b, MeshKit.box(), m, mid, Vector3(w + 0.012, h + 0.012, 0.024), yaw)
	StarGearArt._part(b, MeshKit.box(), q.night, mid, Vector3(w - 0.036, h - 0.036, 0.036), yaw)
	var front := mid + side.z * 0.017
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			R.leaf(b, front + side * Vector3(x * w * 0.49, y * h * 0.49, 0.0), side * R.spun(rad_to_deg(atan2(-x, -y))), 0.16, 0.13, "flame", m, [m, m], 0.0, 0.14, 0.0, 0.006, 3, 0.2)
	R.ring(b, front, side, 0.118, 0.012, 0.014, m, null, false, 16)
	Weaver.ring(b, front + side.z * 0.004, side, 0.098, 0.006, Color("58fbe8"), true, 0.0, 360.0, 16)
	for k in 6:
		R.leaf(b, front + side.z * 0.004, side * R.spun(60.0 * k), 0.085, 0.066, "round", m, [q.rose, q.rose], 0.0, 0.2, 0.0, 0.0, 2, 0.2)
	R.stone(b, front + side.z * 0.012, side, Vector3(0.062, 0.062, 0.034), q.soul, m, "oval", 7)
	for y: float in [-1.0, 1.0]:
		R.stone(b, front + side * Vector3(0, y * h * 0.33, 0), side, Vector3(0.04, 0.055, 0.018), q.white, m, "drop", 6)


## A block of leaves swelling from the spine, lines of rose light written on it.
static func _pages(b: Dictionary, q: Dictionary, foot: Vector3, out: Vector3, up: Vector3, w: float, h: float) -> void:
	var top := []
	var base := []
	var n := 5
	for k in n + 1:
		var u := float(k) / n
		base.append(foot + out * w * u)
		top.append(foot + out * w * u + up * (0.012 + 0.052 * pow(sin(PI * minf(1.0, 0.12 + u * 0.88)), 0.7) + 0.022 * u))
	var paper := Color("fff6e2")
	var y := Vector3(0, h * 0.5, 0)
	var face := [[], []]
	var tint := [[], []]
	for k in n + 1:
		for e in 2:
			face[e].append((top[k] as Vector3) + y * (1.0 - 2.0 * e))
			tint[e].append(paper.darkened(0.2 * pow(1.0 - float(k) / n, 3.0)))
	R.weave(b, face, tint, up)
	for e: float in [1.0, -1.0]:
		var lip := [[], []]
		var tone := [[], []]
		for k in n + 1:
			lip[0].append((top[k] as Vector3) + y * e)
			lip[1].append((base[k] as Vector3) + y * e)
			tone[0].append(Color("f3dfb6"))
			tone[1].append(Color("d9bd88"))
		R.weave(b, lip, tone, y.normalized() * e)
	R.weave(b, [[(top[n] as Vector3) + y, (top[n] as Vector3) - y], [(base[n] as Vector3) + y, (base[n] as Vector3) - y]], [[Color("f3dfb6"), Color("f3dfb6")], [Color("d9bd88"), Color("d9bd88")]], out)
	for k in 6:
		var at := Vector3(0, h * (0.36 - 0.14 * k), 0)
		var reach := [5, 4, 5, 5, 3, 4][k] as int
		var line := [[], []]
		var glow := [[], []]
		for j in range(1, reach):
			for e in 2:
				line[e].append((top[j] as Vector3) + up * 0.004 + at + Vector3(0, 0.009 * (1.0 - 2.0 * e), 0))
				glow[e].append(Color("ff6ac8"))
		R.weave(b, line, glow, up, false, true)
