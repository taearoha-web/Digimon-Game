extends RefCounted
## The warrior's swords: a squire's iron blade, the knight's sword with a red fuller, the
## champion's broad blade out of a lion's jaws. Then one sword a star: a leaf of the dawn
## wood, a cut of blue crystal, the winged king's, the eclipse with the moon in its blade;
## the Flame Sovereign's flamberge, a dragon coiled up a jade edge, the sky's feather,
## heaven's pearl under a sun and the Infernal Sovereign's burning greatsword. Arsenal's
## grip frame: the hand at the origin, +Y to the point, the flat to +Z.
const K := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const W := preload("res://characters/regalia/warrior_regalia.gd")


static func draws(_rank: int) -> bool:
	return true


## The dragon's own colours for a warrior's arms: jade, gold and the class's fire.
static func dragon_dress(p: Dictionary) -> Dictionary:
	var q := W.dress(p, Regalia.SET)
	q.g = 16
	q.fire = false
	q.plate = GearFinish.metal(Color("12705a"))
	q.trim = GearFinish.metal(Color("e6a636"))
	q.enamel = GearFinish.metal(Color("0c4a40"))
	q.cape = GearFinish.satin(Color("a3141c"))
	q["hide"] = GearFinish.scale(Color("1a8a6a"))
	q["belly"] = GearFinish.metal(Color("e9b44a"))
	q["horn"] = GearFinish.metal(Color("f0bc4c"))
	q["fin"] = GearFinish.feather(Color("0e6a58"))
	q.tip = GearFinish.feather(Color("8df2cf"))
	q.gem = GearFinish.gem(p.get("pearl", Color("ff7a2a")))
	q["eye"] = p.get("eye", Color("ff9a3a"))
	return q


