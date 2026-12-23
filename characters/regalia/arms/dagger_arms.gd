extends RefCounted
## The assassin's twin knives, one in each hand: curved, engraved, a ring at the butt. A
## tracker's hooked knife (Lv.1-30), a fang with a wing guard (Lv.40-60), a lacquered one
## with a hooked back (Lv.70-90), the champion's with a crescent guard (Lv.100). The stars:
## ★50 the serpent's waving fang, ★100 a cluster of ice, ★150 a raven's quill, ★200 a blade
## rising from the moon. The sets: a toothed demon's blade alight with blood (★250), one out
## of a dragon's jaws (★300), rose crystal among clouds (★350), pearl between a moth's
## wings (★500) and the scythe of the king of the dead (Chatur). Grip at the origin, the
## blade up +Y, its cutting edge to +x, its face to +z (raw size, Arsenal holds it at 0.62).
const S := preload("res://characters/regalia/swift_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")
const Wear := preload("res://characters/regalia/assassin_regalia.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const ID := Basis.IDENTITY
const BACK := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))
const STEEL := Color("c4ccd6")


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Wear.dress(p, rank)
	var g := Cuts.grade(rank)
	q["g"] = g
	q["glow"] = Color(p.get("glow", p.get("gem", q.gem)), 1.0)
	if rank == Regalia.DRAGON:
		q.metal = F.metal(Color("e0a436"))
		q.trim = F.metal(Color("ffe6a4"))
		q.lace = q.metal
		q.gem = F.gem(Color("ffc83a"))
		q.scarf = [Color("2fc49a"), Color("12594c"), Color("0c3a34")]
		q.plate = [(q.metal as Color).lightened(0.18), q.metal, (q.metal as Color).darkened(0.12)]
	var look := _look(q, rank)
	_blade(b, q, look, rank)
	_hilt(b, q, rank)
	_guard(b, q, rank)


