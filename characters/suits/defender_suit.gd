extends RefCounted
## The defender's Chatur set (ClassSuit): the knight of the ice keep, silver steel over
## slate with blue ice in it. He: a helm open to the sky with a comb and small wings, close shoulder
## lames, a steel leaf on either hip, two slate tails. She: a winged diadem, a pointed
## shoulder plate, ribbons that freeze towards their ends. A tower shield round a great cut
## of ice.

const K := preload("res://characters/regalia/regal_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")

const PALETTE := {"metal": Color("b9c6d3"), "edge": Color("e6eef6"), "cloth": Color("3a4656"), "gem": Color("58c4f5"),
	"dark": Color("232c38"), "glow": Color("9be4ff"), "slate": Color("50627c"), "ice": Color("9be4ff"), "frost": Color("d8f3ff")}
const PARTS := {"armor": ["pauldron", "belt"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"greatshield": 1.0}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _diadem(b, p) if girl else _helm(b, p)
		"pauldron": _shoulder(b, p, side, girl)
		"belt": _ribbons(b, p) if girl else _tails(b, p)


static func _out(deg: float) -> Vector3:
	return Vector3(sin(deg_to_rad(deg)), 0, cos(deg_to_rad(deg)))


# --- The head -----------------------------------------------------------------------

## A band of steel with enamel let into it, [param half] degrees either side of the brow;
## [param low] and [param high]: Callable(degrees) -> the height of its edges.
static func _band(b: Dictionary, p: Dictionary, half: float, low: Callable, high: Callable, bead: float, off := 0.004, n := 34) -> void:
	var slate := GearFinish.metal(p.slate)
	var steel: Color = p.metal
	var pts := []
	var cols := []
	var outs := []
	for r in 9:
		pts.append([])
		cols.append([])
		outs.append([])
	for j in n + 1:
		var deg: float = lerpf(-half, half, float(j) / n)
		var lo: float = low.call(deg)
		var hi: float = high.call(deg)
		var rows := [[hi, -0.003, steel.darkened(0.2)], [hi, 0.004, p.edge], [hi - bead * 0.7, 0.0058, p.edge], [hi - bead * 1.3, 0.003, steel], [hi - bead * 1.3, 0.003, slate],
			[lo + bead * 1.3, 0.003, slate], [lo + bead * 1.3, 0.003, steel], [lo + bead * 0.6, 0.0062, p.edge], [lo, -0.003, steel.darkened(0.2)]]
		for r in 9:
			pts[r].append(ClassSuit.skull(deg, rows[r][0], off + float(rows[r][1])))
			cols[r].append(rows[r][2])
			outs[r].append(_out(deg) + Vector3(0, 0.3 if r < 4 else -0.1, 0))
	H.grid(b, pts, cols, outs)


## His helm, open at the crown and the nape: one sheet of steel from temple to temple, its
## brow drawn up to a point, its cheeks let down before the ears; a wing at either temple.
static func _helm(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var slate := GearFinish.metal(p.slate)
	var low := func(d: float) -> float:
		return 0.206 - 0.022 * exp(-d * d / 200.0) - 0.096 * exp(-pow((absf(d) - 73.0) / 12.5, 2.0)) + 0.016 * smoothstep(84.0, 118.0, absf(d))
	var high := func(d: float) -> float:
		return 0.236 + 0.046 * pow(maxf(0.0, 1.0 - absf(d) / 34.0), 1.5) + 0.016 * exp(-pow((absf(d) - 80.0) / 22.0, 2.0))
	# From the lower edge up: [share of the height, depth from that edge, lift, colour].
	var rows := [[0.0, 0.0, -0.006, steel.darkened(0.3)], [0.0, 0.0006, 0.0035, p.edge], [0.0, 0.004, 0.0042, p.edge], [0.0, 0.0056, 0.0012, steel], [0.0, 0.0056, 0.0012, slate.darkened(0.15)], [0.46, 0.002, 0.002, slate],
		[0.46, 0.002, 0.002, steel], [0.46, 0.0048, 0.0062, p.edge], [0.62, 0.003, 0.0048, steel.darkened(0.08)], [0.82, 0.0, 0.0038, steel], [1.0, -0.0058, 0.0016, steel.lightened(0.1)],
		[1.0, -0.005, 0.0042, p.edge], [1.0, -0.0006, 0.0036, p.edge], [1.0, 0.0, -0.006, steel.darkened(0.3)]]
	var pts := []
	var cols := []
	var outs := []
	for r in rows.size():
		pts.append([])
		cols.append([])
		outs.append([])
	for j in 57:
		var deg := lerpf(-118.0, 118.0, j / 56.0)
		var lo: float = low.call(deg)
		var hi: float = high.call(deg)
		var ridge := 0.005 * exp(-deg * deg / 24.0)
		for r in rows.size():
			var q: Array = rows[r]
			var y: float = lerpf(lo, hi, q[0]) + float(q[1])
			pts[r].append(ClassSuit.skull(deg, y, 0.0095 - 0.026 * smoothstep(0.19, 0.1, y) + float(q[2]) + ridge * clampf(r - 5.0, 0.0, 1.0) - exp(-deg * deg / 700.0) * (0.01 + 0.009 * float(q[0]))))
			cols[r].append(q[3])
			outs[r].append(_out(deg) + Vector3(0, -0.2 if r < 3 else 0.3, 0))
	pts.reverse()
	cols.reverse()
	outs.reverse()
	H.grid(b, pts, cols, outs)
	_star(b, p, ClassSuit.skull(0, 0.215, 0.011), Basis(Vector3.RIGHT, -0.05), 0.032)
	for s: float in [1.0, -1.0]:
		_wing(b, p, ClassSuit.skull(s * 84.0, 0.222, 0.019), s, 0.13, 5)


## Wings of steel tipped with ice at the temple, swept up and back and a little out.
static func _wing(b: Dictionary, p: Dictionary, at: Vector3, s: float, long: float, n: int) -> void:
	var out := Vector3(s * 0.86, 0, 0.5)
	for k in range(n - 1, -1, -1):
		var a := deg_to_rad(lerpf(68.0, 4.0, float(k) / (n - 1)))
		var way := Vector3(s * (0.3 + 0.14 * k), sin(a), -cos(a) * 0.9)
		K.blade(b, at + out * (0.002 * (n - k)) + Vector3(0, -0.004 * k, -0.003 * k), way, out, long * (1.0 - 0.15 * k), long * 0.24, [GearFinish.metal(p.slate).lightened(0.15), p.metal, p.edge, p.edge] if k > 0 else [p.metal, p.edge, GearFinish.metal(p.ice)], null, {"shape": "feather", "rows": 6, "ridge": 0.24, "bend": Vector3(-s * 0.16, 0.14, -0.1)})
	H.boss(b, at + out * 0.008, Basis(Vector3.UP, s * 1.2), 0.016, 0.008, p.edge, 12)
	K.stone(b, at + out * 0.013, Basis(Vector3.UP, s * 1.2), Vector3(0.0085, 0.0085, 0.008), p.gem, GearFinish.metal(p.slate), "round")


## A kite of ice with short points of steel round it.
static func _star(b: Dictionary, p: Dictionary, at: Vector3, basis: Basis, s: float) -> void:
	for k in 6:
		var a := TAU * k / 6.0
		if k != 3:
			K.blade(b, at - basis.z * 0.004, basis * Vector3(sin(a), cos(a), 0), basis.z, s * (1.0 if k == 0 else 0.72), s * 0.3, [p.metal, p.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.3})
	K.stone(b, at, basis, Vector3(s * 0.32, s * 0.5, s * 0.34), p.gem, p.edge, "kite")


## Her diadem: a slim band that dips to a cut of ice, a spray of frost over it, and wings.
static func _diadem(b: Dictionary, p: Dictionary) -> void:
	_band(b, p, 112.0, func(d: float) -> float: return 0.204 - 0.018 * exp(-d * d / 380.0) + 0.006 * absf(d) / 112.0,
		func(d: float) -> float: return 0.221 + 0.008 * absf(d) / 112.0, 0.0042, 0.003)
	for s: float in [1.0, -1.0]:
		for k in 4:
			var deg: float = s * (8.0 + 9.0 * k)
			K.blade(b, ClassSuit.skull(deg, 0.217, 0.006), Vector3(s * (0.16 + 0.2 * k), 1, 0) - _out(deg) * 0.16, _out(deg), [0.082, 0.05, 0.062, 0.036][k], [0.017, 0.011, 0.014, 0.01][k], [p.metal, p.edge, GearFinish.metal(p.ice)], null, {"shape": "spear", "rows": 4, "ridge": 0.34})
		_wing(b, p, ClassSuit.skull(s * 76.0, 0.214, 0.01), s, 0.126, 5)
	_star(b, p, ClassSuit.skull(0, 0.211, 0.012), Basis(Vector3.RIGHT, -0.08), 0.03)


# --- The body -----------------------------------------------------------------------

## The shoulder: a low cap with a ridge. Under it his three close lames down the arm; her
## one long leaf between two of enamel.
static func _shoulder(b: Dictionary, p: Dictionary, side: float, girl: bool) -> void:
	var steel: Color = p.metal
	var slate := GearFinish.metal(p.slate)
	var face := Basis(Vector3.BACK, side * 0.06) * Basis(Vector3.UP, side * PI * 0.5)
	var at := Vector3(side * 0.007, -0.018, 0.0)
	var size := Vector3(0.042, 0.033, 0.05) if girl else Vector3(0.048, 0.034, 0.055)
	if girl:
		for k: int in [0, 2, 1]:
			var turn := (k - 1) * 0.85
			var out := face * Vector3(sin(turn), 0, cos(turn))
			K.blade(b, at + Vector3(0, 0.012, 0) + out * 0.044, out * 0.2 + Vector3(side * 0.3, -1, 0), out + Vector3(0, 0.3, 0), 0.084 if k == 1 else 0.056, 0.05 if k == 1 else 0.042, [steel.lightened(0.05), steel, p.edge] if k == 1 else [slate.lightened(0.12), slate], p.edge, {"shape": "point" if k == 1 else "petal", "rows": 6, "ridge": 0.22, "edge": 0.0036, "bend": -out * 0.24})
	else:
		var lean := Basis(Vector3.BACK, side * 0.36) * Basis(Vector3.UP, side * PI * 0.5)
		for k in range(2, -1, -1):
			var w := 0.046 - 0.002 * k
			var map := P.on(Vector3(side * 0.06, -0.004, 0) + lean * Vector3(0, -0.02 - 0.024 * k, 0), lean * Basis(Vector3.RIGHT, -0.14), 0.062)
			var line := H.outline([Vector2(0, 0.018), Vector2(w * 0.6, 0.018), Vector2(w, 0.014), Vector2(w, -0.006), Vector2(w * 0.62, -0.015), Vector2(0, -0.021)], 1)
			var tone := slate if k == 1 else steel
			P.board(b, map, line, [[0.0, -0.006, steel.darkened(0.3)], [0.0, 0.001, steel], [0.0024, 0.0034, p.edge], [0.005, 0.0016, steel], [0.005, 0.0016, tone.darkened(0.15)], [0.012, 0.0052, tone.lightened(0.06), 0.55]], Vector2(0, 0.0))
	P.lame(b, at, face, size, 158.0, 89.0, 18.0, [steel.lightened(0.16), steel, steel.darkened(0.08), slate.lightened(0.14)], p.edge, {"cut": "round", "drop": 8.0, "flare": 0.03, "band": 0.17, "n": 18, "rows": 4})
	# Flutes over the cap, the long one in the middle.
	for k in 5:
		var lon := (k - 2) * 0.52
		var path := []
		for u: float in [0.0, 0.35, 0.7, 1.0]:
			var lat := lerpf(1.42, 0.52 + 0.14 * absi(k - 2), u)
			path.append(at + face * (Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat)) * size * (1.015 + 0.03 * sin(PI * u))))
		P.lock(b, path, 0.0105 if k == 2 else 0.0075, face * Vector3(sin(lon) * 0.6, 0.7, 0.6), p.edge, p.metal, {"belly": 0.5, "start": 0.3, "taper": 1.0, "crease": 0.3})


