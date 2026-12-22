extends RefCounted
## The shaman's spirit lanterns (Arsenal: the hand at the origin, +Y up the shaft; the lamp
## hangs from the crook at LAMP): a paper lantern on bamboo, a horned brazier, a shrine lamp,
## then the lotus, the crystal cage, the sky temple, the eclipse king's crown, the fox fire,
## the dragon's shrine, the moon cage, heaven's three-tiered lamp and the Naga King's pearl.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Shaman := preload("res://characters/regalia/summoner_regalia.gd")
const LAMP := Vector3(-0.6, 0.85, 0)
const FACE := Basis.IDENTITY


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Shaman.dress(p, rank)
	if rank == Regalia.DRAGON:
		q.main = p.dark
		q.deep = (p.dark as Color).darkened(0.3)
		q.metal = p.metal
		q.fire = p.glow
	var g: int = q.g
	if rank >= Regalia.PLAIN and g == 0:
		_paper(b, q, rank - Regalia.PLAIN)
		return
	_staff(b, q)
	match g:
		1: _brazier(b, q)
		2: _shrine(b, q, 1, 0.27)
		3:
			_shrine(b, q, 2, 0.27)
			_wings(b, q, 0.3)
		4: _lotus(b, q)
		5: _crystal(b, q)
		6:
			_shrine(b, q, 2, 0.31)
			_wings(b, q, 0.36)
			_halo(b, q, 0.44)
		7: _eclipse(b, q)
		8: _foxfire(b, q)
		9:
			if rank == Regalia.DRAGON:
				_shrine(b, q, 2, 0.31)
				DragonGearArt._dragon(b, p, "lantern")
				DragonGearArt._extras(b, p, "lantern")
			else:
				_mooncage(b, q)
		10: _heaven(b, q)
		11: _naga_pearl(b, q)


# --- Pieces ---------------------------------------------------------------------------

static func _collar(b: Dictionary, y: float, r: float, h: float, color: Color) -> void:
	Tailor.turn(b, Vector3(0, y, 0), FACE, [Vector2(r * 0.8, h * 0.5), Vector2(r * 1.14, h * 0.25), Vector2(r * 1.14, -h * 0.25), Vector2(r * 0.8, -h * 0.5)], [color.lightened(0.25), color, color.darkened(0.15)], 9)


static func _wrap(b: Dictionary, color: Color) -> void:
	Tailor.turn(b, Vector3.ZERO, FACE, [Vector2(0.05, 0.14), Vector2(0.06, 0.1), Vector2(0.052, 0.05), Vector2(0.06, 0.0), Vector2(0.052, -0.05), Vector2(0.06, -0.1), Vector2(0.05, -0.14)], [color.lightened(0.1), color, color.darkened(0.12)], 9)


