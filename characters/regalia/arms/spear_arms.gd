extends RefCounted
## The lancer's spears: a boar spear, a winged partisan with its pennon, the officer's
## partisan between dragon's wings, the champion's blade in a dragon's jaws. Then one head a
## star: the wyvern's leaf between its webbed wings, the frost serpent's trident, the sun
## dragon breathing a royal blade, the night's great glaive with the moon in its hook; the
## Thunder Dragon's forged bolt, a jade dragon wound up the shaft to its pearl, the cloud
## dragon's feather, heaven's pearl in a halo of scales and Indra's vajra, whose claws close
## over the lightning. Arsenal's grip frame: the hand at the origin, +Y to the point, the
## flat to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const F := preload("res://characters/regalia/fort_kit.gd")
const R := preload("res://characters/regalia/lancer_regalia.gd")
const Swords := preload("res://characters/regalia/arms/sword_arms.gd")


static func draws(_rank: int) -> bool:
	return true


## The dragon's own colours for the spear: the jade of every dragon weapon, gold, and the
## class's teal light.
static func dragon_dress(p: Dictionary) -> Dictionary:
	var q := R.dress(p, Regalia.SET)
	q.g = 16
	q.bolt = false
	q.plate = GearFinish.metal(Color("12705a"))
	q.low = GearFinish.metal(Color("0c4a40"))
	q.trim = GearFinish.metal(Color("e0a038"))
	q.scale = GearFinish.scale(Color("1a8a6a"))
	q.tail = GearFinish.satin(Color("e0961e"))
	q.shade = GearFinish.satin(Color("a8401a"))
	q.hide = GearFinish.scale(Color("1a8a6a"))
	q.belly = GearFinish.metal(Color("e9b44a"))
	q.horn = GearFinish.metal(Color("f0bc4c"))
	q.fin = GearFinish.feather(Color("0e6a58"))
	q.tip = GearFinish.feather(Color("8df2cf"))
	q.web = GearFinish.satin(Color("2fb48c"))
	q.jewel = GearFinish.gem(p.get("pearl", Color("ffd84a")))
	q.gem = Color("8dffdc")
	return q