## His: a leaf of steel on either hip, two tails of slate behind.
static func _tails(b: Dictionary, p: Dictionary) -> void:
	var steel: Color = p.metal
	var slate := GearFinish.metal(p.slate)
	for s: float in [1.0, -1.0]:
		for k: int in [1, 0]:
			var map := P.on(Vector3(s * (0.126 + 0.004 * (1 - k)), 0.066 - 0.028 * k, 0.004), Basis(Vector3.BACK, s * 0.14) * Basis(Vector3.UP, s * PI * 0.5), 0.1)
			var w: float = 0.05 - 0.004 * k
			var line := H.outline([Vector2(0, 0.045), Vector2(w * 0.8, 0.045), Vector2(w, 0.036), Vector2(w, -0.012), Vector2(w * 0.6, -0.04), Vector2(0, -0.062)], 1)
			P.board(b, map, line, [[0.0, -0.005, steel.darkened(0.3)], [0.0, 0.002, steel], [0.003, 0.005, p.edge], [0.006, 0.0025, steel], [0.006, 0.0025, slate], [0.011, 0.0035, slate], [0.011, 0.0035, steel.darkened(0.1)], [0.018, 0.0075, steel], [0.02, 0.0125, p.edge, 0.0]], Vector2(0, 0.0))
		for face: float in [1.0, -1.0]:
			var root := Vector3(s * 0.046, 0.118, -0.078)
			K.sash(b, [root, root + Vector3(s * 0.006, -0.07, -0.016), root + Vector3(s * 0.014, -0.14, -0.036), root + Vector3(s * 0.02, -0.195, -0.052)], 0.084, 0.078, [GearFinish.satin(p.cloth), GearFinish.satin(p.cloth), GearFinish.satin(Color("5f8fb4"))] if face > 0.0 else [GearFinish.satin(p.dark)], p.edge, Vector3(s * 0.22, 0, -1) * face, 0.0045, 0.04)