## The shaft and its crook, reaching over to the lamp.
static func _staff(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var wood: Color = [Color("7a5230"), Color("5a3a28"), Color("4a3a48"), q.main, q.deep, q.deep, q.deep, q.deep, q.deep, q.deep, q.main, q.deep][g]
	var w := 0.042 + 0.0014 * g
	Tailor.turn(b, Vector3.ZERO, FACE, [Vector2(w, 1.1), Vector2(w * 0.86, 0.8), Vector2(w, 0.3), Vector2(w, -0.3), Vector2(w * 0.92, -0.62), Vector2(w * 0.68, -0.76)], [wood.lightened(0.15), wood.lightened(0.05), wood, wood.darkened(0.12)], 10)
	_wrap(b, q.main if g not in [3, 10] else q.deep)
	for y: float in [0.17, -0.17]:
		_collar(b, y, 0.058 + 0.001 * g, 0.055, q.metal)
	_collar(b, -0.72, 0.055, 0.09, q.metal)
	if g < 4:
		Tailor.horn(b, [Vector3(0, -0.76, 0), Vector3(0, -0.88, 0)], [0.036, 0.004], [q.metal, q.edge], false, 7)
	else:
		Weaver.crystal(b, Vector3(0, -0.73, 0), Basis(Vector3.BACK, PI), 0.08, 0.15, q.fire, true, 6, 0.3)
	for k in mini(1 + g / 3, 4):
		_collar(b, 0.46 + 0.2 * k, w * 1.15, 0.045, q.metal if k % 2 == 0 else q.edge)
	_collar(b, 1.06, 0.07, 0.12, q.metal)
	if g == 11:
		return
	# The crook, a horn or a branch of metal.
	var hook := Tailor.curve([Vector3(0, 1.05, 0), Vector3(-0.02, 1.36, 0), Vector3(-0.2, 1.6, 0), Vector3(-0.46, 1.58, 0), Vector3(-0.62, 1.4, 0), Vector3(-0.6, 1.24, 0)], 3)
	var radii := []
	for i in hook.size():
		radii.append(lerpf(0.052 + 0.0015 * g, 0.016, pow(float(i) / (hook.size() - 1), 1.3)))
	var ramp := [q.metal, q.edge] if g >= 3 else [wood, q.metal]
	if g == 7:
		ramp = [q.deep, q.bone, q.fire]
	Tailor.horn(b, hook, radii, ramp, false, 8)
	# What grows on the crook.
	if g >= 2:
		for k in 2 + mini(g / 3, 2):
			var at: Vector3 = hook[2 + k * 2]
			var out := Vector3(at.x + 0.24, at.y - 1.2, 0).normalized()
			var tall := 0.17 + 0.012 * g - 0.022 * k
			if g == 4:
				Tailor.panel(b, at, Basis(Vector3.BACK, PI + atan2(-out.x, out.y) + 0.5), tall, 0.1, [Color("3f9a5a"), Color("a8e07a")], q.metal, "leaf", 0.0, 0.2, 0.01, 0.0, 0.007, false, 5)
			elif g == 5:
				Weaver.crystal(b, at, Basis(Vector3.BACK, atan2(-out.x, out.y)), 0.07, tall * 1.2, q.gem, true, 5)
			else:
				Tailor.panel(b, at, Basis(Vector3.BACK, PI + atan2(-out.x, out.y) + 0.35), tall, 0.085, [q.metal, q.edge], q.fire if g >= 7 else null, "flame", 0.0, 0.2, 0.012, 0.04, 0.008, false, 5)
	if g >= 6:
		Tailor.jewel(b, Vector3(0, 1.06, 0.085), FACE, Vector3(0.07, 0.09, 0.03), q.fire, q.metal, "drop")
	# The chain.
	for k in 2:
		Weaver.ring(b, Vector3(-0.6, 1.235 - 0.045 * k, 0), Basis(Vector3.UP, 0.0 if k == 0 else PI * 0.5), 0.028, 0.009, q.metal, false, 0.0, 360.0, 8)
	if g >= 3:
		# Feathers and charms tied under the collar.
		for k in 2 + int(g >= 8):
			var root := Vector3(0.045, 1.0, 0.03 - 0.03 * k)
			Tailor.panel(b, root, Basis(Vector3.BACK, 0.42 - 0.24 * k) * Basis(Vector3.UP, 0.4), 0.3 + 0.012 * g - 0.05 * k, 0.085, [q.deep, q.main, q.pale] if k % 2 == 0 else [q.pale, q.pale, q.fire], q.metal if k == 0 else null, "leaf", 0.03, 0.16, 0.008, 0.02, 0.006, false, 5)


## The spirit in the lamp: a glowing ball with a flame for a heart.
static func _spirit(b: Dictionary, at: Vector3, r: float, q: Dictionary, tall := 1.0) -> void:
	Tailor.turn(b, at, FACE, [Vector2(0.0, r * 1.15 * tall), Vector2(r * 0.55, r * 0.85 * tall), Vector2(r * 0.95, r * 0.3), Vector2(r, -r * 0.2), Vector2(r * 0.7, -r * 0.8), Vector2(0.0, -r)], [(q.fire as Color).darkened(0.1), q.fire, (q.fire as Color).lightened(0.35), (q.fire as Color).lightened(0.7)], 12, true)


## A temple roof of [param n] sides with upturned corners.
static func _roof(b: Dictionary, at: Vector3, r: float, h: float, n: int, top: Color, low: Color, rim: Color) -> void:
	var steps := n * 2
	var spot := func(u: float, k: int, lift: float) -> Vector3:
		var a := TAU * k / steps
		var corner := 1.0 if k % 2 == 0 else cos(PI / n) * 0.97
		var out := lerpf(0.1, 1.0, pow(u, 1.25)) * r * corner
		return at + Vector3(sin(a) * out, h * pow(1.0 - u, 1.35) + (0.09 * r / 0.3 * u * u * u if k % 2 == 0 else 0.0) + lift, cos(a) * out)
	var pts := []
	var cols := []
	for i in 5:
		var line := []
		var tint := []
		for k in steps + 1:
			line.append(spot.call(i / 4.0, k, 0.0))
			tint.append(top.lerp(low, i / 4.0).darkened(0.0 if k % 2 == 0 else 0.1))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, at - Vector3(0, h, 0))
	var edge := [[], [], []]
	var gold := [[], [], []]
	for k in steps + 1:
		edge[0].append(spot.call(0.9, k, 0.004))
		edge[1].append(spot.call(1.02, k, 0.004))
		edge[2].append(spot.call(1.0, k, -0.03))
		for i in 3:
			gold[i].append(rim.darkened(0.12 * i))
	Tailor.sheet(b, edge, gold, at - Vector3(0, h, 0))


