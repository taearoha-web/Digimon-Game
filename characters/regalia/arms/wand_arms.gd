extends RefCounted
## The priest's wand: a monstrance. A carved wooden cross in a ring grows into a disc of
## stained glass held up on a turned shaft, winged from the first star on, ringed by
## lancets, sun rays and a second window as it climbs; Brahma's is a wheel of golden rays
## under a tiered spire.
const Dress := preload("res://characters/regalia/priest_regalia.gd")
const TOP := Vector3(0, 0.84, 0)


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var dragon := rank == Regalia.DRAGON
	var q := Dress.dress(p, rank)
	var t: int = q.t
	if dragon:
		q.metal = p.metal
		q.accent = p.dark
		q.gem = p.gem
		q.glass = [Color("4ae0b0"), Color("ffe9a0"), Color("ff9a5a"), Color("ffe9a0")]
	var metal: Color = q.metal
	var accent: Color = q.accent
	var white: Color = q.white
	var I := Basis.IDENTITY
	var r := 0.15 + 0.0075 * t
	_shaft(b, q, TOP.y - r - 0.02)
	if t < 2:
		Couture.hoop(b, TOP, I, r, 0.028, 0.03, metal, 0.0, 360.0, 16)
		Couture.cross(b, TOP + Vector3(0, 0.01, 0), I, r * 0.72, metal.lightened(0.22), q.gem if t == 1 else null, 1.15)
		return
	if t < 4:
		Couture.hoop(b, TOP, I, r, 0.024, 0.028, metal, 0.0, 360.0, 18)
		Couture.cross(b, TOP, I, r * 0.8, metal.lightened(0.15), q.gem, 1.1)
		for k in 4:
			Couture.ray(b, TOP, I, TAU * (k + 0.5) / 4.0, r + 0.02, 0.09 + 0.02 * (t - 2), 0.06, metal.lightened(0.1))
		return
	if t == 18:
		_brahma(b, q, r)
		return
	# The glass, its lancets, and the cross before it.
	var n := 6 if t < 7 else (8 if t < 11 else (10 if t < 13 else 12))
	Couture.window(b, TOP, I, r * 0.44, r, n, q.glass, metal, 0.0, 360.0, 0.0 if t < 7 else r * 0.22, 0.014)
	Tailor.turn(b, TOP, Basis(Vector3.RIGHT, PI * 0.5), [Vector2(0.001, 0.05), Vector2(r * 0.3, 0.035), Vector2(r * 0.44, 0.0), Vector2(r * 0.3, -0.035), Vector2(0.001, -0.05)], [white, accent, white], 12)
	for face: float in [1.0, -1.0]:
		Couture.cross(b, TOP + Vector3(0, 0, face * 0.045), Basis(Vector3.UP, 0.0 if face > 0.0 else PI), r * 0.42, metal.lightened(0.16), q.gem, 1.2)
	var rim := r * (1.0 if t < 7 else 1.2)
	if t >= 12:
		# A second, outer window behind the first.
		if t in [13, 16, 17] or dragon:
			Couture.window(b, TOP - Vector3(0, 0, 0.012), I, rim + 0.012, rim + 0.075, n, [q.glass[1], q.glass[0]] if q.glass.size() == 4 else q.glass, metal, 180.0 / n, 360.0 + 180.0 / n, 0.05, 0.012)
			rim += 0.115
		var rays := 12 if t < 15 else 16
		for k in rays:
			var great := k % 2 == 0
			Couture.ray(b, TOP - Vector3(0, 0, 0.004), I, TAU * k / rays, rim, (0.19 if great else 0.11) * (1.0 if t != 15 else 1.35), 0.075 if great else 0.055, metal.lightened(0.12) if great else Color("fff0b0"), not great)
	elif t >= 9:
		for k in n:
			Couture.ray(b, TOP, I, TAU * (k + 0.5) / n, r + 0.012, 0.1 if t == 9 else 0.13, 0.05, metal.lightened(0.1))
	if t >= 8:
		# Wings at the neck of it.
		var long := 0.2 + 0.016 * (t - 8)
		for s: float in [-1.0, 1.0]:
			var out := I if s > 0.0 else Basis(Vector3.UP, PI)
			Couture.wing(b, Vector3(s * 0.035, TOP.y - r - 0.06, 0.0), out, long, 3 if t < 11 else (4 if t < 15 else 5), [white, white.darkened(0.05)], metal, 38.0 if t < 12 else 16.0, -46.0)
	if t >= 12:
		# Stole ends tied under it.
		for s: float in [-1.0, 1.0]:
			Tailor.panel(b, Vector3(s * 0.03, TOP.y - r - 0.1, 0.045), Basis(Vector3.BACK, s * 0.32), 0.3, 0.07, [accent.darkened(0.1), accent], metal, "straight", 0.05, 0.05, 0.0, s * 0.05, 0.009, false, 5)
	if t == 17:
		Couture.hoop(b, TOP - Vector3(0, 0, 0.02), I, rim + 0.13, 0.009, 0.009, Color("fff0b0"), 0.0, 360.0, 28, 1.0, true)
		for k in 6:
			var a := TAU * (k + 0.5) / 6.0
			Tailor.jewel(b, TOP + Vector3(sin(a), cos(a), 0) * (rim + 0.13), Basis(Vector3.BACK, -a), Vector3(0.05, 0.075, 0.03), Color("4ae0b0"), metal, "drop")
	if dragon:
		DragonGearArt._dragon(b, p, "wand")