## The steel: [edge, flat, fuller's inlay, light].
static func _steel(q: Dictionary) -> Array:
	var m := func(a: String, c: String, d: Color, light: String) -> Array: return [GearFinish.metal(Color(a)), GearFinish.metal(Color(c)), d, Color(light)]
	match int(q.g):
		0: return m.call("a9b0ba", "7d858f", GearFinish.metal(Color("666e78")), "ffffff")
		1: return m.call("b2bac5", "86909c", GearFinish.metal(Color("6b7480")), "ffffff")
		2: return m.call("bcc6d2", "8d99a8", GearFinish.metal(Color("8e6a3a")), "ffffff")
		3: return m.call("c4ceda", "93a1b2", GearFinish.metal(Color("9a7038")), "ffffff")
		4: return m.call("ccd6e2", "8f9fb4", q.enamel, "ff5a4a")
		5: return m.call("cfd4ee", "8c8fc0", q.enamel, "ff6a5a")
		6: return m.call("c8d8f4", "6f8cc8", q.enamel, "ff6a5a")
		7: return m.call("d8dee6", "98a4b2", q.enamel, "ff7a5a")
		8: return m.call("e08a4a", "6a2c26", q.enamel, "ff8a3a")
		9: return m.call("e2e8ef", "9caabc", q.enamel, "ffb63a")
		10: return m.call("ffe39a", "1c7c5c", q.dark, "6dffc4")
		11: return [GearFinish.gem(Color("bff0ff")), GearFinish.gem(Color("3f9ce8")), q.enamel, Color("8df0ff")]
		12: return m.call("f0c25a", "2f5fb8", q.enamel, "7fe0ff")
		13: return m.call("e0a23c", "33224a", q.dark, "e58bff")
		15: return m.call("ff9a34", "5c1a16", q.dark, "ffb52e")
		16: return m.call("c8f2dc", "1d8a6c", q.enamel, "8dffdc")
		17: return m.call("f0f6fc", "8fbce8", q.enamel, "7feaff")
		18: return [GearFinish.metal(Color("efc772")), GearFinish.pearl(Color("fbf6ee")), q.enamel, Color("5cf2c2")]
		19: return m.call("f6b83c", "a80f22", q.dark, "ffe28a")
	return m.call("e2e8ef", "9caabc", q.enamel, "ffb63a")


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q: Dictionary = dragon_dress(p) if rank == Regalia.DRAGON else W.dress(p, rank)
	var g: int = q.g
	var steel := _steel(q)
	var wide: float = K.step(g, [[0, 0.1], [1, 0.112], [2, 0.122], [4, 0.142], [7, 0.16], [9, 0.185], [10, 0.21], [11, 0.2], [12, 0.215], [13, 0.23], [14, 0.2], [15, 0.225], [16, 0.19], [17, 0.225], [18, 0.225], [19, 0.27]])
	var tip: float = K.step(g, [[0, 1.45], [1, 1.6], [2, 1.72], [4, 1.86], [6, 1.96], [8, 2.02], [9, 2.14], [10, 2.2], [11, 2.26], [12, 2.32], [13, 2.38], [15, 2.42], [16, 2.3], [17, 2.44], [18, 2.46], [19, 2.56]])
	var style: String = {10: "leaf", 11: "crystal", 13: "eclipse", 15: "flame", 17: "feather", 18: "lotus", 19: "flame"}.get(g, "straight" if g < 4 else ("knight" if g < 9 else "royal"))
	var thick := 0.044 + 0.0014 * g
	var edge: Color = steel[0]
	var flat: Color = steel[1]
	var inlay: Color = steel[2]
	var rows := _profile(style, 0.24, tip, wide, thick)
	if g < 4:
		P.blade(b, Vector3.ZERO, Basis.IDENTITY, rows, [[0.0, 0.62, inlay], [0.2, 0.62, inlay], [0.26, 1.0, flat.lightened(0.1)], [0.7, 0.62, flat], [0.7, 0.62, edge], [1.0, 0.0, edge.lightened(0.1)]])
	else:
		# A sunk fuller of enamel between two gold beads, the hollow flat, the honed edge.
		P.blade(b, Vector3.ZERO, Basis.IDENTITY, rows, [[0.0, 0.55, inlay], [0.26, 0.55, inlay.darkened(0.12)], [0.26, 1.0, q.trim], [0.36, 1.02, (q.trim as Color).lightened(0.12)], [0.36, 0.84, flat.darkened(0.1)], [0.68, 0.62, flat.lightened(0.06)], [0.68, 0.66, edge], [1.0, 0.0, edge.lightened(0.16)]])
		_inlay(b, q, g, rows, thick, steel[3])
	_hilt(b, q, g)
	_guard(b, q, g, wide)
	match g:
		11:
			# Shards grown along the blade's root.
			for side in [-1.0, 1.0]:
				for k in 3:
					W._shard(b, Vector3(side * (0.16 + 0.03 * k), 0.36 - 0.05 * k, 0), Vector3(side * (0.34 + 0.34 * k), 1.0, 0), 0.44 - 0.08 * k, 0.058 - 0.008 * k, q.gem, q.trim)
		13: _eclipse(b, q, steel)
		16: _coil(b, q)
		18: _sun(b, q)
		19: _burn(b, q, wide, tip)
	if g in [13, 15, 17, 18]:
		_floating(b, q, g, wide, steel)