## The steel: [edge, flat, fuller's inlay, light].
static func _steel(q: Dictionary) -> Array:
	var m := func(a: String, c: String, d: Color, light: String) -> Array: return [GearFinish.metal(Color(a)), GearFinish.metal(Color(c)), d, Color(light)]
	var low: Color = q.low
	match int(q.g):
		0: return m.call("a9b0ba", "7d858f", GearFinish.metal(Color("666e78")), "ffffff")
		1: return m.call("b2bac5", "86909c", GearFinish.metal(Color("6b7480")), "ffffff")
		2: return m.call("bcc6d2", "8d99a8", GearFinish.metal(Color("8e6a3a")), "ffffff")
		3: return m.call("c4ceda", "93a1b2", GearFinish.metal(Color("9a7038")), "ffffff")
		4: return m.call("ccd6e2", "8f9fb4", low, "3ae0e0")
		5: return m.call("d0dae6", "8fa8b8", low, "3ae0e0")
		6: return m.call("c8d8f4", "6f8cc8", low, "6fd0ff")
		7: return m.call("d8dee6", "98a4b2", low, "4af0dc")
		8: return m.call("e08a4a", "24485a", low, "ffa23a")
		9: return m.call("e2e8ef", "9caabc", low, "ffd84a")
		10: return m.call("ffe39a", "1c7c5c", GearFinish.metal(Color("0c4a38")), "6dffc4")
		11: return [GearFinish.gem(Color("c8f2ff")), GearFinish.gem(Color("48a8e8")), low, Color("8df0ff")]
		12: return m.call("f0c25a", "2f5fb8", GearFinish.metal(Color("b83a1a")), "ffd060")
		13: return m.call("d8a044", "3c2a78", GearFinish.metal(Color("1c1238")), "f29cff")
		15: return m.call("ffd848", "2f58c8", GearFinish.metal(Color("142258")), "fff27a")
		16: return m.call("c8f2dc", "1d8a6c", low, "8dffdc")
		17: return m.call("e4f2fc", "4a9cd8", GearFinish.metal(Color("1c5a94")), "8ff8e4")
		18: return [GearFinish.metal(Color("efc772")), GearFinish.pearl(Color("fbf6ee")), low, Color("5cf2c2")]
		19: return m.call("f0c060", "2a62e8", GearFinish.metal(Color("0e1c60")), "d8f2ff")
	return m.call("e2e8ef", "9caabc", low, "ffd84a")


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q: Dictionary = dragon_dress(p) if rank == Regalia.DRAGON else R.dress(p, rank)
	var g: int = q.g
	var steel := _steel(q)
	# A long shaft: held across the body, it carries the head clear of the face.
	var y0: float = K.step(g, [[0, 1.36], [2, 1.46], [4, 1.62], [7, 1.72], [9, 1.9], [11, 1.94], [12, 1.98], [15, 2.0], [16, 1.96], [17, 2.0]])
	var tip: float = y0 + K.step(g, [[0, 0.46], [2, 0.54], [4, 0.66], [6, 0.72], [9, 0.84], [10, 0.86], [11, 0.92], [13, 0.96], [15, 0.98], [16, 0.92], [17, 0.98], [18, 1.0], [19, 1.04]])
	var wide: float = K.step(g, [[0, 0.085], [2, 0.1], [4, 0.122], [7, 0.135], [9, 0.155], [10, 0.18], [11, 0.12], [12, 0.18], [13, 0.2], [15, 0.17], [16, 0.16], [17, 0.18], [18, 0.19], [19, 0.15]])
	var style: String = {10: "leaf", 11: "crystal", 13: "glaive", 15: "bolt", 17: "feather", 18: "lotus", 19: "vajra"}.get(g, "plain" if g < 4 else ("partisan" if g < 9 else "royal"))
	var thick := 0.042 + 0.0012 * g
	var edge: Color = steel[0]
	var flat: Color = steel[1]
	var inlay: Color = steel[2]
	_shaft(b, q, g, y0)
	# In a dragon's jaws the blade begins at his teeth, on a narrow tang.
	var bite: float = {9: 0.27, 12: 0.28, 13: 0.26, 15: 0.29, 16: 0.31, 17: 0.29}.get(g, 0.0)
	var rows := _profile(style, y0 + 0.02 if bite == 0.0 else y0 + bite * 0.62, tip, wide, thick)
	if bite > 0.0:
		rows.push_front([y0, float(rows[0][1]) * 0.5, float(rows[0][2]) * 0.5, thick])
	if g < 4:
		P.blade(b, Vector3.ZERO, Basis.IDENTITY, rows, [[0.0, 1.0, inlay], [0.14, 0.8, inlay], [0.14, 0.86, flat.lightened(0.08)], [0.7, 0.5, flat], [0.7, 0.56, edge], [1.0, 0.0, edge.lightened(0.1)]])
	else:
		# A sunk fuller of enamel between two gold beads, the hollow flat, the honed edge.
		P.blade(b, Vector3.ZERO, Basis.IDENTITY, rows, [[0.0, 0.55, inlay], [0.26, 0.55, inlay.darkened(0.12)], [0.26, 1.0, q.trim], [0.36, 1.02, (q.trim as Color).lightened(0.12)], [0.36, 0.84, flat.darkened(0.1)], [0.68, 0.62, flat.lightened(0.06)], [0.68, 0.66, edge], [1.0, 0.0, edge.lightened(0.16)]])
		Swords._inlay(b, {"trim": q.trim, "gem": q.jewel}, mini(g, 8), rows, thick, steel[3])
	_head(b, q, g, steel, y0, bite)
	if g >= 2:
		_pennon(b, q, g, y0)