## The turned shaft: a pommel, a bound grip, gold knops, a chalice under the glass.
static func _shaft(b: Dictionary, q: Dictionary, top: float) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var I := Basis.IDENTITY
	var wood: Color = Color("7a4e2c") if t < 4 else ((q.white as Color) if t >= 10 else (q.deep as Color))
	var thick := 0.036 + 0.0008 * t
	Tailor.turn(b, Vector3.ZERO, I, [Vector2(thick, top), Vector2(thick * 0.8, top * 0.6), Vector2(thick * 0.95, 0.13), Vector2(thick, -0.24)], [wood.lightened(0.12), wood, wood.darkened(0.12)], 8)
	# The grip's winding.
	var wrap: Color = (q.accent as Color) if t >= 4 else (q.accent as Color).darkened(0.25)
	Tailor.turn(b, Vector3.ZERO, I, [Vector2(thick * 1.12, 0.12), Vector2(thick * 1.3, 0.06), Vector2(thick * 1.16, 0.0), Vector2(thick * 1.3, -0.06), Vector2(thick * 1.12, -0.12)], [wrap.lightened(0.1), wrap], 8)
	for y in ([-0.15, 0.15] if t < 7 else [-0.15, 0.15, top * 0.62 + 0.06]):
		Tailor.turn(b, Vector3(0, y, 0), I, [Vector2(thick, 0.028), Vector2(thick * 1.75, 0.0), Vector2(thick, -0.028)], [metal.lightened(0.25), metal, metal.darkened(0.2)], 10)
	# The pommel.
	Tailor.turn(b, Vector3(0, -0.24, 0), I, [Vector2(thick, 0.02), Vector2(thick * 1.7, -0.02), Vector2(thick * 1.3, -0.055), Vector2(0.001, -0.1 - 0.002 * t)], [metal.lightened(0.2), metal, metal.darkened(0.2)], 10)
	if t >= 4:
		# The chalice.
		Tailor.turn(b, Vector3(0, top, 0), I, [Vector2(0.095 + 0.002 * t, 0.035), Vector2(0.075, -0.02), Vector2(0.035, -0.06), Vector2(0.06, -0.085), Vector2(0.03, -0.12)], [metal.lightened(0.25), metal, metal.darkened(0.15)], 12)
	if t >= 10:
		Tailor.jewel(b, Vector3(0, top - 0.028, 0.068), I, Vector3(0.05, 0.05, 0.025), q.gem, metal)


## Brahma's wheel: petals and flames of gold round four small faces of light, a spire of
## three tiers above.
static func _brahma(b: Dictionary, q: Dictionary, r: float) -> void:
	var metal: Color = q.metal
	var accent: Color = q.accent
	var white: Color = q.white
	var I := Basis.IDENTITY
	Couture.window(b, TOP, I, r * 0.42, r, 12, q.glass, metal, 0.0, 360.0, 0.0, 0.014)
	Couture.window(b, TOP - Vector3(0, 0, 0.012), I, r + 0.014, r + 0.08, 12, [Color("fff6c8"), Color("ffc83a")], metal, 15.0, 375.0, 0.06, 0.013)
	for k in 24:
		var great := k % 6 == 0
		var mid := k % 2 == 0
		if great and k == 12:
			continue
		Couture.ray(b, TOP - Vector3(0, 0, 0.004), I, TAU * k / 24.0, r + 0.12, 0.3 if great else (0.2 if mid else 0.12), 0.1 if great else 0.06, metal.lightened(0.18) if mid else Color("fff0a0"), not mid)
	Tailor.turn(b, TOP, Basis(Vector3.RIGHT, PI * 0.5), [Vector2(0.001, 0.07), Vector2(r * 0.3, 0.05), Vector2(r * 0.44, 0.0), Vector2(r * 0.3, -0.05), Vector2(0.001, -0.07)], [white, accent, white], 14)
	for face: float in [1.0, -1.0]:
		var turn := Basis(Vector3.UP, 0.0 if face > 0.0 else PI)
		for k in 8:
			var petal := turn * Basis(Vector3.BACK, TAU * k / 8.0)
			Couture.leaf(b, TOP + petal * Vector3(0, 0.03, 0.055), petal, r * 0.44, r * 0.3, [metal, accent.lightened(0.25)], "leaf", -0.015, 0.2, 3)
		Tailor.jewel(b, TOP + Vector3(0, 0, face * 0.075), turn, Vector3(0.1, 0.1, 0.05), Color("fff6c0"), metal)
	# Flames of gold for wings at the neck.
	for s: float in [-1.0, 1.0]:
		ChaturGearArt._ga_kranok(b, Vector3(s * 0.05, 0.36, 0), 0.38, 0.17, -s * 1.15, metal.lightened(0.12), s, false, 0.024)
		ChaturGearArt._ga_kranok(b, Vector3(s * 0.05, 0.3, 0.012), 0.27, 0.12, -s * 1.75, accent, s, false, 0.024)
		Tailor.panel(b, Vector3(s * 0.03, 0.3, 0.05), Basis(Vector3.BACK, s * 0.3), 0.34, 0.075, [accent.darkened(0.12), accent], metal, "point", 0.05, 0.05, 0.0, s * 0.06, 0.009, false, 5)