## Rows for P.blade: the cut of each style, from [param y0] to the point at [param y1].
static func _profile(style: String, y0: float, y1: float, wide: float, thick: float) -> Array:
	var rows := []
	var keys: Array = {
		"straight": [[0.0, 1.0], [0.45, 0.94], [0.84, 0.86], [0.93, 0.52], [1.0, 0.0]],
		"knight": [[0.0, 0.94], [0.1, 0.88], [0.5, 0.86], [0.76, 0.94], [0.88, 0.66], [0.95, 0.34], [1.0, 0.0]],
		"royal": [[0.0, 0.72], [0.09, 0.8], [0.2, 0.7], [0.36, 0.74], [0.56, 0.9], [0.7, 1.0], [0.79, 0.94], [0.88, 0.62], [0.95, 0.3], [1.0, 0.0]],
		"leaf": [[0.0, 0.6], [0.1, 0.66], [0.22, 0.6], [0.36, 0.72], [0.52, 0.95], [0.64, 1.0], [0.76, 0.86], [0.88, 0.52], [0.95, 0.25], [1.0, 0.0]],
		"crystal": [[0.0, 0.7], [0.14, 0.92], [0.3, 0.78], [0.36, 0.98], [0.56, 0.84], [0.62, 1.0], [0.8, 0.8], [0.92, 0.42], [1.0, 0.0]],
		"eclipse": [[0.0, 0.62], [0.08, 0.98], [0.15, 1.12], [0.24, 1.08], [0.32, 0.7], [0.44, 0.7], [0.6, 0.88], [0.7, 1.0], [0.8, 0.86], [0.9, 0.5], [1.0, 0.0]],
		"feather": [[0.0, 0.62], [0.12, 0.78], [0.24, 0.94], [0.245, 0.8], [0.44, 0.96], [0.445, 0.82], [0.64, 0.98], [0.645, 0.86], [0.8, 0.86], [0.91, 0.5], [1.0, 0.0]],
		"lotus": [[0.0, 0.7], [0.08, 0.96], [0.18, 0.72], [0.34, 0.68], [0.52, 0.84], [0.68, 1.0], [0.78, 0.96], [0.88, 0.62], [0.95, 0.3], [1.0, 0.0]]}.get(style, [])
	if style == "flame":
		for i in 15:
			var u := i / 14.0
			var w := (0.94 + 0.1 * cos(u * PI * 4.6)) * (1.0 if u < 0.72 else pow(maxf(0.0, 1.0 - (u - 0.72) / 0.28), 0.8))
			keys.append([u, w, 0.2 * sin(u * PI * 4.6) * (1.0 - 0.4 * u)])
	for k in keys:
		var off: float = wide * float(k[2]) if k.size() > 2 else 0.0
		var u: float = k[0]
		rows.append([lerpf(y0, y1, u), off - wide * float(k[1]), off + wide * float(k[1]), thick * (1.0 - 0.72 * u * u)])
	return rows


## What lies in the fuller, on both faces: a lit core, gold scrollwork climbing it, stones.
static func _inlay(b: Dictionary, q: Dictionary, g: int, rows: Array, thick: float, light: Color) -> void:
	var at := func(u: float) -> Array:
		var y := lerpf(rows[0][0], rows[-1][0], u)
		for i in rows.size() - 1:
			if y <= float(rows[i + 1][0]):
				var t := inverse_lerp(rows[i][0], rows[i + 1][0], y)
				return [y, (lerpf(rows[i][1], rows[i + 1][1], t) + lerpf(rows[i][2], rows[i + 1][2], t)) * 0.5, (lerpf(rows[i][2], rows[i + 1][2], t) - lerpf(rows[i][1], rows[i + 1][1], t)) * 0.5, lerpf(rows[i][3], rows[i + 1][3], t)]
		return [y, 0.0, 0.0, 0.0]
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		var flip := 1.0 if face == 0.0 else -1.0
		var ground := P.on(Vector3.ZERO, turn)
		if g >= 6:
			# The light runs up the last part of the fuller, the scrollwork fills the rest.
			var from := 0.3 if g < 9 else 0.5
			var line := []
			var tint := []
			for k in 6:
				var r: Array = at.call(lerpf(from, 0.94, k / 5.0))
				var w: float = float(r[2]) * 0.13 * sin(PI * clampf(0.12 + 0.88 * k / 5.0, 0.0, 1.0))
				var z: float = float(r[3]) * 0.6 + 0.002
				line.append([turn * Vector3(float(r[1]) * flip - w, r[0], z), turn * Vector3(float(r[1]) * flip + w, r[0], z)])
				tint.append([light, light.lightened(0.3)])
			K.grid(b, line, tint, turn.z, true)
		if g >= 9:
			for k in 3:
				var r: Array = at.call(0.14 + 0.115 * k)
				var side := (1.0 if k % 2 == 0 else -1.0)
				var w: float = float(r[2])
				var x: float = float(r[1]) * flip
				P.scroll(b, ground, [Vector2(x - side * w * 0.12, float(r[0]) - 0.13), Vector2(x + side * w * 0.16, float(r[0]) - 0.02), Vector2(x + side * w * 0.02, float(r[0]) + 0.1), Vector2(x - side * w * 0.14, float(r[0]) + 0.04), Vector2(x - side * w * 0.02, float(r[0]) - 0.02)], 0.026, thick * 0.56, (q.trim as Color).lightened(0.1), 2)
			var r: Array = at.call(0.47)
			P.stone(b, ground, Vector2(float(r[1]) * flip, r[0]), Vector3(0.036, 0.056, 0.05), q.gem, q.trim, "kite" if g == 11 else "drop")
		elif g >= 4:
			var r: Array = at.call(0.24)
			P.stone(b, ground, Vector2(0, r[0]), Vector3(0.026, 0.05, 0.05), q.gem, q.trim, "drop")


