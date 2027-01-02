extends RefCounted
## The mechanic's Chatur set (ClassSuit): a brilliant inventor in brown leather, copper brass
## and cream. Goggles pushed up on the brow, pouches and a spanner at the belt, one slim
## gauntlet of brass with its gauge and piston on the right forearm. He has a loupe on his
## goggles and a second pouch, she a cog and copper plumes and a bustle of hide. In the
## hands a steam hammer: a cog and a lit dial between the block that strikes and the piston
## that drives it.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const PALETTE := {"metal": Color("c9813a"), "edge": Color("f2c07a"), "gold": Color("e2ab55"), "cloth": Color("7a4a28"), "gem": Color("ffb03a"),
	"dark": Color("3a2314"), "glow": Color("3a2410"), "hide": Color("7a4a28"), "umber": Color("54331e"), "cream": Color("f0e2c4"), "iron": Color("5b4a40"), "lit": Color("ffcf6a")}
const PARTS := {"armor": ["waist", "bracer"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"hammer": 1.0}
const I := Basis.IDENTITY
## Turned so that a profile's +y looks out along +z, along +x, along -x.
const OUT := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
const LIE := Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1))
const BACK := Basis(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1))


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _goggles(b, p, girl)
		"waist":
			_pouches(b, p, girl)
			if girl:
				_bustle(b, p)
		"bracer":
			if side < 0.0:
				_gauntlet(b, p)


# --- Small parts ----------------------------------------------------------------------------

## A cog facing the basis' +z: square teeth, a dished web, a bore.
static func _cog(b: Dictionary, at: Vector3, basis: Basis, r: float, thick: float, teeth: int, color: Color, edge: Color, bore := 0.3) -> void:
	var line := []
	for k in teeth:
		for f: Array in [[-0.31, 0.8], [-0.19, 1.0], [0.19, 1.0], [0.31, 0.8]]:
			var a := TAU * (k + float(f[0])) / teeth
			line.append([Vector3(sin(a), cos(a), 0), float(f[1]) * r])
	var n := line.size()
	var z := basis.z * thick * 0.5
	for k in n:
		var d0: Vector3 = basis * line[k][0]
		var d1: Vector3 = basis * line[(k + 1) % n][0]
		var p0 := d0 * float(line[k][1])
		var p1 := d1 * float(line[(k + 1) % n][1])
		H.grid(b, [[at + p0 + z, at + p1 + z], [at + p0 - z, at + p1 - z]], [[color, color], [color.darkened(0.3), color.darkened(0.3)]], p0 + p1)
		H.grid(b, [[at + p0 + z, at + p1 + z], [at + d0 * r * 0.72 + z, at + d1 * r * 0.72 + z]], [[color, color], [edge, edge]], basis.z)
		if r < 0.1:
			H.grid(b, [[at + d0 * r * 0.72 + z, at + d1 * r * 0.72 + z], [at + d0 * r * bore + z * 0.2, at + d1 * r * bore + z * 0.2]], [[color, color], [color.darkened(0.45), color.darkened(0.45)]], basis.z)
			continue
		H.grid(b, [[at + d0 * r * 0.72 + z, at + d1 * r * 0.72 + z], [at + d0 * r * 0.66 + z * 0.3, at + d1 * r * 0.66 + z * 0.3], [at + d0 * r * bore + z * 0.3, at + d1 * r * bore + z * 0.3]], [[edge, edge], [color.darkened(0.35), color.darkened(0.35)], [color.darkened(0.25), color.darkened(0.25)]], basis.z)


