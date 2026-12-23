extends RefCounted
## The gunslinger's twin rune pistols (TwinPistols holds them). A drover's iron with a wooden
## grip (Lv.1-30), a cavalry piece engraved and mounted in brass (Lv.40-60), an officer's
## with a second barrel and a winged hammer (Lv.70-90), the champion's (Lv.100). The stars:
## ★50 a longhorn's horns and a grip of bone, ★100 barrels of ice, ★150 an eagle screaming
## over the muzzle, ★200 a star's ring round the barrel; the divine one turns on a clock.
## The sets: ★250 three barrels of blued steel alight at the seams, ★300 jade and gold for
## the dragon that coils on it (DragonGearArt), ★350 a wheel of wind, ★500 a lotus of pearl
## in a ring of stars; the Chatur's carries the axe of the god of thunder. Held size: the
## grip at the origin with its handle along Y, the barrel along +X at y 0.16, its mouth at
## TwinPistols.MUZZLE.
const S := preload("res://characters/regalia/swift_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")
const Wear := preload("res://characters/regalia/gunslinger_regalia.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const ID := Basis.IDENTITY
const BACK := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))
const ALONG := Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1))
const BARREL := 0.16


## [param tone] TwinPistols.tones: metal, body, grip and gem of the plain tiers; the ranks
## above wear the colours of the outfit they belong to.
static func draw(b: Dictionary, tone: Dictionary, g: int, rank: int) -> void:
	var q := _look(tone, rank)
	q["g"] = g
	_grip(b, q, rank)
	_frame(b, q, rank)
	_drum(b, q, rank)
	_barrels(b, q, rank)
	match rank:
		Regalia.STAR: _longhorn(b, q)
		Regalia.STAR + 1: _ice(b, q)
		Regalia.STAR + 2: _eagle(b, q)
		Regalia.STAR + 3: _orbit(b, q)
		Regalia.DIVINE: _clock(b, q)
		Regalia.SET: _thunder(b, q)
		Regalia.DRAGON: _dragon(b, q)
		Regalia.SKY: _wind(b, q)
		Regalia.HEAVEN: _lotus(b, q)
		Regalia.CHATUR: _axe(b, q)