static func _bell(b: Dictionary, at: Vector3, h: float, q: Dictionary) -> void:
	Tailor.turn(b, at, FACE, [Vector2(h * 0.08, 0.0), Vector2(h * 0.24, -h * 0.18), Vector2(h * 0.28, -h * 0.55), Vector2(h * 0.4, -h * 0.75)], [q.edge, q.metal], 7)
	Weaver.orb(b, at - Vector3(0, h * 0.85, 0), h * 0.13, q.fire, true, 5)


static func _tassel(b: Dictionary, at: Vector3, h: float, q: Dictionary) -> void:
	Weaver.orb(b, at - Vector3(0, h * 0.12, 0), h * 0.13, q.gem, true, 7)
	Tailor.turn(b, at - Vector3(0, h * 0.24, 0), FACE, [Vector2(h * 0.08, 0.0), Vector2(h * 0.13, -h * 0.12), Vector2(h * 0.11, -h * 0.5), Vector2(h * 0.18, -h * 0.76)], [q.metal, q.main, q.main, (q.main as Color).lightened(0.25)], 8)


static func _halo(b: Dictionary, q: Dictionary, r: float) -> void:
	Weaver.ring(b, LAMP, FACE, r, 0.02, q.metal, false, 0.0, 360.0, 26)
	for k in 8:
		if k == 0:
			continue
		var a := TAU * k / 8.0
		Weaver.star(b, LAMP + Vector3(sin(a), cos(a), 0) * r, Basis(Vector3.BACK, -a), 0.055, 4, q.metal if k % 2 == 0 else q.fire, k % 2 == 1, 0.34, 0.24, 1.0, 1.4)


static func _wings(b: Dictionary, q: Dictionary, size: float) -> void:
	for s: float in [-1.0, 1.0]:
		Tailor.wing(b, LAMP + Vector3(s * 0.2, 0.0, -0.03), Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), size, 4, [q.edge, q.pale], q.metal, 60.0, -8.0)


# --- Lamps ----------------------------------------------------------------------------