## What the blade is: heart (root to tip), edge, inlay (the engraved panel), vein (the light
## down its middle), and its outline: tall, wide, bend, back and front (widths root to tip).
static func _look(q: Dictionary, rank: int) -> Dictionary:
	var g: int = q.g
	var steel := F.metal(STEEL)
	var o := {"heart": [steel.darkened(0.25), steel], "edge": [F.metal(Color("f2f6fa"))], "inlay": [steel.darkened(0.45), steel.darkened(0.3)], "vein": null,
		"tall": 1.02 + 0.036 * g, "wide": 0.088 + 0.0085 * g, "bend": 0.1 + 0.014 * g, "wave": 0.0,
		"back": [0.9, 1.0, 1.05, 0.95, 0.8, 0.45, 0.0], "front": [0.8, 1.05, 1.25, 1.3, 1.1, 0.65, 0.0]}
	var hook := [0.9, 0.95, 1.05, 1.0, 1.0, 1.8, 0.6, 0.62, 0.4, 0.0]
	var t := rank - Regalia.PLAIN
	if t >= 0:
		if t >= 3:
			o.inlay = [q.lac[2], q.lac[1]] if t < 6 else [q.lac[1], q.scarf[1]]
			o.vein = q.metal
		if t >= 6:
			o.back = hook
			o.heart = [q.metal.darkened(0.3), q.metal] if t in [7, 9] else o.heart
			o.vein = Color(q.gem, 1.0)
		return o
	match rank:
		Regalia.STAR:
			o.merge({"heart": [F.metal(Color("1f7a62")), F.metal(Color("4fd0a0"))], "edge": [F.metal(Color("e6fff2"))], "inlay": [F.scale(Color("0f4a40")), F.scale(Color("1f8a70"))], "vein": q.metal, "wave": 0.042}, true)
		Regalia.STAR + 1:
			o.merge({"heart": [F.gem(Color("2f78c8")), F.gem(Color("9fe4ff"))], "edge": [Color("f4fdff")], "inlay": [Color("1f4a8a"), Color("6fc4f4")], "vein": Color("d8fbff"), "back": [0.9, 1.1, 0.8, 1.35, 0.8, 1.1, 0.5, 0.0], "front": [0.8, 1.05, 1.3, 1.0, 1.3, 0.8, 0.35, 0.0]}, true)
		Regalia.STAR + 2:
			o.merge({"heart": [F.metal(Color("e6eefa")), F.metal(Color("a8c4ec"))], "edge": [F.metal(Color("fff0c8"))], "inlay": [q.lac[2], q.lac[1]], "vein": q.metal, "back": [0.9, 0.7, 0.6, 0.6, 0.55, 0.35, 0.0]}, true)
		Regalia.STAR + 3:
			o.merge({"heart": [F.metal(Color("2a1a44")), F.metal(Color("6a3aa4"))], "edge": [F.metal(Color("f0c8ff"))], "inlay": [Color("170c26"), Color("38205c")], "vein": Color("e08aff"), "bend": 0.24, "back": hook}, true)
		Regalia.SET:
			o.merge({"heart": [F.metal(Color("1c1218")), F.metal(Color("3c2430"))], "edge": [Color("ff2c48"), Color("ff6a78")], "inlay": [Color("3a0610"), Color("8a0c20")], "vein": Color("ff4058"), "back": [0.9, 1.0, 1.7, 0.85, 1.85, 0.85, 1.75, 0.7, 1.1, 0.4, 0.0]}, true)
		Regalia.DRAGON:
			o.merge({"heart": [F.scale(Color("0f5a4c")), F.metal(Color("4fd8ac"))], "edge": [F.metal(Color("eafff6"))], "inlay": [F.scale(Color("0a3a34")), F.scale(Color("169070"))], "vein": Color("a8ffdc"), "back": [0.9, 1.3, 0.9, 1.4, 0.85, 1.2, 0.6, 0.3, 0.0]}, true)
		Regalia.SKY:
			o.merge({"heart": [F.gem(Color("ff9cc0")), F.gem(Color("fff0f6"))], "edge": [Color("ffffff")], "inlay": [Color("ff86b0"), Color("ffd4e4")], "vein": Color("ffffff"), "bend": 0.22}, true)
		Regalia.HEAVEN:
			o.merge({"heart": [F.pearl(Color("e8eefc")), F.pearl(Color("ffffff"))], "edge": [F.metal(Color("fff0c0"))], "inlay": [q.band, Color(q.scarf[1])], "vein": Color("bfe8ff"), "bend": 0.23}, true)
		Regalia.CHATUR:
			o.merge({"heart": [F.metal(Color("4a0c38")), F.metal(Color("c01e88"))], "edge": [F.metal(Color("ffd8f0"))], "inlay": [Color("30061f"), Color("8a1464")], "vein": Color("ff8ad4"), "bend": 0.34, "wide": 0.2, "back": [0.8, 0.95, 1.2, 0.9, 1.3, 0.8, 1.15, 0.5, 0.0]}, true)
	return o


static func _path(o: Dictionary, n: int) -> Array:
	var out := []
	for i in n:
		var u := float(i) / (n - 1)
		out.append(Vector3(-float(o.bend) * sin(u * PI * 0.92) + float(o.bend) * 1.05 * u * u + float(o.wave) * sin(u * TAU * 1.5) * (1.0 - 0.5 * u), 0.2 + float(o.tall) * u, 0))
	return out