## metal (mounts), trim (their light), body (the barrel: root to mouth), panel (engraved
## into it), stock (the grip's three shades), plate (the frame), gem, lit.
static func _look(tone: Dictionary, rank: int) -> Dictionary:
	var wear := Wear.dress({"gem": tone.gem}, rank)
	var gem: Color = wear.gem
	var q := {"metal": wear.metal, "trim": wear.trim, "gem": gem, "lit": Color(tone.glow, 1.0), "plume": wear.plume, "wear": wear}
	var t := rank - Regalia.PLAIN
	if t >= 0:
		var steel := F.metal(Color(tone.metal, 1.0).lerp(Color("8f9aa8"), 0.4)) if t < 6 else F.metal(Color(wear.coat, 1.0).lightened(0.06))
		q["body"] = [steel.darkened(0.18), steel, steel.lightened(0.15)]
		q["panel"] = [Color(wear.coat, 1.0).darkened(0.2), Color(wear.coat, 1.0)] if t < 6 else [Color(wear.lining, 1.0).darkened(0.3), Color(wear.lining, 1.0)]
		var wood := Color(["8a5a34", "7a4a2c", "5e3a26", "7a2e20", "8a2028", "3a5a8c", "5a3a86", "f4ead8", "26346a", "f4f0e4"][t])
		q["stock"] = [wood.lightened(0.15), wood, wood.darkened(0.25)]
		if t < 3:
			q.metal = F.metal(Color(tone.metal, 1.0))
			q.trim = q.metal.lightened(0.35)
		return q
	var row: Array = {
		Regalia.STAR: [["c8925a", "2c7a62", "1c5a4a"], ["e8c06a", "f6e0a0"], ["fff6e0", "f0dcb0", "b08850"]],
		Regalia.STAR + 1: [["5aa8e8", "a8e4ff", "e8fbff"], ["2c62b0", "4a8fe0"], ["ffffff", "d8f0ff", "8ac0ec"]],
		Regalia.STAR + 2: [["dfe8f8", "ffffff", "ffffff"], ["2c5ab4", "4a86e0"], ["3a68c0", "26509e", "183670"]],
		Regalia.STAR + 3: [["3a2264", "5a3490", "8a50cc"], ["1e1034", "46247a"], ["b088d8", "7a48b0", "44246c"]],
		Regalia.DIVINE: [["e4ecfa", "ffffff", "ffffff"], ["1a90b4", "4fe0f4"], ["3a549a", "27396a", "182448"]],
		Regalia.SET: [["2c3c58", "46597a", "6a80a4"], ["0c3a50", "1494b0"], ["4c607e", "2c3c58", "18243a"]],
		Regalia.DRAGON: [["0f6a54", "1a9a78", "4fd8ac"], ["8a5a14", "e0a83c"], ["1a9a78", "0f6a54", "0a4238"]],
		Regalia.SKY: [["a8e0f0", "e8fbff", "ffffff"], ["3aa8cc", "8ae8f0"], ["ffffff", "d4f0fa", "8accdf"]],
		Regalia.HEAVEN: [["f4ecf0", "ffffff", "ffffff"], ["1f8a7a", "3fc8aa"], ["ffffff", "f0eaf0", "c4dcd4"]],
		Regalia.CHATUR: [["14240e", "2a4818", "3c6a1c"], ["4c8a14", "a4f020"], ["2a4818", "1c3010", "101c0a"]],
	}[rank]
	var finish := func(c: String) -> Color:
		return F.gem(Color(c)) if rank == Regalia.STAR + 1 else (F.pearl(Color(c)) if rank == Regalia.HEAVEN else (F.scale(Color(c)) if rank == Regalia.DRAGON else F.metal(Color(c))))
	q["body"] = (row[0] as Array).map(finish)
	q["panel"] = (row[1] as Array).map(func(c: String) -> Color: return Color(c))
	q["stock"] = (row[2] as Array).map(finish if rank != Regalia.STAR else func(c: String) -> Color: return Color(c))
	if rank == Regalia.DRAGON:
		q.metal = F.metal(Color("e2a83a"))
		q.trim = F.metal(Color("ffe8a4"))
		q.gem = F.gem(Color("ffc83a"))
		q.plume = [Color("0f6a54"), Color("4fd8ac"), Color("d4ffe8")]
	return q


## Something flat on both sides of the gun, [param z] from its middle: the path's points
## are (x, y).
static func _sides(b: Dictionary, points: Array, z: float, width: float, cut: String, fill: Array, rim: Variant = null, o := {}) -> void:
	var path := Tailor.curve(points.map(func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, 0)), int(o.get("steps", 3)))
	for side: float in [1.0, -1.0]:
		S.lay(b, path.map(func(p: Vector3) -> Vector3: return p + Vector3(0, 0, side * z)), Vector3(0, 0, side), width, cut, fill, rim, o)


## A leaf on each side, leaning away from the gun by [param out].
static func _leaves(b: Dictionary, at: Vector2, z: float, dir: Vector2, out: float, long: float, wide: float, fill: Array, rim: Variant, cut := "feather", o := {}) -> void:
	for side: float in [1.0, -1.0]:
		var opts := {"cut": cut, "rows": 5, "band": 0.005, "round": 0.2}
		opts.merge(o, true)
		opts["sway"] = float(opts.get("sway", 0.0)) * side
		S.petal(b, Vector3(at.x, at.y, side * z), S.aim(Vector3(dir.x, dir.y, side * out), Vector3(0, 0, side)), long, wide, fill, rim, opts)


static func _stones(b: Dictionary, at: Vector2, z: float, size: Vector3, color: Color, metal: Variant, shape := "oval") -> void:
	S.stone(b, Vector3(at.x, at.y, z), ID, size, color, metal, shape)
	S.stone(b, Vector3(at.x, at.y, -z), BACK, size, color, metal, shape)


# --- The gun ------------------------------------------------------------------------------