## Lv.1-30: a round paper lantern on a bamboo pole.
static func _paper(b: Dictionary, q: Dictionary, t: int) -> void:
	var cane := [Color("8a9a4a"), Color("7a6a3a"), Color("5a4a3a")][t] as Color
	for k in 5:
		var y0 := -0.86 + 0.42 * k
		var y1 := minf(y0 + 0.42, 1.24)
		Tailor.turn(b, Vector3(0, y0, 0), FACE, [Vector2(0.05, y1 - y0), Vector2(0.04, y1 - y0 - 0.05), Vector2(0.04, 0.05), Vector2(0.05, 0.0)], [cane.lightened(0.2), cane, cane.darkened(0.2)], 8)
	Tailor.horn(b, Tailor.curve([Vector3(0, 1.2, 0), Vector3(-0.08, 1.42, 0), Vector3(-0.32, 1.5, 0), Vector3(-0.56, 1.36, 0), Vector3(-0.6, 1.2, 0)], 3), [0.04, 0.038, 0.036, 0.034, 0.032, 0.03, 0.028, 0.026, 0.024, 0.022, 0.019, 0.016, 0.012], [cane, cane.lightened(0.15)], false, 7)
	_wrap(b, q.main)
	for y: float in [0.16, -0.16]:
		_collar(b, y, 0.055, 0.045, q.metal)
	var paper := [Color("ff7a4a"), Color("ff9a3a"), Color("ff6a6a")][t] as Color
	var profile := []
	for k in 9:
		var a := PI * (0.12 + 0.76 * k / 8.0)
		profile.append(Vector2(sin(a) * (0.235 if k % 2 == 0 else 0.215), cos(a) * 0.25))
	Tailor.turn(b, LAMP + Vector3(0, 0.05, 0), FACE, profile, [paper.lightened(0.1), paper.lightened(0.4), Color("ffe6a0"), paper.lightened(0.3), paper], 12, true)
	for y: float in [0.29, -0.2]:
		Tailor.turn(b, LAMP + Vector3(0, y, 0), FACE, [Vector2(0.03, 0.05), Vector2(0.1, 0.02), Vector2(0.1, -0.03), Vector2(0.03, -0.05)], [q.metal, (q.metal as Color).darkened(0.2)], 10)
	# A painted paw.
	var face := LAMP + Vector3(0, 0.03, 0.236)
	Tailor.panel(b, face + Vector3(0, 0.03, 0), FACE, 0.09, 0.11, [q.deep, q.deep], null, "round", 0.0, 0.1, 0.0, 0.0, 0.0, false, 4)
	for k in 3:
		Weaver.orb(b, face + Vector3((k - 1) * 0.055, 0.075 - 0.018 * absf(k - 1.0), -0.006), 0.022, q.deep, false, 6)
	_tassel(b, LAMP + Vector3(0, -0.24, 0), 0.26, q)
	for k in 1 + t:
		Tailor.panel(b, Vector3(0.03, 1.12 - 0.04 * k, 0.03), Basis(Vector3.BACK, 0.5 - 0.35 * k), 0.24, 0.075, [q.main, q.pale], null, "leaf", 0.02, 0.15, 0.006, 0.0, 0.0, false, 4)


## Lv.40-60: a horned brazier of black iron.
static func _brazier(b: Dictionary, q: Dictionary) -> void:
	Tailor.turn(b, LAMP + Vector3(0, -0.12, 0), FACE, [Vector2(0.24, 0.05), Vector2(0.265, 0.02), Vector2(0.24, -0.04), Vector2(0.15, -0.14), Vector2(0.0, -0.18)], [q.metal, q.deep, q.dark], 12)
	Tailor.turn(b, LAMP + Vector3(0, 0.3, 0), FACE, [Vector2(0.02, 0.1), Vector2(0.08, 0.05), Vector2(0.21, -0.02), Vector2(0.24, -0.06)], [q.metal, q.deep, q.metal], 12)
	_spirit(b, LAMP + Vector3(0, 0.04, 0), 0.165, q, 1.2)
	for k in 6:
		var turn := Basis(Vector3.UP, TAU * k / 6.0)
		Tailor.horn(b, [LAMP + turn * Vector3(0, 0.25, 0.225), LAMP + turn * Vector3(0, 0.08, 0.26), LAMP + turn * Vector3(0, -0.12, 0.25)], [0.013, 0.015, 0.013], [q.metal, q.dark], false, 5)
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, Tailor.curve([LAMP + Vector3(s * 0.2, 0.28, 0), LAMP + Vector3(s * 0.36, 0.32, 0), LAMP + Vector3(s * 0.4, 0.5, 0)], 3), [0.04, 0.038, 0.034, 0.028, 0.02, 0.011, 0.001], [q.metal, q.bone], false, 7)
	_tassel(b, LAMP + Vector3(0, -0.29, 0), 0.24, q)