static func _blade(b: Dictionary, q: Dictionary, o: Dictionary, rank: int) -> void:
	var g: int = q.g
	var n := 15 if g >= 4 else 12
	var path := _path(o, n)
	var wide: float = o.wide
	var thick := 0.034 + 0.002 * g
	Cuts.blade(b, path, Cuts.spread(o.back, n, wide * 0.85), Cuts.spread(o.front, n, wide), thick, o.heart, o.edge)
	# The engraved panel let into each face, bordered in metal, and the light down it.
	var left := Cuts.spread(o.back, n, wide * 0.85)
	var right := Cuts.spread(o.front, n, wide)
	if g >= 1:
		var m := int(n * 0.84)
		S.inlay(b, path.slice(0, m), left.slice(0, m), right.slice(0, m), thick, [0.6, 0.66, 0.62, 0.5, 0.0], o.inlay, q.metal if g >= 2 else null, 0.012)
	if o.vein is Color:
		var m := int(n * 0.8)
		S.inlay(b, path.slice(1, m), left.slice(1, m), right.slice(1, m), thick, [0.0, 0.14, 0.13, 0.09, 0.0], [o.vein], null, 0.0, 0.009, g >= 3 and rank not in [Regalia.STAR, Regalia.STAR + 2])
	if g >= 5:
		# Stones let into the panel.
		for k in 3:
			var i := 2 + 2 * k
			var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
			for side: float in [1.0, -1.0]:
				S.stone(b, (path[i] as Vector3) + Vector3(0, 0, side * thick * 1.42), S.aim(-along, Vector3(0, 0, side)), Vector3(0.05, 0.075, 0.018) * (1.1 - 0.16 * k) * (1.0 + 0.02 * g), q.gem, q.trim, "leaf")
	match rank:
		Regalia.STAR + 1:
			# Splinters about its root.
			for k in 4:
				var side := -1.0 if k % 2 == 0 else 1.0
				_twin(b, Vector3(side * 0.05, 0.24, 0), Vector3(side * (0.5 + 0.12 * k), 1.0, 0), 0.4 - 0.06 * k, 0.11, [Color("2f78c8"), Color("9fe4ff"), Color("f4fdff")], q.trim, "blade", {"round": 0.32})
		Regalia.STAR + 2:
			# The vane of the quill along its back.
			for k in 8:
				var u := 0.08 + 0.1 * k
				var at: Vector3 = path[clampi(roundi(u * (n - 1)), 0, n - 1)]
				_twin(b, at + Vector3(-0.03, 0, 0.0), Vector3(-0.78, 1.0 + 0.09 * k, 0), 0.34 - 0.02 * absf(k - 2.0), 0.105, Wear._plume(q), q.metal if k % 2 == 0 else q.trim, "feather", {"band": 0.008, "round": 0.12, "sway": 0.05})
		Regalia.SKY:
			for k in 3:
				_twin(b, path[3 + 3 * k] + Vector3(-0.06, 0, 0), Vector3(-0.7, 1.0, 0), 0.28 - 0.05 * k, 0.09, [Color("ff9cc0"), Color("ffffff")], q.trim, "blade", {"round": 0.3})
		Regalia.HEAVEN:
			for k in 3:
				_twin(b, path[2 + 3 * k] + Vector3(-0.07, 0, 0), Vector3(-0.9, 0.9, 0), 0.24 - 0.04 * k, 0.12, [q.lac[2], q.lac[0]], q.metal, "petal", {"round": 0.16})
		Regalia.CHATUR:
			# Flames down the scythe's back.
			for k in 5:
				_twin(b, path[1 + 2 * k] + Vector3(-0.1, 0, 0), Vector3(-1.0, 0.75, 0), 0.32 - 0.035 * k, 0.15, [q.lac[2], q.lac[0]] if k % 2 == 0 else q.plate, q.metal if k % 2 == 0 else q.trim, "ogee", {"round": 0.2, "sway": -0.06, "band": 0.014})