## A curved handle, a panel set into each side, a cap and a ring at the butt.
static func _grip(b: Dictionary, q: Dictionary, _rank: int) -> void:
	var g: int = q.g
	var stock: Array = q.stock
	var metal: Color = q.metal
	Tailor.horn(b, Tailor.curve([Vector3(0.006, 0.12, 0), Vector3(-0.01, 0.03, 0), Vector3(-0.05, -0.09, 0), Vector3(-0.112, -0.19, 0)], 3), Cuts.spread([1.0, 0.84, 0.98, 1.14], 10, 0.048), [stock[1], stock[0], stock[1], stock[2]], false, 9)
	if g >= 1:
		_sides(b, [Vector2(0.0, 0.075), Vector2(-0.024, -0.03), Vector2(-0.082, -0.145)], 0.042, 0.054, "shield", [stock[2], stock[1]], metal, {"band": 0.0065, "round": 0.34})
	var butt := Vector3(-0.12, -0.202, 0)
	var turn := Basis(Vector3.BACK, 2.58)
	Tailor.turn(b, butt, turn, [Vector2(0.0, 0.05), Vector2(0.036, 0.04), Vector2(0.058, 0.014), Vector2(0.062, -0.01), Vector2(0.052, -0.026)], [q.trim, metal.lightened(0.1), metal, metal, metal.darkened(0.25)], 9)
	if g >= 3:
		_stones(b, Vector2(-0.042, -0.06), 0.058, Vector3(0.032, 0.044, 0.014), q.gem, q.trim, "oval")