## A shrine lamp: six gilt posts round the spirit, a base, and [param tiers] temple roofs.
static func _shrine(b: Dictionary, q: Dictionary, tiers: int, r: float) -> void:
	_spirit(b, LAMP, r * 0.66, q, 1.15)
	Tailor.turn(b, LAMP + Vector3(0, -0.24, 0), FACE, [Vector2(r * 0.8, 0.05), Vector2(r * 0.98, 0.02), Vector2(r * 0.95, -0.03), Vector2(r * 0.55, -0.08), Vector2(0.0, -0.11)], [q.metal, q.main, q.metal, q.deep], 12)
	for k in 6:
		var turn := Basis(Vector3.UP, TAU * k / 6.0)
		Tailor.horn(b, [LAMP + turn * Vector3(0, 0.2, r * 0.76), LAMP + turn * Vector3(0, -0.21, r * 0.76)], [0.017, 0.017], [q.edge, q.metal], false, 5)
	_roof(b, LAMP + Vector3(0, 0.19, 0), r * 1.18, 0.15, 6, q.deep, q.main, q.metal)
	var top := LAMP + Vector3(0, 0.33, 0)
	if tiers > 1:
		Tailor.turn(b, top + Vector3(0, 0.0, 0), FACE, [Vector2(r * 0.4, 0.05), Vector2(r * 0.42, -0.04)], [q.metal, q.metal], 8)
		_roof(b, top + Vector3(0, 0.03, 0), r * 0.76, 0.13, 6, q.deep, q.main, q.metal)
		top += Vector3(0, 0.13, 0)
	Weaver.orb(b, top + Vector3(0, 0.03, 0), 0.034, q.metal, false, 8)
	for k in 6:
		if k % 2 == 0 and tiers == 1:
			continue
		var turn := Basis(Vector3.UP, TAU * k / 6.0)
		_bell(b, LAMP + turn * Vector3(0, 0.205, r * 1.16), 0.095, q)
	_tassel(b, LAMP + Vector3(0, -0.34, 0), 0.27, q)


## ★50: the spirit asleep in an opening lotus.
static func _lotus(b: Dictionary, q: Dictionary) -> void:
	_spirit(b, LAMP + Vector3(0, 0.05, 0), 0.17, q, 1.35)
	for ring in 3:
		var n := 8
		for k in n:
			var a := TAU * (k + 0.5 * (ring % 2)) / n
			var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI - [0.12, 0.55, 1.05][ring])
			var pale := [q.pale, Color("ffd8e8"), Color("ff9ac0")] if ring < 2 else [Color("2f7a4a"), Color("8ad06a")]
			Tailor.panel(b, LAMP + Basis(Vector3.UP, a) * Vector3(0, -0.2, 0.06 + 0.02 * ring), turn, [0.4, 0.36, 0.3][ring], 0.17, [pale[-1], pale[0], pale[0]] if ring < 2 else pale, q.metal if ring < 2 else null, "leaf", -0.02, 0.22, 0.0, 0.0, 0.008, false, 5)
	Tailor.turn(b, LAMP + Vector3(0, -0.21, 0), FACE, [Vector2(0.1, 0.04), Vector2(0.12, 0.0), Vector2(0.05, -0.07), Vector2(0.0, -0.09)], [q.metal, (q.metal as Color).darkened(0.15)], 10)
	Weaver.hoop(b, LAMP + Vector3(0, 0.3, 0), FACE, Vector2(0.09, 0.09), Vector2(0.012, 0.018), q.metal, 0.0, 360.0, false, 14)
	_tassel(b, LAMP + Vector3(0, -0.29, 0), 0.26, q)


## ★100: a cage of living crystal.
static func _crystal(b: Dictionary, q: Dictionary) -> void:
	_spirit(b, LAMP, 0.16, q, 1.3)
	for k in 6:
		var turn := Basis(Vector3.UP, TAU * k / 6.0)
		Tailor.horn(b, Tailor.curve([LAMP + turn * Vector3(0, 0.36, 0.03), LAMP + turn * Vector3(0, 0.2, 0.24), LAMP + turn * Vector3(0, -0.1, 0.25), LAMP + turn * Vector3(0, -0.33, 0.04)], 3), [0.014, 0.018, 0.021, 0.023, 0.024, 0.024, 0.023, 0.021, 0.018, 0.014], [q.metal, q.edge], false, 5)
		Weaver.crystal(b, LAMP + turn * Vector3(0, -0.16, 0.265), turn * Basis(Vector3.RIGHT, 0.12), 0.08, 0.36 if k % 2 == 0 else 0.25, q.gem if k % 2 == 0 else q.edge, true, 5)
	for y: float in [0.33, -0.31]:
		Tailor.turn(b, LAMP + Vector3(0, y, 0), FACE, [Vector2(0.05, 0.05), Vector2(0.12, 0.015), Vector2(0.12, -0.02), Vector2(0.05, -0.05)], [q.edge, q.metal], 10)
	for k in 5:
		var a := (k - 2) * 0.42
		Weaver.crystal(b, LAMP + Vector3(sin(a) * 0.05, 0.34, 0), Basis(Vector3.BACK, -a), 0.055, 0.19 - 0.03 * absf(k - 2.0), q.gem, true, 5)
	Weaver.crystal(b, LAMP + Vector3(0, -0.34, 0), Basis(Vector3.BACK, PI), 0.09, 0.28, q.gem, true, 6, 0.3)