## Hers: ribbons from a cut of ice at the small of her back, frozen at their ends.
static func _ribbons(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0, 0.122, -0.1)
	var run := [GearFinish.satin(p.cloth), GearFinish.satin(Color("5f8fb4")), GearFinish.satin(p.ice), GearFinish.satin(p.frost)]
	for c: Array in [[0.03, 0.2, 0.052], [0.078, 0.15, 0.044]]:
		for s: float in [1.0, -1.0]:
			for face: float in [1.0, -1.0]:
				K.blade(b, at + Vector3(s * float(c[0]) * 0.6, 0, absf(c[0]) * 0.3), Vector3(s * float(c[0]) * 3.4, -1, -0.16), Vector3(s * 0.25, 0, -1) * face, c[1], c[2], run, p.edge, {"shape": "tongue" if c[0] > 0.05 else "flame", "rows": 6, "bend": Vector3(s * 0.05, 0, -0.1), "ridge": 0.08 * face, "edge": 0.0036})
	_star(b, p, at + Vector3(0, 0.0, -0.01), Basis(Vector3.UP, PI), 0.034)


# --- The shield ---------------------------------------------------------------------

static func arm(b: Dictionary, kind: String, p: Dictionary) -> void:
	if kind != "greatshield":
		return
	var steel: Color = p.metal
	var slate := GearFinish.metal(p.slate)
	var ground := P.on(Vector3(0, -0.2, 0.09), Basis.IDENTITY, 1.0, 3.2)
	var line := H.outline([Vector2(0, 0.64), Vector2(0.13, 0.555), Vector2(0.28, 0.55), Vector2(0.41, 0.61), Vector2(0.432, 0.46), Vector2(0.4, 0.3), Vector2(0.415, 0.02), Vector2(0.39, -0.36), Vector2(0.27, -0.69), Vector2(0, -0.97)])
	StarGearArt._part(b, MeshKit.box(), GearFinish.tag(p.dark, GearFinish.CLOTH), Vector3.ZERO, Vector3(0.3, 0.06, 0.06))
	P.back(b, ground, line, steel, GearFinish.tag(p.dark, GearFinish.CLOTH), GearFinish.tag(Color("51606f"), GearFinish.CLOTH), [0.36, 0.04], 0.3)
	# Ice grown up through the wall's head.
	for q: Array in [[0.335, 0.32, 0.42, 0.42, 0.13], [0.255, 0.4, 0.22, 0.33, 0.12], [0.135, 0.38, 0.1, 0.44, 0.15], [0.0, 0.34, 0.0, 0.58, 0.19]]:
		for s: float in ([1.0] if q[0] == 0.0 else [1.0, -1.0]):
			_shard(b, ground.call(Vector3(s * float(q[0]), q[1], 0.026)), Vector3(s * sin(q[2]), cos(q[2]), -0.16), q[3], q[4], 0.05, p.ice)
	P.board(b, ground, line, [[0.0, 0.0, steel.darkened(0.35)], [0.012, 0.045, steel], [0.03, 0.06, p.edge], [0.05, 0.042, steel], [0.05, 0.042, slate.darkened(0.3)], [0.056, 0.048, slate], [0.088, 0.05, slate], [0.088, 0.05, steel], [0.097, 0.062, p.edge], [0.108, 0.05, steel.darkened(0.1)],
		[0.108, 0.05, slate.darkened(0.25)], [0.2, 0.066, slate], [0.2, 0.09, slate.lightened(0.12), 0.0]], Vector2(0, -0.04))
	_face(b, p, ground)