## Rows for P.blade: the cut of each style, from [param y0] to the point at [param y1].
static func _profile(style: String, y0: float, y1: float, wide: float, thick: float) -> Array:
	var rows := []
	# [height, half width] or, for the one-sided cuts, [height, left, right].
	var keys: Array = {
		"plain": [[0.0, 0.34], [0.12, 0.78], [0.3, 1.0], [0.6, 0.76], [0.86, 0.34], [1.0, 0.0]],
		"partisan": [[0.0, 0.4], [0.08, 0.7], [0.2, 0.66], [0.34, 0.98], [0.44, 1.0], [0.66, 0.74], [0.86, 0.36], [1.0, 0.0]],
		"royal": [[0.0, 0.42], [0.1, 0.74], [0.2, 0.62], [0.34, 0.94], [0.46, 1.0], [0.62, 0.8], [0.8, 0.56], [0.92, 0.28], [1.0, 0.0]],
		"leaf": [[0.0, 0.36], [0.1, 0.6], [0.2, 0.52], [0.36, 0.92], [0.48, 1.0], [0.62, 0.88], [0.78, 0.56], [0.9, 0.28], [1.0, 0.0]],
		"crystal": [[0.0, 0.6], [0.12, 1.0], [0.3, 0.82], [0.36, 1.06], [0.58, 0.8], [0.64, 1.0], [0.84, 0.6], [1.0, 0.0]],
		"feather": [[0.0, 0.42], [0.14, 0.8], [0.32, 1.0], [0.34, 0.86], [0.52, 0.94], [0.54, 0.78], [0.72, 0.78], [0.74, 0.62], [0.88, 0.36], [1.0, 0.0]],
		"lotus": [[0.0, 0.5], [0.1, 0.92], [0.2, 0.62], [0.32, 0.72], [0.46, 1.0], [0.58, 0.94], [0.74, 0.6], [0.88, 0.3], [1.0, 0.0]],
		"vajra": [[0.0, 0.5], [0.12, 0.84], [0.26, 0.72], [0.44, 1.0], [0.62, 0.8], [0.82, 0.44], [1.0, 0.0]],
		"glaive": [[0.0, -0.4, 0.46], [0.07, -0.86, 0.6], [0.14, -1.24, 0.56], [0.17, -0.66, 0.5], [0.24, -0.42, 0.52], [0.38, -0.4, 0.8], [0.54, -0.5, 1.02], [0.7, -0.72, 0.96], [0.84, -0.98, 0.5], [0.93, -1.18, -0.2], [1.0, -1.4, -1.36]],
		"bolt": [[0.0, -0.4, 0.4], [0.1, -0.86, 0.7], [0.3, -0.36, 1.16], [0.38, -1.12, 0.6], [0.58, -0.42, 1.0], [0.65, -0.94, 0.42], [0.82, -0.3, 0.6], [0.87, -0.5, 0.24], [1.0, 0.08, 0.08]]}[style]
	for k in keys:
		var u: float = k[0]
		var left: float = -float(k[1]) if k.size() == 2 else float(k[1])
		var right: float = float(k[1]) if k.size() == 2 else float(k[2])
		rows.append([lerpf(y0, y1, u), left * wide, right * wide, thick * (1.0 - 0.72 * u * u)])
	return rows


## Shaft, wound grip, rings and the butt.
static func _shaft(b: Dictionary, q: Dictionary, g: int, y0: float) -> void:
	var trim: Color = q.trim
	var wood := Color("7c4f2e")
	if g >= 4:
		wood = GearFinish.metal({9: Color("1b4a58"), 10: Color("14553f"), 11: Color("2a6eae"), 12: Color("1c3a86"), 13: Color("2a1c58"), 15: Color("18285e"), 16: Color("5c1e16"), 17: Color("dfeaf2"), 18: Color("f2ead8"), 19: Color("16307e")}.get(g, Color("245060")))
	if g == 18:
		wood = GearFinish.pearl(wood)
	var r := 0.032 + 0.0004 * g
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(r * 0.92, y0), Vector2(r, 0.6), Vector2(r, 0.24)], [wood.lightened(0.1), wood, wood.lightened(0.06)], 7)
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, [Vector2(r, -0.24), Vector2(r, -0.6)], [wood.lightened(0.06), wood.darkened(0.12)], 7)
	# The grip, wound in the pennon's colour.
	var wind: Color = R.LEATHER if g < 4 else GearFinish.tag((q.tail as Color).darkened(0.1) if g not in [11, 17, 18] else q.shade, GearFinish.CLOTH)
	var pts := []
	var ramp := []
	for k in 6:
		pts.append(Vector2(r * 1.32, 0.23 - 0.08 * k))
		pts.append(Vector2(r * 1.1, 0.19 - 0.08 * k))
		ramp.append_array([wind.lightened(0.1), wind.darkened(0.2)])
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, pts, ramp, 7)
	var metal: Color = trim if g >= 2 else GearFinish.metal(Color("767e88"))
	for y in ([0.25, -0.25] if g < 7 else [0.25, -0.25, 1.24, -0.5]):
		Tailor.turn(b, Vector3(0, y, 0), Basis.IDENTITY, [Vector2(r * 1.05, 0.03), Vector2(r * 1.55, 0.012), Vector2(r * 1.55, -0.012), Vector2(r * 1.05, -0.03)], [metal.lightened(0.15), metal, metal.lightened(0.1), metal.darkened(0.2)], 8)
	# The butt: an iron shoe, a spike, a stone in a dragon's claws.
	var foot := 0.05 + 0.0014 * g
	if g < 9:
		Tailor.turn(b, Vector3(0, -0.6, 0), Basis.IDENTITY, [Vector2(r * 1.1, 0.03), Vector2(foot, 0.0), Vector2(foot * 0.8, -0.05), Vector2(0.001, -0.12 - 0.012 * g)], [metal, metal.lightened(0.15), metal, metal.lightened(0.3)], 8)
		return
	Tailor.turn(b, Vector3(0, -0.6, 0), Basis.IDENTITY, [Vector2(r * 1.1, 0.05), Vector2(foot * 1.05, 0.02), Vector2(foot * 1.05, -0.01), Vector2(foot * 0.7, -0.03)], [metal, metal.lightened(0.15), metal, metal.darkened(0.15)], 8)
	Tailor.turn(b, Vector3(0, -0.68, 0), Basis.IDENTITY, [Vector2(0.03, 0.06), Vector2(foot * 0.86, 0.02), Vector2(foot * 0.8, -0.03), Vector2(0.0, -0.12)], [(q.jewel as Color).lightened(0.2), q.jewel, (q.jewel as Color).darkened(0.1), (q.jewel as Color).darkened(0.25)], 7)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		var out := Vector3(sin(a), 0, cos(a))
		P.tress(b, Vector3(0, -0.6, 0) + out * foot * 0.7, (out * 0.62 - Vector3.UP).normalized(), (out + Vector3.UP * 0.5).normalized(), 0.19, 0.056, metal, metal.lightened(0.2), 0.0, -0.5, {"rows": 3})