## ★200: the eclipse king's lamp: a black crown over a violet fire, a dark halo.
static func _eclipse(b: Dictionary, q: Dictionary) -> void:
	_spirit(b, LAMP, 0.2, q, 1.25)
	Tailor.turn(b, LAMP + Vector3(0, -0.23, 0), FACE, [Vector2(0.23, 0.06), Vector2(0.26, 0.02), Vector2(0.24, -0.04), Vector2(0.12, -0.1), Vector2(0.0, -0.13)], [q.metal, q.dark, q.metal, q.dark], 12)
	for k in 6:
		var turn := Basis(Vector3.UP, TAU * k / 6.0)
		Tailor.horn(b, Tailor.curve([LAMP + turn * Vector3(0, -0.22, 0.22), LAMP + turn * Vector3(0, 0.02, 0.29), LAMP + turn * Vector3(0, 0.28, 0.21), LAMP + turn * Vector3(0, 0.47, 0.27)], 3), [0.026, 0.028, 0.029, 0.029, 0.028, 0.026, 0.022, 0.016, 0.009, 0.001], [q.dark, q.bone, q.metal], false, 6)
	Tailor.crown(b, LAMP + Vector3(0, 0.26, 0), FACE, Vector2(0.2, 0.2), 0.055, 8, 0.2, q.metal, q.fire, "point", -180.0, 180.0, 0.05)
	Weaver.ring(b, LAMP, FACE, 0.42, 0.024, q.metal, false, 0.0, 360.0, 28)
	Weaver.ring(b, LAMP, FACE, 0.385, 0.01, q.fire, true, 0.0, 360.0, 28)
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		Tailor.panel(b, LAMP + Vector3(sin(a), cos(a), 0) * 0.42, Basis(Vector3.BACK, PI - a), 0.17 if k % 2 == 0 else 0.11, 0.08, [q.metal, q.edge] if k % 2 == 0 else [q.fire, q.edge], null, "flame", 0.0, 0.18, 0.01, 0.02, 0.0, k % 2 == 1, 4)
	_tassel(b, LAMP + Vector3(0, -0.35, 0), 0.28, q)


## ★250: fox fire: the flame itself, held between two horns, with wisps wheeling round it.
static func _foxfire(b: Dictionary, q: Dictionary) -> void:
	_spirit(b, LAMP + Vector3(0, -0.02, 0), 0.215, q, 1.1)
	for k in 8:
		var a := TAU * k / 8.0
		Weaver.flame(b, LAMP + Vector3(sin(a) * 0.12, 0.05, cos(a) * 0.12), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.15), 0.42 if k % 2 == 0 else 0.3, 0.17, [q.fire, (q.fire as Color).lightened(0.25), (q.fire as Color).lightened(0.6)], 0.03 if k % 2 == 0 else -0.03)
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, Tailor.curve([LAMP + Vector3(s * 0.05, -0.33, 0), LAMP + Vector3(s * 0.31, -0.2, 0), LAMP + Vector3(s * 0.4, 0.1, 0), LAMP + Vector3(s * 0.29, 0.38, 0), LAMP + Vector3(s * 0.33, 0.56, 0)], 3), [0.03, 0.04, 0.046, 0.05, 0.05, 0.048, 0.044, 0.038, 0.031, 0.023, 0.015, 0.008, 0.001], [q.metal, q.bone, q.bone, q.fire], false, 7)
	Tailor.turn(b, LAMP + Vector3(0, -0.27, 0), FACE, [Vector2(0.15, 0.08), Vector2(0.2, 0.05), Vector2(0.18, -0.02), Vector2(0.07, -0.08), Vector2(0.0, -0.12)], [q.metal, q.main, q.metal, q.deep], 12)
	Weaver.orbit(b, LAMP + Vector3(0, 0.03, 0), Basis.from_euler(Vector3(0.3, 0, 0.22)), 0.43, 0.014, q.metal, [q.fire, q.pale, q.fire, q.gem], 0.05, 20.0, false)
	Weaver.moon(b, LAMP + Vector3(0, -0.24, 0.2), FACE, 0.075, 0.4, q.edge, false, 100.0, 0.15)
	_tassel(b, LAMP + Vector3(0, -0.37, 0), 0.3, q)


