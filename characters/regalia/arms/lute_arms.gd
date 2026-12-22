extends RefCounted
## The bard's lute, its pear and its rosette where StarGearArt.LUTE_PEAR and
## WeaponKit.LUTE_ROSETTE put them (the strumming hand and every note start there). A
## road lute of striped wood; inlaid and gilded for the court, a scroll at its head; from
## the first star a lyre's horns rise from its shoulders, then crystal, feathers, a sunrise
## of rays, the northern lights, until the Gandharva's lute of gold flame and lotus.
const Dress := preload("res://characters/regalia/bard_regalia.gd")
const FACE := 0.02
const ROSE := Vector3(0, -0.3, 0.026)
const HEART := Vector2(0, -0.34)


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Dress.dress(p, rank)
	var t: int = q.t
	var dragon := rank == Regalia.DRAGON
	if dragon:
		q.metal = p.metal
		q.coat = p.dark
		q.lining = Color("38b088")
		q.gem = p.gem
	var metal: Color = q.metal
	var gem: Color = q.gem
	var wood := Color("8a5228") if t < 5 else (q.coat as Color).darkened(0.12)
	var stripe := Color("c08a4c") if t < 5 else ((q.lining as Color) if t < 10 else (q.coat as Color).lightened(0.2))
	# Honey wood, then a soundboard in each tier's own light.
	var board: Color = [Color("e2b673"), Color("e8c07c"), Color("f0cc8c"), Color("f4d49a"), Color("ffd98a"), Color("e8d0ff"), Color("ffe0a8"), Color("ffd0dc"), Color("ffcf9a"), Color("fff4e8"),
		Color("f2dc8c"), Color("bfe6ff"), Color("ffc8b0"), Color("6a48b0"), Color("d8f8ff"), Color("9af2e0"), Color("d8ccff"), Color("fffaf0"), Color("ffc4e6")][t]
	if dragon:
		board = Color("1f7a60")
	if t == 17:
		wood = Color("fff4e4")
		stripe = q.lining
	elif t == 18:
		wood = q.coat
		stripe = Color("fff2f8")
	_bowl(b, wood, stripe)
	_board(b, board, metal, t)
	_neck(b, q, wood)
	# The rosette.
	var I := Basis.IDENTITY
	StarGearArt._part(b, MeshKit.cylinder(), Color("3a2030"), ROSE - Vector3(0, 0, 0.003), Vector3(0.1, 0.002, 0.1), Vector3(90, 0, 0))
	Couture.hoop(b, ROSE, I, 0.052, 0.008, 0.005, metal, 0.0, 360.0, 14)
	if t >= 4:
		for k in 6:
			Couture.ray(b, ROSE, I, TAU * k / 6.0, 0.006, 0.042, 0.02, metal.lightened(0.15) if t < 10 else gem, t >= 10)
	if t >= 8:
		for k in 8:
			var petal := Basis(Vector3.BACK, -TAU * k / 8.0)
			Couture.leaf(b, ROSE + petal * Vector3(0, 0.058, -0.001), petal, 0.032 + 0.0012 * (t - 8), 0.026, [metal, metal.lightened(0.25)], "leaf", 0.0, 0.14, 3)
	# Bridge and strings.
	StarGearArt._part(b, MeshKit.box(), metal if t >= 2 else wood.darkened(0.2), Vector3(0, -0.465, FACE + 0.007), Vector3(0.12, 0.016, 0.014))
	for k in 5:
		var x := (k - 2.0) * 0.0085
		Couture._bar(b, Vector3(x * 0.75, 0.32, 0.024), Vector3(x * 1.6, -0.465, FACE + 0.014), Vector3(0.0018, 0, 0), Color("fff6dc") if t < 10 else gem.lightened(0.35), Vector3.BACK, true)
	if t >= 10 or t == 9:
		_horns(b, q)
	_finery(b, q, dragon)
	if dragon:
		DragonGearArt._dragon(b, p, "lute")


## The round back of ribs, striped.
static func _bowl(b: Dictionary, wood: Color, stripe: Color) -> void:
	var pear := StarGearArt.LUTE_PEAR
	var n := pear.size()
	var pts := []
	var cols := []
	for i in 5:
		var u := deg_to_rad(90.0 * i / 4.0)
		var line := []
		var tint := []
		for j in n + 1:
			var o := HEART + (pear[j % n] - HEART) * maxf(cos(u), 0.02)
			line.append(Vector3(o.x, o.y, FACE - 0.005 - sin(u) * 0.15))
			tint.append((wood if (j / 2) % 2 == 0 else stripe).darkened(0.05 * i))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, Vector3(HEART.x, HEART.y, FACE))


