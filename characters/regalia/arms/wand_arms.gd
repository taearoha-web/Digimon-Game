extends RefCounted
## The priest's wand, a monstrance carried to battle, each rank's head its own: a turned
## cross in a ring; a silver sunburst; a rose of glass between lily points; then the
## bishop's great jewelled cross, the archbishop's winged shield of light, the cardinal's
## window in full flower, the patriarch's sun in its wheel; a naga reared round its pearl;
## the dawn over the horizon, the rainbow window on its cloud, the seraph's six wings, and
## Brahma's wheel under a spire of gold.
const Dress := preload("res://characters/regalia/priest_regalia.gd")
const C := preload("res://characters/regalia/court_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const TOP := Vector3(0, 0.84, 0)
const I := Basis.IDENTITY
const BACK := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Dress.dress(p, rank)
	var t: int = q.t
	if rank == Regalia.DRAGON:
		_naga(b, q)
		return
	var metal: Color = q.metal
	var pale: Color = q.pale
	if t < 2:
		_shaft(b, q, 0.67)
		C.hoop(b, TOP, I, 0.17 + 0.01 * t, 0.024, metal, 0.0, 360.0, 18)
		C.plaque(b, TOP + Vector3(0, 0.012, 0), I, C.cross_line(0.135 + 0.01 * t, 1.25, 0.46, 0.2), metal.lightened(0.18), null, 0.022, 0.8, true)
		for k in 3:
			C.ball(b, TOP + Vector3(sin((k - 1) * PI * 0.5), cos((k - 1) * PI * 0.5), 0) * (0.2 + 0.01 * t), 0.026, metal.lightened(0.1), 7)
		return
	if t < 4:
		_shaft(b, q, 0.6)
		_beams(b, 12, 0.17, 0.12 + 0.02 * (t - 2), 0.062, metal, pale)
		C.hoop(b, TOP, I, 0.17, 0.02, metal, 0.0, 360.0, 20)
		C.plaque(b, TOP, I, C.round_line(0.158, 0.158, 14), metal, q.accent, 0.016, 0.8, true)
		_both(b, func(turn: Basis) -> void:
			C.plaque(b, TOP + turn.z * 0.022, turn, C.cross_line(0.115, 1.12, 0.42, 0.18), pale, null, 0.014)
			C.gem(b, TOP + turn.z * 0.044, turn, Vector3(0.075, 0.075, 0.036), q.gem, metal))
		return
	if t < 7:
		var r := 0.2 + 0.01 * (t - 4)
		_shaft(b, q, TOP.y - r - 0.03)
		_rose(b, q, 0.075, r, 6, 0.03)
		for k in 4:
			_lily(b, TAU * k / 4.0, r + 0.02, 0.13 + 0.01 * (t - 4), metal, pale)
		return
	if t < 10:
		var r := 0.21 + 0.008 * (t - 7)
		_shaft(b, q, TOP.y - r - 0.05)
		_rose(b, q, 0.078, r, 8, 0.05)
		_beams(b, 8, r + 0.045, 0.13 + 0.012 * (t - 7), 0.07, metal, pale, 0.5)
		_wings(b, q, 0.26 + 0.02 * (t - 7), 3 if t < 9 else 4, 0.0)
		_ribbons(b, q, 0.26)
		return
	match t:
		10:
			# A great cross, a stone in every arm, glass between them.
			_shaft(b, q, 0.56)
			C.hoop(b, TOP, I, 0.235, 0.018, metal, 0.0, 360.0, 24)
			for k in 4:
				C.pane(b, TOP, I, 0.09, 0.222, 45.0 + 90.0 * k - 30.0, 45.0 + 90.0 * k + 30.0, q.glass[k % 2], metal, 0.0, 0.014, 0.012, 3)
				C.beam(b, TOP, I, TAU * (k + 0.5) / 4.0, 0.25, 0.12, 0.075, metal, pale)
			_both(b, func(turn: Basis) -> void:
				C.plaque(b, TOP + turn.z * 0.004, turn, C.cross_line(0.35, 1.06, 0.44, 0.2), metal, q.rich, 0.03, 0.78)
				for k in 4:
					var a := TAU * k / 4.0
					C.gem(b, TOP + turn * Vector3(sin(a) * 0.25, cos(a) * 0.25, 0.034), turn * Basis(Vector3.BACK, -a), Vector3(0.07, 0.1, 0.036), q.gem2, metal, "drop")
				C.brooch(b, TOP + turn.z * 0.036, turn, 0.1, metal, q.gem, 10))
			_ribbons(b, q, 0.3)
		11:
			# A shield of light between two wings.
			_shaft(b, q, 0.6)
			_wings(b, q, 0.56, 5, 0.26, 72.0)
			_both(b, func(turn: Basis) -> void:
				C.plaque(b, TOP + turn * Vector3(0, -0.02, 0.03), turn, C.shield_line(0.4, 0.66), metal, q.rich, 0.034, 0.82)
				C.plaque(b, TOP + turn * Vector3(0, 0.02, 0.066), turn, C.cross_line(0.17, 1.3, 0.42, 0.17), pale, null, 0.018)
				C.gem(b, TOP + turn * Vector3(0, 0.02, 0.094), turn, Vector3(0.11, 0.11, 0.05), q.gem, metal))
			for k in 5:
				C.beam(b, TOP + Vector3(0, 0.12, 0), I, (k - 2) * 0.36, 0.18, 0.19 - 0.03 * absf(k - 2.0), 0.07, pale if k % 2 == 1 else metal)
			_ribbons(b, q, 0.32)
		12:
			# The window in flower: pointed panes round a ruby, a crown of petals behind.
			_shaft(b, q, 0.5)
			for k in 12:
				C.petal(b, TOP + Vector3(sin(TAU * (k + 0.5) / 12.0), cos(TAU * (k + 0.5) / 12.0), 0) * 0.22, Basis(Vector3.BACK, -TAU * (k + 0.5) / 12.0), 0.17, 0.12, "lotus", [q.accent, q.rich], metal, {"both": true, "back": metal, "edge": 0.014, "rows": 4})
			_rose(b, q, 0.1, 0.27, 8, 0.08)
			C.plaque(b, TOP + Vector3(0, 0.44, 0), I, C.cross_line(0.075, 1.3), metal, null, 0.016, 0.8, true)
			_ribbons(b, q, 0.36)
		13:
			# The sun, and a wheel floating round it.
			_shaft(b, q, 0.52)
			_beams(b, 16, 0.2, 0.17, 0.085, metal, pale)
			_rose(b, q, 0.09, 0.2, 8, 0.02)
			C.hoop(b, TOP, I, 0.39, 0.02, metal, 22.0, 158.0, 14, true)
			C.hoop(b, TOP, I, 0.39, 0.02, metal, 202.0, 338.0, 14, true)
			for k in 6:
				var a := TAU * (k + 0.5) / 6.0 + (PI / 6.0)
				if absf(cos(a)) > 0.95:
					continue
				C.gem(b, TOP + Vector3(sin(a), cos(a), 0) * 0.39 + Vector3(0, 0, 0.004), Basis(Vector3.BACK, -a), Vector3(0.07, 0.085, 0.04), q.gem, metal)
				C.gem(b, TOP + Vector3(sin(a), cos(a), 0) * 0.39 - Vector3(0, 0, 0.004), BACK * Basis(Vector3.BACK, a), Vector3(0.07, 0.085, 0.04), q.gem, metal)
			C.beam(b, TOP, I, 0.0, 0.34, 0.2, 0.11, metal, q.accent)
			_wings(b, q, 0.3, 4, 0.0)
			_ribbons(b, q, 0.4)
		14, 15:
			# The dawn: half a sun over its horizon, broad flames, tails of coral silk.
			_shaft(b, q, 0.6)
			var c := Vector3(0, 0.74, 0)
			for k in 11:
				var a := (k - 5) * 0.3
				var great := k % 2 == 1
				C.beam(b, c, I, a, 0.22, (0.32 if k == 5 else 0.27) if not great else 0.17, 0.11 if not great else 0.085, metal if not great else pale, F.metal(Color("f0703a")) if not great else null)
			for k in 5:
				C.pane(b, c, I, 0.1, 0.225, -90.0 + 36.0 * k, -54.0 + 36.0 * k, q.glass[k % 4], metal, 0.02, 0.013, 0.018, 3)
			C.hoop(b, c, I, 0.235, 0.018, metal, -92.0, 92.0, 18)
			_both(b, func(turn: Basis) -> void:
				C.brooch(b, c + turn.z * 0.012, turn, 0.115, metal, q.gem, 12, F.satin(Color("e0662c")))
				for s: float in [-1.0, 1.0]:
					C.petal(b, c + turn * Vector3(s * 0.05, -0.03, 0.022), turn * Basis(Vector3.BACK, -s * 1.75), 0.33, 0.13, "leaf", [q.white, q.white], metal, {"sway": -s * 0.1, "edge": 0.014}))
			_ribbons(b, q, 0.42, [F.satin(Color("ffb04a")), F.satin(Color("e2465a"))])
		16:
			# The rainbow window riding its cloud, crystal points above.
			_shaft(b, q, 0.5)
			for k in 7:
				var a := (k - 3) * 0.42
				var tone: Color = q.glass[(k + 3) % 6]
				C.petal(b, TOP + Vector3(sin(a), cos(a), 0) * 0.25, Basis(Vector3.BACK, -a), 0.2 - 0.02 * absf(k - 3.0), 0.085, "spear", [tone, tone.lightened(0.4)], metal, {"both": true, "back": tone, "edge": 0.01, "bulge": 0.36, "rows": 4})
			_rose(b, q, 0.085, 0.25, 12, 0.0)
			C.hoop(b, TOP, I, 0.258, 0.016, metal, 0.0, 360.0, 26)
			for d in [[-0.2, -0.21, 0.11], [0.2, -0.21, 0.11], [0.0, -0.27, 0.125], [-0.33, -0.15, 0.08], [0.33, -0.15, 0.08], [-0.105, -0.26, 0.105], [0.105, -0.26, 0.105]]:
				C.ball(b, TOP + Vector3(d[0], d[1], 0), d[2], q.pearl, 9)
			for s: float in [-1.0, 1.0]:
				var turn := I if s > 0.0 else BACK
				for z: float in [0.09, -0.09]:
					var pts := []
					for k in 9:
						var a := 0.5 + k * 0.7
						var r := 0.12 * (1.0 - 0.1 * k)
						pts.append(Vector2(sin(a) * r, cos(a) * r))
					C.scroll(b, TOP + Vector3(s * 0.24, -0.2, z), turn, pts, 0.016, metal, true, 2)
			_ribbons(b, q, 0.44, [q.white, q.accent])
		17:
			# Six wings of pearl round a heart of jade, two rings of light.
			_shaft(b, q, 0.5)
			var mint := F.pearl(Color("bff0dc"))
			for s: float in [-1.0, 1.0]:
				var out := I if s > 0.0 else BACK
				C.wing(b, TOP + Vector3(s * 0.07, 0.05, 0), out, 0.44, 5, [q.pearl, q.pearl], mint, 84.0, 38.0, 0.26, false)
				C.wing(b, TOP + Vector3(s * 0.09, -0.02, 0.012), out, 0.4, 4, [q.pearl, q.pearl], mint, 24.0, -16.0, 0.28, false)
				C.wing(b, TOP + Vector3(s * 0.06, -0.1, 0.02), out, 0.32, 4, [q.pearl, q.pearl], mint, -34.0, -70.0, 0.3, false)
			C.hoop(b, TOP, I, 0.215, 0.018, metal, 0.0, 360.0, 26)
			C.hoop(b, TOP, I, 0.4, 0.013, pale, 0.0, 360.0, 32)
			for k in 4:
				C.beam(b, TOP, I, TAU * k / 4.0, 0.415, 0.13 if k != 2 else 0.05, 0.07, metal)
			_both(b, func(turn: Basis) -> void:
				C.plaque(b, TOP + turn.z * 0.03, turn, C.round_line(0.17, 0.17, 16), metal, q.pearl, 0.026, 0.86)
				C.plaque(b, TOP + turn.z * 0.058, turn, C.cross_line(0.14, 1.2, 0.42, 0.17), metal, null, 0.016)
				C.gem(b, TOP + turn.z * 0.08, turn, Vector3(0.11, 0.11, 0.05), q.gem, metal)
				for k in 4:
					var a := TAU * (k + 0.5) / 4.0
					C.gem(b, TOP + turn * Vector3(sin(a) * 0.4, cos(a) * 0.4, 0.004), turn * Basis(Vector3.BACK, -a), Vector3(0.06, 0.09, 0.034), q.gem, metal, "drop"))
			_ribbons(b, q, 0.42, [q.white, F.satin(Color("8fe0c0"))])
		_:
			_brahma(b, q)


## Whatever [param what](turn) draws, on the front and on the back.
static func _both(_b: Dictionary, what: Callable) -> void:
	what.call(I)
	what.call(BACK)


static func _beams(b: Dictionary, n: int, from: float, long: float, wide: float, metal: Color, pale: Color, turned := 0.0) -> void:
	for k in n:
		var great := k % 2 == 0
		C.beam(b, TOP, I, TAU * (k + turned) / n, from, long if great else long * 0.62, wide if great else wide * 0.76, metal if great else pale)


## The rose of glass: [param n] panes from [param r0] to [param r1] round a jewelled boss.
static func _rose(b: Dictionary, q: Dictionary, r0: float, r1: float, n: int, tip: float) -> void:
	for k in n:
		C.pane(b, TOP, I, r0, r1, 360.0 * k / n, 360.0 * (k + 1) / n, q.glass[k % (q.glass as Array).size()], q.metal, tip, 0.014, 0.02, 3 if n >= 8 else 4)
	_both(b, func(turn: Basis) -> void: C.brooch(b, TOP + turn.z * 0.014, turn, r0 * 1.3, q.metal, q.gem, 8, q.accent))


## A lily point: three leaves standing out of the rim.
static func _lily(b: Dictionary, a: float, from: float, h: float, metal: Color, pale: Color) -> void:
	var root := TOP + Vector3(sin(a), cos(a), 0) * from
	C.beam(b, root, I, a, 0.0, h, h * 0.5, metal)
	for s: float in [-1.0, 1.0]:
		C.beam(b, root, I, a + s * 0.75, 0.0, h * 0.72, h * 0.36, pale, null, s * 0.35)
	C.ball(b, root, h * 0.16, metal, 6)


## Two wings at the neck of the wand.
static func _wings(b: Dictionary, q: Dictionary, long: float, n: int, up: float, from := 40.0) -> void:
	for s: float in [-1.0, 1.0]:
		C.wing(b, Vector3(s * 0.05, 0.5 + up, 0.0), I if s > 0.0 else BACK, long, n, [q.white, q.white] if int(q.t) != 11 else [q.metal, q.metal], q.metal if int(q.t) != 11 else q.pale, from, from - 78.0, 0.3)


## Stole ends tied under the head, falling to either side.
static func _ribbons(b: Dictionary, q: Dictionary, long: float, ramp := []) -> void:
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * 0.02, 0.46, 0.05), Vector3(s * 0.1, 0.42, 0.075), Vector3(s * 0.15, 0.42 - long * 0.5, 0.06), Vector3(s * (0.14 + long * 0.2), 0.42 - long, 0.045)], 2)
		C.strip(b, path, Vector3(s * 0.35, 0.2, 1), 0.085, ramp if not ramp.is_empty() else [q.rich, q.rich], {"trim": q.metal, "edge": 0.013, "end": "swallow", "tip": 0.05, "bulge": 0.2})
		C.strip(b, path.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0, 0.012)), Vector3(-s * 0.35, -0.2, -1), 0.085, [q.lining, q.lining], {"end": "swallow", "tip": 0.05})