## A gauge facing the basis' +z: a rim, a lit dial, its marks and its hand.
static func _gauge(b: Dictionary, at: Vector3, basis: Basis, r: float, p: Dictionary, hand := 40.0) -> void:
	K.lathe(b, at, basis * OUT, [[r * 0.2, r * 0.8, p.edge], [r * 0.34, r * 0.86, p.edge], [r * 0.34, r * 0.96, p.edge], [r * 0.1, r * 1.1, p.metal], [-r * 0.3, r * 1.1, p.metal]], 14)
	var pts := [[], []]
	var cols := [[], []]
	for k in 17:
		var a := TAU * k / 16.0
		pts[0].append(at + basis.z * r * 0.2)
		pts[1].append(at + basis * Vector3(sin(a) * r * 0.82, cos(a) * r * 0.82, r * 0.2))
		cols[0].append((p.lit as Color).lightened(0.35))
		cols[1].append((p.lit as Color).darkened(0.1))
	H.grid(b, pts, cols, basis.z, true)
	for k in 5:
		var d := basis * Vector3(sin(deg_to_rad(-120.0 + 60.0 * k)), cos(deg_to_rad(-120.0 + 60.0 * k)), 0)
		K.blade(b, at + d * r * 0.74 + basis.z * r * 0.22, -d, basis.z, r * 0.2, r * 0.1, [p.dark], null, {"shape": "sword", "rows": 3, "ridge": 0.1})
	var d := basis * Vector3(sin(deg_to_rad(hand)), cos(deg_to_rad(hand)), 0)
	K.blade(b, at - d * r * 0.16 + basis.z * r * 0.24, d, basis.z, r * 0.78, r * 0.16, [Color("9a2410")], null, {"shape": "spear", "rows": 3, "ridge": 0.2})
	K.lathe(b, at + basis.z * r * 0.24, basis * OUT, [[r * 0.1, 0.0, p.edge], [r * 0.06, r * 0.11, p.edge], [0.0, r * 0.13, p.metal]], 8)


static func _rivet(b: Dictionary, at: Vector3, basis: Basis, r: float, color: Color) -> void:
	K.lathe(b, at, basis * OUT, [[r * 0.7, 0.0, color.lightened(0.15)], [r * 0.5, r * 0.66, color], [0.0, r, color.darkened(0.15)]], 7)


# --- On the head ----------------------------------------------------------------------------