## The soundboard, shaded round its edge and bound in metal.
static func _board(b: Dictionary, board: Color, metal: Color, t: int) -> void:
	var pear := StarGearArt.LUTE_PEAR
	var n := pear.size()
	var edge := 0.009 + 0.0007 * t
	var rows := [[1.0, FACE + 0.002], [0.8, FACE + 0.006], [0.02, FACE + 0.008]]
	var pts := [[], [], []]
	var cols := [[], [], []]
	var rim := [[], [], []]
	var gold := [[], [], []]
	for j in n + 1:
		var o: Vector2 = pear[j % n]
		var out := (o - HEART).normalized()
		for e in 3:
			var at := HEART + (o - HEART) * float(rows[e][0])
			pts[e].append(Vector3(at.x, at.y, rows[e][1]))
			cols[e].append([board.darkened(0.22), board, board.lightened(0.08)][e])
			var r: Vector2 = o + out * float([-0.002, edge * 0.5, edge][e])
			rim[e].append(Vector3(r.x, r.y, FACE + [0.007, 0.014, -0.006][e]))
			gold[e].append([metal.darkened(0.1), metal.lightened(0.2), metal.darkened(0.15)][e])
	Tailor.sheet(b, pts, cols, Vector3(0, HEART.y, -10))
	Tailor.sheet(b, rim, gold, Vector3(0, HEART.y, -0.1))


## Neck (bare where the hand closes), frets, the bent head, its scroll and pegs.
static func _neck(b: Dictionary, q: Dictionary, wood: Color) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var dark := wood.darkened(0.35) if t != 17 else Color("c8783a")
	Tailor.turn(b, Vector3(0, 0, -0.004), Basis.from_scale(Vector3(1, 1, 0.82)), [Vector2(0.026, 0.33), Vector2(0.024, 0.1), Vector2(0.027, -0.13)], [dark.lightened(0.1), dark], 8)
	StarGearArt._part(b, MeshKit.box(), Color("33222e"), Vector3(0, 0.11, 0.0155), Vector3(0.044, 0.43, 0.008))
	for y in [0.1, 0.16, 0.22, 0.28, -0.09]:
		StarGearArt._part(b, MeshKit.box(), metal, Vector3(0, y, 0.02), Vector3(0.046, 0.006, 0.003))
	var path := Tailor.curve([Vector3(0, 0.32, -0.004), Vector3(0, 0.38, -0.03), Vector3(0, 0.45, -0.09), Vector3(0, 0.49, -0.07), Vector3(0, 0.475, -0.04)], 3)
	var radii := []
	for i in path.size():
		radii.append(0.026 * (1.0 - 0.62 * float(i) / (path.size() - 1)))
	Tailor.horn(b, path, radii, [dark, dark.lightened(0.1), metal] if t >= 2 else [dark, dark], false, 6)
	for k in 3:
		for s: float in [-1.0, 1.0]:
			Couture.ball(b, Vector3(s * 0.04, 0.35 + k * 0.032, -0.018 - k * 0.022), 0.0125, metal if t >= 2 else wood.lightened(0.2), false, 6)
	if t >= 5:
		Tailor.jewel(b, Vector3(0, 0.36, 0.014), Basis(Vector3.RIGHT, -0.35), Vector3(0.028, 0.036, 0.012), q.gem, metal, "drop")


## The lyre's horns: from the lute's shoulders out and up, clear of the hand on the neck.
static func _horns(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var up := mini(t, 17) - 9
	var tall := 0.13 + 0.024 * up
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * 0.175, -0.235, 0.0), Vector3(s * 0.25, -0.15, -0.012), Vector3(s * (0.22 + 0.004 * up), -0.15 + tall * 0.55, -0.02), Vector3(s * (0.2 + 0.008 * up), -0.15 + tall, -0.02), Vector3(s * (0.265 + 0.01 * up), -0.15 + tall * 1.16, -0.015), Vector3(s * (0.285 + 0.01 * up), -0.15 + tall * 0.98, -0.01)], 3)
		var radii := []
		for i in path.size():
			radii.append((0.019 + 0.0007 * up) * (1.0 - 0.7 * pow(float(i) / (path.size() - 1), 1.5)))
		Tailor.horn(b, path, radii, [metal.darkened(0.1), metal, metal.lightened(0.3)], false, 6)
		Couture.ball(b, path[-1], 0.02 + 0.0008 * up, q.gem, true, 6)