## The bound grip, the pommel and its tassel.
static func _hilt(b: Dictionary, q: Dictionary, g: int) -> void:
	var trim: Color = q.trim
	var metal: Color = trim if g >= 2 else GearFinish.metal(Color("767e88"))
	var wrap: Color = W.LEATHER if g < 4 else (q.wine as Color).lightened(0.12)
	if g == 16:
		wrap = q.cape
	var pts := [Vector2(0.052, 0.2), Vector2(0.056, 0.17), Vector2(0.044, 0.16)]
	var ramp := [metal.lightened(0.1), metal, metal.darkened(0.1)]
	for k in 4:
		pts.append_array([Vector2(0.047, 0.13 - 0.078 * k), Vector2(0.039, 0.1 - 0.078 * k)])
		ramp.append_array([wrap.lightened(0.1), wrap.darkened(0.2)])
	Tailor.turn(b, Vector3.ZERO, Basis.IDENTITY, pts, ramp, 8)
	var knob := 0.056 + 0.0018 * g
	if g < 9:
		Tailor.turn(b, Vector3(0, -0.2, 0), Basis.IDENTITY, [Vector2(0.04, 0.05), Vector2(knob * 1.06, 0.025), Vector2(knob * 1.18, 0.0), Vector2(knob * 0.95, -0.045), Vector2(0.0, -0.075)], [metal.lightened(0.1), metal, metal.lightened(0.15), metal.darkened(0.05), metal.darkened(0.2)], 9)
	else:
		# A crowned pommel: a gem held in gold claws.
		Tailor.turn(b, Vector3(0, -0.17, 0), Basis.IDENTITY, [Vector2(0.044, 0.03), Vector2(0.07, 0.01), Vector2(0.074, -0.01), Vector2(0.05, -0.03)], [trim.lightened(0.1), trim, trim.lightened(0.14), trim.darkened(0.2)], 8)
		Tailor.turn(b, Vector3(0, -0.25, 0), Basis.IDENTITY, [Vector2(0.03, 0.06), Vector2(knob * 0.94, 0.02), Vector2(knob * 0.94, -0.02), Vector2(0.0, -0.08)], [(q.gem as Color).lightened(0.2), q.gem, (q.gem as Color).darkened(0.1), (q.gem as Color).darkened(0.3)], 7)
		for k in 4:
			var a := TAU * (k + 0.5) / 4.0
			var out := Vector3(sin(a), 0, cos(a))
			P.tress(b, Vector3(0, -0.18, 0) + out * 0.05, (out * 0.75 - Vector3.UP).normalized(), (out + Vector3.UP * 0.6).normalized(), 0.16, 0.05, trim, trim.lightened(0.15), 0.0, -0.5, {"rows": 3})
	if g >= 4 and g < 9:
		for face in [0.0, PI]:
			P.stone(b, P.on(Basis(Vector3.UP, face) * Vector3(0, -0.2, knob * 0.94), Basis(Vector3.UP, face)), Vector2.ZERO, Vector3(0.026, 0.028, 0.026), q.gem, metal, "square")
	if g >= 7:
		# A tassel of the mane's hair.
		var end := -0.27 if g < 9 else -0.33
		var hair: Color = GearFinish.feather(q.cape)
		var foot: Color = hair.lightened(0.12)
		if g == 11:
			hair = q.mane; foot = q.tip
		elif g == 18:
			hair = GearFinish.feather(Color(q.enamel)); foot = q.tip
		elif g == 15:
			hair = q.mane; foot = q.tip
		Tailor.turn(b, Vector3(0, end, 0), Basis.IDENTITY, [Vector2(0.012, 0.03), Vector2(0.034, 0.01), Vector2(0.036, -0.02), Vector2(0.024, -0.03)], [trim, trim.lightened(0.15), trim, trim.darkened(0.2)], 6)
		for k in 5:
			var a := TAU * k / 5.0
			var out := Vector3(sin(a), 0, cos(a))
			P.tress(b, Vector3(0, end - 0.02, 0) + out * 0.014, (out * 0.2 - Vector3.UP).normalized(), out, 0.1 + 0.03 * float(k % 2), 0.055, hair, foot, 0.1, 0.12, {"rows": 3, "taper": 0.5})