static func _goggles(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var r := 0.036 if girl else 0.0395
	var hide := p.hide as Color
	# The strap, a little lower behind.
	var line := []
	for k in 31:
		var deg := lerpf(32.0, 328.0, k / 30.0)
		var fore := cos(deg_to_rad(deg))
		line.append(ClassSuit.skull(deg, 0.212 + 0.016 * fore, lerpf(-0.036, 0.0055, smoothstep(-1.1, 0.45, fore))))
	K.sash(b, line, 0.03, 0.03, [hide], p.umber, null, 0.005)
	for s in [1.0, -1.0]:
		var deg: float = s * 74.0
		var at := ClassSuit.skull(deg, 0.2165, 0.006)
		var turn := Basis(Vector3.UP, deg_to_rad(deg))
		K.lathe(b, at, turn * OUT, [[0.0, 0.01, p.umber], [0.004, 0.012, p.edge], [0.004, 0.017, p.edge], [0.0, 0.02, p.metal]], 4)
	# The cups: hide against the brow, a ring of brass, a dome of amber glass.
	for s in [1.0, -1.0]:
		var deg: float = s * 19.5
		var turn := Basis(Vector3.UP, deg_to_rad(deg)) * Basis(Vector3.RIGHT, -0.26) * Basis(Vector3.BACK, -s * 0.06)
		var at := ClassSuit.skull(deg, 0.231, 0.006)
		K.lathe(b, at, turn * OUT, [[0.033, 0.0, p.gem], [0.0315, r * 0.42, p.gem], [0.026, r * 0.74, (p.gem as Color).darkened(0.25)], [0.026, r * 0.76, p.edge], [0.033, r * 0.84, p.edge], [0.031, r * 0.98, p.edge], [0.024, r * 1.03, p.metal], [0.013, r * 1.03, p.metal], [0.012, r * 0.95, p.dark], [0.002, r * 1.0, hide.lightened(0.06)], [-0.016, r * 1.1, hide.darkened(0.15)], [-0.026, r * 1.06, hide.darkened(0.3)]], 20)
		for k in 6:
			var a := TAU * (k + 0.5) / 6.0
			_rivet(b, at + turn * Vector3(sin(a) * r * 0.92, cos(a) * r * 0.92, 0.0315), turn, 0.0034, p.metal)
		if s > 0.0 and not girl:
			# A loupe on its arm, swung up over the left glass.
			var root := at + turn * Vector3(r * 1.0, r * 0.25, 0.022)
			var lens := at + turn * Vector3(r * 0.86, r * 1.12, 0.034)
			K.tube(b, [root, root + turn * Vector3(0.011, 0.012, 0.006), lens + turn * Vector3(0.016, -0.012, 0)], [0.0036], [p.metal, p.edge], 6)
			K.lathe(b, lens, turn * OUT, [[0.004, 0.0, p.cream], [0.003, 0.012, p.cream], [0.003, 0.013, p.edge], [0.006, 0.016, p.edge], [0.0, 0.019, p.metal], [-0.005, 0.016, p.metal], [-0.005, 0.0, p.metal]], 14)
	K.tube(b, [ClassSuit.skull(-7.5, 0.232, 0.018), ClassSuit.skull(0.0, 0.2335, 0.022), ClassSuit.skull(7.5, 0.232, 0.018)], [0.0062, 0.0075, 0.0062], [p.metal, p.edge, p.metal], 7)
	if girl:
		# A cog at her left temple, copper plumes from behind it.
		var at := ClassSuit.skull(58.0, 0.226, 0.014)
		var turn := Basis(Vector3.UP, deg_to_rad(62.0))
		var fan := Basis(Vector3.UP, deg_to_rad(36.0))
		for k in 3:
			var d := (fan * Vector3(0.34 + 0.3 * k, 0.9 - 0.26 * k, -0.3)).normalized()
			K.blade(b, at - turn.z * 0.004, d, fan.z, 0.105 - 0.012 * k, 0.034 - 0.003 * k, [[p.metal, p.edge], [p.cream, p.cream], [p.hide, (p.hide as Color).lightened(0.15)]][k], [p.edge, p.metal, p.edge][k], {"shape": "feather", "rows": 5, "ridge": 0.14, "edge": 0.0028, "back": true, "bend": fan * Vector3(0.14, -0.06, -0.22)})
		_cog(b, at + turn.z * 0.004, turn, 0.026, 0.009, 9, p.metal, p.edge)
		K.stone(b, at + turn.z * 0.008, turn, Vector3(0.0085, 0.0085, 0.008), p.gem, p.edge, "round")


# --- At the belt ----------------------------------------------------------------------------

static func _pouch(b: Dictionary, at: Vector3, turn: Basis, size: Vector3, p: Dictionary) -> void:
	var hide := p.hide as Color
	var half := [Vector2(0.0, 0.5), Vector2(0.42, 0.5), Vector2(0.5, 0.42), Vector2(0.52, -0.28), Vector2(0.4, -0.5), Vector2(0.0, -0.53)]
	var line := H.outline(half.map(func(v: Vector2) -> Vector2: return v * Vector2(size.x, size.y)))
	H.board(b, at, turn, line, [[1.0, -size.z, hide.darkened(0.3)], [1.0, size.z * 0.66, hide.darkened(0.1)], [0.9, size.z * 0.92, hide], [0.0, size.z, hide.lightened(0.05)]])
	# The flap, its edge bound, a stud of brass.
	var flap := H.outline([Vector2(0.0, 0.54), Vector2(0.5, 0.54), Vector2(0.56, 0.44), Vector2(0.55, 0.1), Vector2(0.3, -0.04), Vector2(0.0, -0.16)].map(func(v: Vector2) -> Vector2: return v * Vector2(size.x, size.y)))
	H.board(b, at, turn, flap, [[1.0, size.z * 0.1, hide], [1.0, size.z * 1.02, hide.lightened(0.04)], [0.95, size.z * 1.16, p.cream], [0.9, size.z * 1.16, p.cream], [0.89, size.z * 1.16, hide.lightened(0.14)], [0.0, size.z * 1.24, hide.lightened(0.2)]], Vector2(0, size.y * 0.2))
	_rivet(b, at + turn * Vector3(0, -size.y * 0.01, size.z * 1.16), turn, 0.0075, p.gold)


static func _pouches(b: Dictionary, p: Dictionary, girl: bool) -> void:
	# A pouch on the left hip, a second behind it (his); on the right a gauge and a spanner.
	var left := Basis(Vector3.UP, deg_to_rad(72.0)) * Basis(Vector3.RIGHT, 0.1)
	_pouch(b, left * Vector3(0, 0, 0.104) + Vector3(0, 0.006, 0), left, Vector3(0.056, 0.058, 0.026), p)
	if not girl:
		var rear := Basis(Vector3.UP, deg_to_rad(114.0)) * Basis(Vector3.RIGHT, 0.1)
		_pouch(b, rear * Vector3(0, 0, 0.102) + Vector3(0, 0.008, 0), rear, Vector3(0.046, 0.05, 0.024), p)
	var right := Basis(Vector3.UP, deg_to_rad(-76.0)) * Basis(Vector3.RIGHT, 0.06)
	var at := right * Vector3(0, 0, 0.113) + Vector3(0, 0.03, 0)
	H.board(b, at, right, H.outline([Vector2(0.0, 0.026), Vector2(0.018, 0.026), Vector2(0.02, -0.024), Vector2(0.012, -0.034), Vector2(0.0, -0.036)]), [[1.0, -0.04, p.umber], [1.0, 0.003, p.umber], [0.0, 0.007, (p.umber as Color).lightened(0.08)]])
	_gauge(b, at + right * Vector3(0, 0.002, 0.007), right, 0.0155, p, -50.0)
	# The spanner hangs behind it in a loop.
	var steel := (p.gold as Color).lerp(Color("cfc6ba"), 0.45)
	var jaw := [Vector2(0.0035, 0.024), Vector2(0.01, 0.031), Vector2(0.0105, 0.045), Vector2(0.005, 0.051), Vector2(-0.005, 0.051), Vector2(-0.0105, 0.045), Vector2(-0.01, 0.031), Vector2(-0.0035, 0.024), Vector2(-0.0045, -0.026), Vector2(-0.013, -0.034), Vector2(-0.015, -0.049), Vector2(-0.0085, -0.06), Vector2(-0.006, -0.046), Vector2(0.006, -0.046), Vector2(0.0085, -0.06), Vector2(0.015, -0.049), Vector2(0.013, -0.034), Vector2(0.0045, -0.026)]
	var loop := Basis(Vector3.UP, deg_to_rad(-104.0)) * Basis(Vector3.RIGHT, 0.08)
	var hang := loop * Vector3(0, 0, 0.124) + Vector3(0, -0.002, 0)
	H.board(b, hang, loop * Basis(Vector3.BACK, 0.1), jaw, [[1.0, -0.02, steel.darkened(0.3)], [1.0, 0.002, steel], [0.9, 0.0045, steel.lightened(0.2)], [0.0, 0.0045, steel]], Vector2(0, -0.004))
	H.board(b, hang + Vector3(0, 0.014, 0), loop, [Vector2(-0.011, 0.007), Vector2(0.011, 0.007), Vector2(0.011, -0.007), Vector2(-0.011, -0.007)], [[1.0, -0.03, p.umber], [1.0, 0.006, p.hide], [0.0, 0.008, p.hide]])


## Hers: a half skirt of hide gathered behind her waist, a frill of cream under it.
static func _bustle(b: Dictionary, p: Dictionary) -> void:
	var hide := p.hide as Color
	var turn := Basis(Vector3.UP, PI)
	K.coat(b, Vector3.ZERO, turn, [Vector3(0.02, 0.09, 0.07), Vector3(-0.04, 0.118, 0.112), Vector3(-0.09, 0.13, 0.134), Vector3(-0.145, 0.135, 0.148)], -60.0, 60.0, [(p.cream as Color).darkened(0.25), p.cream], [[0.004, p.metal]],
		{"folds": 9.0, "deep": 0.007, "n": 36, "sides": false, "hem": func(j: float) -> float: return -0.05 * pow(absf(j * 2.0 - 1.0), 2.0)})
	K.coat(b, Vector3.ZERO, turn, [Vector3(0.05, 0.1, 0.084), Vector3(0.01, 0.122, 0.118), Vector3(-0.035, 0.137, 0.136), Vector3(-0.08, 0.143, 0.149), Vector3(-0.11, 0.144, 0.155)], -64.0, 64.0, [hide.darkened(0.12), hide, hide.lightened(0.1)], [[0.0045, p.metal], [0.0035, p.edge]],
		{"folds": 5.0, "deep": 0.007, "n": 30, "lining": p.umber, "hem": func(j: float) -> float: return 0.022 * cos(j * TAU * 2.5) - 0.05 * pow(absf(j * 2.0 - 1.0), 2.0)})
	var pin := Vector3(0, 0.034, -0.112)
	_cog(b, pin, turn, 0.024, 0.016, 10, p.metal, p.edge)
	K.stone(b, pin + turn.z * 0.007, turn, Vector3(0.008, 0.008, 0.008), p.gem, p.edge, "round")


# --- On the right arm -----------------------------------------------------------------------

## A cuff of brass lames over padded hide, slim at the wrist and flared to the elbow, the
## works of it set low along the outside. It leans as the forearms of all the bodies do.
static func _gauntlet(b: Dictionary, p: Dictionary) -> void:
	var y := Vector3(0.27, 0.95, -0.13).normalized()  # (from the wrist up to the elbow)
	var z := (Vector3.BACK - y * y.z).normalized()
	var arm := Basis(y.cross(z), y, z) * Basis(Vector3.BACK, -0.2)
	var mid := arm * Vector3(0.011, 0, -0.008)
	var hide := p.umber as Color
	var metal := p.metal as Color
	var wide := func(t: float) -> Vector2: return Vector2(0.0375, 0.0425).lerp(Vector2(0.0455, 0.0465), smoothstep(-0.07, 0.006, t))
	var ring := func(t: float, out: float) -> Vector4:
		var w: Vector2 = wide.call(t)
		return Vector4(t, w.x + out, w.y + out, 0)
	# The padding, closed above and below on the arm inside it.
	H.shell(b, mid, arm, [Vector4(0.013, 0.02, 0.022, 0), ring.call(0.011, -0.007), ring.call(0.005, -0.001), ring.call(-0.07, 0.0), ring.call(-0.075, -0.006), Vector4(-0.076, 0.016, 0.018, 0)], [hide.darkened(0.3), hide.lightened(0.08), hide, hide, hide.darkened(0.2), hide.darkened(0.4)], -180.0, 180.0, 18)
	for t: float in [0.006, -0.064]:
		H.shell(b, mid, arm, [ring.call(t, -0.002), ring.call(t, 0.003), ring.call(t - 0.006, 0.003), ring.call(t - 0.006, -0.002)], [p.edge, p.edge, metal, metal.darkened(0.2)], -180.0, 180.0, 18)
	# Three lames from the back of the arm round its outer side.
	for k in 3:
		var t := -0.001 - 0.021 * k
		H.shell(b, mid, arm, [ring.call(t, 0.0), ring.call(t - 0.0165, 0.0028), ring.call(t - 0.017, 0.0042), ring.call(t - 0.021, 0.0042), ring.call(t - 0.0215, 0.0)], [metal.darkened(0.22), metal, p.edge, p.edge, metal], -176.0, 20.0, 14)
	# The dial, a cog in mesh beside it, a thin piston down the front.
	_gauge(b, mid + arm * Vector3(-0.0385, -0.024, 0.0175), arm * Basis(Vector3.UP, -PI * 0.5 + 0.4) * Basis(Vector3.RIGHT, 0.1), 0.0145, p, 60.0)
	_cog(b, mid + arm * Vector3(-0.0435, -0.012, -0.0045), arm * Basis(Vector3.UP, -PI * 0.5 - 0.06) * Basis(Vector3.RIGHT, 0.1), 0.0125, 0.006, 8, p.gold, p.edge)
	K.lathe(b, mid + arm * Vector3(-0.0205, 0, 0.0425), arm, [[0.002, 0.0, p.edge], [0.0, 0.0062, p.edge], [-0.028, 0.0062, p.gold], [-0.03, 0.0078, p.edge], [-0.035, 0.0078, metal], [-0.036, 0.0034, p.cream], [-0.058, 0.0034, p.cream], [-0.059, 0.0064, p.edge], [-0.066, 0.0064, metal], [-0.068, 0.0, metal]], 8)


# --- The hammer -----------------------------------------------------------------------------

const HEAD := GearedHammer.HEAD


static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	var metal: Color = p.metal
	var lit: Color = p.edge
	var iron := F.metal(p.iron)
	var pale := F.metal((p.iron as Color).lightened(0.35))
	var cream: Color = p.cream
	_haft(b, p, iron)
	# The block that strikes: eight sides of iron, its edges honed, bound in brass.
	_block(b, HEAD, LIE, [[0.405, 0.0, pale], [0.405, 0.118, pale], [0.398, 0.126, iron], [0.398, 0.146, iron], [0.405, 0.154, pale], [0.405, 0.176, pale], [0.382, 0.206, lit], [0.362, 0.214, metal], [0.362, 0.206, iron], [0.252, 0.206, iron], [0.252, 0.216, metal], [0.222, 0.216, lit], [0.212, 0.2, metal], [0.186, 0.168, metal]], 8)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var out := Vector3(0, cos(a), sin(a))
		_rivet(b, HEAD + Vector3(0.307, 0, 0) + out * 0.19, Basis(out.cross(Vector3.RIGHT), Vector3.RIGHT, out), 0.017, p.gold)
	# The body: a drum in cream enamel between hoops of brass.
	K.lathe(b, HEAD, LIE, [[0.2, 0.166, metal], [0.172, 0.172, lit], [0.162, 0.166, metal], [0.16, 0.15, cream], [-0.13, 0.15, cream], [-0.132, 0.166, metal], [-0.142, 0.172, lit], [-0.17, 0.164, metal], [-0.182, 0.12, metal]], 20)
	# The piston behind it, finned, and the vent that drives the blow.
	K.lathe(b, HEAD, LIE, [[-0.17, 0.106, iron], [-0.2, 0.106, iron], [-0.204, 0.136, metal], [-0.214, 0.136, lit], [-0.218, 0.106, iron], [-0.236, 0.106, iron], [-0.24, 0.134, metal], [-0.25, 0.134, lit], [-0.254, 0.106, iron], [-0.272, 0.106, iron], [-0.276, 0.13, metal], [-0.286, 0.13, lit], [-0.29, 0.09, iron], [-0.31, 0.084, iron], [-0.345, 0.104, metal], [-0.4, 0.132, metal], [-0.408, 0.14, lit], [-0.404, 0.122, lit], [-0.345, 0.082, iron]], 18)
	var ember := [[], [], []]
	var tint := [[], [], []]
	for k in 17:
		var a := TAU * k / 16.0
		for e in 3:
			ember[e].append(HEAD + Vector3([-0.368, -0.36, -0.372][e], cos(a) * [0.0, 0.05, 0.094][e], sin(a) * [0.0, 0.05, 0.094][e]))
			tint[e].append([(p.lit as Color).lightened(0.5), p.lit, Color("e8741a")][e])
	H.grid(b, ember, tint, Vector3.LEFT, true)
	# On either flank a great cog, the dial alight in it, a little one in mesh with it.
	for s in [1.0, -1.0]:
		var turn := I if s > 0.0 else Basis(Vector3.UP, PI)
		_cog(b, HEAD + Vector3(0.006, 0, s * 0.158), turn, 0.15, 0.036, 12, metal, lit, 0.5)
		_gauge(b, HEAD + Vector3(0.006, 0, s * 0.17), turn, 0.07, p, 55.0)
		_cog(b, HEAD + Vector3(-0.118, 0.118, s * 0.137), turn * Basis(Vector3.BACK, 0.2), 0.05, 0.024, 8, p.gold, lit)
	# The valve on top: a stem, its wheel, a whistle.
	K.lathe(b, HEAD + Vector3(0.004, 0.14, 0), I, [[0.118, 0.0, lit], [0.112, 0.016, lit], [0.1, 0.02, p.gold], [0.092, 0.011, metal], [0.062, 0.011, metal], [0.058, 0.032, lit], [0.04, 0.036, metal], [0.036, 0.024, iron], [0.02, 0.026, iron], [0.014, 0.05, lit], [-0.002, 0.054, metal]], 10)
	# Steam pipes from the haft up into the drum.
	for s in [1.0, -1.0]:
		K.tube(b, T.curve([Vector3(s * 0.034, 0.97, 0), Vector3(s * 0.07, 1.03, 0), Vector3(s * 0.105, 1.11, 0), Vector3(s * 0.1, 1.2, 0), Vector3(s * 0.085, 1.29, 0)], 2), [0.0165], [metal, lit, metal], 8, {"hint": Vector3.BACK})
		K.lathe(b, Vector3(s * 0.1025, 1.16, 0), I, [[0.02, 0.018, metal], [0.016, 0.024, lit], [-0.016, 0.024, metal], [-0.02, 0.018, metal]], 9)
		K.lathe(b, Vector3(s * 0.085, 1.272, 0), I, [[0.03, 0.03, metal], [0.01, 0.034, lit], [0.0, 0.02, metal]], 9)


## The haft: bronzed iron, two grips bound in hide, collars of brass, a cog at the foot.
static func _haft(b: Dictionary, p: Dictionary, iron: Color) -> void:
	var metal: Color = p.metal
	var lit: Color = p.edge
	var half := GearedHammer.HANDLE * 0.5
	var foot := GearedHammer.POMMEL_Y
	K.tube(b, [Vector3(0, foot, 0), Vector3(0, 0.5, 0), Vector3(0, 1.22, 0)], [half * 0.92, half, half * 1.1], [iron, iron], 10, {"hint": Vector3.BACK})
	for y: float in [0.0, GearedHammer.SUPPORT]:
		var rows := []
		for k in 9:
			var u := k / 8.0
			rows.append([y + 0.14 - 0.28 * u, half * (1.34 if k % 2 == 1 else 1.14), (p.hide as Color).lightened(0.1) if k % 2 == 1 else p.umber])
		K.lathe(b, Vector3.ZERO, I, rows, 10)
		for e: float in [-0.155, 0.155]:
			K.lathe(b, Vector3(0, y + e, 0), I, [[0.022, half * 1.1, metal], [0.014, half * 1.5, lit], [-0.014, half * 1.5, metal], [-0.022, half * 1.1, metal]], 12)
	# A band of cream enamel between brass rings, under the neck.
	K.lathe(b, Vector3.ZERO, I, [[0.93, half * 1.1, metal], [0.92, half * 1.55, lit], [0.9, half * 1.55, metal], [0.896, half * 1.36, p.cream], [0.78, half * 1.36, p.cream], [0.776, half * 1.55, lit], [0.756, half * 1.55, metal], [0.75, half * 1.1, metal]], 12)
	K.lathe(b, Vector3.ZERO, I, [[1.3, 0.11, metal], [1.255, 0.104, lit], [1.24, 0.092, metal], [1.19, 0.06, iron], [1.06, 0.05, iron], [1.05, 0.066, lit], [1.02, 0.07, metal], [0.965, 0.066, metal], [0.95, 0.044, metal]], 14)
	_cog(b, Vector3(0, foot + 0.028, 0), Basis(Vector3.RIGHT, -PI * 0.5), 0.082, 0.036, 10, metal, lit)
	K.lathe(b, Vector3(0, foot, 0), I, [[0.012, half * 1.5, metal], [0.0, half * 1.72, lit], [-0.03, half * 1.5, metal], [-0.055, half * 0.8, iron], [-0.07, 0.0, lit]], 12)


## A turned block with flat sides ([param rows] as K.lathe's, from the top down).
static func _block(b: Dictionary, at: Vector3, basis: Basis, rows: Array, sides: int) -> void:
	for k in sides:
		var a0 := TAU * k / sides
		var a1 := TAU * (k + 1) / sides
		var d0 := Vector3(sin(a0), 0, cos(a0))
		var d1 := Vector3(sin(a1), 0, cos(a1))
		for i in rows.size() - 1:
			var q: Array = rows[i]
			var r: Array = rows[i + 1]
			var fall := float(q[0]) - float(r[0])
			var grow := float(r[1]) - float(q[1])
			H.grid(b, [[at + basis * (d0 * float(q[1]) + Vector3(0, q[0], 0)), at + basis * (d1 * float(q[1]) + Vector3(0, q[0], 0))], [at + basis * (d0 * float(r[1]) + Vector3(0, r[0], 0)), at + basis * (d1 * float(r[1]) + Vector3(0, r[0], 0))]],
				[[q[2], q[2]], [r[2], r[2]]], basis * ((d0 + d1) * fall + Vector3(0, grow * 2.0 + 0.0001, 0)))