## What each great tier adds.
static func _finery(b: Dictionary, q: Dictionary, dragon: bool) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var gem: Color = q.gem
	var I := Basis.IDENTITY
	if t >= 2:
		# Ribbons tied at the head, in the class's colours.
		for k in (1 if t < 7 else 2):
			var s := 1.0 - 2.0 * k
			Tailor.panel(b, Vector3(s * 0.012, 0.33, -0.028), Basis(Vector3.BACK, s * 0.3 + 0.1), 0.14 + 0.007 * mini(t, 14), 0.036, [(q.lining as Color).lightened(0.15 * k), q.lining], null, "straight", -0.03, 0.05, 0.0, s * 0.03, 0.0, false, 4)
	if t >= 7:
		# Gold foliage on the soundboard's foot.
		for s: float in [-1.0, 1.0]:
			for k in 2:
				Couture.leaf(b, Vector3(s * 0.018, -0.522 + 0.012 * k, FACE + 0.011), Basis(Vector3.BACK, -s * (1.15 - 0.5 * k)), 0.1 - 0.018 * k, 0.034, [metal, metal.lightened(0.2)], "leaf", 0.0, 0.1, 3)
		Tailor.jewel(b, Vector3(0, -0.515, FACE + 0.014), I, Vector3(0.034, 0.04, 0.014), gem, metal, "drop")
	match t:
		10:
			for s: float in [-1.0, 1.0]:
				for k in 3:
					Couture.leaf(b, Vector3(s * (0.19 - 0.012 * k), -0.29 - 0.065 * k, 0.005), Basis(Vector3.BACK, -s * (1.0 + 0.4 * k)), 0.12, 0.06, [Color("3f9a4a"), Color("a8e07a")], "leaf", 0.02, 0.16, 3)
		11:
			for s: float in [-1.0, 1.0]:
				for k in 4:
					Couture.ray(b, Vector3(s * (0.19 - 0.016 * k), -0.28 - 0.06 * k, 0.004), I, s * (1.0 + 0.32 * k), 0.0, 0.16 - 0.018 * k, 0.05, Color("a8ecff") if k % 2 == 0 else Color("eafcff"), true)
		12, 14, 16:
			_feathers(b, q, 5 if t != 16 else 6, 0.24 if t != 16 else 0.29)
		13:
			_rays(b, q, 15, 0.12)
			_feathers(b, q, 3, 0.22)
		15:
			if not dragon:
				_rays(b, q, 15, 0.1)
				Couture.curtain(b, Vector3(0, -0.34, -0.012), Basis(Vector3.BACK, PI), 0.23, 0.17, 5, [Color("b46aff"), q.lining, Color("6affa8"), q.lining, Color("ff8ad8")], Color.WHITE, -118.0, 118.0)
		17:
			_feathers(b, q, 6, 0.28)
			_rays(b, q, 17, 0.15)
			Couture.stave(b, Vector3(0, -0.34, -0.02), I, 0.3, 0.02, 3, 6, metal.lightened(0.3), q.tints, 95.0, 265.0, 0.07)
		18:
			for k in 11:
				var a := lerpf(80.0, 280.0, k / 10.0)
				var petal := Basis(Vector3.BACK, -deg_to_rad(a))
				var long := 0.17 if k % 2 == 0 else 0.12
				var at := Vector3(0, -0.34, -0.004) + petal * Vector3(0, 0.185, 0)
				Couture.leaf(b, at, petal, long, 0.1, [metal, metal.lightened(0.25)], "leaf", 0.03, 0.12, 4)
				Couture.leaf(b, at + petal * Vector3(0, 0.012, 0.01), petal, long * 0.76, 0.064, [Color("fff2f8"), q.coat] if k % 2 == 0 else [q.coat, Color("fff2f8")], "leaf", 0.026, 0.14, 3)
			for s: float in [-1.0, 1.0]:
				ChaturGearArt._ga_kranok(b, Vector3(s * 0.2, -0.24, 0.002), 0.27, 0.12, -s * 0.85, metal.lightened(0.1), s, false, 0.014)
				ChaturGearArt._ga_kranok(b, Vector3(s * 0.21, -0.23, 0.012), 0.17, 0.075, -s * 0.85, q.coat, s, false, 0.014)
			for k in 3:
				Couture.leaf(b, Vector3((k - 1) * 0.02, 0.47, -0.06), Basis(Vector3.BACK, -(k - 1) * 0.55), 0.13 - 0.03 * absf(k - 1), 0.05, [metal, Color("fff2f8")], "leaf", 0.01, 0.14, 3)
			Couture.stave(b, Vector3(0, -0.34, -0.02), I, 0.325, 0.02, 3, 7, metal.lightened(0.3), [Color("aaf4ff"), Color("fff0a0"), Color.WHITE], 95.0, 265.0, 0.075)


static func _feathers(b: Dictionary, q: Dictionary, n: int, long: float) -> void:
	for s: float in [-1.0, 1.0]:
		var out := Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI)
		Couture.wing(b, Vector3(s * 0.175, -0.27, 0.0 if s > 0.0 else 0.012), out, long, n, [q.plume[0], q.plume[1]], q.metal, 14.0, -78.0, 0.3)


static func _rays(b: Dictionary, q: Dictionary, n: int, long: float) -> void:
	for k in n:
		var a := deg_to_rad(lerpf(82.0, 278.0, k / (n - 1.0)))
		var great := k % 2 == 0
		var metal: Color = q.metal
		Couture.ray(b, Vector3(0, -0.34, -0.004), Basis.IDENTITY, a, 0.2, long * (1.15 if great else 0.75), 0.05, metal.lightened(0.14) if great else Color("fff0b8"), not great)