## The pennon and its tassel: on the side that hangs down when the spear is carried across
## the body.
static func _pennon(b: Dictionary, q: Dictionary, g: int, y0: float) -> void:
	var trim: Color = q.trim
	var tail: Color = q.tail
	var shade: Color = q.shade
	var y := y0 - (0.2 if g != 16 else 0.24)
	Tailor.turn(b, Vector3(0, y, 0), Basis.IDENTITY, [Vector2(0.04, 0.045), Vector2(0.06, 0.02), Vector2(0.06, -0.02), Vector2(0.04, -0.045)], [trim, trim.lightened(0.14), trim, trim.darkened(0.2)], 8)
	var long: float = K.step(g, [[2, 0.36], [4, 0.46], [7, 0.52], [9, 0.58], [12, 0.62], [15, 0.64], [16, 0.56], [17, 0.64]])
	var wide: float = K.step(g, [[2, 0.09], [4, 0.13], [9, 0.16]])
	var ramp := [tail, tail, tail.lerp(shade, 0.6), shade]
	var cut: Dictionary = {"cut": "swallow" if g not in [14, 15, 18] else ("points" if g == 15 else "petal"), "points": 2.0 if g == 15 else 1.0}
	var o := {"folds": 1.0, "deep": 0.012, "back": 0.0, "band": 0.014, "line": false, "cols": 4, "rows": 4, "sway": 0.12, "lining": shade.lerp(tail, 0.4)}
	o.merge(cut)
	P.cloth(b, Vector3(0.035, y + 0.02, 0.012), Basis(Vector3.BACK, 0.56), long, 0.07, wide, ramp, trim if g >= 4 else tail.darkened(0.3), o)
	if g >= 4:
		var second: Color = q.coat if g != 16 else q.low
		o["rows"] = 3
		P.cloth(b, Vector3(0.02, y, -0.014), Basis(Vector3.BACK, 0.2), long * 0.72, 0.06, wide * 0.8, [second, (second as Color).lightened(0.08)], trim, o)
	if g >= 7:
		# Horsehair under the head, all round.
		var hair := GearFinish.feather({9: tail, 11: q.web, 12: Color("e05a20"), 13: Color("8a2ca0"), 15: Color("f0c02c"), 16: Color("e0861e"), 17: Color("f4faff"), 18: Color("2fae8c"), 19: Color("9cc8ff")}.get(g, tail))
		for k in 6:
			var a := TAU * k / 6.0
			var out := Vector3(sin(a), 0, cos(a))
			P.tress(b, Vector3(0, y + 0.03, 0) + out * 0.045, (out * 0.5 - Vector3.UP).normalized(), (out + Vector3.UP * 0.3).normalized(), 0.22 + 0.04 * float(k % 2), 0.08, hair, hair.lightened(0.2), 0.12, -0.24, {"rows": 3, "taper": 0.55})