## Two wings of steel folded up the wall, and between them the heart of the ice.
static func _face(b: Dictionary, p: Dictionary, ground: Callable) -> void:
	var steel: Color = p.metal
	var slate := GearFinish.metal(p.slate)
	var near := P.on(Vector3(0, -0.2, 0.16), Basis.IDENTITY, 1.0, 3.2)
	# The keel, from the stone to the foot.
	K.blade(b, ground.call(Vector3(0, -0.24, 0.085)), Vector3(0, -1, -0.09), Vector3(0, 0, 1), 0.58, 0.14, [steel.darkened(0.15), steel, p.edge], p.edge, {"shape": "spear", "rows": 6, "ridge": 0.3, "edge": 0.012, "bend": Vector3(0, 0, -0.15)})
	for s: float in [1.0, -1.0]:
		for k in 7:
			var turn: float = s * deg_to_rad([98.0, 80.0, 64.0, 49.0, 35.0, 22.0, 11.0][k])
			var long: float = [0.24, 0.31, 0.37, 0.43, 0.47, 0.47, 0.4][k]
			var root: Vector3 = ground.call(Vector3(s * 0.05, -0.3 + 0.05 * k, 0.088 + 0.007 * k))
			K.blade(b, root, Vector3(sin(turn), cos(turn), 0), Vector3(s * 0.28, 0, 1), long, 0.118, [slate.darkened(0.35), slate, steel, p.edge, GearFinish.metal(p.ice)], p.edge, {"shape": "feather", "rows": 6, "ridge": 0.24, "edge": 0.008, "bend": Vector3(-s * 0.1, 0.16, -0.1)})
	P.stone(b, near, Vector2(0, 0.0), Vector3(0.14, 0.3, 0.2), p.gem, p.edge, "kite")