## ★350: a crescent moon for a cage, a sky pearl within.
static func _mooncage(b: Dictionary, q: Dictionary) -> void:
	_spirit(b, LAMP, 0.2, q)
	for turn: float in [0.0, PI * 0.5]:
		Weaver.moon(b, LAMP, Basis(Vector3.UP, turn), 0.36, 0.3, q.metal, false, 80.0, 0.14, q.edge, 16)
	_roof(b, LAMP + Vector3(0, 0.27, 0), 0.24, 0.14, 8, q.deep, q.main, q.metal)
	_wings(b, q, 0.46)
	Weaver.orbit(b, LAMP, Basis.from_euler(Vector3(0.35, 0, -0.25)), 0.44, 0.014, q.edge, [q.fire, q.pale, q.gem], 0.045, 0.0, false)
	for s: float in [-1.0, 1.0]:
		Weaver.star(b, LAMP + Vector3(s * 0.25, 0.36, 0), FACE, 0.07, 4, q.fire, true, 0.32, 0.25, 1.0, 1.4)
	_tassel(b, LAMP + Vector3(0, -0.37, 0), 0.3, q)


## ★500: a three-tiered royal lamp over a jade lotus.
static func _heaven(b: Dictionary, q: Dictionary) -> void:
	var jade: Color = Star500Gear.JADE
	_spirit(b, LAMP, 0.2, q, 1.15)
	for k in 6:
		var turn := Basis(Vector3.UP, TAU * k / 6.0)
		Tailor.horn(b, [LAMP + turn * Vector3(0, 0.21, 0.24), LAMP + turn * Vector3(0, -0.2, 0.24)], [0.018, 0.018], [q.edge, q.metal], false, 5)
	for k in 8:
		var a := TAU * k / 8.0
		Tailor.panel(b, LAMP + Basis(Vector3.UP, a) * Vector3(0, -0.28, 0.1), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI - 0.85), 0.27, 0.17, [jade.darkened(0.1), jade.lightened(0.3), q.pale], q.metal, "leaf", -0.02, 0.22, 0.0, 0.0, 0.009, false, 4)
	Tailor.turn(b, LAMP + Vector3(0, -0.27, 0), FACE, [Vector2(0.22, 0.05), Vector2(0.25, 0.02), Vector2(0.12, -0.06), Vector2(0.0, -0.09)], [q.metal, q.edge, q.metal], 12)
	for k in 3:
		_roof(b, LAMP + Vector3(0, 0.2 + 0.125 * k, 0), 0.365 - 0.09 * k, 0.14, 8, q.main if k % 2 == 0 else jade, q.pale if k % 2 == 0 else jade.lightened(0.2), q.metal)
	Tailor.horn(b, [LAMP + Vector3(0, 0.54, 0), LAMP + Vector3(0, 0.6, 0), LAMP + Vector3(0, 0.74, 0)], [0.02, 0.035, 0.001], [q.metal, q.edge], false, 7)
	for k in 8:
		if k % 2 == 0:
			_bell(b, LAMP + Basis(Vector3.UP, TAU * k / 8.0) * Vector3(0, 0.225, 0.355), 0.1, q)
	Weaver.ring(b, LAMP, FACE, 0.5, 0.024, q.metal, false, 0.0, 360.0, 30)
	Weaver.ring(b, LAMP, FACE, 0.46, 0.01, Star500Gear.GOLD_LIGHT, true, 0.0, 360.0, 30)
	for k in 12:
		var a := TAU * (k + 0.5) / 12.0
		Weaver.star(b, LAMP + Vector3(sin(a), cos(a), 0) * 0.52, Basis(Vector3.BACK, -a), 0.055, 4, q.metal if k % 2 == 0 else q.fire, k % 2 == 1, 0.3, 0.22, 1.0, 1.6)
	_tassel(b, LAMP + Vector3(0, -0.37, 0), 0.3, q)