## What holds the blade.
static func _head(b: Dictionary, q: Dictionary, g: int, steel: Array, y0: float, bite: float) -> void:
	var trim: Color = q.trim
	var metal: Color = trim if g >= 2 else GearFinish.metal(Color("767e88"))
	# The socket.
	Tailor.turn(b, Vector3(0, y0, 0), Basis.IDENTITY, [Vector2(0.026, 0.12), Vector2(0.048, 0.06), Vector2(0.056, 0.0), Vector2(0.044, -0.08), Vector2(0.056, -0.1), Vector2(0.04, -0.14)], [metal.lightened(0.14), metal, metal.lightened(0.1), metal.darkened(0.12), metal, metal.darkened(0.2)], 8)
	if g < 2:
		if g == 1:
			K.blade(b, Vector3(0, y0 + 0.02, 0), Basis(Vector3.BACK, PI * 0.5), [[-0.17, -0.004, 0.004, 0.004], [-0.1, -0.03, 0.03, 0.02], [0.1, -0.03, 0.03, 0.02], [0.17, -0.004, 0.004, 0.004]], metal.lightened(0.2), metal, metal, false)
		return
	# Leaves of metal, feather or flame to either side, on both faces.
	var fan := func(n: int, from: float, to: float, long: float, less: float, width: float, root: Color, end: Color, curl: float, o: Dictionary, x := 0.03, y := -0.02) -> void:
		for side in [-1.0, 1.0]:
			for k in n:
				var u := float(k) / maxi(n - 1, 1)
				var a := deg_to_rad(lerpf(from, to, u))
				for face in [1.0, -1.0]:
					P.tress(b, Vector3(side * (x + 0.02 * u), y0 + y - 0.03 * u, 0.012 * face), Vector3(side * sin(a), cos(a), 0), Vector3(0, 0, face), long - less * u, width, root, end, curl * side * face, 0.06, o)
	# Skin stretched between bones, a wing to either side.
	var wings := func(degs: Array, longs: Array, o: Dictionary, y := -0.02) -> void:
		for side in [-1.0, 1.0]:
			var ribs := []
			for k in degs.size():
				var a := deg_to_rad(float(degs[k]))
				ribs.append([Vector3(side * sin(a), cos(a), 0), longs[k]])
			D.web(b, Vector3(side * 0.035, y0 + y, 0), Vector3(0, 0, 1), ribs, q.web, trim, q.horn, o)
	# The crescent: two horns of steel curving up beside the blade.
	var horns := func(reach: float, rise: float, r: float, tone: Color, y := -0.02) -> void:
		for side in [-1.0, 1.0]:
			D.horn(b, [Vector3(side * 0.03, y0 + y, 0), Vector3(side * reach * 0.72, y0 + y + 0.02, 0), Vector3(side * reach, y0 + y + rise * 0.45, 0), Vector3(side * reach * 0.8, y0 + y + rise, 0)], r, tone, 0, 3, 6)
	var badge := func(s: float, y := 0.03) -> void:
		for face in [0.0, PI]:
			var turned := Basis(Vector3.UP, face)
			P.framed(b, P.on(turned * Vector3(0, y0 + y, 0.044), turned), K.outline([Vector2(0, 0.13), Vector2(0.06, 0.07), Vector2(0.086, 0.0), Vector2(0.056, -0.066), Vector2(0, -0.11)]), 0.018, 0.02, trim, q.low, Vector2.ZERO, 0.5)
			D.mark(b, turned * Vector3(0, y0 + y, 0.074), turned, s, trim.lightened(0.1), q.gem)
	var stone := func(y: float, size: Vector3, shape := "drop", z := 0.05) -> void:
		for face in [0.0, PI]:
			var turned := Basis(Vector3.UP, face)
			P.stone(b, P.on(turned * Vector3(0, y0 + y, z), turned), Vector2.ZERO, size, q.jewel, trim, shape)
	match g:
		2, 3:
			horns.call(0.16, 0.16, 0.036, metal)
			stone.call(0.0, Vector3(0.03, 0.04, 0.04))
		4, 5, 6:
			horns.call(0.21, 0.27, 0.044, metal)
			fan.call(1, 74.0, 74.0, 0.3, 0.0, 0.12, q.plate, q.plate, -0.4, {"rim": trim, "edge": 0.24, "rows": 3, "crease": 0.2}, 0.03, -0.05)
			badge.call(0.062)
		7, 8:
			wings.call([26.0, 58.0, 92.0], [0.42, 0.38, 0.28], {"r": 0.014, "sag": 0.24, "claw": 0.12})
			horns.call(0.17, 0.26, 0.036, metal, 0.02)
			badge.call(0.066)
		9:
			_dragon(b, q, y0, bite, 1)
			wings.call([34.0, 64.0, 96.0], [0.46, 0.42, 0.3], {"r": 0.015, "sag": 0.24, "claw": 0.12}, -0.1)
		10:
			# The wyvern's wings opened behind the leaf.
			wings.call([22.0, 50.0, 78.0, 106.0], [0.6, 0.6, 0.5, 0.34], {"r": 0.018, "sag": 0.26, "claw": 0.12})
			fan.call(2, 26.0, 70.0, 0.34, 0.08, 0.13, q.plate, q.plate, -0.3, {"rim": trim, "edge": 0.22, "rows": 3, "crease": 0.2}, 0.03, 0.0)
			stone.call(0.02, Vector3(0.06, 0.084, 0.08))
		11:
			# A trident of ice, sails between its points.
			wings.call([14.0, 36.0, 62.0, 90.0], [0.62, 0.56, 0.42, 0.3], {"r": 0.012, "sag": 0.16, "claw": 0.1})
			for side in [-1.0, 1.0]:
				var rows := _profile("crystal", 0.0, 0.6, 0.066, 0.05)
				P.blade(b, Vector3(side * 0.27, y0 + 0.14, 0), Basis(Vector3.BACK, -side * 0.1), rows, [[0.0, 0.6, q.low], [0.3, 1.0, trim], [0.3, 0.8, steel[1]], [1.0, 0.0, steel[0]]])
				D.horn(b, [Vector3(side * 0.03, y0 - 0.02, 0), Vector3(side * 0.16, y0 - 0.02, 0), Vector3(side * 0.25, y0 + 0.06, 0), Vector3(side * 0.275, y0 + 0.2, 0)], 0.034, trim, 0, 2, 6)
			stone.call(0.0, Vector3(0.07, 0.09, 0.09), "kite")
		12:
			# The sun dragon breathes the blade; his fire streams back.
			for k in 9:
				var a := deg_to_rad(-104.0 + 26.0 * k)
				var big := k % 2 == 0
				# (shorter towards the hands: carried across him, they pass his face)
				var back := lerpf(1.0, 0.36, smoothstep(30.0, 80.0, absf(rad_to_deg(a))))
				for face in [1.0, -1.0]:
					P.tress(b, Vector3(sin(a) * 0.05, y0 + 0.02 + cos(a) * 0.05, 0.004 * face), Vector3(sin(a), cos(a), 0), Vector3(0, 0, face), (0.4 if big else 0.28) * back, 0.13 if big else 0.1, q.fin if big else trim, q.tip if big else trim.lightened(0.15), 0.0, 0.0, {"rows": 3, "rim": trim if big else null, "edge": 0.2, "taper": 0.95})
			_dragon(b, q, y0, bite, 1)
		13:
			# The moon hangs in the glaive's hook, the bat's wing behind.
			wings.call([34.0, 66.0, 100.0], [0.52, 0.48, 0.36], {"r": 0.018, "sag": 0.34, "claw": 0.16}, -0.06)
			for face in [0.0, PI]:
				var turn := Basis(Vector3.UP, face)
				K.arc(b, Vector3(-0.2, y0 + 0.42, 0) + turn.z * 0.012, turn, 0.13, 0.04, 0.02, -180.0, 180.0, trim, 16)
				K.arc(b, Vector3(-0.2, y0 + 0.42, 0) + turn.z * 0.02, turn, 0.092, 0.022, 0.012, -180.0, 180.0, steel[3], 14, false, true)
				P.stone(b, P.on(Vector3(-0.2, y0 + 0.42, 0) + turn.z * 0.008, turn), Vector2.ZERO, Vector3(0.066, 0.066, 0.044), q.jewel)
			_dragon(b, q, y0, bite, 1)
		15:
			# Bolts leap from the socket; two more keep pace with the blade.
			for side in [-1.0, 1.0]:
				for k in 2:
					var a := deg_to_rad(36.0 + 46.0 * k)
					D.strike(b, Vector3(side * 0.06, y0 - 0.03 * k, 0), Vector3(side * sin(a), cos(a), 0), Vector3(0, 0, 1), 0.52 - 0.1 * k, trim, q.gem, 0.05)
			_dragon(b, q, y0, bite, 1, true)
		16: _coil(b, q, y0)
		17:
			fan.call(4, 26.0, 92.0, 0.6, 0.34, 0.16, GearFinish.feather(Color("8fc8ee")), GearFinish.feather(Color.WHITE), -0.3, {"rim": trim, "edge": 0.15, "taper": 0.58, "crease": 0.18, "rows": 3}, 0.03, -0.06)
			_dragon(b, q, y0, bite, 2)
			for face in [0.0, PI]:
				var turn := Basis(Vector3.UP, face)
				F.cloud(b, P.on(Vector3(0.12, y0 - 0.2, 0) + turn.z * 0.05, turn), 0.15, Color("f2f8fd"), Color("9fd0ec"), 1.0 if face == 0.0 else -1.0)
			fan.call(3, 40.0, 104.0, 0.36, 0.08, 0.13, q.low, (q.low as Color).lightened(0.12), -0.3, {"rim": trim, "edge": 0.2, "taper": 0.6, "rows": 3}, 0.03, -0.05)
		18:
			K.arc(b, Vector3(0, y0 + 0.2, 0), Basis.IDENTITY, 0.36, 0.05, 0.026, -180.0, 180.0, trim, 26)
			K.arc(b, Vector3(0, y0 + 0.2, 0), Basis.IDENTITY, 0.31, 0.022, 0.018, -180.0, 180.0, q.gem, 24, false, true)
			for k in 12:
				var a := TAU * (k + 0.5) / 12.0
				var low := k % 2 == 0
				for face in [1.0, -1.0]:
					P.tress(b, Vector3(sin(a) * 0.37, y0 + 0.2 + cos(a) * 0.37, 0), Vector3(sin(a), cos(a), 0), Vector3(0, 0, face), 0.13 if low else 0.17, 0.11, q.low if low else q.plate, q.low if low else q.plate, 0.0, 0.0, {"rows": 2, "rim": trim, "edge": 0.22, "taper": 0.8})
			fan.call(3, 26.0, 96.0, 0.34, 0.08, 0.13, q.plate, q.plate, -0.2, {"rim": trim, "edge": 0.18, "taper": 0.7, "crease": 0.18, "rows": 3}, 0.03, 0.0)
			stone.call(0.02, Vector3(0.066, 0.084, 0.09), "drop")
		19: _vajra(b, q, steel, y0)