## The guard: a bar, curved quillons, then a lion with something of its own on each side of
## him: leaves, crystal, wings, a corona, flames, the dragon's claws, clouds, lotus petals.
static func _guard(b: Dictionary, q: Dictionary, g: int, wide: float) -> void:
	var trim: Color = q.trim
	var metal: Color = trim if g >= 2 else GearFinish.metal(Color("767e88"))
	if g < 2:
		StarGearArt._part(b, MeshKit.box(), metal, Vector3(0, 0.235, 0), Vector3(0.42 + 0.06 * g, 0.05, 0.085))
		for side in [-1.0, 1.0]:
			StarGearArt._part(b, MeshKit.box(), metal.lightened(0.08), Vector3(side * (0.21 + 0.03 * g), 0.235, 0), Vector3(0.05, 0.085, 0.1))
		return
	var reach: float = K.step(g, [[2, 0.26], [4, 0.3], [7, 0.34], [9, 0.37], [10, 0.34], [12, 0.36], [19, 0.46]])
	var rise: float = K.step(g, [[2, 0.03], [4, 0.09], [7, 0.15], [9, 0.18], [19, 0.3]])
	if g < 10 or g in [14, 19]:
		for side in [-1.0, 1.0]:
			var path := Tailor.curve([Vector3(0, 0.24, 0), Vector3(side * reach * 0.45, 0.215, 0), Vector3(side * reach * 0.86, 0.24 + rise * 0.3, 0), Vector3(side * reach, 0.24 + rise, 0)], 2 if g < 9 else 3)
			var radii := []
			for k in path.size():
				var u := float(k) / (path.size() - 1)
				radii.append(lerpf(0.05, 0.034, u) if g < 7 else (0.06 * (1.0 - 0.95 * pow(u, 1.8)) + 0.004))
			Tailor.horn(b, path, radii, [metal.darkened(0.1), metal, metal.lightened(0.2)] if g != 19 else [GearFinish.metal(Color("2a0810")), GearFinish.metal(Color("8a1020")), trim], false, 6)
			if g < 7:
				for f in [0.0, PI]:
					K.boss(b, Vector3(side * reach, 0.24 + rise, 0.02 if f == 0.0 else -0.02), Basis(Vector3.UP, f), 0.05, 0.034, metal.lightened(0.08), 6)
	var fan := func(n: int, from: float, to: float, long: float, less: float, width: float, tones: Array, o: Dictionary, x := 0.1, y := 0.24) -> void:
		for side in [-1.0, 1.0]:
			for k in n:
				var u := float(k) / maxi(n - 1, 1)
				var a := deg_to_rad(lerpf(from, to, u))
				for face in [1.0, -1.0]:
					P.tress(b, Vector3(side * (x + 0.05 * u), y - 0.02 * u, 0.012 * face), Vector3(side * sin(a), cos(a), 0), Vector3(0, 0, face), long - less * u, width, tones[0], tones[1], -0.24 * side * face, 0.1, o)
	match g:
		10: fan.call(3, 34.0, 100.0, 0.52, 0.14, 0.17, [q.enamel, (q.enamel as Color).lightened(0.12)], {"rim": trim, "edge": 0.2, "crease": 0.2, "rows": 4})
		12:
			fan.call(4, 26.0, 104.0, 0.66, 0.22, 0.16, [trim.darkened(0.06), trim.lightened(0.2)], {"taper": 0.6, "crease": 0.2, "rows": 3})
			fan.call(3, 40.0, 100.0, 0.36, 0.08, 0.14, [q.enamel, (q.enamel as Color).lightened(0.1)], {"rim": trim, "edge": 0.22, "taper": 0.6, "rows": 3})
		13: fan.call(4, 42.0, 128.0, 0.5, 0.16, 0.14, [q.plate, (q.plate as Color).lightened(0.12)], {"rim": trim, "edge": 0.26, "taper": 1.0, "rows": 3})
		15: fan.call(4, 26.0, 108.0, 0.62, 0.2, 0.18, [q.plate, q.mane], {"rim": trim, "edge": 0.22, "taper": 1.15, "rows": 4})
		17:
			fan.call(4, 22.0, 104.0, 0.76, 0.26, 0.17, [GearFinish.feather(Color("8fc8ee")), GearFinish.feather(Color.WHITE)], {"rim": trim, "edge": 0.15, "taper": 0.58, "crease": 0.18, "rows": 3})
			fan.call(3, 36.0, 100.0, 0.4, 0.1, 0.15, [q.enamel, (q.enamel as Color).lightened(0.2)], {"rim": trim, "edge": 0.2, "taper": 0.6, "rows": 3})
		18: fan.call(4, 24.0, 116.0, 0.5, 0.12, 0.2, [q.plate, q.plate], {"rim": trim, "edge": 0.18, "taper": 0.7, "crease": 0.18, "rows": 3})
		19: fan.call(4, 24.0, 92.0, 0.6, 0.18, 0.18, [q.plate, q.mane], {"rim": trim, "edge": 0.2, "taper": 1.15, "rows": 4})
	if g == 16:
		return
	if g >= 9:
		var s: float = K.step(g, [[9, 0.155], [11, 0.16], [12, 0.175], [13, 0.18], [15, 0.185], [19, 0.215]])
		P.lion(b, Vector3(0, 0.25, 0.05), Basis.IDENTITY, s, q, {"mane": 1 if g < 12 else 2, "long": 0.95, "roar": g in [13, 15, 19], "glow": g == 19, "lite": g < 12, "sweep": 0.4})
		P.lion(b, Vector3(0, 0.25, -0.05), Basis(Vector3.UP, PI), s, q, {"mane": 1, "long": 0.95, "roar": g in [13, 15, 19], "lite": true, "sweep": 0.4})
	else:
		for face in [0.0, PI]:
			var turned := Basis(Vector3.UP, face)
			var ground := P.on(turned * Vector3(0, 0.24, 0.046), turned)
			P.framed(b, ground, K.outline([Vector2(0, 0.13), Vector2(0.075, 0.075), Vector2(0.1, 0.0), Vector2(0.07, -0.07), Vector2(0, -0.1)], 1 if g >= 4 else 0), 0.022, 0.02, metal, q.enamel if g >= 4 else metal.darkened(0.1), Vector2(0, 0.0), 0.5)
			if g >= 4:
				W.mark(b, turned * Vector3(0, 0.25, 0.078), turned, 0.064, metal.lightened(0.15))