## The turned shaft: a jewelled pommel, a bound grip, knops, a calyx under the head.
static func _shaft(b: Dictionary, q: Dictionary, top: float) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var pale: Color = q.pale
	var r := 0.036 + 0.0009 * t
	var stem: Color = Color("8a5a32") if t < 4 else (q.accent if t < 10 else q.plain)
	if t in [10, 12]:
		stem = q.deep
	elif t in [16, 17, 18]:
		stem = q.pearl
	C.turn(b, Vector3.ZERO, I, [Vector2(r * 1.05, top), Vector2(r * 0.78, lerpf(0.16, top, 0.7)), Vector2(r * 0.95, 0.15)], [stem.lightened(0.1), stem], 9)
	# The grip, bound in cloth between two rings.
	var wrap: Color = q.accent if t >= 4 else (q.accent as Color).darkened(0.2)
	if t == 10 or t == 12:
		wrap = q.white
	C.turn(b, Vector3.ZERO, I, [Vector2(r * 1.12, 0.14), Vector2(r * 1.3, 0.07), Vector2(r * 1.14, 0.0), Vector2(r * 1.3, -0.07), Vector2(r * 1.1, -0.16)], [wrap.lightened(0.08), wrap], 9)
	for y: float in ([0.15, -0.16] if t < 7 else [0.15, -0.16, lerpf(0.16, top, 0.52)]):
		C.turn(b, Vector3(0, y, 0), I, [Vector2(r, 0.034), Vector2(r * 1.55, 0.02), Vector2(r * 1.9, 0.0), Vector2(r * 1.55, -0.02), Vector2(r, -0.034)], [metal, metal.lightened(0.14), metal, metal.darkened(0.12)], 10)
	# The pommel.
	C.turn(b, Vector3(0, -0.17, 0), I, [Vector2(r * 0.9, 0.0), Vector2(r * 1.2, -0.03), Vector2(r * 2.0, -0.075), Vector2(r * 1.7, -0.12), Vector2(r * 0.6, -0.15), Vector2(0.0, -0.17)], [metal.lightened(0.1), metal, metal.darkened(0.12)], 10)
	if t >= 7:
		for k in 4:
			C.gem(b, Vector3(sin(TAU * k / 4.0), 0, cos(TAU * k / 4.0)) * r * 1.9 + Vector3(0, -0.245, 0), Basis(Vector3.UP, TAU * k / 4.0), Vector3(r * 1.0, r * 1.0, r * 0.5), q.gem, pale, "oval", 6)
	if t < 2:
		return
	# The calyx: a cup of leaves opening under the head.
	var y := top - 0.085
	C.turn(b, Vector3(0, y, 0), I, [Vector2(0.075 + 0.0016 * t, 0.1), Vector2(0.066, 0.05), Vector2(r * 1.1, 0.005), Vector2(r * 1.7, -0.02), Vector2(r, -0.045)], [metal.lightened(0.14), metal, metal.darkened(0.08)], 12)
	if t >= 4:
		C.ring(b, Vector3(0, y, 0), I, 0.02, Vector2(0.042, 0.042), 6, 0.12 + 0.002 * t, 0.075, "lotus", [q.accent if t < 16 else q.pearl, q.rich if t < 16 else q.pearl], metal, 30.0, -180.0, 180.0, {"both": true, "back": metal, "edge": 0.01, "rows": 4})


