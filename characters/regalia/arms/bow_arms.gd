extends RefCounted
## The archer's bows: a forester's yew bow with a feather on it (Lv.1-30), laminated bows
## with leaves of bronze (Lv.40-60) and lacquered ones backed with metal (Lv.70-90), the
## champion's golden bough (Lv.100). The stars: ★50 two living branches wound round each
## other, ★100 a wing of cut crystal, ★150 the hawk's own wings, ★200 a black bow within the
## crescent of an eclipse. The sets: blades of wind (★250), two nagas guarding a pearl
## (★300), cloud and wind-drops (★350), the white stag's antlers (★500), and Garuda with his
## wings spread (Chatur). Drawn flat: grip at the origin, the limbs along Y, their back to -x, the
## tips behind it at x 0. [method take] then turns the whole bow the way the archer holds it.
const S := preload("res://characters/regalia/swift_kit.gd")
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Drake := preload("res://characters/regalia/drake_kit.gd")
const Wear := preload("res://characters/regalia/archer_regalia.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const ID := Basis.IDENTITY
const YEW := Color("8a5228")
## How far behind the grip (-z, the arrow leaves along +z) the resting string is: where the
## archer's draw looks for it.
const STRING := 0.209


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var flat := StarGearArt._builder()
	var string := _flat(flat, p, rank)
	take(b, flat)
	cord(b, string[0], string[1], string[2], string[3])


## How far the bow leans outward: its share of the height.
const LEAN := 0.12


## From the flat drawing to the hand. The limbs belly outward, to the archer's left (+x), the
## lower one a little forward and the upper one a little back; the bow leans outward as archers
## cant it, and the string runs behind the hand, where it is drawn. Beside the face there is
## only sky: an archer looks past the string, not through the bow.
static func hold(v: Vector3) -> Vector3:
	return Vector3(-v.x, v.y, v.z) * turned(v.y) + Vector3(LEAN * v.y, 0, -0.17 * smoothstep(0.1, 0.95, absf(v.y)))


## The turn of the bow at the height [param y] (applied from the right: v * basis).
static func turned(y: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(lerpf(16.0, -24.0, smoothstep(-0.3, 0.42, y))))


## Everything drawn flat in [param flat], turned by [method hold] into [param b].
static func take(b: Dictionary, flat: Dictionary) -> void:
	for layer: String in ["solid", "glow"]:
		if int(flat[layer + "_count"]) == 0:
			continue
		var arrays: Array = (flat[layer] as SurfaceTool).commit_to_arrays()
		var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normal: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var color: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var cloth: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var st: SurfaceTool = b[layer]
		for i in range(0, at.size(), 3):
			for k: int in [i, i + 2, i + 1]:  # (mirrored: the other way round)
				var n := normal[k]
				st.set_color(color[k])
				n = Vector3(-n.x, n.y, n.z) * turned(at[k].y)
				st.set_normal(Vector3(n.x, n.y - LEAN * n.x, n.z).normalized())
				if not cloth.is_empty():
					st.set_uv(cloth[k])
				st.add_vertex(hold(at[k]))
		if not cloth.is_empty():
			st.set_uv(Vector2.ZERO)
		b[layer + "_count"] += int(flat[layer + "_count"])


## The string between two nocks of the flat drawing.
static func cord(b: Dictionary, foot: Vector3, tip: Vector3, color: Color, lit: bool) -> void:
	Tailor.horn(b, [hold(foot), Vector3(0, 0, -STRING), hold(tip)], [0.007, 0.0085, 0.007], [color], lit, 4)


## The bow without its string: returns the string's nocks, its colour and whether it shines.
static func _flat(b: Dictionary, p: Dictionary, rank: int) -> Array:
	var q := Wear.dress(p, rank)
	var g := Cuts.grade(rank)
	q["g"] = g
	q["glow"] = Color(p.get("glow", p.get("gem", q.gem)), 1.0)
	var tall := 0.62 + 0.014 * g if g < 4 else 0.68 + 0.018 * (g - 4)
	var metal: Color = q.metal
	# The stave: its lacquer (or wood), its border and the rib along its heart.
	var fill: Array = [YEW.darkened(0.12), YEW, YEW.lightened(0.18)]
	var rim: Color = YEW.darkened(0.42)
	var vein: Variant = null
	var t := rank - Regalia.PLAIN
	if t >= 3:
		rim = metal
		fill = [YEW.darkened(0.25), YEW] if t < 6 else [Color(q.coat, 1.0), Color(q.coat, 1.0).lightened(0.12)]
		vein = metal if t >= 6 else null
	match rank:
		Regalia.PLAIN + 9:
			fill = [Color("1c6a40"), Color("2f9a58")]
			vein = q.trim
		Regalia.STAR:
			fill = [Color("5a3a1e"), Color("7a4e26"), Color("4f7a34")]
			rim = metal
		Regalia.STAR + 1:
			fill = [Color("17335e"), Color("2f6fae"), Color("5fcaf4")]
			rim = metal
			vein = q.trim
		Regalia.STAR + 2:
			fill = [Color("1c4390"), Color("2f66bc")]
			rim = metal
			vein = q.trim
		Regalia.STAR + 3:
			fill = [Color("1a1028"), Color("38205c")]
			rim = metal
			vein = q.gem
		Regalia.SET:
			fill = [Color("06402c"), Color("0f7a50")]
			rim = metal
			vein = q.trim
		Regalia.DRAGON:
			metal = F.metal(Color("e0a436"))
			q.metal = metal
			q.trim = F.metal(Color("ffe6a4"))
			fill = [F.scale(Color("0f8a66")), F.scale(Color("16a47c")), F.scale(Color("52d8ac"))]
			rim = metal
			vein = F.metal(Color("f4d27a"))
		Regalia.SKY:
			fill = [F.pearl(Color("f4fbff")), F.pearl(Color("d8f0ff"))]
			rim = metal
			vein = q.gem
		Regalia.HEAVEN:
			fill = [F.pearl(Color("fff6e4")), F.pearl(Color("fffdf6"))]
			rim = metal
			vein = F.metal(Color("ffe9a8"))
		Regalia.CHATUR:
			fill = [Color("06461a"), Color("0f8a28")]
			rim = metal
			vein = q.trim
	var wide := 0.13 + 0.0085 * g
	var low := tall * (0.94 if rank == Regalia.CHATUR else 1.0)  # (the tallest bow: its foot stays off the ground)
	for side: float in [-1.0, 1.0]:
		var path := Tailor.curve(limb(side, tall if side > 0.0 else low, wide), 4)
		var slim := 1.0 if side < 0.0 else 0.9
		S.twice(b, path, Vector3.BACK, wide * slim, "limb", fill, rim, {"band": 0.018 + 0.0014 * g, "round": 0.34, "vein": vein, "rib": 0.2})
		var n := path.size()
		if g >= 1:
			_bind(b, path, int(n * 0.22), wide * slim * 0.52, metal, q.trim)
			_bind(b, path, int(n * 0.8), wide * slim * 0.36, metal, q.trim)
		_dress_limb(b, path, side, q, rank, wide * slim)
	_riser(b, q, rank)
	# The string: a cord, then light.
	return [Vector3(-0.03, -LOWER * low, 0), Vector3(-0.03, UPPER * tall, 0), Color("f2ead8") if g < 3 else (q.glow as Color).lightened(0.45), g >= 3]


## Where the string is tied, up and down, of the bow's [i]tall[/i]: held below its middle as
## the great bows of the east are, the lower limb stays off the ground.
const UPPER := 1.24
const LOWER := 1.0


## The points of a limb. Both leave the hand steeply, belly out and come back to the string;
## the upper one is at its widest beside the face, and its inner edge stays clear of it.
static func limb(side: float, tall: float, wide: float) -> Array:
	var out := 0.245 + wide * 0.45
	var pts := [Vector3(0.0, 0.08, 0), Vector3(-0.07, 0.26, 0), Vector3(-out * 0.74, 0.44, 0), Vector3(-out, 0.7, 0), Vector3(-out * 0.84, 0.95, 0), Vector3(-0.03, UPPER, 0), Vector3(-0.1, UPPER + 0.18, 0)]
	if side < 0.0:
		pts = [Vector3(0.0, 0.08, 0), Vector3(-0.07, 0.25, 0), Vector3(-out * 0.74, 0.39, 0), Vector3(-out * 0.98, 0.58, 0), Vector3(-out * 0.82, 0.78, 0), Vector3(-0.03, LOWER, 0), Vector3(-0.09, LOWER + 0.13, 0)]
	return pts.map(func(v: Vector3) -> Vector3: return Vector3(v.x, v.y * side * tall, 0))


## A collar of metal round a limb.
static func _bind(b: Dictionary, path: Array, i: int, r: float, metal: Color, trim: Color) -> void:
	var along: Vector3 = ((path[i + 1] - path[i - 1]) as Vector3).normalized()
	Tailor.horn(b, [path[i] - along * 0.05, path[i] - along * 0.042, path[i] - along * 0.014, path[i] + along * 0.014, path[i] + along * 0.042, path[i] + along * 0.05], [r, r * 1.22, r * 1.08, r * 1.08, r * 1.22, r], [trim, metal, metal, trim], false, 8)


## Everything a limb carries: [i]at[/i] a place along it, [i]along[/i] towards its tip,
## [i]out[/i] away from the string.
static func _on_limb(path: Array, side: float, u: float) -> Array:
	var i := clampi(roundi(u * (path.size() - 1)), 1, path.size() - 2)
	var along: Vector3 = ((path[i + 1] - path[i - 1]) as Vector3).normalized()
	return [path[i], along, Vector3(-along.y * side, along.x * side, 0)]


## [param n] leaves (feathers, shards) growing out of the limb's back, swept towards its tip.
static func _grow(b: Dictionary, path: Array, side: float, n: int, long: float, wide: float, fill: Array, rim: Variant, o := {}) -> void:
	for k in n:
		var u := lerpf(float(o.get("from", 0.2)), float(o.get("to", 0.9)), float(k) / maxi(n - 1, 1))
		var spot := _on_limb(path, side, u)
		var along: Vector3 = spot[1]
		var out: Vector3 = spot[2]
		var sweep: float = float(o.get("sweep", 0.7)) + 0.5 * u
		var size := long * (0.72 + 0.42 * sin(PI * clampf(0.1 + u * 0.9, 0.0, 1.0)))
		if side < 0.0:
			# Off the ground: shorter towards the foot, and lying further out.
			size *= 1.0 - 0.34 * u
			sweep *= 1.0 - 0.3 * u
		var dir := (out + along * sweep).normalized()
		S.petal(b, (spot[0] as Vector3) + out * float(o.get("off", 0.02)) + Vector3(0, 0, float(o.get("z", -0.02)) - 0.003 * k), S.aim(dir), size, wide * (size / long), fill, rim, {"cut": o.get("cut", "leaf"), "sway": -side * size * float(o.get("curl", 0.14)), "band": o.get("band", 0.01), "rows": 5, "round": o.get("round", 0.16), "vein": o.get("vein"), "rib": 0.12})


static func _dress_limb(b: Dictionary, path: Array, side: float, q: Dictionary, rank: int, wide: float) -> void:
	var metal: Color = q.metal
	var trim: Color = q.trim
	var tip: Vector3 = path[-1]
	var ahead: Vector3 = ((path[-1] as Vector3) - path[-3]).normalized()
	var end := 1.0 if side > 0.0 else (0.72 if rank != Regalia.CHATUR else 0.36)  # (what stands on the lower nock is smaller)
	match rank:
		Regalia.STAR:
			# A second branch wound round the first, in leaf.
			var vine := []
			var radii := []
			for i in path.size() - 1:
				var u := float(i) / (path.size() - 1)
				var spot := _on_limb(path, side, u)
				vine.append((path[i] as Vector3) + (spot[2] as Vector3) * sin(u * TAU * 1.5) * wide * 0.66 + Vector3(0, 0, cos(u * TAU * 1.5) * wide * 0.56))
				radii.append(0.04 * (1.0 - 0.6 * u))
			Tailor.horn(b, vine, radii, [metal, trim], false, 6)
			_grow(b, path, side, 5, 0.38, 0.17, q.leaf, metal)
			_grow(b, path, side, 3, 0.17, 0.09, q.plate, trim, {"from": 0.32, "to": 0.72, "z": 0.05, "sweep": 1.2})
			S.petal(b, tip, S.aim(ahead + Vector3(0.5, 0, 0)), 0.2 * end, 0.1, q.leaf, metal, {"band": 0.01})
			S.petal(b, tip, S.aim(ahead + Vector3(-0.6, 0, 0)), 0.15 * end, 0.08, q.plate, trim, {"band": 0.008})
		Regalia.STAR + 1:
			_grow(b, path, side, 5, 0.47, 0.155, q.leaf, trim, {"cut": "blade", "round": 0.3, "curl": 0.04, "sweep": 0.85})
			_grow(b, path, side, 4, 0.22, 0.1, q.plate, trim, {"cut": "blade", "round": 0.3, "curl": 0.0, "z": 0.05, "from": 0.26, "to": 0.76, "sweep": 1.1})
			for k in 3:
				S.petal(b, tip, S.aim(ahead + Vector3((k - 1) * 0.6, 0, 0)), (0.26 if k == 1 else 0.17) * end, 0.085, q.leaf, trim, {"cut": "blade", "round": 0.32, "band": 0.008})
		Regalia.STAR + 2:
			_grow(b, path, side, 7, 0.52, 0.155, q.plume, trim, {"cut": "feather", "sweep": 0.75, "z": -0.03})
			_grow(b, path, side, 6, 0.27, 0.13, q.down, metal, {"cut": "feather", "sweep": 0.9, "z": 0.05, "from": 0.2, "to": 0.8})
			_scrolled_tip(b, tip, ahead, side, metal, trim)
		Regalia.STAR + 3:
			# The outer crescent, from the hand almost to the tip.
			var arc := Tailor.curve([_at(path, 0.12), _at(path, 0.3) + Vector3(-0.15, 0, 0), _at(path, 0.52) + Vector3(-0.15, 0, 0), _at(path, 0.76) + Vector3(-0.1, 0, 0), _at(path, 0.93) + Vector3(-0.08, side * 0.06, 0)], 4)
			S.twice(b, arc, Vector3.BACK, 0.11, "spindle", q.plate, trim, {"band": 0.012, "round": 0.22})
			_grow(b, path, side, 4, 0.24, 0.11, q.leaf, metal, {"cut": "ogee", "sweep": 1.2, "from": 0.3, "to": 0.8, "z": 0.045})
			for k in 2:
				S.petal(b, tip, S.aim(ahead + Vector3(0.75 - 1.4 * k, 0, 0)), 0.24 * end, 0.1, q.leaf if k == 0 else q.plate, metal if k == 0 else trim, {"cut": "ogee"})
		Regalia.SET:
			# Three blades of wind leave each limb and curl away.
			for k in 3:
				var spot := _on_limb(path, side, 0.24 + 0.22 * k)
				var along: Vector3 = spot[1]
				var out: Vector3 = spot[2]
				var long := 0.5 - 0.05 * k
				var line := Tailor.curve([spot[0], (spot[0] as Vector3) + (out * 0.42 + along * 0.3) * long, (spot[0] as Vector3) + (out * 0.62 + along * 0.72) * long, (spot[0] as Vector3) + (out * 0.42 + along * 1.16) * long], 4)
				S.twice(b, line, Vector3.BACK, 0.135 - 0.014 * k, "spindle", q.plate if k % 2 == 0 else q.leaf, trim if k % 2 == 0 else metal, {"band": 0.01, "round": 0.2})
			_grow(b, path, side, 4, 0.22, 0.1, q.leaf, metal, {"cut": "ogee", "z": 0.045, "sweep": 1.2, "from": 0.3, "to": 0.82})
			S.scroll(b, tip, Basis(Vector3.BACK, 0.0), 0.085, 0.055, q.plate, trim, 1.1, side, PI, {"band": 0.007})
			S.petal(b, tip, S.aim(ahead + Vector3(0.4, 0, 0)), 0.24 * end, 0.1, q.leaf, metal, {"cut": "ogee"})
		Regalia.DRAGON:
			_naga(b, path, side, q, wide)
		Regalia.SKY:
			for k in 3:
				var spot := _on_limb(path, side, 0.26 + 0.2 * k)
				var r := 0.135 - 0.018 * k
				for face: float in [1.0, -1.0]:
					S.cloud(b, (spot[0] as Vector3) + (spot[2] as Vector3) * (0.055 + r * 0.35) + Vector3(0, 0, face * 0.02), ID if face > 0.0 else Basis(Vector3.UP, PI), r, [F.pearl(Color("e8f6ff")), F.pearl(Color.WHITE)], metal, side * face, 0.4 * side, 10)
			_grow(b, path, side, 4, 0.36, 0.1, q.leaf, trim, {"cut": "blade", "round": 0.3, "curl": 0.1, "sweep": 1.0, "from": 0.34, "to": 0.9, "z": -0.05})
			S.petal(b, tip, S.aim(ahead), 0.24 * end, 0.1, q.leaf, trim, {"cut": "blade", "round": 0.3})
			S.stone(b, tip + Vector3(0, 0, 0.03), ID, Vector3(0.07, 0.09, 0.04), q.gem, trim, "drop")
		Regalia.HEAVEN:
			_antler(b, path, side, q)
		Regalia.CHATUR:
			# (The lower wing is folded shorter: at every step it stays off the ground.)
			_grow(b, path, side, 7, 0.55 if side > 0.0 else 0.46, 0.17, q.plume, metal, {"cut": "feather", "sweep": 0.72, "z": -0.035, "band": 0.013, "vein": q.vest, "to": 0.9 if side > 0.0 else 0.78})
			_grow(b, path, side, 5, 0.25, 0.125, q.plate, trim, {"cut": "ogee", "sweep": 0.95, "z": 0.055, "from": 0.2, "to": 0.76, "band": 0.012})
			for k in 3:
				var x := k - 1.0
				S.petal(b, tip + Vector3(0, 0, 0.01 * (1.0 - absf(x))), S.aim(ahead + Vector3(x * 0.75, 0, 0)), (0.3 if k == 1 else 0.2) * end, 0.12, q.leaf if k == 1 else q.plate, metal if k == 1 else trim, {"cut": "ogee", "sway": -x * 0.05, "band": 0.011})
		_:
			var t := rank - Regalia.PLAIN
			if t < 3:
				# Horn at the nock, a wrap of hide, and a feather on the lower limb.
				Tailor.horn(b, [path[-3], path[-2], tip + ahead * 0.05], [0.036, 0.034, 0.0], [Color("e8d8b4"), Color("fff6dc")] if t < 2 else [metal, trim], false, 6)
				if t >= 1:
					_bind(b, path, int(path.size() * 0.5), wide * 0.5, q.hide, (q.hide as Color).lightened(0.2))
				if side < 0.0:
					for k in 2 + int(t >= 2):
						S.petal(b, (_at(path, 0.8) as Vector3) + Vector3(-0.02, 0.0, 0.05), S.aim(Vector3(-0.35 - 0.5 * k, -1.0, 0.1)), 0.26 - 0.03 * k, 0.085, q.plume if k % 2 == 0 else q.down, null, {"cut": "feather"})
				return
			if t < 6:
				_grow(b, path, side, 2 if t < 5 else 3, 0.22, 0.12, q.leaf, metal, {"from": 0.3, "to": 0.62})
				S.petal(b, tip, S.aim(ahead + Vector3(0.3, 0, 0)), 0.15 * end, 0.09, q.plate, trim, {})
				return
			_grow(b, path, side, 4 if t < 9 else 5, 0.26, 0.13, q.leaf, metal)
			_grow(b, path, side, 3, 0.15, 0.085, q.plate, trim, {"from": 0.3, "to": 0.7, "z": 0.05, "sweep": 1.2})
			_scrolled_tip(b, tip, ahead, side, metal, trim)


static func _at(path: Array, u: float) -> Vector3:
	return path[clampi(roundi(u * (path.size() - 1)), 0, path.size() - 1)]


## The nock curls over into a volute with a leaf behind it.
static func _scrolled_tip(b: Dictionary, tip: Vector3, ahead: Vector3, side: float, metal: Color, trim: Color) -> void:
	S.scroll(b, tip + Vector3(-0.05, side * 0.02, 0.012), ID, 0.075, 0.05, [metal, trim], null, 1.15, side, 0.0, {"round": 0.3})
	S.petal(b, tip, S.aim(ahead + Vector3(0.55, 0, 0)), 0.2, 0.1, [metal, metal], trim, {"cut": "ogee"})


## ★300: the limb is a naga's own body, fins of gold down its back, its tail at the nock;
## its neck arches out before the hand and the two heads watch the pearl.
static func _naga(b: Dictionary, path: Array, side: float, q: Dictionary, wide: float) -> void:
	var skin := [F.scale(Color("0f8a66")), F.scale(Color("16a47c")), F.scale(Color("52d8ac"))]
	for k in 7:
		var spot := _on_limb(path, side, 0.24 + 0.1 * k)
		var out: Vector3 = spot[2]
		var size := 0.24 - 0.02 * k
		S.petal(b, (spot[0] as Vector3) + (spot[2] as Vector3) * wide * 0.3, S.aim(out * 0.8 + (spot[1] as Vector3)), size, size * 0.5, q.plate if k % 2 == 0 else [Color("1fae88"), Color("a4fadc")], q.trim if k % 2 == 0 else q.metal, {"cut": "ogee", "rows": 5, "sway": -side * 0.04})
	var tip: Vector3 = path[-1]
	var ahead: Vector3 = (tip - path[-3]).normalized()
	for k in 3:
		S.petal(b, tip, S.aim(ahead + Vector3((k - 1) * 0.75, 0, 0)), (0.3 if k == 1 else 0.2) * (1.0 if side > 0.0 else 0.72), 0.11, [Color("17a880"), Color("9cf6d4")], q.metal, {"cut": "ogee", "sway": -(k - 1) * 0.04})
	var neck := Tailor.curve([Vector3(-0.25, side * 0.42, 0), Vector3(-0.36, side * 0.49, 0), Vector3(-0.47, side * 0.45, 0), Vector3(-0.51, side * 0.33, 0)], 3)
	Tailor.horn(b, neck, Cuts.spread([0.05, 0.075, 0.075, 0.062], neck.size(), 1.0), [skin[0], skin[1]], false, 8)
	for k in 3:
		var at: Vector3 = neck[2 + 2 * k]
		S.petal(b, at, S.aim(at - Vector3(-0.33, side * 0.33, 0)), 0.15, 0.08, q.plate, q.trim, {"cut": "ogee", "rows": 4, "sway": -side * 0.03})
	var look := Vector3(0.1, -side, 0).normalized()
	var up := Vector3(-1, -side * 0.1, 0).normalized()
	Drake.dragon(b, Vector3(-0.51, side * 0.27, 0), Basis(up.cross(look), up, look), 0.14, {"hide": skin[1], "horn": q.metal, "gem": Color("ffd24a"), "fin": Color("8ff2cc")}, 1)


## ★500: the limb puts out the tines of an antler, leaves of jade on their ends.
static func _antler(b: Dictionary, path: Array, side: float, q: Dictionary) -> void:
	var bone := [F.pearl(Color("fff4dc")), F.pearl(Color("fffdf6")), q.metal]
	for k in 4:
		var spot := _on_limb(path, side, [0.22, 0.42, 0.62, 0.8][k])
		var out: Vector3 = spot[2]
		var along: Vector3 = spot[1]
		var long: float = [0.3, 0.4, 0.36, 0.26][k] if side > 0.0 else [0.3, 0.38, 0.3, 0.15][k]  # (off the ground)
		var at: Vector3 = spot[0]
		var end := at + (out * 0.62 + along * 0.95) * long
		S.bough(b, [at, at + (out * 0.55 + along * 0.18) * long, at + (out * 0.78 + along * 0.58) * long, end], 0.04 - 0.004 * k, bone, [[0.45, out * 0.9 + along * 0.1, long * 0.36]] if k < 3 else [], 3, 6)
		S.petal(b, end, S.aim(out * 0.2 + along), 0.13 if side > 0.0 else 0.11, 0.075, [q.lining, F.satin(Color("a8f0d2"))], q.metal, {"rows": 4, "band": 0.007})
	_grow(b, path, side, 3, 0.2, 0.1, [q.lining, F.satin(Color("8fe6c4"))], q.metal, {"from": 0.3, "to": 0.72, "z": 0.05, "sweep": 1.3})
	var tip: Vector3 = path[-1]
	var ahead: Vector3 = (tip - path[-3]).normalized()
	for k in 3:
		S.petal(b, tip, S.aim(ahead + Vector3((k - 1) * 0.65, 0, 0)), (0.24 if k == 1 else 0.17) * (1.0 if side > 0.0 else 0.72), 0.09, q.leaf if k == 1 else [q.lining, F.satin(Color("8fe6c4"))], q.metal, {"cut": "ogee"})


## The riser: the grip in hide or crystal between two collars, and what sits before the hand.
static func _riser(b: Dictionary, q: Dictionary, rank: int) -> void:
	var g: int = q.g
	var metal: Color = q.metal
	var trim: Color = q.trim
	var wrap: Color = q.hide if g < 4 else (Color(q.band, 1.0) if g < 8 else F.gem((q.gem as Color).darkened(0.35)))
	if g < 3:
		wrap = (q.hide as Color).darkened(0.1)
	var ring: Color = metal if g >= 1 else (q.hide as Color).lightened(0.25)
	var fat := 1.0 + 0.012 * g
	Tailor.turn(b, Vector3.ZERO, ID, [Vector2(0.034, 0.2), Vector2(0.06, 0.185), Vector2(0.066, 0.165), Vector2(0.05, 0.145), Vector2(0.05, 0.12), Vector2(0.05, 0.05), Vector2(0.044, 0.0), Vector2(0.05, -0.05), Vector2(0.05, -0.12), Vector2(0.05, -0.145), Vector2(0.066, -0.165), Vector2(0.06, -0.185), Vector2(0.034, -0.2)].map(func(v: Vector2) -> Vector2: return Vector2(v.x * fat, v.y)),
		[ring, ring.lightened(0.15), ring, ring.darkened(0.1), wrap, wrap.lightened(0.1), wrap, wrap.lightened(0.1), wrap, ring.darkened(0.1), ring, ring.lightened(0.15), ring], 9)
	if g < 1:
		return
	# Leaves of metal before the hand, out and up, out and down.
	if rank not in [Regalia.DRAGON, Regalia.CHATUR]:
		for side: float in [-1.0, 1.0]:
			for k in 1 + int(g >= 2) + int(g >= 5):
				S.petal(b, Vector3(-0.03, side * (0.15 - 0.02 * k), 0.0), S.aim(Vector3(-1.0, side * (0.62 - 0.42 * k), 0)), (0.2 + 0.013 * g) * (1.0 - 0.14 * k), 0.095 + 0.003 * g, q.plate if k % 2 == 0 else q.leaf, trim if k % 2 == 0 else metal, {"cut": "ogee", "sway": side * 0.05, "band": 0.01})
	var hub := Vector3(-0.075, 0, 0)
	match rank:
		Regalia.STAR + 2:
			# The hawk leans out over the hand, looking where the arrow goes.
			Cuts.hawk(b, Vector3(-0.17, 0.2, 0), Basis(Vector3.UP, -PI * 0.5), 0.17, Color("ffffff"), metal, Color("5fd8ff"), 3, [q.plume[0], q.plume[2]])
		Regalia.STAR + 3:
			hub = Vector3(-0.17, 0, 0)
			for face: float in [1.0, -1.0]:
				K.arc(b, hub + Vector3(0, 0, face * 0.02), ID if face > 0.0 else Basis(Vector3.UP, PI), 0.13, 0.045, 0.02, 0.0, 360.0, metal, 22)
			for k in 7:
				var a := deg_to_rad(90.0 + (k + 0.5) * 180.0 / 7.0)
				var d := Vector3(cos(a), sin(a), 0)
				S.petal(b, hub + d * 0.14, S.aim(d), 0.13 if k % 2 == 1 else 0.09, 0.055, q.plate, trim, {"cut": "leaf", "rows": 4, "band": 0.007})
		Regalia.SKY:
			for side: float in [-1.0, 1.0]:
				for face: float in [1.0, -1.0]:
					S.cloud(b, Vector3(-0.11, side * 0.16, face * 0.03), ID if face > 0.0 else Basis(Vector3.UP, PI), 0.085, [F.pearl(Color("e8f6ff")), F.pearl(Color.WHITE)], metal, side * face, 0.0, 10)
		Regalia.HEAVEN:
			hub = Vector3(-0.2, 0, 0)
			K.arc(b, hub, ID, 0.17, 0.028, 0.016, 0.0, 360.0, metal, 26)
			for k in 6:
				var a := deg_to_rad(90.0 + (k + 0.5) * 30.0)
				var d := Vector3(cos(a), sin(a), 0)
				S.petal(b, hub + d * 0.175, S.aim(d), 0.14 if k in [2, 3] else 0.1, 0.06, q.leaf if k % 2 == 0 else [q.lining, F.satin(Color("8fe6c4"))], metal, {"rows": 4, "band": 0.007})
		Regalia.CHATUR:
			# Garuda himself: crowned, his breast a green stone, a sun of gold behind him.
			hub = Vector3(-0.2, -0.04, 0)
			K.arc(b, Vector3(-0.15, 0.04, -0.01), ID, 0.27, 0.05, 0.02, 90.0 - 235.0, 90.0 - 125.0, metal, 24, true)
			for side: float in [-1.0, 1.0]:
				for k in 3:
					S.petal(b, Vector3(-0.05, side * 0.13, 0.0), S.aim(Vector3(-1.0, side * (1.0 - 0.45 * k), 0)), 0.36 - 0.03 * k, 0.12, q.leaf if k % 2 == 0 else q.plate, metal if k % 2 == 0 else trim, {"cut": "ogee", "sway": side * 0.08, "band": 0.012})
			Cuts.hawk(b, Vector3(-0.24, 0.19, 0), Basis(Vector3.UP, -PI * 0.5), 0.2, metal, trim, q.glow, 0)
			for k in 4:
				S.petal(b, Vector3(-0.2 + 0.045 * k, 0.27, 0), S.aim(Vector3(0.28 + 0.24 * k, 1.0 - 0.12 * k, 0)), 0.25 - 0.03 * k, 0.095, q.leaf if k % 2 == 0 else q.plate, metal if k % 2 == 0 else trim, {"cut": "ogee", "rows": 5, "band": 0.01})
		Regalia.DRAGON:
			hub = Vector3(-0.27, 0, 0)
			for side: float in [-1.0, 1.0]:
				for z: float in [-0.05, 0.05]:
					S.bough(b, [Vector3(-0.02, side * 0.1, 0), Vector3(-0.15, side * 0.13, z), Vector3(-0.27, side * 0.095, z), Vector3(-0.34, side * 0.02, z * 0.8)], 0.028, [q.metal, q.trim], [], 3, 5)
			for face: float in [1.0, -1.0]:
				S.stone(b, hub + Vector3(0, 0, 0.0), ID if face > 0.0 else Basis(Vector3.UP, PI), Vector3(0.17, 0.17, 0.09), F.gem(Color("ffd98a")), q.metal, "oval")
			return
	var size := 0.075 + 0.006 * g
	for face: float in [1.0, -1.0]:
		S.stone(b, hub + Vector3(0, 0, face * (0.035 if hub.x > -0.1 else 0.0)), ID if face > 0.0 else Basis(Vector3.UP, PI), Vector3(size, size * 1.35, 0.05), q.gem, trim if g >= 4 else metal, "oval" if hub.x < -0.1 else "drop")
	if g >= 6:
		# A tassel from the lower collar.
		Couture.tassel(b, Vector3(0.02, -0.2, 0.05), Basis(Vector3.BACK, 0.12), 0.26, Color(q.lining, 1.0) if rank != Regalia.CHATUR else Color("c8182c"), metal)