## The eclipse: the moon's dark disc in the root of the blade, a lit ring round it.
static func _eclipse(b: Dictionary, q: Dictionary, steel: Array) -> void:
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		K.arc(b, turn * Vector3(0, 0.62, 0.052), turn, 0.17, 0.05, 0.022, -180.0, 180.0, q.trim, 18)
		K.arc(b, turn * Vector3(0, 0.62, 0.068), turn, 0.115, 0.026, 0.012, -180.0, 180.0, steel[3], 14, false, true)
		P.stone(b, P.on(turn * Vector3(0, 0.62, 0.056), turn), Vector2.ZERO, Vector3(0.09, 0.09, 0.05), q.gem)


## A jade dragon winding up the blade, his head over the flat, a pearl in his claws.
static func _coil(b: Dictionary, q: Dictionary) -> void:
	var wound := P.winding(Vector3(0, 0.34, 0), Vector3(0, 1.5, 0), 0.25, 0.115, 2.25, 30, 0.6, func(u: float) -> float: return 0.8 + 0.3 * sin(PI * u))
	P.serpent(b, wound[0], wound[1], func(u: float) -> float: return 0.012 + 0.062 * pow(sin(PI * clampf(0.04 + u * 0.72, 0.0, 1.0)), 0.7), q.hide, q.belly, q.fin, q.tip, 2)
	var look := {"hide": q.hide, "belly": q.belly, "horn": q.horn, "fin": q.fin, "tip": q.tip, "gem": q.eye}
	var neck: Vector3 = (wound[0] as Array)[-1]
	# In profile over the flat, looking to the point.
	var nose := Vector3(-0.3, 1.0, 0.16).normalized()
	var up := Vector3(1.0, 0.3, 0.55)
	up = (up - nose * nose.dot(up)).normalized()
	P.dragon(b, neck + nose * 0.14 + Vector3(0, 0, 0.03), Basis(up.cross(nose), up, nose), 0.24, look, {"grand": 2, "glow": true})
	# His tail curls into the guard, his claws hold the pearl at the hilt.
	for s in [-1.0, 1.0]:
		for face in [1.0, -1.0]:
			for k in 3:
				var a := deg_to_rad(30.0 + 38.0 * k)
				P.tress(b, Vector3(s * (0.1 + 0.03 * k), 0.26 - 0.03 * k, 0.012 * face), Vector3(s * sin(a), cos(a), 0), Vector3(0, 0, face), 0.44 - 0.07 * k, 0.16, q.fin, q.tip, -0.3 * s * face, 0.1, {"rim": q.trim, "edge": 0.2, "taper": 1.0, "rows": 3})
	for face in [0.0, PI]:
		var turn := Basis(Vector3.UP, face)
		P.stone(b, P.on(turn * Vector3(0, 0.26, 0.05), turn), Vector2.ZERO, Vector3(0.085, 0.085, 0.09), q.gem, q.trim)
		for k in 5:
			var a := deg_to_rad(-120.0 + 60.0 * k)
			var out := turn * Vector3(sin(a), cos(a), 0)
			P.tress(b, turn * Vector3(0, 0.26, 0.05) + out * 0.13, (turn.z * 0.8 - out * 0.75).normalized(), (out + turn.z).normalized(), 0.13, 0.06, q.trim, (q.trim as Color).lightened(0.25), 0.0, -0.2, {"rows": 2})