## How a head sits on the socket: nose up the blade, crown to -x, and deeper through skull
## and jaw than a head seen from the front, for a spear shows it from the side.
const PROFILE := Basis(Vector3(0, 0, -1.12), Vector3(-1.32, 0, 0), Vector3(0, 1, 0))


## A dragon in profile over the socket, the blade out of his jaws: his crown to -x, the side
## that rides uppermost when the spear is carried.
static func _dragon(b: Dictionary, q: Dictionary, y0: float, s: float, grand: int, lit := false) -> void:
	var look := {"hide": q.hide if int(q.g) != 13 else q.plate, "belly": q.belly, "horn": q.horn, "fin": q.fin, "tip": q.tip, "gem": GearFinish.tag(q.gem, GearFinish.CLOTH)}
	P.dragon(b, Vector3(0.0, y0 - 0.1, 0), PROFILE, s, look, {"grand": grand, "jaw": 0.62, "glow": lit})


## The jade dragon: wound up the shaft from the hands to the head, his jaws at the blade's
## root, a pearl in the claws under him.
static func _coil(b: Dictionary, q: Dictionary, y0: float) -> void:
	var wound := P.winding(Vector3(0, 0.62, 0), Vector3(0, y0 - 0.12, 0), 0.115, 0.115, 3.75, 44, 0.4, func(u: float) -> float: return 0.72 + 0.36 * sin(PI * clampf(u * 0.9, 0.0, 1.0)))
	P.serpent(b, wound[0], wound[1], func(u: float) -> float: return 0.012 + 0.05 * pow(sin(PI * clampf(0.04 + u * 0.7, 0.0, 1.0)), 0.7), q.hide, q.belly, q.fin, q.tip, 2)
	var look := {"hide": q.hide, "belly": q.belly, "horn": q.horn, "fin": q.fin, "tip": q.tip, "gem": Color("ffd84a")}
	var neck: Vector3 = (wound[0] as Array)[-1]
	P.dragon(b, Vector3(0.0, y0 - 0.1, neck.z * 0.4), PROFILE, 0.28, look, {"grand": 1, "glow": true, "jaw": 0.62})
	# His fins open behind him; under his chin the claws hold the pearl.
	for side in [-1.0, 1.0]:
		for k in 3:
			var a := deg_to_rad(28.0 + 36.0 * k)
			for face in [1.0, -1.0]:
				P.tress(b, Vector3(side * 0.05, y0 - 0.02 * k, 0.01 * face), Vector3(side * sin(a), cos(a), 0), Vector3(0, 0, face), [0.44, 0.24, 0.13][k], 0.15, q.low, q.plate, -0.3 * side * face, 0.0, {"rim": q.trim, "edge": 0.2, "taper": 1.0, "rows": 3})
	var pearl := Vector3(0.2, y0 - 0.12, 0)
	Tailor.turn(b, pearl, Basis.IDENTITY, [Vector2(0.0, 0.078), Vector2(0.056, 0.055), Vector2(0.078, 0.0), Vector2(0.056, -0.055), Vector2(0.0, -0.078)], [(q.jewel as Color).lightened(0.3), (q.jewel as Color).lightened(0.12), q.jewel, (q.jewel as Color).darkened(0.1), (q.jewel as Color).darkened(0.2)], 8)
	for k in 3:
		var a := TAU * k / 3.0 + 0.5
		D.horn(b, [Vector3(0.05, y0 - 0.22, 0), pearl + Vector3(0.02, -0.1, 0) + Vector3(cos(a), 0, sin(a)) * 0.04, pearl + Vector3(0.06, -0.02, 0) + Vector3(cos(a) * 0.4, 0.3, sin(a)) * 0.085], 0.026, q.trim, 0, 2, 5)


