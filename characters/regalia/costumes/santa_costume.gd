extends RefCounted
## ชุดซานต้า: the master of the winter feast. A long coat of crimson velvet closed with gold
## cords, snowflakes of gold thread on it and slim white fur along every edge; a short fur
## pelerine with holly at the throat; the red hat on its fur brim, its tip falling to one
## side; black boots cuffed in fur; and behind it all an evergreen wreath on a great snowflake.
const R := preload("res://characters/regalia/robe_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")
const B := preload("res://characters/regalia/bloom_kit.gd")
const M := preload("res://characters/regalia/mage_regalia.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const I := Basis.IDENTITY
const HEAD := Vector3(0, 0.208, 0.0)

const PALETTE := {"metal": Color("f2b838"), "edge": Color("ffe79c"), "cloth": Color("bd1026"), "gem": Color("ff2438"), "dark": Color("740818"), "light": Color("ffd9a0"),
	"fur": Color("ffffff"), "holly": Color("14683a"), "black": Color("241c20"), "ice": Color("cdeaff")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "santa"


static func _dye(p: Dictionary) -> Dictionary:
	var g := GearFinish
	return {"metal": p.metal, "edge": p.edge, "berry": p.gem, "velvet": g.satin(p.cloth), "woven": g.brocade(p.cloth), "deep": g.satin(p.dark),
		"fur": p.fur, "shade": Color("dbe4f6"), "holly": g.satin(p.holly), "leaf": g.satin((p.holly as Color).lightened(0.16)), "pine": Color("0f5230"),
		"needle": Color("3fa868"), "black": g.satin(p.black), "ice": g.gem(p.ice), "frost": g.gem(Color("f4fbff"))}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var q := _dye(p)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"shoe": F.shoe(b, side, q.black, q.black, q.metal, {"toe": 0.012, "sole": Color("4a3428")})
		"back": _wreath(b, q)


# --- Fur, holly, bells ----------------------------------------------------------------------

## A slim roll of fur along [param line], short locks laid over its [param out] side.
static func _fur(b: Dictionary, q: Dictionary, line: Array, r: float, out: Callable, locks := 1, sides := 5) -> void:
	var radii := []
	for i in line.size():
		radii.append(r * (1.0 + 0.09 * sin(i * 2.3)) * (0.7 if i == 0 or i == line.size() - 1 else 1.0))
	K.tube(b, line, radii, [q.fur], sides)
	for i in line.size() - 1:
		for k in locks:
			var at: Vector3 = (line[i] as Vector3).lerp(line[i + 1], (k + 0.5) / locks)
			var o: Vector3 = (out.call(at) as Vector3).normalized()
			var way := Basis.looking_at(-o, Vector3.UP if absf(o.y) < 0.9 else Vector3.BACK)
			R.lock(b, at + o * r * 0.72 + way.y * r * 0.5, way * Basis(Vector3.BACK, 0.5 * sin(i * 2.7 + k * 1.9)), r * 1.9, r * 1.5, q.fur, q.shade if (i + k) % 3 == 0 else q.fur, 0.0, 0.0)


static func _hoop(at: Vector3, basis: Basis, r: Vector2, n: int, from := 0.0, to := 360.0, dip := 0.0) -> Array:
	var out := []
	for i in n + 1:
		var a := deg_to_rad(lerpf(from, to, float(i) / n))
		out.append(at + basis * Vector3(sin(a) * r.x, -dip * maxf(0.0, cos(a)), cos(a) * r.y))
	return out


## A holly leaf growing up the basis' y, its edge drawn out into prickles.
static func _holly(b: Dictionary, q: Dictionary, at: Vector3, basis: Basis, s: float) -> void:
	var pts := []
	var cols := []
	for row in [[0.0, 0.03], [0.16, 0.3], [0.27, 0.19], [0.44, 0.37], [0.56, 0.2], [0.72, 0.28], [0.82, 0.12], [1.0, 0.0]]:
		var u: float = row[0]
		var w: float = float(row[1]) * s
		var z := 0.16 * s * sin(PI * u)
		pts.append([at + basis * Vector3(-w, u * s, z - w * 0.14), at + basis * Vector3(0, u * s - 0.02 * s, z), at + basis * Vector3(w, u * s, z - w * 0.14)])
		cols.append([q.leaf, q.holly, q.leaf])
	R.weave(b, pts, cols, basis.z)
	K.piping(b, [pts[0][1] + basis.z * 0.001, pts[3][1] + basis.z * 0.002, pts[7][1]], 0.0028, q.metal, 3)


## Holly: [param turns] (degrees) of leaves round three berries.
static func _sprig(b: Dictionary, q: Dictionary, at: Vector3, basis: Basis, s: float, turns: Array) -> void:
	for deg: float in turns:
		_holly(b, q, at, basis * R.spun(deg) * Basis(Vector3.RIGHT, -0.12), s)
	for k in 3:
		R.ball(b, at + basis * (R.spun(120.0 * k) * Vector3(0, s * 0.16, 0) + Vector3(0, 0, s * 0.17)), s * 0.17, [(q.berry as Color).lightened(0.25), q.berry, (q.berry as Color).darkened(0.25)], 7, 4)


static func _bell(b: Dictionary, q: Dictionary, at: Vector3, s: float) -> void:
	Tailor.turn(b, at, I, [Vector2(0, s), Vector2(s * 0.72, s * 0.7), Vector2(s, s * 0.12), Vector2(s * 1.12, 0), Vector2(s, -s * 0.12), Vector2(s * 0.7, -s * 0.74), Vector2(0, -s)], [q.edge, q.metal, q.edge, q.metal], 7)


## A six-armed snowflake: [param twigs] of [how far out an arm, how long], [param arms] the
## share of its length each arm has.
static func _flake(b: Dictionary, at: Vector3, basis: Basis, r: float, wide: float, ramp: Array, twigs := [[0.55, 0.32]], arms := [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]) -> void:
	for k in 6:
		var long: float = r * float(arms[k])
		if long <= 0.0:
			continue
		var way := basis * R.spun(60.0 * k)
		K.blade(b, at, way.y, basis.z, long, wide, ramp, null, {"shape": "sword", "rows": 3, "ridge": 0.5})
		for t: Array in twigs:
			for s: float in [-1.0, 1.0]:
				K.blade(b, at + way.y * long * float(t[0]), way.y * 0.5 + way.x * s, basis.z, long * float(t[1]), wide * 0.72, ramp, null, {"shape": "spear", "rows": 3, "ridge": 0.5})


# --- The coat -------------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var c := Vector3(0, 0, -0.006)
	var front := R.cut(c, [Vector4(0.094, 0.084, 0.078, 0.004), Vector4(0.05, 0.12, 0.102, 0.002), Vector4(-0.03, 0.133, 0.114, 0), Vector4(-0.125, 0.136, 0.116, 0)], -104.0, 104.0)
	R.cloth(b, front, [[0.0, q.velvet], [1.0, q.velvet]], 18, 4, null, 0.0)
	var back := R.cut(c, [Vector4(0.112, 0.09, 0.088, 0), Vector4(0.076, 0.158, 0.13, 0), Vector4(0.0, 0.162, 0.136, 0), Vector4(-0.125, 0.14, 0.12, 0)], 92.0, 268.0)
	R.cloth(b, back, [[0.0, q.woven], [1.0, q.woven]], 14, 3, null, 0.0)
	# Gold cords across the breast, each looped to its button.
	for k in 4:
		var y := 0.028 - 0.04 * k
		var far := 0.082 - 0.006 * k
		for s: float in [-1.0, 1.0]:
			var line := []
			for i in 7:
				var u := i / 6.0
				var x := far * u if u < 0.9 else far * 0.9
				var seat := R.on(front, rad_to_deg(asin(clampf(x / 0.13, -1.0, 1.0))) * s, clampf((0.094 - y) / 0.219, 0.02, 0.98), 0.006)
				line.append(Vector3(seat.x, y + 0.009 * sin(u * PI) + (0.008 if i == 6 else 0.0), seat.z))
			K.piping(b, line, 0.0052, q.metal)
			var knot: Vector3 = line[5]
			R.stone(b, knot + Vector3(0, 0, 0.002), R.turned(s * 38.0), Vector3(0.02, 0.02, 0.012), q.metal, null, "oval", 7)
		var mid := R.on(front, 0.0, clampf((0.094 - y) / 0.219, 0.02, 0.98), 0.008)
		R.stone(b, Vector3(0, y, mid.z), I, Vector3(0.023, 0.023, 0.015), q.edge, q.metal, "oval", 8)
	# The pelerine: snowflakes on velvet, gold and fur along its edge.
	var hem := func(d: float) -> float: return 0.016 * cos(deg_to_rad(d * 2.0))
	var cape := R.cut(Vector3(0, 0, -0.008), [Vector4(0.116, 0.078, 0.076, 0), Vector4(0.092, 0.122, 0.108, 0), Vector4(0.05, 0.168, 0.142, 0), Vector4(-0.002, 0.196, 0.166, 0)], 27.0, 333.0, 0, 0.0, hem)
	R.cloth(b, cape, [[0.0, q.woven], [0.8, q.woven], [1.0, q.deep]], 28, 4, q.deep, 0.0)
	R.border(b, cape, 0.79, 0.85, q.metal, 0.005, 28)
	var rim := []
	for i in 23:
		rim.append(R.on(cape, lerpf(27.0, 333.0, i / 22.0), 1.0, 0.0))
	_fur(b, q, rim, 0.0145, func(v: Vector3) -> Vector3: return Vector3(v.x, 0.012, v.z))
	for deg: float in [27.0, 333.0]:
		var line := []
		for i in 5:
			line.append(R.on(cape, deg, i / 4.0, 0.002))
		_fur(b, q, line, 0.013, func(v: Vector3) -> Vector3: return Vector3(v.x * 0.4, 0.0, v.z))
	_fur(b, q, _hoop(Vector3(0, 0.112, -0.01), Basis(Vector3.RIGHT, 0.16), Vector2(0.088, 0.083), 15), 0.018, func(v: Vector3) -> Vector3: return Vector3(v.x, 0.02, v.z))
	# Holly at the throat, a bell under it.
	var knot := Vector3(0, 0.078, 0.128)
	B.bow(b, knot + Vector3(0, -0.004, -0.006), Basis(Vector3.RIGHT, -0.2), 0.062, [q.holly, q.leaf], q.pine, q.metal, {"tails": 0.085, "low": 0.0, "wide": 0.03})
	_sprig(b, q, knot + Vector3(0, 0.004, 0.006), Basis(Vector3.RIGHT, -0.2), 0.044, [62.0, -62.0])
	_bell(b, q, knot + Vector3(0, -0.034, 0.02), 0.0185)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	# A tunic of green under the coat, gold at its foot.
	var tunic := M._skirt(0.165, Vector2(0.198, 0.188), 0.0, 14, 0.008, Callable(), -0.014)
	R.cloth(b, tunic, [[0.0, q.holly], [1.0, q.holly]], 22, 2, null)
	R.border(b, tunic, 0.93, 1.01, q.metal, 0.005, 22)
	var hem := func(d: float) -> float: return 0.026 * (1.0 - cos(deg_to_rad(d))) * 0.5 - 0.012
	var coat := M._skirt(0.196, Vector2(0.25, 0.24), 25.0, 7, 0.011, hem)
	R.cloth(b, coat, [[0.0, q.woven], [0.86, q.woven], [1.0, q.deep]], 34, 4, q.holly, 0.2)
	R.border(b, coat, 0.74, 0.79, q.metal, 0.005, 34)
	R.border(b, coat, 0.81, 0.835, q.edge, 0.005, 34)
	var foot := []
	for i in 26:
		foot.append(R.on(coat, lerpf(coat.from, coat.to, i / 25.0), 1.0, 0.0))
	_fur(b, q, foot, 0.0175, func(v: Vector3) -> Vector3: return Vector3(v.x, 0.03, v.z))
	for deg: float in [coat.from, coat.to]:
		var line := []
		for i in 7:
			line.append(R.on(coat, deg, i / 6.0, 0.003))
		_fur(b, q, line, 0.014, func(v: Vector3) -> Vector3: return Vector3(v.x * 0.3, 0.0, v.z))
	R.band(b, Vector3(0, 0.142, -0.005), I, Vector2(0.13, 0.114), [[0.035, 0.0], [-0.04, 0.004]], [q.velvet, q.velvet], 16)
	# The belt of black leather, a great snowflake for its buckle, bells swung over the hips.
	var top := Vector3(0, 0.094, -0.005)
	R.girdle(b, top, I, Vector2(0.142, 0.124), 0.05, q.metal, q.black, 26, 0.011)
	for s: float in [-1.0, 1.0]:
		var line := []
		for i in 9:
			var u := i / 8.0
			var a := deg_to_rad(s * lerpf(24.0, 118.0, u))
			line.append(Vector3(sin(a) * (0.158 + 0.02 * sin(PI * u)), 0.074 - 0.052 * sin(PI * u), cos(a) * (0.142 + 0.02 * sin(PI * u)) - 0.005))
		K.piping(b, line, 0.0055, q.metal)
		for i: int in [2, 4, 6]:
			_bell(b, q, (line[i] as Vector3) + Vector3(0, -0.014, 0) + Vector3(line[i].x, 0, line[i].z).normalized() * 0.008, 0.0145)
		for deg: float in [38.0, 74.0, 110.0, 146.0]:
			var a := deg_to_rad(deg * s)
			R.stone(b, top + Vector3(sin(a) * 0.151, 0, cos(a) * 0.133), R.turned(deg * s), Vector3(0.018, 0.018, 0.01), q.metal, null, "oval", 6)
	var buckle := top + Vector3(0, 0, 0.136)
	R.stone(b, buckle, I, Vector3(0.062, 0.062, 0.012), q.deep, q.metal, "oval", 10)
	_flake(b, buckle + Vector3(0, 0, 0.012), I, 0.06, 0.016, [q.metal, q.edge])
	R.stone(b, buckle + Vector3(0, 0, 0.014), I, Vector3(0.02, 0.02, 0.013), q.berry, q.edge, "oval", 7)


# --- Arms and feet --------------------------------------------------------------------------

static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var arm := Basis(Vector3.BACK, side * 0.52)
	var at := Vector3(side * 0.004, 0, 0)
	var sleeve := R.cut(at, [Vector4(0.05, 0.036, 0.046, 0), Vector4(0.004, 0.066, 0.072, 0), Vector4(-0.09, 0.061, 0.065, 0), Vector4(-0.172, 0.062, 0.066, 0)], -180.0, 180.0, 0, 0.0, Callable(), arm)
	R.cloth(b, sleeve, [[0.0, q.woven], [1.0, q.woven]], 18, 3, q.deep, 0.0, 0.7)
	R.border(b, sleeve, 0.76, 0.81, q.metal, 0.006, 18)
	_fur(b, q, _hoop(at + arm * Vector3(0, -0.172, 0), arm, Vector2(0.066, 0.07), 13), 0.0185, func(v: Vector3) -> Vector3: return arm * ((arm.inverse() * (v - at)) * Vector3(1, 0, 1)))
	# On the shoulder: a crest of holly over a fall of gold cords, a bell among the leaves.
	var knot := Vector3(side * 0.034, 0.064, 0.016)
	var turn := Basis(Vector3.UP, side * 0.9) * Basis(Vector3.RIGHT, -0.62)
	for k in 3:
		var from := knot + turn * Vector3(0.03 * (k - 1), -0.012, -0.004)
		var dip := 0.034 + 0.012 * (k % 2)
		K.piping(b, Tailor.curve([knot + turn * Vector3(-0.044, 0, -0.01), from + turn * Vector3(0, -dip, 0.022 + 0.006 * k), knot + turn * Vector3(0.044, 0, -0.01)], 4), 0.0048, [q.metal, q.edge, q.metal][k])
	for spec in [[90.0, 0.084], [-90.0, 0.084], [38.0, 0.07], [-38.0, 0.07], [150.0, 0.056], [-150.0, 0.056]]:
		_holly(b, q, knot, turn * R.spun(spec[0]) * Basis(Vector3.RIGHT, 0.24), spec[1])
	for k in 3:
		R.ball(b, knot + turn * (R.spun(120.0 * k + 60.0) * Vector3(0, 0.021, 0) + Vector3(0, 0, 0.014)), 0.0125, [(q.berry as Color).lightened(0.25), q.berry], 7, 4)
	_bell(b, q, knot + turn * Vector3(0, 0, 0.03), 0.017)


static func _boots(b: Dictionary, q: Dictionary) -> void:
	var c := Vector3(0, 0, -0.008)
	var leg := R.cut(c, [Vector4(0.012, 0.064, 0.066, 0), Vector4(-0.04, 0.061, 0.065, 0), Vector4(-0.098, 0.06, 0.066, 0.002)])
	R.cloth(b, leg, [[0.0, q.black], [1.0, q.black]], 14, 2, null, 0.0)
	_fur(b, q, _hoop(c + Vector3(0, 0.012, 0), I, Vector2(0.068, 0.07), 13), 0.0205, func(v: Vector3) -> Vector3: return Vector3(v.x, 0.0, v.z))
	R.band(b, c + Vector3(0, -0.082, 0.002), I, Vector2(0.062, 0.068), [[0.012, 0.0], [0.0, 0.009], [-0.012, 0.0]], [q.metal, q.edge, q.metal], 16)
	_flake(b, c + Vector3(0, -0.04, 0.072), I, 0.026, 0.009, [q.metal, q.edge])
	R.stone(b, c + Vector3(0, -0.04, 0.073), I, Vector3(0.014, 0.014, 0.01), q.berry, null, "oval", 6)


# --- The hat --------------------------------------------------------------------------------

## The cap stands on the hair and leans to the hero's left; its swaying tip (CostumeArt)
## comes out of the gold ring at [constant CostumeArt.SANTA_TIP].
static func _helm(b: Dictionary, q: Dictionary) -> void:
	var t := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	var brim := HEAD + t * Vector3(0, 0.022, 0)
	# [the middle of a ring of the cap, its radius, its lean]
	var rows := [[Vector3(0, 0.02, 0), 0.196, 0.0], [Vector3(0.002, 0.082, -0.002), 0.186, 0.04], [Vector3(0.012, 0.142, -0.008), 0.156, 0.16], [Vector3(0.036, 0.194, -0.018), 0.116, 0.36], [Vector3(0.072, 0.232, -0.03), 0.08, 0.62], [Vector3(0.112, 0.254, -0.042), 0.054, 0.9]]
	var pts := []
	var cols := []
	var outs := []
	for i in rows.size():
		var lean := t * Basis(Vector3.BACK, -float(rows[i][2]))
		var line := []
		var tint := []
		var out := []
		for k in 25:
			var a := TAU * k / 24.0
			var d := lean * Vector3(sin(a), 0, cos(a) * 0.97)
			# Soft creases where the velvet leans over.
			var fold := 1.0 + 0.05 * sin(a * 3.0 + i * 1.3) * smoothstep(1.0, 3.0, i)
			line.append(HEAD + t * (rows[i][0] as Vector3) + d * float(rows[i][1]) * fold)
			tint.append(q.woven if i < 3 else q.velvet)
			out.append(d + t.y * 0.4)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	R.weave(b, pts, cols, outs, true)
	R.band(b, HEAD + t * Vector3(0, 0.062, -0.001), t, Vector2(0.19, 0.185), [[0.011, 0.0], [0.0, 0.008], [-0.011, 0.002]], [q.metal, q.edge, q.metal], 24)
	var neck := t * Basis(Vector3.BACK, -1.0)
	R.band(b, HEAD + t * Vector3(0.118, 0.257, -0.044), neck, Vector2(0.05, 0.05), [[0.014, -0.006], [0.0, 0.01], [-0.014, 0.004]], [q.metal, q.edge, q.metal], 14)
	_fur(b, q, _hoop(brim, t, Vector2(0.201, 0.196), 24), 0.0265, func(v: Vector3) -> Vector3: return (v - brim) * Vector3(1, 0, 1) + Vector3(0, 0.03, 0), 2, 7)
	# Holly on the brim over the left brow, a star of gold before the cap.
	var deg := 34.0
	_sprig(b, q, HEAD + t * R.turned(deg) * Vector3(0, 0.04, 0.226), t * R.turned(deg, 6.0), 0.072, [82.0, -82.0, 18.0])
	_bell(b, q, HEAD + t * R.turned(deg + 1.0) * Vector3(0, 0.016, 0.246), 0.02)
	var brow := HEAD + t * Vector3(0, 0.108, 0.186)
	_flake(b, brow, t * Basis(Vector3.RIGHT, -0.26), 0.047, 0.014, [q.metal, q.edge])
	R.stone(b, brow + t * Vector3(0, 0, 0.003), t * Basis(Vector3.RIGHT, -0.26), Vector3(0.022, 0.022, 0.014), q.berry, q.edge, "oval", 8)


# --- The wreath -----------------------------------------------------------------------------

## A wreath of evergreen behind the shoulders on a snowflake of ice and gold, holly and bells
## in it, a great gold star at its heart; a bow of red velvet ties it below.
static func _wreath(b: Dictionary, q: Dictionary) -> void:
	var turn := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	var hub := Vector3(0, 0.105, -0.2)
	var back := turn * Basis(Vector3.UP, PI)
	_flake(b, hub + back.z * 0.05, back, 0.58, 0.056, [q.ice, q.ice, q.frost], [[0.7, 0.24]], [0.74, 1.0, 1.0, 0.0, 1.0, 1.0])
	var r := 0.285
	R.ring(b, hub, turn, r, 0.026, 0.02, q.pine, q.pine, true, 18)
	# Boughs: three rings of needles, all combed one way round.
	for row in [[22, 0.022, 0.12, -56.0, 0.006], [20, -0.018, 0.105, -126.0, 0.016]]:
		var n: int = row[0]
		for k in n:
			var way := turn * R.spun(360.0 * k / n + 7.0 * sin(k * 2.0))
			for f: float in [1.0, -1.0]:
				var dir := way * (R.spun(float(row[3]) + 9.0 * sin(k * 3.1)).y)
				K.blade(b, hub + way * Vector3(0, r + float(row[1]), f * float(row[4])), dir + turn.z * f * 0.22, turn.z * f, float(row[2]) * (1.0 + 0.12 * sin(k * 1.7)), 0.06, [q.pine, q.needle] if k % 3 != 0 else [q.holly, q.leaf], null, {"shape": "spear", "rows": 3, "ridge": 0.4})
	for k in 6:
		var deg := 30.0 + 60.0 * k
		for face: Basis in [turn, back]:
			var at := hub + face * (R.spun(deg) * Vector3(0, r, 0) + Vector3(0, 0, 0.036))
			if k % 3 == 1:
				_bell(b, q, at + face.z * 0.012, 0.028)
			else:
				for i in 2:
					R.ball(b, at + face * Vector3(0.02 * (i * 2 - 1), 0.012 * (i * 2 - 1), 0), 0.0185, [(q.berry as Color).lightened(0.25), q.berry], 7, 4)
	# The star of the feast, seen from behind.
	Weaver.star(b, hub + back.z * 0.062, back, 0.155, 5, q.metal, false, 0.44, 0.3)
	R.stone(b, hub + back.z * 0.094, back, Vector3(0.056, 0.056, 0.03), q.berry, q.edge, "oval", 9)
	B.bow(b, hub + back * Vector3(0, -r - 0.004, 0.044), back, 0.12, [q.velvet, q.velvet], q.deep, q.metal, {"low": 0.0, "gem": [q.edge, q.metal]})