## Heaven's sun behind the lion: two rings and pearl petals.
static func _sun(b: Dictionary, q: Dictionary) -> void:
	K.arc(b, Vector3(0, 0.26, 0), Basis.IDENTITY, 0.4, 0.05, 0.024, -180.0, 180.0, q.trim, 24)
	K.arc(b, Vector3(0, 0.26, 0), Basis.IDENTITY, 0.345, 0.024, 0.018, -180.0, 180.0, q.gem, 24)
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		for face in [1.0, -1.0]:
			P.tress(b, Vector3(sin(a) * 0.41, 0.26 + cos(a) * 0.41, 0), Vector3(sin(a), cos(a), 0), Vector3(0, 0, face), 0.15, 0.12, q.plate, q.plate, 0.0, 0.0, {"rows": 2, "rim": q.trim, "edge": 0.22, "taper": 0.8})


## The Infernal Sovereign's blade burns: tongues of fire leap off both edges.
static func _burn(b: Dictionary, q: Dictionary, wide: float, tip: float) -> void:
	for side in [-1.0, 1.0]:
		for k in 6:
			var u := 0.2 + 0.11 * k
			var y := lerpf(0.24, tip, u)
			var x: float = wide * (0.2 * sin(u * PI * 4.6) * (1.0 - 0.4 * u) + side * (0.82 if u < 0.72 else 0.6))
			var burn := k % 2 == 0
			for face in [1.0, -1.0]:
				P.tress(b, Vector3(x, y, 0.004 * face), Vector3(side * 0.5, 1.0, 0).normalized(), Vector3(0, 0, face), 0.4 - 0.026 * k, 0.17, q.mane if burn else q.cape, q.tip if burn else q.mane, -0.34 * side * face, 0.0, {"rows": 3, "taper": 1.2, "glow": burn, "rim": null if burn else q.trim, "edge": 0.18})


## Small blades keeping pace beside the great swords.
static func _floating(b: Dictionary, q: Dictionary, g: int, wide: float, steel: Array) -> void:
	var n: int = K.step(g, [[13, 1], [15, 2], [17, 1], [18, 2]])
	for side in [-1.0, 1.0]:
		for k in n:
			var long := 0.42 - 0.06 * k
			var rows := [[-long * 0.5, 0.0, 0.0, 0.0], [-long * 0.16, -0.052, 0.052, 0.026], [long * 0.5, 0.0, 0.0, 0.0]]
			P.blade(b, Vector3(side * (wide * 1.2 + 0.15 - 0.02 * k), 0.94 + 0.38 * k, 0), Basis(Vector3.BACK, -side * 0.1), rows, [[0.0, 1.0, q.gem], [0.46, 0.7, (q.gem as Color).lightened(0.12)], [0.46, 0.8, q.trim], [1.0, 0.0, (q.trim as Color).lightened(0.15)]])