## Indra's vajra: great claws of gold closing over the blade and the lightning beside it, a
## second set below closing on the shaft.
static func _vajra(b: Dictionary, q: Dictionary, steel: Array, y0: float) -> void:
	var trim: Color = q.trim
	Tailor.turn(b, Vector3(0, y0 - 0.04, 0), Basis.IDENTITY, [Vector2(0.05, 0.16), Vector2(0.1, 0.12), Vector2(0.096, 0.09), Vector2(0.15, 0.04), Vector2(0.15, -0.04), Vector2(0.096, -0.09), Vector2(0.1, -0.12), Vector2(0.05, -0.16)], [trim, trim.lightened(0.15), trim.darkened(0.1), q.plate, q.plate, trim.darkened(0.1), trim.lightened(0.15), trim.darkened(0.2)], 12)
	for part in [[1.0, y0 + 0.04, 0.86, 0.33], [-1.0, y0 - 0.12, 0.42, 0.2]]:
		var up: float = part[0]
		var h: float = part[2]
		var r: float = part[3]
		var foot: float = part[1]
		# Two broad blades of claws in the flat, a slim one before and behind.
		for side in [-1.0, 1.0]:
			var path := Tailor.curve([Vector3(side * 0.07, foot, 0), Vector3(side * r * 0.9, foot + up * h * 0.16, 0), Vector3(side * r, foot + up * h * 0.5, 0), Vector3(side * r * 0.62, foot + up * h * 0.84, 0), Vector3(side * r * 0.16, foot + up * h, 0)], 2)
			for face in [1.0, -1.0]:
				P.lock(b, path, r * 0.46, Vector3(0, 0, face), trim, trim.lightened(0.2), {"start": 0.6, "rim": trim.lightened(0.25), "edge": 0.2})
			# A barb outside each claw.
			for face in [1.0, -1.0]:
				P.tress(b, Vector3(side * r * 0.92, foot + up * h * 0.36, 0), Vector3(side * 0.8, up * 0.6, 0).normalized(), Vector3(0, 0, face), h * 0.24, 0.09, q.plate, q.plate, 0.34 * side * face * up, 0.0, {"rows": 3, "rim": trim, "edge": 0.24})
	for side in [-1.0, 1.0]:
		D.strike(b, Vector3(side * 0.19, y0 + 0.14, 0), Vector3(side * 0.08, 1, 0), Vector3(0, 0, 1), 0.42, trim, q.gem, 0.05)
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		P.stone(b, P.on(turn * Vector3(0, y0 - 0.04, 0.142), turn), Vector2.ZERO, Vector3(0.076, 0.076, 0.07), q.jewel, trim)
		# A lotus of blades opens at the blade's root.
		for k in 3:
			for side in ([1.0] if k == 0 else [-1.0, 1.0]):
				var a: float = deg_to_rad(36.0 * k) * side
				P.tress(b, turn * Vector3(sin(a) * 0.04, y0 + 0.08, 0.03), turn * Vector3(sin(a), cos(a), 0), turn.z, 0.26 - 0.03 * k, 0.12, q.plate if k % 2 == 0 else trim, q.plate if k % 2 == 0 else trim, 0.0, 0.16, {"rows": 3, "rim": trim, "edge": 0.22, "crease": 0.2})