## ★300: a naga of sky-blue scales climbing the wand, reared over the pearl of dawn.
static func _naga(b: Dictionary, q: Dictionary) -> void:
	var gold := F.metal(Color("eeb03a"))
	var hide := F.scale(Color("2a78d0"))
	var belly := F.metal(Color("f2c04e"))
	var fin := F.satin(Color("8fd8ff"))
	var pearl := F.gem(Color("ffc22e"))
	var own := q.duplicate()
	own.merge({"metal": gold, "pale": F.metal(Color("fff0c4")), "accent": F.satin(Color("8a1a3a")), "rich": F.brocade(Color("8a1a3a")), "gem": pearl, "t": 13, "plain": Color("fff4dc"), "white": F.satin(Color("fff4dc"))}, true)
	_shaft(b, own, 0.56)
	# The halo of flames behind, the pearl in its cradle of claws.
	for k in 9:
		var a := (k - 4) * 0.46
		C.beam(b, TOP, I, a, 0.245, (0.2 if k % 2 == 0 else 0.13) - 0.008 * absf(k - 4.0), 0.09 if k % 2 == 0 else 0.07, gold, F.metal(Color("f0703a")) if k % 2 == 0 else null)
	C.hoop(b, TOP, I, 0.24, 0.02, gold, -125.0, 125.0, 24, true)
	C.ball(b, TOP + Vector3(0, -0.02, 0), 0.125, pearl, 14)
	C.hoop(b, TOP + Vector3(0, -0.02, 0), I, 0.155, 0.011, Color("ffe08a"), 0.0, 360.0, 22, false, 1.0, true)
	for k in 5:
		var a := TAU * k / 5.0
		C.K.tuft(b, TOP + Vector3(sin(a) * 0.05, -0.2, cos(a) * 0.05), Vector3(sin(a) * 0.62, 1, cos(a) * 0.62).normalized(), Vector3(sin(a), 0, cos(a)), 0.2, 0.06, gold, gold.lightened(0.15), 0.0, 0.0, false, 2)
	# Up the shaft, round behind the pearl, and out over it.
	var path := C.coil(0.2, 0.6, Vector2(0.085, 0.15), 1.75, 0.6, 26)
	path.append_array(Tailor.curve([path[-1], Vector3(0.24, 0.72, -0.06), Vector3(0.25, 0.92, 0.02), Vector3(0.13, 1.08, 0.1), Vector3(0.0, 1.12, 0.17)], 3).slice(1))
	C.serpent(b, path, func(u: float) -> float: return 0.066 * (smoothstep(-0.05, 0.3, u) * 0.85 + 0.15) * (1.0 - 0.15 * smoothstep(0.85, 1.0, u)), hide, belly, fin, Vector3.ZERO, 13)
	C.naga(b, Vector3(-0.03, 1.1, 0.2), Basis(Vector3.UP, -0.25) * Basis(Vector3.RIGHT, 0.35), 0.2, {"hide": hide, "belly": belly, "horn": gold, "fin": fin, "gem": F.gem(Color("ff5a4a"))})
	_ribbons(b, own, 0.34)


