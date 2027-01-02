extends RefCounted
## The Muay Thai fighter's Chatur set (ClassSuit): the champion tiger of the ring, in tiger
## orange, black and bronze. He: bare to the waist, a twisted cord about his neck, the
## mongkhon with its two fangs on his brow, a champion's plate on his belt. She: a slim
## mongkhon with a marigold at her ear, a striped sash knotted on her hip. Their fists: rope
## and four long claws under a bronze knuckle guard.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/couture.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const W := preload("res://characters/regalia/arms/wraps_arms.gd")

const PALETTE := {"metal": Color("c98a3c"), "edge": Color("f2c987"), "cloth": Color("ff8a1e"), "gem": Color("ff9a1e"),
	"dark": Color("1a1512"), "glow": Color("ff8a1e"), "ember": Color("d4530b"), "rope": Color("ecd2a0"), "fang": Color("fff2d8"), "petal": Color("ffab2e")}
const PARTS := {"armor": ["belt", "pauldron", "chest"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"wraps": 1.0}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _mongkhon(b, p, girl)
		"pauldron": _prajioud(b, p, side, girl)
		"belt": _sash(b, p) if girl else _plate(b, p)
		"chest":
			if not girl:
				_cord(b, p)


## A cord of [param cols] strands twisted [param turns] times along [param path].
static func _twist(b: Dictionary, path: Array, r: float, cols: Array, turns: float, sides := 5) -> void:
	var n := path.size()
	var up := Vector3.UP
	var ways := []
	for i in n:
		var along: Vector3 = ((path[mini(i + 1, n - 1)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		if absf(along.dot(up)) > 0.96:
			up = Vector3.BACK if absf(along.z) < 0.9 else Vector3.RIGHT
		var x := along.cross(up).normalized()
		up = x.cross(along).normalized()
		ways.append([x, up])
	for s in cols.size():
		var line := []
		for i in n:
			var a := TAU * (turns * i / (n - 1.0) + float(s) / cols.size())
			line.append((path[i] as Vector3) + ((ways[i][0] as Vector3) * cos(a) + (ways[i][1] as Vector3) * sin(a)) * r * 0.5)
		K.tube(b, line, [r * (0.64 if cols.size() < 3 else 0.56)], [cols[s]], sides)


## A striped ribbon let down along [param path]: satin, its tiger stripes, a bronze tip.
static func _ribbon(b: Dictionary, p: Dictionary, path: Array, w0: float, w1: float, face: Variant, point := 0.014) -> void:
	K.sash(b, path, w0, w1, [p.cloth, p.cloth, p.ember], p.dark, face, w1 * 0.14, point)


static func _mongkhon(b: Dictionary, p: Dictionary, girl: bool) -> void:
	# The cord round the brow, a little lower in front.
	var ring := []
	for k in 61:
		var deg := 360.0 * k / 60.0
		var front := cos(deg_to_rad(deg))
		ring.append(ClassSuit.skull(deg, 0.212 - 0.016 * front, (0.006 if girl else 0.01) - 0.007 * maxf(front, 0.0)))
	_twist(b, ring, 0.0088 if girl else 0.0125, [p.cloth, p.dark, p.metal] if girl else [p.cloth, p.dark], 15.0 if girl else 11.0)
	var back := ClassSuit.skull(180, 0.226, 0.014)
	if girl:
		# A marigold behind her left ear, two ribbons from it.
		var at := ClassSuit.skull(70, 0.198, 0.015)
		var out := (at * Vector3(1, 0, 1)).normalized()
		_marigold(b, p, at, out, 0.042)
		for s in 2:
			var root := at - Vector3(0, 0.018, 0) + out * 0.002
			var drift := Vector3(0.008, 0, -0.05 - 0.028 * s)
			_ribbon(b, p, [root, root + drift * 0.5 + Vector3(0.006, -0.035, 0), root + drift + Vector3(0.002, -0.08, 0), root + drift * 1.5 + Vector3(0.008, -0.125 + 0.02 * s, 0)], 0.01, 0.018, out, 0.01)
		K.stone(b, ClassSuit.skull(0, 0.196, 0.0085), Basis.IDENTITY, Vector3(0.012, 0.016, 0.009), p.gem, p.metal, "drop")
		return
	# His: a bronze plate on the brow between two fangs.
	var at := ClassSuit.skull(0, 0.198, 0.016)
	var line := H.outline([Vector2(0, 0.03), Vector2(0.016, 0.018), Vector2(0.026, 0.002), Vector2(0.016, -0.014), Vector2(0, -0.026)], 2)
	H.board(b, at, Basis(Vector3.RIGHT, -0.1), line, [[1.0, -0.004, (p.metal as Color).darkened(0.25)], [0.96, 0.006, p.metal], [0.76, 0.0095, p.edge], [0.64, 0.007, p.dark], [0.0, 0.01, p.dark]])
	K.stone(b, at + Vector3(0, 0, 0.0085), Basis.IDENTITY, Vector3(0.0095, 0.0125, 0.009), p.gem, p.edge, "kite")
	for s: float in [-1.0, 1.0]:
		var root := ClassSuit.skull(s * 9.0, 0.196, 0.016)
		var mid := ClassSuit.skull(s * 19.0, 0.206, 0.023)
		var tip := ClassSuit.skull(s * 23.0, 0.252, 0.03)
		K.tube(b, T.curve([root, mid, mid.lerp(tip, 0.5) + mid * Vector3(0.05, 0, 0.0), tip], 3), K.taper(10, 0.0092, 0.6), [p.metal, p.fang, p.fang, p.fang], 7)
		K.lathe(b, root.lerp(mid, 0.3), Basis(Quaternion(Vector3.UP, (mid - root).normalized())), [[0.005, 0.008, p.edge], [0.002, 0.0115, p.metal], [-0.004, 0.0115, p.metal], [-0.007, 0.009, p.edge]], 8)
	# The tail of the cord, bound in bronze, its two ends let fly.
	K.tube(b, [back + Vector3(0, 0, 0.002), back + Vector3(0, 0.004, -0.014)], [0.015, 0.0135], [p.metal, p.edge], 8)
	for s: float in [-1.0, 1.0]:
		var path := T.curve([back + Vector3(s * 0.003, 0.002, -0.012), back + Vector3(s * 0.018, 0.018, -0.036), back + Vector3(s * 0.036, 0.0, -0.058), back + Vector3(s * 0.046, -0.04, -0.064)], 4)
		_twist(b, path, 0.0078, [p.cloth, p.dark], 3.0, 4)
		_tassel(b, p, path[-1], (path[-1] as Vector3) - path[-2], 0.042)


## A tassel hung at the end of a cord along [param dir].
static func _tassel(b: Dictionary, p: Dictionary, at: Vector3, dir: Vector3, long: float) -> void:
	var way := Basis(Quaternion(Vector3.DOWN, dir.normalized().lerp(Vector3.DOWN, 0.5).normalized()))
	var dark: Color = p.dark
	K.lathe(b, at, way, [[long * 0.16, long * 0.1, p.edge], [long * 0.02, long * 0.26, p.metal], [-long * 0.16, long * 0.2, p.edge], [-long * 0.17, long * 0.18, p.cloth], [-long * 0.5, long * 0.27, p.cloth], [-long * 0.95, long * 0.3, p.ember], [-long, long * 0.1, dark]], 8)


## A marigold facing [param out], [param r] wide.
static func _marigold(b: Dictionary, p: Dictionary, at: Vector3, out: Vector3, r: float) -> void:
	var x := Vector3.UP.cross(out).normalized()
	for ring in 3:
		var n: int = [9, 7, 5][ring]
		for k in n:
			var a := TAU * (k + 0.5 * ring) / n
			var d := x * cos(a) + Vector3.UP * sin(a)
			K.blade(b, at + out * 0.004 * ring, d + out * (0.25 + 0.55 * ring), out - d * 0.2, r * (1.0 - 0.2 * ring), r * 0.66, [p.cloth, p.petal, (p.petal as Color).lightened(0.3)], null, {"shape": "petal", "rows": 3, "ridge": -0.14})
	C.ball(b, at + out * 0.016, r * 0.2, p.metal, false, 6)


## The armband's knot, its two ends let down.
static func _prajioud(b: Dictionary, p: Dictionary, side: float, girl: bool) -> void:
	var out := Vector3(side * 0.86, 0.45, -0.25).normalized()
	var at := Vector3(side * (0.033 if girl else 0.037), -0.037, -0.006)
	for s in 2:
		var lean := Vector3(side * 0.006, 0, -0.016 + 0.03 * s)
		_ribbon(b, p, [at, at + Vector3(side * 0.018, -0.022, 0) + lean * 0.5, at + Vector3(side * 0.022, -0.056 + 0.012 * s, 0) + lean], 0.01, 0.017, out, 0.008)
	_knotted(b, p, at, out, 0.013)


## The cord about his neck, its two ends on his breast.
static func _cord(b: Dictionary, p: Dictionary) -> void:
	var half := [Vector3(0.05, 0.05, 0.083), Vector3(0.057, 0.08, 0.077), Vector3(0.073, 0.11, 0.06), Vector3(0.094, 0.13, 0.026), Vector3(0.099, 0.138, -0.022), Vector3(0.07, 0.14, -0.068), Vector3(0, 0.138, -0.092)]
	var whole := half.duplicate()
	for k in range(half.size() - 2, -1, -1):
		whole.append((half[k] as Vector3) * Vector3(-1, 1, 1))
	var path := T.curve(whole, 6)
	_twist(b, path, 0.018, [p.cloth, p.dark], 8.0, 6)
	for e in 2:
		var s := 1.0 if e == 0 else -1.0
		var foot := Vector3(s * 0.05, 0.05, 0.083)
		K.lathe(b, foot, Basis.IDENTITY, [[0.01, 0.013, p.edge], [0.006, 0.0195, p.metal], [-0.004, 0.0195, p.metal], [-0.008, 0.014, p.edge]], 9)
		_tassel(b, p, foot - Vector3(0, 0.012, 0), Vector3(-s * 0.1, -1, 0.06), 0.046)


## The champion's plate on a belt, [param s] of his size: flames of bronze about a stone.
static func _buckle(b: Dictionary, p: Dictionary, at: Vector3, s: float) -> void:
	var line := H.outline([Vector2(0, 0.044) * s, Vector2(0.03, 0.036) * s, Vector2(0.05, 0.016) * s, Vector2(0.05, -0.014) * s, Vector2(0.03, -0.034) * s, Vector2(0, -0.05) * s], 2)
	H.board(b, at, Basis(Vector3.RIGHT, 0.06), line, [[1.0, -0.008, (p.metal as Color).darkened(0.25)], [0.97, 0.004, p.metal], [0.86, 0.008, p.edge], [0.78, 0.006, p.dark], [0.5, 0.009, p.dark], [0.0, 0.01, p.dark]])
	for x: float in [-1.0, 1.0]:
		K.kanok(b, at + Vector3(x * 0.007 * s, -0.004 * s, 0.011), Vector3(x * 0.9, 0.5, 0), Vector3(x * 0.12, 0, 1), 0.04 * s, 0.022 * s, [p.metal, p.edge], p.edge, x * 0.5, null, 0.002 * s)
		K.kanok(b, at + Vector3(x * 0.006 * s, -0.012 * s, 0.011), Vector3(x * 0.8, -0.7, 0), Vector3(x * 0.12, 0, 1), 0.03 * s, 0.018 * s, [p.metal, p.edge], p.edge, -x * 0.5, null, 0.002 * s)
	K.stone(b, at + Vector3(0, -0.002 * s, 0.013), Basis.IDENTITY, Vector3(0.014, 0.018, 0.012) * s, p.gem, p.edge, "kite")


static func _plate(b: Dictionary, p: Dictionary) -> void:
	_buckle(b, p, Vector3(0, 0.146, 0.098), 1.0)
	_knot(b, p, Vector3(0.095, 0.13, 0.056), 0.15)


## Two striped ribbons knotted on the left hip, [param long] long.
static func _knot(b: Dictionary, p: Dictionary, hip: Vector3, long: float) -> void:
	var out := Vector3(0.74, 0, 0.67)
	for k in 2:
		var lean := Vector3(-0.022, 0.0, 0.024) * (1.0 if k == 0 else -1.0)
		_ribbon(b, p, [hip, hip + Vector3(0.016, -0.3 * long, 0) + lean * 0.35, hip + Vector3(0.02, -0.68 * long, 0) + lean * 0.8, hip + Vector3(0.014, -long * (1.0 + 0.16 * k), 0) + lean * 1.2], 0.024, 0.04, out, 0.02)
	_knotted(b, p, hip, out, 0.02)


## A tied knot lying flat, its face to [param out]: two folds over a band.
static func _knotted(b: Dictionary, p: Dictionary, at: Vector3, out: Vector3, r: float) -> void:
	var way := Basis(Vector3.UP.cross(out).normalized(), Vector3.UP, out)
	for s: float in [-1.0, 1.0]:
		A.ball(b, at + way * Vector3(s * r * 0.5, 0, 0), way * Basis(Vector3.BACK, s * 0.35), Vector3(r * 0.62, r * 0.78, r * 0.5), [(p.cloth as Color).lightened(0.12), p.cloth, p.ember], false, 7, 4)
	A.ball(b, at + out * r * 0.12, way, Vector3(r * 0.24, r * 0.66, r * 0.52), [p.dark], false, 6, 4)


static func _sash(b: Dictionary, p: Dictionary) -> void:
	_buckle(b, p, Vector3(0, 0.172, 0.1), 0.72)
	_knot(b, p, Vector3(0.1, 0.16, 0.058), 0.2)


# --- The fists --------------------------------------------------------------------------------

static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	var q := {"g": 1.22, "metal": p.metal, "edge": p.edge, "gem": p.gem, "silk": p.cloth, "second": p.dark}
	W._glove(b, q, p.dark)
	W._cord(b, q, 5, p.rope, 0.0098)
	W._cuff(b, q, p.dark, 0.06, 0.016)
	W._bar(b, q, p.metal, 0.025)
	W._claws(b, q, 0.128, 0.021, -0.5, [p.metal, p.edge, p.fang, p.fang], 7)
	W._plate(b, q, p.dark, 0.024)