## A leaf of plate seen from both faces.
static func _twin(b: Dictionary, at: Vector3, dir: Vector3, long: float, wide: float, fill: Array, rim: Variant, cut: String, o := {}) -> void:
	var opts := {"cut": cut, "rows": 5, "band": 0.011}
	opts.merge(o, true)
	S.petal(b, at + Vector3(0, 0, 0.004), S.aim(dir), long, wide, fill, rim, opts)
	opts["sway"] = -float(opts.get("sway", 0.0))
	S.petal(b, at - Vector3(0, 0, 0.004), S.aim(dir, Vector3.FORWARD), long, wide, fill, rim, opts)


static func _both(b: Dictionary, at: Vector3, z: float, size: Vector3, color: Color, metal: Variant, shape: String) -> void:
	S.stone(b, at + Vector3(0, 0, z), ID, size, color, metal, shape)
	S.stone(b, at - Vector3(0, 0, z), BACK, size, color, metal, shape)


## The grip bound in cord, a ferrule at each end, the ring with its stone and a tassel.
static func _hilt(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var metal: Color = q.metal
	var trim: Color = q.trim
	var wrap: Color = q.hide if g < 2 else Color(q.scarf[1], 1.0).darkened(0.2)
	var low: Color = wrap.darkened(0.35)
	Tailor.turn(b, Vector3.ZERO, ID, [Vector2(0.05, 0.18), Vector2(0.066, 0.165), Vector2(0.066, 0.14), Vector2(0.05, 0.13), Vector2(0.056, 0.1), Vector2(0.044, 0.075), Vector2(0.056, 0.045), Vector2(0.044, 0.02), Vector2(0.056, -0.01), Vector2(0.044, -0.035), Vector2(0.056, -0.065), Vector2(0.044, -0.09), Vector2(0.054, -0.12), Vector2(0.066, -0.14), Vector2(0.066, -0.165), Vector2(0.04, -0.18)],
		[trim, metal, metal, metal.darkened(0.2), wrap, low, wrap, low, wrap, low, wrap, low, wrap, metal, metal.lightened(0.1), trim], 9)
	var hub := Vector3(0, -0.275, 0)
	var r := 0.086 + 0.0028 * g
	var ring := []
	for k in 13:
		var a := TAU * k / 12.0 + PI * 0.5
		ring.append(hub + Vector3(cos(a), sin(a), 0) * r)
	Cuts.blade(b, ring, Cuts.spread([1, 1], 13, 0.026), Cuts.spread([1, 1], 13, 0.026), 0.03, [trim], [metal.darkened(0.1)])
	if g >= 3:
		_both(b, hub, 0.0, Vector3(0.11, 0.11, 0.05), q.gem, null, "oval")
	if g >= 2:
		# A spur under the ring.
		_twin(b, hub + Vector3(0, -r, 0), Vector3(0.1, -1, 0), 0.12 + 0.006 * g, 0.08, q.plate, trim, "ogee", {"round": 0.3, "sway": 0.03})
	if g >= 4 and rank != Regalia.DRAGON:
		Couture.tassel(b, hub + Vector3(-r * 0.8, -r * 0.5, 0), Basis(Vector3.BACK, -0.25), 0.3, Color(q.scarf[0], 1.0), metal)


static func _guard(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var metal: Color = q.metal
	var trim: Color = q.trim
	var at := Vector3(0, 0.2, 0)
	var stone := Vector3(0.1 + 0.006 * g, 0.135 + 0.008 * g, 0.045)
	if g < 2:
		Tailor.turn(b, at, Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 0.55)), [Vector2(0.06, 0.035), Vector2(0.125, 0.014), Vector2(0.125, -0.014), Vector2(0.06, -0.035)], [trim, metal.lightened(0.1), metal, metal.darkened(0.2)], 10)
		if g == 1:
			_both(b, at, 0.05, Vector3(0.07, 0.09, 0.03), q.gem, metal, "drop")
		return
	match rank:
		Regalia.STAR:
			# The serpent's jaws: two fangs of ivory either side of the blade.
			for side: float in [-1.0, 1.0]:
				_twin(b, at, Vector3(side, 0.12, 0), 0.27, 0.15, [F.scale(Color("164a44")), F.scale(Color("2f9a7c"))], metal, "ogee", {"sway": side * 0.06})
				Tailor.horn(b, Tailor.curve([Vector3(side * 0.18, 0.2, 0), Vector3(side * 0.26, 0.27, 0), Vector3(side * 0.25, 0.4, 0), Vector3(side * 0.17, 0.5, 0)], 3), Cuts.spread([0.045, 0.042, 0.028, 0.0], 10, 1.0), [metal, trim, Color("fffaf0")], false, 7)
		Regalia.STAR + 1:
			for side: float in [-1.0, 1.0]:
				for k in 2:
					_twin(b, at, Vector3(side, 0.32 - 0.75 * k, 0), 0.3 - 0.08 * k, 0.12, [q.lac[2], q.lac[1], q.lac[0]], trim, "blade", {"round": 0.32})
		Regalia.STAR + 2:
			# The raven's head bites the root of the blade.
			for side: float in [-1.0, 1.0]:
				for k in 3:
					_twin(b, at + Vector3(0, -0.02 * k, 0), Vector3(side, 0.5 - 0.55 * k, 0), 0.32 - 0.05 * k, 0.105, Wear._plume(q) if k != 1 else q.plate, metal if k != 1 else trim, "feather", {"sway": side * 0.05, "round": 0.14})
			Cuts.hawk(b, Vector3(0.06, 0.25, 0), Basis(Vector3.UP, PI * 0.5), 0.12, Color("23407e"), metal, Color("9fe4ff"), 0)
		Regalia.STAR + 3:
			_moon(b, q, 0.27, 0.115, q.plate, trim)
			_moon(b, q, 0.225, 0.034, [q.lac[0], Color(q.gem, 1.0)], null)
			for side: float in [-1.0, 1.0]:
				_twin(b, at, Vector3(side, -0.35, 0), 0.24, 0.12, q.lac, metal, "ogee", {"sway": side * 0.06})
		Regalia.SET:
			# A demon's brow: horns forward, one eye.
			for side: float in [-1.0, 1.0]:
				_twin(b, at, Vector3(side, -0.25, 0), 0.3, 0.17, q.lac, q.lace, "blade", {"sway": side * 0.08, "round": 0.24})
				Tailor.horn(b, Tailor.curve([Vector3(side * 0.08, 0.2, 0), Vector3(side * 0.25, 0.24, 0), Vector3(side * 0.33, 0.38, 0), Vector3(side * 0.27, 0.56, 0)], 3), Cuts.spread([0.06, 0.052, 0.034, 0.0], 10, 1.0), [q.lac[2], q.lac[1], Color("b81430"), Color("ff5060")], false, 7)
			stone *= Vector3(1.25, 0.85, 1.0)
		Regalia.DRAGON:
			_drake(b, q)
			return
		Regalia.SKY:
			for side: float in [-1.0, 1.0]:
				for face: float in [1.0, -1.0]:
					var turn := ID if face > 0.0 else BACK
					S.cloud(b, at + Vector3(side * 0.13, -0.01, face * 0.012), turn, 0.115, [Color("ffc8da"), Color.WHITE], metal, side * face, 0.0, 10)
					S.cloud(b, at + Vector3(side * 0.25, 0.05, face * 0.004), turn, 0.08, [Color("dfe8ff"), Color.WHITE], metal, side * face, 0.0, 9)
			_moon(b, q, 0.21, 0.05, [Color("ffe6b0"), F.metal(Color("ffd884"))], trim, 80.0)
		Regalia.HEAVEN:
			# The moth's four wings.
			for side: float in [-1.0, 1.0]:
				_twin(b, at, Vector3(side, 0.62, 0), 0.4, 0.24, [q.lac[2], q.lac[1], q.lac[0]], metal, "petal", {"sway": side * 0.04, "round": 0.1, "band": 0.014, "vein": trim, "rib": 0.05})
				_twin(b, at + Vector3(0, -0.03, 0), Vector3(side, -0.55, 0), 0.27, 0.16, [q.vest, q.lac[0]], metal, "petal", {"round": 0.1, "band": 0.012})
				_both(b, at + Vector3(side * 0.225, 0.14, 0), 0.02, Vector3(0.075, 0.075, 0.02), q.gem, metal, "oval")
		Regalia.CHATUR:
			for side: float in [-1.0, 1.0]:
				for k in 3:
					_twin(b, at + Vector3(0, -0.02 * k, 0), Vector3(side, 0.75 - 0.7 * k, 0), 0.36 - 0.05 * k, 0.16, [q.lac[2], q.lac[1], q.lac[0]] if k != 1 else q.plate, metal if k != 1 else trim, "ogee", {"sway": side * 0.09, "round": 0.2, "band": 0.014})
			for face: float in [1.0, -1.0]:
				Wear._skull(b, at + Vector3(0, 0.02, face * 0.085), ID if face > 0.0 else BACK, 0.11, q)
			return
		_:
			var t := rank - Regalia.PLAIN
			for side: float in [-1.0, 1.0]:
				_twin(b, at, Vector3(side, 0.28, 0), 0.27 + 0.01 * t, 0.125, q.plate, trim, "ogee", {"sway": side * 0.07, "round": 0.26})
				if t >= 6:
					_twin(b, at + Vector3(0, -0.03, 0), Vector3(side, -0.45, 0), 0.2, 0.1, q.lac, metal, "blade", {"sway": side * 0.03})
			if t == 9:
				_moon(b, q, 0.2, 0.06, q.plate, trim, 76.0)
	_both(b, at, 0.052, stone, q.gem, trim, "drop" if rank != Regalia.STAR + 1 else "leaf")