## จตุรเทพ: the wheel of the law on its lotus, flames of gold about it, a spire over all.
static func _brahma(b: Dictionary, q: Dictionary) -> void:
	var metal: Color = q.metal
	var pale: Color = q.pale
	var ivory: Color = F.pearl(Color("fff4d4"))
	_shaft(b, q, 0.46)
	# The lotus throne.
	C.ring(b, Vector3(0, 0.47, 0), I, 0.0, Vector2(0.06, 0.06), 8, 0.17, 0.11, "lotus", [q.dark, F.satin(Color("c02a50"))], metal, 52.0, -180.0, 180.0, {"both": true, "back": metal, "edge": 0.012, "rows": 4})
	# Petals and rays round the wheel.
	for k in 16:
		var a := TAU * k / 16.0
		if k == 8:
			continue
		if k % 2 == 1:
			C.petal(b, TOP + Vector3(sin(a), cos(a), 0) * 0.25, Basis(Vector3.BACK, -a), 0.14, 0.12, "lotus", [ivory, ivory], metal, {"both": true, "back": ivory, "edge": 0.013, "rows": 4})
		else:
			C.beam(b, TOP, I, a, 0.26, 0.25 if k % 4 == 0 else 0.19, 0.1, metal, q.dark if k % 4 == 0 else null)
	for k in 8:
		C.pane(b, TOP, I, 0.17, 0.255, 45.0 * k, 45.0 * (k + 1), q.glass[k % 4], metal, 0.0, 0.012, 0.018, 3)
		C.beam(b, TOP, I, TAU * (k + 0.5) / 8.0, 0.05, 0.13, 0.055, pale)
	C.hoop(b, TOP, I, 0.265, 0.02, metal, 0.0, 360.0, 28)
	_both(b, func(turn: Basis) -> void:
		C.plaque(b, TOP - turn.z * 0.004, turn, C.round_line(0.165, 0.165, 12), metal, q.dark, 0.006, 0.9)
		C.brooch(b, TOP + turn.z * 0.02, turn, 0.105, metal, q.gem, 10, ivory))
	# The spire, three storeys.
	for k in 3:
		var r := 0.075 - 0.02 * k
		C.turn(b, TOP + Vector3(0, 0.33 + 0.055 * k, 0), I, [Vector2(r * 0.6, 0.05), Vector2(r, 0.02), Vector2(r * 1.15, 0.0), Vector2(r * 0.6, -0.02)], [metal.lightened(0.14), metal, metal.darkened(0.1)], 9)
	C.turn(b, TOP + Vector3(0, 0.5, 0), I, [Vector2(0.0, 0.13), Vector2(0.012, 0.05), Vector2(0.026, 0.02), Vector2(0.012, 0.0)], [pale, metal], 8)
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.BACK, -s * 1.35)
		Dress._kranok(b, Vector3(s * 0.05, 0.42, 0.0), I, 0.34, s * 1.2, metal, -s, q.dark)
		Dress._kranok(b, Vector3(s * 0.05, 0.36, 0.0), I, 0.22, s * 1.85, metal, -s, q.accent)
	_ribbons(b, q, 0.44, [q.dark, F.satin(Color("c02a50"))])