## The frame over the hand, the hammer, the trigger in its guard.
static func _frame(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var metal: Color = q.metal
	var body: Array = q.body
	Cuts.blade(b, [Vector3(-0.1, 0.125, 0), Vector3(-0.03, 0.148, 0), Vector3(0.1, 0.15, 0), Vector3(0.24, 0.15, 0)], [0.022, 0.056, 0.064, 0.05], [0.03, 0.054, 0.07, 0.05], 0.05, [body[1]], [metal])
	if g >= 2:
		# Scrollwork let into the frame.
		_sides(b, [Vector2(-0.092, 0.122), Vector2(-0.03, 0.15), Vector2(0.056, 0.15)], 0.046, 0.082, "leaf", q.panel, metal, {"band": 0.008, "round": 0.18})
		_stones(b, Vector2(-0.02, 0.148), 0.058, Vector3(0.044, 0.044, 0.018), q.gem, q.trim, "oval")
	# The hammer: a spur, from Lv.70 a wing.
	var root := Vector2(-0.07, 0.16)
	if g < 3:
		Cuts.blade(b, Tailor.curve([Vector3(-0.066, 0.15, 0), Vector3(-0.116, 0.2, 0), Vector3(-0.108, 0.268, 0)], 3), Cuts.spread([1.0, 1.0, 0.8, 0.0], 7, 0.026), Cuts.spread([1.0, 1.0, 0.8, 0.0], 7, 0.024), 0.02, [q.trim], [metal])
	else:
		var n := 3 if g < 6 else 4
		for k in n:
			var u := float(k) / (n - 1)
			_leaves(b, root + Vector2(0.012 - 0.012 * k, 0.012 - 0.012 * k), 0.014 + 0.006 * k, Vector2(lerpf(-0.45, -1.0, u), lerpf(1.0, 0.12, u)), 0.12, (0.17 + 0.006 * g) * (1.0 - 0.13 * k), 0.056, [metal.darkened(0.1), metal, q.trim] if k % 2 == 0 else q.plume, q.trim if k % 2 == 0 else metal, "feather", {"sway": 0.03, "band": 0.004})
		_stones(b, root + Vector2(0.004, 0.012), 0.03, Vector3(0.03, 0.03, 0.014), q.gem, metal, "oval")
	# Guard and trigger.
	Tailor.horn(b, Tailor.curve([Vector3(0.0, 0.088, 0), Vector3(0.024, 0.016, 0), Vector3(0.09, 0.01, 0), Vector3(0.132, 0.05, 0), Vector3(0.13, 0.1, 0)], 2), Cuts.spread([1, 1.3, 1], 9, 0.0115), [metal, q.trim, metal], false, 6)
	Tailor.horn(b, [Vector3(0.056, 0.1, 0), Vector3(0.066, 0.064, 0), Vector3(0.052, 0.036, 0)], [0.011, 0.009, 0.005], [metal.darkened(0.3)], false, 5)
	if g >= 5 and rank not in [Regalia.CHATUR]:
		# A flourish under the frame, before the guard.
		_sides(b, [Vector2(0.13, 0.062), Vector2(0.19, 0.03), Vector2(0.26, 0.05)], 0.012, 0.036, "ogee", [q.trim, metal], metal, {"band": 0.004, "round": 0.2})


## The drum: six rounds of light in their windows.
static func _drum(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var metal: Color = q.metal
	var body: Array = q.body
	var r := 0.078 + 0.0016 * g
	Tailor.turn(b, Vector3(0.14, BARREL, 0), ALONG, [Vector2(0.03, 0.086), Vector2(r * 0.86, 0.078), Vector2(r * 1.04, 0.064), Vector2(r * 1.04, 0.052), Vector2(r, 0.05), Vector2(r, -0.05), Vector2(r * 1.04, -0.052), Vector2(r * 1.04, -0.064), Vector2(r * 0.86, -0.074)],
		[q.trim, q.trim, metal, metal, body[1], body[0], metal, metal, metal.darkened(0.3)], 12)
	if rank in [Regalia.DIVINE]:
		return
	for k in 6:
		var a := TAU * k / 6.0 + PI / 6.0
		var d := Vector3(0, cos(a), sin(a))
		var at := Vector3(0.185, BARREL, 0) + d * r
		if g >= 1:
			S.petal(b, at + d * 0.003, S.aim(Vector3(-1, 0, 0), d), 0.092, 0.05, [q.panel[0]], q.trim, {"cut": "leaf", "rows": 3, "round": 0.1, "band": 0.006})
		S.petal(b, at + d * 0.007 - Vector3(0.016, 0, 0), S.aim(Vector3(-1, 0, 0), d), 0.06, 0.026, [q.lit, (q.lit as Color).lightened(0.4)], null, {"cut": "leaf", "rows": 2, "round": 0.4, "lit": g >= 2})


## The barrel (one, two or three), its bands, rib and engraved panel; the mouth.
static func _barrels(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var metal: Color = q.metal
	var trim: Color = q.trim
	var body: Array = q.body
	var end: float = TwinPistols.MUZZLE.x
	var fat := 0.036 + 0.0016 * g
	var bell := 1.62 if g >= 3 else 1.4
	if rank == Regalia.DRAGON:
		fat = 0.044
	if rank == Regalia.SET:
		# Three barrels in a bundle.
		for k in 3:
			var a := TAU * k / 3.0
			var off := Vector3(0, cos(a), sin(a)) * 0.036
			Tailor.turn(b, Vector3(0, BARREL, 0) + off, ALONG, [Vector2(0.019, end), Vector2(0.034, end - 0.004), Vector2(0.036, end - 0.034), Vector2(0.027, end - 0.044), Vector2(0.027, 0.22)], [trim, trim, metal, body[2], body[0]], 7)
			Tailor.turn(b, Vector3(0, BARREL, 0) + off, ALONG, [Vector2(0.0, end - 0.012), Vector2(0.02, end + 0.001)], [Color.WHITE, q.lit], 7, true)
		for x: float in [0.3, 0.45]:
			Tailor.turn(b, Vector3(x, BARREL, 0), ALONG, [Vector2(0.05, 0.022), Vector2(0.072, 0.016), Vector2(0.072, -0.016), Vector2(0.05, -0.022)], [trim, metal, metal, metal.darkened(0.25)], 12)
		return
	Tailor.turn(b, Vector3(0, BARREL, 0), ALONG, [Vector2(fat * 0.66, end), Vector2(fat * bell, end - 0.004), Vector2(fat * bell * 1.04, end - 0.026), Vector2(fat * 1.08, end - 0.062), Vector2(fat, end - 0.064), Vector2(fat, 0.33), Vector2(fat * 1.34, 0.325), Vector2(fat * 1.34, 0.29), Vector2(fat * 1.16, 0.285), Vector2(fat * 1.3, 0.21)],
		[trim, trim, metal, metal, body[2], body[1], trim, metal, body[0], body[0]], 10)
	var mouth: Color = q.lit if g >= 3 else Color("10141c")
	Tailor.turn(b, Vector3(0, BARREL, 0), ALONG, [Vector2(0.0, end - 0.02), Vector2(fat * 0.68, end + 0.001)], [mouth.lightened(0.5) if g >= 3 else mouth, mouth], 8, g >= 3)
	if g >= 2 and rank != Regalia.DRAGON:
		# The engraved panel along each side, a line of light in it.
		_sides(b, [Vector2(0.342, BARREL), Vector2(0.42, BARREL), Vector2(end - 0.068, BARREL)], fat * 0.86, fat * 1.3, "spindle", q.panel, trim, {"band": 0.0055, "round": 0.2, "steps": 3})
		if g >= 3:
			_sides(b, [Vector2(0.37, BARREL), Vector2(0.42, BARREL), Vector2(end - 0.09, BARREL)], fat * 0.86 + 0.013, 0.012, "spindle", [q.lit], null, {"round": 0.4, "lit": true, "steps": 2})
	# The rib and its sight.
	Cuts.blade(b, [Vector3(0.2, BARREL + fat, 0), Vector3(0.4, BARREL + fat, 0), Vector3(end - 0.05, BARREL + fat, 0)], [0.026, 0.018, 0.012], [0.01, 0.01, 0.01], 0.013, [metal], [trim])
	if g < 3:
		Cuts.blade(b, [Vector3(end - 0.05, BARREL + fat, 0), Vector3(end - 0.034, BARREL + fat + 0.044, 0)], [0.02, 0.0], [0.016, 0.0], 0.011, [trim], [metal])
	elif rank not in [Regalia.STAR + 2, Regalia.DRAGON, Regalia.HEAVEN]:
		Wear._star(b, Vector3(end - 0.034, BARREL + fat * bell + 0.024, 0), ID, 0.034 + 0.0012 * g, 5 if g < 5 else 6, trim, metal, 0.46, true)
	if rank - Regalia.PLAIN >= 6 or g >= 5 and rank not in [Regalia.CHATUR, Regalia.DRAGON]:
		# The second barrel, slimmer, held under the first.
		var y := BARREL - fat - 0.03
		Tailor.turn(b, Vector3(0, y, 0), ALONG, [Vector2(0.0, end - 0.075), Vector2(0.026, end - 0.08), Vector2(0.028, end - 0.106), Vector2(0.021, end - 0.114), Vector2(0.021, 0.24)], [q.lit, trim, metal, body[2], body[1]], 8)
		Cuts.blade(b, [Vector3(0.4, BARREL, 0), Vector3(0.4, y - 0.026, 0)], [0.018, 0.016], [0.018, 0.016], fat * 1.05, [metal], [trim])


# --- What each rank adds ------------------------------------------------------------------

## ★50: horns sweeping forward from the frame, the skull on its side.
static func _longhorn(b: Dictionary, q: Dictionary) -> void:
	var bone: Array = q.stock
	for side: float in [1.0, -1.0]:
		var at := Vector3(0.262, BARREL + 0.03, side * 0.048)
		Tailor.horn(b, Tailor.curve([at, at + Vector3(0.05, 0.02, side * 0.045), at + Vector3(0.14, 0.05, side * 0.06), at + Vector3(0.21, 0.13, side * 0.035)], 3), Cuts.spread([0.03, 0.027, 0.018, 0.0], 10, 1.0), [q.metal, bone[0], bone[0], bone[1], (bone[2] as Color).darkened(0.3)], false, 7)
	var turn: Array[Basis] = [ID, BACK]
	for k in 2:
		Wear._skull(b, Vector3(-0.024, 0.146, 0.056 * (1.0 - 2.0 * k)), turn[k], 0.036, {"metal": q.metal, "gem": q.gem})


## ★100: blades of ice for a rib, more round the mouth.
static func _ice(b: Dictionary, q: Dictionary) -> void:
	var ice := [F.gem(Color("3f86d0")), F.gem(Color("a8e4ff")), F.gem(Color("f0fcff"))]
	for k in 4:
		_leaves(b, Vector2(0.27 + 0.066 * k, BARREL + 0.034), 0.006, Vector2(-0.62, 1.0), 0.05, 0.15 - 0.022 * k, 0.06, ice, q.trim, "blade", {"round": 0.32, "band": 0.004})
	_leaves(b, Vector2(0.29, BARREL - 0.05), 0.006, Vector2(1.0, -0.42), 0.04, 0.2, 0.07, ice, q.trim, "blade", {"round": 0.3, "band": 0.004})
	for k in 5:
		var a := TAU * k / 5.0
		var d := Vector3(0, cos(a), sin(a))
		S.petal(b, Vector3(0.548, BARREL, 0) + d * 0.052, S.aim(Vector3(-0.9, 0, 0) + d * 0.7, d + Vector3(0.6, 0, 0)), 0.09, 0.05, ice, q.trim, {"cut": "blade", "rows": 3, "round": 0.3, "band": 0.004})


## ★150: the eagle over the muzzle, its wings along the barrel.
static func _eagle(b: Dictionary, q: Dictionary) -> void:
	Cuts.hawk(b, Vector3(0.5, BARREL + 0.07, 0), Basis(Vector3.UP, PI * 0.5), 0.082, Color("ffffff"), q.metal, q.gem, 0)
	for k in 4:
		_leaves(b, Vector2(0.44 - 0.03 * k, BARREL + 0.066 - 0.012 * k), 0.034, Vector2(-1.0, 0.62 - 0.2 * k), 0.28, 0.25 - 0.026 * k, 0.066, q.plume if k % 2 == 0 else [q.metal, q.trim], q.metal if k % 2 == 0 else q.trim, "feather", {"sway": 0.035, "band": 0.0045})


## ★200: a ring of stars round the barrel, a comet's tail over the hammer.
static func _orbit(b: Dictionary, q: Dictionary) -> void:
	var hub := Vector3(0.42, BARREL - 0.01, 0)
	var tilt := Basis(Vector3.BACK, 0.3) * Basis(Vector3.UP, PI * 0.5)
	K.arc(b, hub, tilt, 0.118, 0.022, 0.008, 0.0, 360.0, q.metal, 24)
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		Wear._star(b, hub + tilt * (Vector3(sin(a), cos(a), 0) * 0.118), tilt, 0.046 if k == 0 else 0.034, 5, q.trim, q.metal if k == 0 else null, 0.42, true)
	for k in 2:
		_sides(b, [Vector2(0.09, BARREL + 0.07), Vector2(-0.02, 0.29 - 0.03 * k), Vector2(-0.14, 0.3 - 0.07 * k), Vector2(-0.24, 0.36 - 0.13 * k)], 0.03 + 0.012 * k, 0.062, "horn", [q.trim, q.gem, q.plume[1], q.plume[0]], q.metal, {"round": 0.16, "band": 0.004})


## The divine pistol: clocks for the sides of its drum, a slender white barrel.
static func _clock(b: Dictionary, q: Dictionary) -> void:
	var d := {"metal": q.metal, "trim": q.trim, "gem": q.gem, "band": Color("27407c")}
	Wear._dial(b, Vector3(0.14, BARREL, 0.082), ID, 0.084, d)
	Wear._dial(b, Vector3(0.14, BARREL, -0.082), BACK, 0.084, d)
	for k in 3:
		_leaves(b, Vector2(0.27 - 0.016 * k, BARREL + 0.05 - 0.01 * k), 0.03, Vector2(-1.0, 0.95 - 0.3 * k), 0.2, 0.2 - 0.028 * k, 0.06, q.plume, q.metal, "feather", {"sway": 0.03, "band": 0.0045})
	for x: float in [0.38, 0.47]:
		K.arc(b, Vector3(x, BARREL, 0), Basis(Vector3.UP, PI * 0.5), 0.072 if x < 0.4 else 0.062, 0.016, 0.008, 0.0, 360.0, q.metal, 18)


## ★250: bolts for fins, light between the barrels.
static func _thunder(b: Dictionary, q: Dictionary) -> void:
	for side: float in [1.0, -1.0]:
		Drake.bolt(b, Vector3(0.2, BARREL + 0.06, side * 0.05), S.aim(Vector3(-1.0, 0.7, side * 0.24), Vector3(0, 0, side)), 0.3, q.trim, Color("6ffaff"), 0.05)
	_sides(b, [Vector2(0.24, BARREL + 0.004), Vector2(0.38, BARREL + 0.004), Vector2(0.53, BARREL + 0.004)], 0.05, 0.016, "spindle", [q.lit], null, {"round": 0.4, "lit": true, "steps": 2})
	_leaves(b, Vector2(0.3, BARREL + 0.05), 0.012, Vector2(-0.5, 1.0), 0.06, 0.12, 0.09, q.body, q.metal, "ogee")
	_leaves(b, Vector2(0.45, BARREL + 0.05), 0.012, Vector2(-0.5, 1.0), 0.06, 0.09, 0.075, q.body, q.metal, "ogee")
	_sides(b, [Vector2(0.24, BARREL - 0.075), Vector2(0.36, BARREL - 0.1), Vector2(0.5, BARREL - 0.075)], 0.012, 0.06, "ogee", q.body, q.metal, {"band": 0.006, "round": 0.2})


## ★300: a plain strong barrel of scales for the dragon to coil on, its claws at the butt
## round the pearl, a fin over the frame.
static func _dragon(b: Dictionary, q: Dictionary) -> void:
	var at := Vector3(-0.15, -0.262, 0)
	S.stone(b, at, ID, Vector3(0.075, 0.075, 0.036), q.gem, null, "oval")
	S.stone(b, at, BACK, Vector3(0.075, 0.075, 0.036), q.gem, null, "oval")
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		var d := Basis(Vector3.BACK, -0.55) * Vector3(cos(a), 0, sin(a))
		Tailor.horn(b, [Vector3(-0.122, -0.206, 0) + d * 0.03, at + d * 0.054, at + d * 0.03 + Vector3(-0.022, -0.036, 0)], [0.016, 0.013, 0.0], [q.metal, q.trim], false, 5)
	for k in 3:
		_leaves(b, Vector2(0.13 - 0.05 * k, BARREL + 0.07), 0.012, Vector2(-0.9, 0.8), 0.1, 0.18 - 0.024 * k, 0.072, q.plume, q.metal, "ogee", {"sway": 0.03})


## ★350: a wheel of wind turns round the barrel, cloud on the frame.
static func _wind(b: Dictionary, q: Dictionary) -> void:
	Wear._wheel(b, Vector3(0.33, BARREL, 0), Basis(Vector3.UP, PI * 0.5), 0.15, {"lac": q.stock, "gem": q.gem, "plume": q.plume, "metal": q.metal, "trim": q.trim}, 5, true)
	for side: float in [1.0, -1.0]:
		var turn := ID if side > 0.0 else BACK
		S.cloud(b, Vector3(-0.05, 0.14, side * 0.052), turn, 0.05, [Color("cdeefa"), Color.WHITE], q.metal, side, 0.0, 9)
		S.cloud(b, Vector3(0.022, 0.125, side * 0.052), turn, 0.036, [Color("cdeefa"), Color.WHITE], q.metal, -side, 0.0, 9)
	for k in 2:
		_leaves(b, Vector2(0.5 - 0.04 * k, BARREL + 0.04), 0.02, Vector2(-1.0, 0.8 - 0.35 * k), 0.16, 0.16 - 0.02 * k, 0.056, q.plume, q.metal, "feather", {"sway": 0.03, "band": 0.004})


## ★500: a lotus opens at the mouth, six stars on a ring, a swan's wing on the frame.
static func _lotus(b: Dictionary, q: Dictionary) -> void:
	for row in 2:
		for k in 6:
			var a := TAU * (k + 0.5 * row) / 6.0
			var d := Vector3(0, cos(a), sin(a))
			S.petal(b, Vector3(0.49 - 0.02 * row, BARREL, 0) + d * 0.044, S.aim(Vector3(-0.9, 0, 0) + d * (0.45 + 0.35 * row), d + Vector3(0.5, 0, 0)), 0.1 - 0.006 * row, 0.06, q.stock if row == 0 else [q.panel[0], q.panel[1]], q.metal, {"cut": "petal", "rows": 3, "round": 0.2, "band": 0.005, "bend": -0.4})
	var hub := Vector3(0.36, BARREL, 0)
	var turn := Basis(Vector3.UP, PI * 0.5)
	K.arc(b, hub, turn, 0.112, 0.018, 0.008, 0.0, 360.0, q.metal, 24)
	for k in 6:
		var a := TAU * k / 6.0
		Wear._star(b, hub + turn * (Vector3(sin(a), cos(a), 0) * 0.112), turn, 0.034, 6, q.gem, null, 0.44, true)
	for k in 4:
		_leaves(b, Vector2(0.22 - 0.03 * k, BARREL + 0.07 - 0.01 * k), 0.036, Vector2(-1.0, 0.95 - 0.26 * k), 0.24, 0.24 - 0.024 * k, 0.07, q.plume, q.metal, "feather", {"sway": 0.035, "band": 0.0045})


## The Chatur: the thunder god's axe under the barrel, flames down its back, bolts abreast.
static func _axe(b: Dictionary, q: Dictionary) -> void:
	var pale := F.metal(Color("e6f4d0"))
	var edge := F.metal(Color("fffff0"))
	var hub := Vector3(0.38, BARREL - 0.012, 0)
	var path := []
	for k in 11:
		var a := deg_to_rad(lerpf(204.0, 336.0, k / 10.0))
		path.append(hub + Vector3(cos(a) * 0.17, sin(a) * 0.155, 0))
	Cuts.blade(b, path, Cuts.spread([0.1, 0.8, 1.0, 0.8, 0.1], 11, 0.058), Cuts.spread([0.0, 0.7, 1.0, 0.7, 0.0], 11, 0.042), 0.02, [pale, q.lit, pale], [edge])
	_sides(b, [Vector2(0.38, BARREL - 0.04), Vector2(0.38, BARREL - 0.1), Vector2(0.38, BARREL - 0.19)], 0.018, 0.12, "ogee", [q.metal, q.trim], q.trim, {"band": 0.007, "round": 0.16})
	_stones(b, Vector2(0.38, BARREL - 0.084), 0.034, Vector3(0.046, 0.056, 0.018), q.gem, q.trim, "drop")
	for k in 4:
		_leaves(b, Vector2(0.46 - 0.066 * k, BARREL + 0.036), 0.012, Vector2(-0.8, 1.0), 0.08, 0.13 + 0.012 * k, 0.076, [q.panel[0], q.panel[1]] if k % 2 == 0 else [q.metal, q.trim], q.metal if k % 2 == 0 else q.trim, "ogee", {"sway": 0.03})
	for side: float in [1.0, -1.0]:
		Drake.bolt(b, Vector3(0.18, BARREL + 0.05, side * 0.07), S.aim(Vector3(-1.0, 0.52, side * 0.3), Vector3(0, 0, side)), 0.27, q.metal, Color("c8ff4a"), 0.05)
	for k in 5:
		var a := TAU * k / 5.0
		var d := Vector3(0, cos(a), sin(a))
		S.petal(b, Vector3(0.53, BARREL, 0) + d * 0.052, S.aim(Vector3(-0.8, 0, 0) + d * 0.6, d + Vector3(0.6, 0, 0)), 0.082, 0.056, [q.metal, q.trim], q.trim, {"cut": "ogee", "rows": 3, "round": 0.22, "band": 0.005})