## Chatur: the Naga King rears from the shaft over his ocean pearl.
static func _naga_pearl(b: Dictionary, q: Dictionary) -> void:
	# The body winds up the shaft and arches over.
	var coil := []
	for k in 17:
		var u := k / 16.0
		var a := u * TAU * 2.0
		coil.append(Vector3(sin(a) * 0.085, 0.42 + 0.7 * u, cos(a) * 0.085))
	coil.append_array([Vector3(0.05, 1.3, 0.03), Vector3(0.0, 1.55, 0.0)])
	var radii := []
	for i in coil.size():
		radii.append(lerpf(0.018, 0.056, float(i) / (coil.size() - 1)))
	Tailor.horn(b, coil, radii, [q.main, (q.main as Color).lightened(0.12), q.main], false, 7)
	# The hood of five heads, the king's in the middle bending to the lamp.
	Tailor.panel(b, Vector3(-0.02, 1.36, -0.05), Basis(Vector3.BACK, PI + 0.12), 0.62, 0.66, [q.deep, q.main, q.main], q.metal, "leaf", 0.0, 0.1, 0.0, 0.0, 0.026, false, 8)
	for k in 5:
		var u := (k - 2) / 2.0
		var a := u * 0.95 - 0.12
		var tip := Vector3(sin(a) * 0.62, 1.42 + cos(a) * 0.62, 0.05)
		if k == 2:
			tip = Vector3(-0.1, 2.12, 0.08)
		Shaman._naga(b, [Vector3(u * 0.05, 1.42, 0.0), Vector3(sin(a) * 0.36, 1.46 + cos(a) * 0.3, -0.02), tip], 0.05 if k == 2 else 0.04, q, Vector3(-0.35 + u * 0.5, -0.1, 1.0))
	# The arm of gold to the pearl.
	Tailor.horn(b, Tailor.curve([Vector3(-0.04, 1.16, 0.02), Vector3(-0.3, 1.3, 0.04), Vector3(-0.55, 1.34, 0.02), Vector3(-0.6, 1.24, 0)], 3), [0.03, 0.033, 0.034, 0.034, 0.032, 0.029, 0.025, 0.021, 0.017, 0.012], [q.metal, q.edge], false, 7)
	_spirit(b, LAMP, 0.225, q)
	for k in 6:
		var turn := Basis(Vector3.UP, TAU * k / 6.0)
		Tailor.horn(b, Tailor.curve([LAMP + turn * Vector3(0, 0.36, 0.02), LAMP + turn * Vector3(0, 0.2, 0.255), LAMP + turn * Vector3(0, -0.12, 0.27), LAMP + turn * Vector3(0, -0.34, 0.03)], 3), [0.012, 0.018, 0.022, 0.025, 0.026, 0.026, 0.025, 0.022, 0.018, 0.012], [q.metal, q.edge, q.metal], false, 5)
		Tailor.panel(b, LAMP + turn * Vector3(0, -0.3, 0.06), turn * Basis(Vector3.RIGHT, PI - 0.75), 0.3, 0.2, [q.main, (q.main as Color).lightened(0.3), q.pale], q.metal, "flame", -0.02, 0.2, 0.0, 0.03, 0.01, false, 5)
	Tailor.crown(b, LAMP + Vector3(0, 0.29, 0), FACE, Vector2(0.15, 0.15), 0.05, 6, 0.17, q.metal, q.main, "flame", -180.0, 180.0, 0.05)
	Weaver.orbit(b, LAMP, Basis.from_euler(Vector3(0.3, 0, 0.25)), 0.47, 0.018, q.metal, [q.fire, q.pale, q.fire, q.metal], 0.05, 20.0, false)
	Weaver.crystal(b, LAMP + Vector3(0, -0.36, 0), Basis(Vector3.BACK, PI), 0.12, 0.34, q.fire, true, 6, 0.3)