## A flat shard of ice let into an edge: six sides, [param deep] thick, a slanted point.
static func _shard(b: Dictionary, root: Vector3, dir: Vector3, long: float, wide: float, deep: float, color: Color) -> void:
	var y := dir.normalized()
	var x := y.cross(Vector3.BACK).normalized()
	var ice := GearFinish.gem(color)
	var ring := [Vector3(0.5, 0, 0), Vector3(0.2, 0, 1), Vector3(-0.24, 0, 1), Vector3(-0.5, 0, 0), Vector3(-0.24, 0, -1), Vector3(0.2, 0, -1)]
	var tip := root + y * long + x * wide * 0.08
	for k in 6:
		var q: Vector3 = ring[k]
		var r: Vector3 = ring[(k + 1) % 6]
		var tone: Color = [ice, ice.lightened(0.26), ice.darkened(0.14), ice.darkened(0.14), ice.lightened(0.2), ice][k]
		var a := x * q.x * wide + Vector3(0, 0, q.z * deep * 0.5)
		var c := x * r.x * wide + Vector3(0, 0, r.z * deep * 0.5)
		var ha := 0.58 if q.x < 0.0 else 0.68
		var hc := 0.58 if r.x < 0.0 else 0.68
		H.grid(b, [[root + a * 0.8, root + c * 0.8], [root + a + y * long * ha, root + c + y * long * hc], [tip, tip]], [[tone.darkened(0.35), tone.darkened(0.35)], [tone, tone], [tone.lightened(0.4), tone.lightened(0.4)]], a + c)