## A crescent about the blade's root, its horns up, seen from both faces.
static func _moon(b: Dictionary, _q: Dictionary, r: float, wide: float, fill: Array, rim: Variant, open := 50.0) -> void:
	Wear._crescent(b, Vector3(0, 0.27, 0), ID, r, wide, fill, rim, open, true)


## ★300: the blade comes out of a dragon's jaws; its body winds down the grip and holds
## the pearl of the butt in its tail.
static func _drake(b: Dictionary, q: Dictionary) -> void:
	var skin := [F.scale(Color("52d8ac")), F.scale(Color("16a47c")), F.scale(Color("0f8a66"))]
	var body := []
	for i in 22:
		var u := i / 21.0
		var a := u * TAU * 2.4 + 0.6
		body.append(Vector3(cos(a) * (0.078 - 0.012 * u), lerpf(0.19, -0.2, u), sin(a) * (0.078 - 0.012 * u)))
	Tailor.horn(b, body, Cuts.spread([0.05, 0.046, 0.036, 0.012], 22, 1.0), [skin[1], skin[2]], false, 7)
	# Seen from the side: the brow to the blade's back, the jaw to its edge.
	var look := Vector3(-0.1, 1.0, 0).normalized()
	var up := Vector3(-1, -0.1, 0).normalized()
	Drake.dragon(b, Vector3(-0.02, 0.21, 0), Basis(up.cross(look), up, look), 0.32, {"hide": F.scale(Color("eab43e")), "horn": F.metal(Color("ffd873")), "gem": Color("ff5a3a"), "fin": Color("8ff2cc")}, 1)
	for side: float in [-1.0, 1.0]:
		for k in 2:
			_twin(b, Vector3(side * 0.04, 0.19 - 0.05 * k, 0), Vector3(side, 0.45 - 0.7 * k, 0), 0.32 - 0.07 * k, 0.13, [Color("1fae88"), Color("a4fadc")] if k == 0 else q.plate, q.metal if k == 0 else q.trim, "ogee", {"sway": side * 0.08})
