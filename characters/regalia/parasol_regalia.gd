extends RefCounted
## The umbrella mage's wardrobe, grown out of ParasolGearArt's petals, parasols and bows.
## An umbrella maker's wrap coat and paper hairpin; a silk kimono of the rainy season with
## the first parasol worn on the hair; then, one layer a star: petal skirts and a flower
## garland, the wide parasol hat and hip parasols, a train and a floating heavenly scarf, a
## fan of lacquered parasol ribs behind the head; the sets ride under parasols of two and
## three storeys, up to the lotus crown of heaven and Manimekhala's own.

const Art := preload("res://characters/parasol_gear_art.gd")
const PEARL := Color("fff6ec")
const GOLD := Color("f2bf52")


static func _step(rank: int) -> int:
	if rank >= Regalia.PLAIN:
		return rank - Regalia.PLAIN
	return [10, 11, 12, 13, 15, 16, 17, 18, 14, 15][rank]


## silk (the coat), blush (its lining), light (the under-silk), sash, metal, gem, flower.
static func dress(p: Dictionary, rank: int) -> Dictionary:
	var t := _step(rank)
	var out := {"t": t, "silk": p.cloth, "blush": Color("ffc2d6"), "light": PEARL, "sash": Color("d8406a"), "metal": GOLD, "gem": p.get("gem", Color("8af0ff")), "flower": PEARL, "glow": p.get("glow", Color("ffc8dc"))}
	if t < 10:
		out.silk = [Color("6f8f86"), Color("c07a4a"), Color("5a86a8"), Color("4a9a78"), Color("cf3f44"), Color("7a5ac0"), Color("2f6fb8"), Color("c23a78"), Color("8a2a3a"), Color("ffe6ee")][t]
		out.blush = [Color("e8cfa0"), Color("f0d8a0"), Color("cfe6ee"), Color("d8f0c0"), Color("ffc89a"), Color("f0c0f0"), Color("a8dcff"), Color("ffc0d8"), Color("ffb070"), Color("ff8fb4")][t]
		out.light = [Color("e9dcc0"), Color("f0e4c8"), Color("f4ecdc"), PEARL][mini(t, 3)]
		out.sash = [Color("b4643c"), Color("5f8a5a"), Color("e09a4a"), Color("f0a8b8"), Color("f7d9a0"), Color("ffb0c8"), Color("ffd27a"), Color("6ad0c8"), Color("f0c060"), Color("e8487e")][t]
		out.metal = [Color("a8743c"), Color("b98548"), Color("c89a58"), Color("e0b060"), GOLD][mini(t, 4)]
		out.flower = [Color("f6e6c8"), Color("fff0d8"), Color("ffe0e8"), Color("ffd0dc")][mini(t, 3)] if t < 9 else Color("ff8fb4")
		if t == 9:
			out.gem = Color("7ae8ff")
	elif t < 14:
		out.silk = [Color("e8517e"), Color("3f7fe0"), Color("7a48c8"), Color("a81c34")][t - 10]
		out.blush = [Color("ffc4d8"), Color("c4e8ff"), Color("ffb0dc"), Color("ffa24a")][t - 10]
		out.sash = [Color("58b878"), Color("ff9ac4"), Color("38b8c8"), Color("2c1828")][t - 10]
		out.metal = [GOLD, Color("cfe4fa"), Color("ffcf70"), Color("ffb84a")][t - 10]
		out.gem = [Color("9affc0"), Color("8ae8ff"), Color("ffe27a"), Color("ffd24a")][t - 10]
	elif t == 14:
		out.silk = Color("d8344e")
		out.blush = Color("ffb0c0")
		out.sash = p.get("dark", Color("3a2030"))
	elif t == 15:
		out.silk = Color("d42a50")
		out.blush = Color("ffb4c6")
		out.sash = Color("ff7aa0")
		out.metal = Color("ffcf74")
	elif t == 16:
		out.silk = Color("ff7eb0")
		out.blush = Color("b8e8ff")
		out.sash = Color("8ab8ff")
		out.metal = Color("ffdf98")
	elif t == 17:
		out.silk = Color("fff4f0")
		out.blush = Color("ff9ec0")
		out.sash = Color("ff7ca8")
		out.metal = Color("f6c04a")
		out.gem = Color("4ae8a8")
		out.flower = Color("ff9ec0")
	else:
		out.silk = Art.SEA
		out.blush = Color("b0ffe6")
		out.sash = Art.LOTUS
		out.metal = ChaturGearArt.GA_GOLD
		out.gem = Color("7ae8ff")
		out.flower = Art.LOTUS
	# ParasolGearArt reads these.
	out["edge"] = out.light
	out["cloth"] = out.silk
	out["dark"] = p.get("dark", Color("4a2438"))
	return out


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"pauldron": _sleeve(b, q, side)
		"belt": _skirts(b, q)
		"helm": _head(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


# --- Chest: the wrap bodice, its collar, the scarf -----------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var I := Basis.IDENTITY
	var silk: Color = q.silk
	var metal: Color = q.metal
	var mid := Vector3(0, 0, -0.008)
	Couture.loft(b, mid, I, [Vector3(0.084, 0.076, 0.074), Vector3(0.05, 0.11, 0.103), Vector3(-0.03, 0.115, 0.108), Vector3(-0.125, 0.118, 0.11)], [silk.lightened(0.05), silk, silk.darkened(0.1)], null, -180.0, 180.0, 0, 0.0, 22)
	# The crossed collar: light under-silk, then the lining, wrapped left over right.
	for layer in 2:
		var tone: Color = q.light if layer == 0 else (q.blush if t >= 3 else q.sash)
		var inset := 0.026 * (1 - layer)
		for s: float in [1.0, -1.0]:
			var pts := [[], []]
			var cols := [[], []]
			var z := 0.004 + 0.003 * layer + (0.003 if s < 0.0 else 0.0)
			for j in 8:
				var u := j / 7.0
				# From behind the neck over the shoulder to the far side of the waist.
				var a := s * lerpf(2.5, -0.62, u)
				var y := 0.09 - 0.16 * pow(maxf(0.0, (u - 0.42) / 0.58), 1.15)
				var ry := lerpf(0.074, 0.112, smoothstep(0.42, 0.8, u)) + z
				for e in 2:
					var lift := (0.032 + 0.0008 * t) * e
					var out := ry + (0.012 if e == 0 else 0.0) + (0.004 if u < 0.5 else 0.0)
					var yy := y + (lift - 0.012 - inset * 0.6 + 0.02 * (1 - layer))
					pts[e].append(mid + Vector3(sin(a) * out * 1.03, yy, cos(a) * out))
					cols[e].append(tone if e == 1 else tone.darkened(0.08))
			Tailor.sheet(b, pts, cols, mid)
	if t >= 4:
		# Gold piping down the wrap.
		StarGearArt._line(b, [Vector3(0.076, 0.082, 0.062), Vector3(0.036, 0.034, 0.112), Vector3(-0.012, -0.022, 0.122), Vector3(-0.06, -0.07, 0.108)], 0.0045, metal)
	# Flowers painted on the breast.
	if t >= 2:
		Art.blossom(b, Vector3(0.072, 0.0, 0.106), Basis(Vector3.UP, 0.55), 0.024 + 0.0006 * t, q.flower, metal)
	if t >= 7:
		Art.blossom(b, Vector3(0.09, -0.046, 0.088), Basis(Vector3.UP, 0.75), 0.017, (q.blush as Color), metal)
	if t >= 5:
		Art.blossom(b, Vector3(0, 0.0, -0.122), Basis(Vector3.UP, PI), 0.042 + 0.0012 * t, q.flower, metal)
	# The standing collar of petals, wider with every star.
	if t >= 8:
		var n := 7 if t < 12 else 9
		for k in n:
			var a := PI + (k - (n - 1) * 0.5) * (0.34 if t < 12 else 0.3)
			var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.42)
			var tall := 0.075 + 0.0075 * (t - 8) * (1.0 if t < 15 else 0.92)
			Couture.leaf(b, Vector3(sin(a) * 0.088, 0.062, cos(a) * 0.084 - 0.01), turn, tall, 0.056 + 0.0016 * (t - 8), [q.silk if k % 2 == 0 or t == 17 else q.blush, q.blush if k % 2 == 0 else q.light], "round", 0.0, 0.1, 3)
	if t >= 12:
		_scarf(b, q)
	if t == 18:
		for k in 7:
			var a := deg_to_rad((k - 3) * 24.0)
			ChaturGearArt._ga_leaf(b, Vector3(sin(a) * 0.076, 0.112 - cos(a) * 0.05, 0.112 - absf(k - 3.0) * 0.012), 0.042, 0.056, PI + a * 0.9, metal, q.silk if k % 2 == 1 else Art.PEARL, 0.006)


## The heavenly scarf: silk floating off the shoulders and out past the hips.
static func _scarf(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var reach := 1.0 + 0.045 * (t - 12)
	var tone: Color = q.blush if t != 17 else Color("8af0c8")
	var deep: Color = q.sash if t != 13 else q.silk
	for s: float in [-1.0, 1.0]:
		var path := Tailor.curve([Vector3(s * 0.03, 0.0, -0.145), Vector3(s * 0.15, 0.075, -0.15), Vector3(s * 0.27 * reach, 0.13 * reach, -0.165), Vector3(s * 0.36 * reach, 0.02, -0.17), Vector3(s * 0.33 * reach, -0.13, -0.15), Vector3(s * 0.41 * reach, -0.27 * reach, -0.17), Vector3(s * 0.52 * reach, -0.3 * reach, -0.22)], 3)
		var pts := []
		var cols := []
		var hem := []
		var gold := []
		var n := path.size() - 1
		for i in n + 1:
			var u := float(i) / n
			var along: Vector3 = (path[mini(i + 1, n)] - path[maxi(i - 1, 0)]).normalized()
			var flat := Vector3(0, 0, 1).lerp(Vector3(s * 0.7, 0.3, 0.6), 0.5 + 0.5 * sin(u * 5.0)).normalized()
			var across := along.cross(flat).normalized() * s
			var w := lerpf(0.026, 0.056 + 0.002 * (t - 12), smoothstep(0.0, 0.5, u)) * (1.0 - 0.35 * smoothstep(0.85, 1.0, u))
			var c := tone.lerp(deep, smoothstep(0.45, 1.0, u))
			pts.append([path[i] - across * w, path[i] + flat * w * 0.25, path[i] + across * w])
			cols.append([c.darkened(0.06), c.lightened(0.08), c.lightened(0.15)])
			hem.append([path[i] + across * w, path[i] + across * w * 1.17 + flat * 0.002])
			gold.append([q.metal, q.metal])
		Tailor.sheet(b, pts, cols, Vector3(s * 0.2, 0, -10))
		Tailor.sheet(b, hem, gold, Vector3(s * 0.2, 0, -10))


# --- Upper arms: kimono sleeves under parasols --------------------------------------------

static func _sleeve(b: Dictionary, q: Dictionary, side: float) -> void:
	var t: int = q.t
	var silk: Color = q.silk
	var metal: Color = q.metal
	var arm := Basis(Vector3.BACK, side * 0.5)
	var at := Vector3(side * 0.006, 0.006, -0.02)
	# The wide sleeve, hanging at the back; from the first star a second one shows below it.
	var flare := 0.058 + 0.0022 * mini(t, 13)
	var hang := 0.008 + 0.0085 * mini(t, 13)
	if t >= 6:
		Couture.loft(b, at, arm, [Vector3(-0.04, 0.05, 0.053), Vector3(-0.108, flare * 1.1, flare * 1.16)], [q.light, q.blush], metal, -180.0, 180.0, 4, 0.04, 20, "back", hang * 1.15, false, 0.1)
	Couture.loft(b, at, arm, [Vector3(0.04, 0.024, 0.028), Vector3(0.018, 0.05, 0.052), Vector3(-0.03, 0.056, 0.058), Vector3(-0.088, flare, flare * 1.05)], [silk.lightened(0.08), silk, silk.darkened(0.06)], q.blush if t < 4 else metal, -180.0, 180.0, 4 if t >= 3 else 0, 0.03, 20, "back", hang, false, 0.14)
	if t >= 3:
		Art.blossom(b, at + arm * Vector3(side * 0.062, -0.05, 0.03), arm * Basis(Vector3.UP, side * 1.0), 0.024, q.flower, metal)
	if t < 5:
		return
	# The shoulder parasol; a second storey from the third star, a third for the sets.
	var tilt := Basis(Vector3.BACK, -side * 0.55)
	var top := Vector3(side * 0.026, 0.016, -0.012)
	var r := 0.072 + 0.0034 * mini(t - 5, 10)
	var silks := [silk, q.light] if t != 17 else [q.blush, q.light]
	Art.canopy(b, top, tilt, r, r * 0.6, 8, silks, metal, metal if t >= 9 else null, 0.0, 360.0, t >= 8)
	var y := r * 0.56
	if t >= 12:
		Art.canopy(b, top + tilt * Vector3(0, y, 0), tilt, r * 0.6, r * 0.42, 8, [q.light, q.blush], metal, null, 0.0, 360.0, false)
		y += r * 0.38
	if t >= 15:
		Art.canopy(b, top + tilt * Vector3(0, y, 0), tilt, r * 0.36, r * 0.28, 6, silks, metal, null, 0.0, 360.0, false)
		y += r * 0.26
	Tailor.turn(b, top + tilt * Vector3(0, y + 0.004, 0), tilt, [Vector2(0.0006, 0.034 + 0.001 * t), Vector2(0.006, 0.014), Vector2(0.009, 0.0)], [metal.lightened(0.3), metal], 6)
	Art.bead(b, top + tilt * Vector3(0, y + 0.038 + 0.001 * t, 0), tilt, 0.009, q.gem, true)
	if t >= 10:
		Art.tassel(b, top + tilt * Vector3(side * r, 0.0, 0.0), 0.055 + 0.004 * (t - 10), q.sash, metal)
	if t >= 13:
		# Petal fans springing out behind the parasol.
		for k in 3:
			var turn := Basis(Vector3.BACK, -side * (0.35 + 0.42 * k))
			Couture.leaf(b, Vector3(side * 0.03, 0.03, -0.062) + turn * Vector3(0, 0.03, 0), turn, 0.13 + 0.006 * (t - 13) - 0.012 * k, 0.062, [q.silk if t != 17 else q.blush, metal.lightened(0.2)], "leaf", 0.012, 0.12, 3)


# --- Hips: skirts of petals, hip parasols, the great bow, the train ----------------------------

static func _skirts(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var I := Basis.IDENTITY
	var silk: Color = q.silk
	var blush: Color = q.blush
	var light: Color = q.light
	var metal: Color = q.metal
	var mid := Vector3(0, 0, -0.018)
	var back := Basis(Vector3.UP, PI)
	var m := mini(t, 13)
	# The train first: it lies lowest.
	if t >= 12:
		for k in 3:
			var s := k - 1.0
			var turn := back * Basis(Vector3.UP, -s * 0.52) * Basis(Vector3.RIGHT, -0.26)
			Art.petal(b, turn * Vector3(0, 0, 0.142) + Vector3(0, 0.06, -0.01), turn, (0.325 if k == 1 else 0.3) + 0.004 * (t - 12), 0.17, 0.1, [light, blush, silk if t != 17 else blush], metal, 0.007, q.flower, metal)
	if t < 5:
		# A wrapped skirt, the lining showing under its hem.
		Couture.loft(b, mid, I, [Vector3(0.06, 0.13, 0.12), Vector3(-0.045 - 0.008 * t, 0.182, 0.17)], [blush.darkened(0.1), blush], null, 26.0, 334.0, 6, 0.04, 30, "back", 0.03 + 0.012 * t)
		Couture.loft(b, mid, I, [Vector3(0.1, 0.126, 0.116), Vector3(0.04, 0.148, 0.137), Vector3(-0.022 - 0.008 * t, 0.182, 0.17)], [silk, silk, silk.darkened(0.08)], metal if t >= 2 else q.sash, 20.0, 340.0, 6, 0.045, 30, "back", 0.028 + 0.012 * t, false, 0.16)
	else:
		# Two rings of petals: light and long under, painted over.
		var long := 0.165 + 0.0095 * (m - 5)
		var under := 6 if t < 10 else 8
		for k in under:
			var deg := lerpf(62.0, 298.0, k / (under - 1.0))
			_petal(b, deg, 0.138, long + 0.035, 0.13 if under == 6 else 0.11, 0.075, [blush, light, light], metal if t >= 8 else null, null, metal)
		var over := 7
		for k in over:
			var deg := lerpf(44.0, 316.0, k / (over - 1.0))
			var near := absf(deg - 180.0) > 120.0
			_petal(b, deg, 0.148, long * (0.86 if near else 1.0), 0.112 if near else 0.13, 0.072, [silk, silk, blush if t != 17 else light], metal, q.flower if k % 2 == 1 or t >= 8 else null, metal)
	if t >= 10:
		# A short third ring, like a parasol's scalloped edge, ribs of gold between.
		for k in 9:
			var deg := lerpf(38.0, 322.0, k / 8.0)
			_petal(b, deg, 0.156, 0.085 + 0.004 * (m - 10), 0.092, 0.035, [q.sash, q.sash, (q.sash as Color).lightened(0.25)], metal, null, metal, 0.004)
	if t >= 11:
		# Hip parasols, half open over the skirt.
		for s: float in [-1.0, 1.0]:
			var lean := Basis(Vector3.BACK, -s * 0.95) * Basis(Vector3.RIGHT, -0.12)
			var r := 0.094 + 0.005 * (mini(t, 15) - 11)
			Art.canopy(b, Vector3(s * 0.152, 0.052, -0.01), lean, r, r * 0.5, 8, [light, silk] if t != 17 else [light, blush], metal, metal, 0.0, 360.0, false)
			Art.bead(b, Vector3(s * 0.152, 0.052, -0.01) + lean * Vector3(0, r * 0.56, 0), lean, 0.013, q.gem, true)
			Art.tassel(b, Vector3(s * 0.2, 0.0, 0.03), 0.1 + 0.004 * (t - 11), q.sash, metal)
	# Front petals under the knot.
	for s: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, s * 0.22) * Basis(Vector3.BACK, s * 0.12)
		Art.petal(b, Vector3(s * 0.036, 0.075, 0.118), turn, 0.09 + 0.005 * m, 0.07, 0.012, [silk, blush, light], metal if t >= 2 else q.sash, 0.004)
	# The broad sash with its cord.
	var sash: Color = q.sash
	Couture.loft(b, mid, I, [Vector3(0.13, 0.121, 0.111), Vector3(0.095, 0.131, 0.121), Vector3(0.056, 0.13, 0.12)], [sash.lightened(0.1), sash, sash.darkened(0.08)], null, -180.0, 180.0, 0, 0.0, 20)
	Couture.bangle(b, mid + Vector3(0, 0.094, 0), I, Vector2(0.133, 0.123), 0.0055, metal if t >= 2 else q.light, 20)
	if t >= 4:
		Art.emblem(b, Vector3(0, 0.092, 0.118), 0.028 + 0.001 * m, q)
	else:
		Art.blossom(b, Vector3(0, 0.092, 0.112), I, 0.022, q.flower, metal)
	# The bow behind, a butterfly that spreads with every tier.
	var s := 0.066 + 0.0056 * mini(t, 15)
	if t >= 10:
		Art.bow(b, Vector3(0, 0.12, -0.146), back, s * 1.12, blush, metal, 0.0)
	Art.bow(b, Vector3(0, 0.094, -0.158), back, s, sash if t != 13 else silk, metal if t >= 3 else blush, 0.1 + 0.012 * m)
	if t == 18:
		ChaturGearArt._ga_leaf(b, Vector3(0, 0.06, 0.142), 0.082, 0.25, PI, metal, silk, 0.007)
		Art.blossom(b, Vector3(0, -0.07, 0.162), I, 0.026, Art.LOTUS, metal)
		for k: float in [-1.0, 1.0]:
			ChaturGearArt._ga_kranok(b, Vector3(k * 0.045, 0.08, 0.14), 0.1, 0.052, -k * 1.9, metal, k, false, 0.007)
		Art.jewel(b, Vector3(0, 0.088, 0.15), 0.03, metal)


static func _petal(b: Dictionary, deg: float, r: float, length: float, w: float, kick: float, silk: Array, rim: Variant, flower: Variant, heart: Color, edge := 0.005) -> void:
	var yaw := deg_to_rad(deg)
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.16)
	Art.petal(b, Vector3(sin(yaw) * r, 0.082, cos(yaw) * r - 0.012), basis, length, w, kick, silk, rim if rim is Color else silk[2], edge if rim is Color else 0.0, flower, heart)


# --- Head: a flower, a parasol on the hair, the parasol hat, crowns ------------------------

static func _head(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	if t == 18:
		Art._mekhala_crown(b, q)
		_fan(b, q, 15, 0.2, 0.17)
		return
	var metal: Color = q.metal
	var silk: Color = q.silk
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	# The band on the hair: cloth, then gold.
	Couture.loft(b, Vector3(0, 0.205, 0.008), tilt, [Vector3(0.009 + 0.0001 * t, 0.192, 0.184), Vector3(0.0, 0.199, 0.191), Vector3(-0.009 - 0.0001 * t, 0.194, 0.186)], [q.sash if t < 4 else metal.lightened(0.2), q.sash if t < 4 else metal], null, -180.0, 180.0, 0, 0.0, 22)
	if t < 11:
		_flowers(b, q)
	var brow := Vector3(0, 0.222, 0.2)
	if t >= 6:
		Art.blossom(b, brow, tilt, 0.026 + 0.001 * t, q.flower, q.gem)
		for s: float in [-1.0, 1.0]:
			Couture.leaf(b, brow + Vector3(s * 0.018, 0.0, -0.003), Basis(Vector3.BACK, -s * 1.15) * Basis(Vector3.UP, s * 0.2), 0.045 + 0.0016 * t, 0.026, [q.blush, metal.lightened(0.2)], "leaf", 0.0, 0.16, 3)
	if t >= 2 and t < 11:
		# The parasol worn on the hair, tilted over the left ear.
		var r := 0.072 + 0.0086 * (t - 2)
		var lean := Basis(Vector3.BACK, -0.62) * Basis(Vector3.RIGHT, -0.12)
		var at := Vector3(0.125, 0.3, -0.015)
		Art.canopy(b, at, lean, r, r * 0.55, 8, [silk if t != 9 else q.sash, q.light], metal, metal if t >= 5 else null, 0.0, 360.0, t >= 4)
		if t >= 10:
			Art.canopy(b, at + lean * Vector3(0, r * 0.5, 0), lean, r * 0.52, r * 0.34, 8, [q.light, q.blush], metal, null, 0.0, 360.0, false)
		var y := r * (0.55 if t < 10 else 0.84)
		Tailor.turn(b, at + lean * Vector3(0, y - 0.004, 0), lean, [Vector2(0.0006, 0.036 + 0.002 * t), Vector2(0.006, 0.014), Vector2(0.01, 0.0)], [metal.lightened(0.3), metal], 6)
	if t >= 11 and t < 17:
		_hat(b, q)
	if t == 13 or t == 14:
		_fan(b, q, 13, 0.23, 0.15)
	elif t == 15:
		_fan(b, q, 15, 0.24, 0.17)
	elif t == 16:
		# The sky's rainbow over clouds.
		var tints := [Color("ff9ab8"), Color("ffe08a"), Color("9af0c8"), Color("8ad8ff"), Color("b89aff")]
		for k in tints.size():
			Couture.hoop(b, Vector3(0, 0.2, -0.215), Basis.IDENTITY, 0.44 - 0.02 * k, 0.02, 0.004, tints[k], -102.0, 102.0, 26, true)
		for s: float in [-1.0, 1.0]:
			for k in 4:
				Couture.ball(b, Vector3(s * (0.405 + 0.045 * (k - 1.4)), 0.095 + (0.03 if k in [1, 2] else 0.0), -0.215), 0.045 if k in [1, 2] else 0.034, Color("ffffff"), false, 7)
	elif t == 17:
		# Heaven: an open lotus, the three-storeyed parasol, a sun of petals.
		for k in 9:
			var a := deg_to_rad((k - 4) * 26.0)
			var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.24)
			Art._leaf(b, Vector3(sin(a) * 0.2, 0.2, cos(a) * 0.196 + 0.006), turn, 0.16 - 0.014 * absf(k - 4.0), 0.066, q.blush if k % 2 == 0 else q.light, metal)
		Art.chatra(b, Vector3(0, 0.355, -0.03), Basis(Vector3.RIGHT, -0.1), 0.16, q, [q.light, q.blush])
		for s: float in [-1.0, 1.0]:
			var face := Basis(Vector3.UP, s * 0.95)
			Art.blossom(b, Vector3(s * 0.205, 0.2, 0.05), face, 0.046, q.blush, metal)
			Art.tassel(b, Vector3(s * 0.215, 0.175, 0.05), 0.13, q.sash, metal)
		_fan(b, q, 17, 0.25, 0.18)


## Flowers over the left ear, with leaves and ribbons as they multiply.
static func _flowers(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var face := Basis(Vector3.UP, 0.85)
	var root := Vector3(0.19, 0.232, 0.062)
	if t >= 1:
		for k in (1 if t < 5 else 2):
			Art.ribbon(b, root + Vector3(0.004, -0.01, -0.02 * k), face * Basis(Vector3.BACK, 0.1 + 0.16 * k), 0.09 + 0.008 * t - 0.03 * k, 0.03, q.sash if k == 0 else q.blush, q.metal)
	for k in (1 if t < 3 else 2):
		Couture.leaf(b, root + face * Vector3(0.01, 0, 0.0), face * Basis(Vector3.BACK, -1.3 + 2.3 * k), 0.062, 0.03, [Color("4a9a5a"), Color("a0dc88")], "leaf", 0.0, 0.16, 3)
	Art.blossom(b, root + face * Vector3(0, 0, 0.012), face, 0.04 + 0.0008 * t, q.flower, q.metal)
	if t >= 3:
		Art.blossom(b, root + face * Vector3(-0.042, 0.03, 0.006), face, 0.028, q.blush, q.metal)
	if t >= 10:
		# The garland of the first star, round the front of the hair.
		for k in 7:
			var a := lerpf(-1.75, 0.55, k / 6.0)
			var turn := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.15)
			Art.blossom(b, Vector3(sin(a) * 0.206, 0.216 + cos(a) * 0.026, cos(a) * 0.2 + 0.008), turn, 0.034 if k % 2 == 0 else 0.026, q.flower if k % 2 == 0 else q.blush, q.metal)


## The parasol hat, worn well back so its rim clears the face; storeys grow with the tier.
static func _hat(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var lean := Basis(Vector3.RIGHT, -0.3) * Basis(Vector3.BACK, -0.1 if t < 13 else 0.0)
	var at := Vector3(0, 0.302, -0.045)
	var r := 0.212 + 0.006 * (mini(t, 15) - 11)
	var silks := [q.silk, q.light]
	Art.canopy(b, at, lean, r, r * 0.5, 10, silks, metal, metal)
	var y := r * 0.42
	if t >= 12:
		Art.canopy(b, at + lean * Vector3(0, y, 0), lean, r * 0.54, r * 0.33, 10, [q.light, q.blush], metal, metal if t >= 15 else null, 0.0, 360.0, false)
		y += r * 0.27
	if t >= 15:
		Art.canopy(b, at + lean * Vector3(0, y, 0), lean, r * 0.32, r * 0.22, 8, silks, metal, null, 0.0, 360.0, false)
		y += r * 0.18
	else:
		y += r * 0.06
	Tailor.turn(b, at + lean * Vector3(0, y - 0.004, 0), lean, [Vector2(0.0006, 0.08), Vector2(0.007, 0.036), Vector2(0.016, 0.018), Vector2(0.01, 0.0)], [metal.lightened(0.35), metal], 7)
	Art.bead(b, at + lean * Vector3(0, y + 0.076, 0), lean, 0.013, q.gem, true)
	for s: float in [-1.0, 1.0]:
		Art.tassel(b, at + lean * Vector3(s * r * 0.98, 0.0, 0.03), 0.11 + 0.006 * (t - 11), q.sash, metal)
		# Veils of silk down the back.
		for k in (1 if t < 12 else 2):
			Art.ribbon(b, Vector3(s * (0.075 + 0.05 * k), 0.235, -0.2), Basis(Vector3.UP, PI) * Basis(Vector3.BACK, s * (0.1 + 0.14 * k)), 0.2 + 0.012 * (t - 11) - 0.04 * k, 0.044, q.blush if k == 0 else q.sash, metal)
	# Flowers pinned on the brim over the left ear.
	var root := at + lean * Vector3(r * 0.68, r * 0.24, r * 0.58)
	var face := Basis(Vector3.UP, 0.75) * Basis(Vector3.RIGHT, -0.45)
	Art.blossom(b, root, face, 0.052, q.flower, metal)
	Art.blossom(b, root + face * Vector3(-0.056, 0.012, -0.002), face, 0.036, q.blush, metal)
	Art.blossom(b, root + face * Vector3(0.044, -0.03, -0.004), face, 0.03, q.sash if t != 13 else q.silk, metal)


## A great parasol open behind the head: silk between gold ribs, seen both sides.
static func _fan(b: Dictionary, q: Dictionary, n: int, inner: float, tall: float) -> void:
	var t: int = q.t
	var metal: Color = q.metal
	var c := Vector3(0, 0.2, -0.222)
	var reach := 112.0 if t < 15 else 128.0
	var step := reach * 2.0 / n
	var tones: Array = [q.silk, q.light] if t < 17 else [q.blush, q.light]
	for i in n:
		var a := deg_to_rad(-reach + step * (i + 0.5))
		var turn := Basis(Vector3.BACK, -a)
		var tone: Color = tones[i % 2]
		var half := deg_to_rad(step * 0.5)
		var pts := [[], [], []]
		var cols := [[], [], []]
		for j in 5:
			var x := (j / 4.0 - 0.5) * 2.0
			for e in 3:
				var r: float = inner + tall * [0.0, 0.62, 1.0][e]
				var scallop := (0.1 * (1.0 - x * x)) * tall * e * 0.5
				pts[e].append(c + turn * Vector3(sin(x * half) * r, cos(x * half) * r + scallop, 0.012 * (1.0 - absf(x)) * e))
				cols[e].append([tone.darkened(0.2), tone, tone.lightened(0.1)][e])
		Tailor.sheet(b, pts, cols, c - Vector3(0, 0, 10))
		var rim := [[], []]
		var gold := [[], []]
		for j in 5:
			var d := turn.y * tall * 0.06
			for e in 2:
				rim[e].append((pts[2][j] as Vector3) + d * (e - 0.3) + Vector3(0, 0, 0.003))
				gold[e].append(metal.lightened(0.1 * e))
		Tailor.sheet(b, rim, gold, c - Vector3(0, 0, 10))
	for i in n + 1:
		var a := deg_to_rad(-reach + step * i)
		var d := Vector3(sin(a), cos(a), 0)
		var side := Vector3(cos(a), -sin(a), 0) * 0.0055
		var lift := Vector3(0, 0, 0.006)
		for z: float in [1.0, -1.0]:
			Couture._bar(b, c + d * (inner - 0.03) + lift * z, c + d * (inner + tall * 1.04) + lift * z, side, metal, Vector3(0, 0, z))
		if t >= 14 or i % 2 == 0:
			Art.bead(b, c + d * (inner + tall * 1.09), Basis.IDENTITY, 0.012, q.gem if t >= 15 else metal, t >= 15)


# --- Boots, ring, amulet ----------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	var I := Basis.IDENTITY
	var metal: Color = q.metal
	var silk: Color = q.silk if t != 17 else q.blush
	var mid := Vector3(0, 0, -0.008)
	Couture.loft(b, mid, I, [Vector3(0.016, 0.062, 0.067), Vector3(-0.03, 0.057, 0.062), Vector3(-0.078, 0.051, 0.057)], [silk, silk.darkened(0.08), q.light if t < 6 else silk.darkened(0.2)], null, -180.0, 180.0, 0, 0.0, 12)
	Couture.bangle(b, mid + Vector3(0, 0.014, 0), I, Vector2(0.065, 0.07), 0.007, metal if t >= 2 else q.sash, 14)
	if t < 4:
		# Criss-crossed cords.
		StarGearArt._line(b, [Vector3(-0.045, 0.0, 0.04), Vector3(0, -0.03, 0.062), Vector3(0.042, -0.062, 0.036)], 0.004, q.sash)
		StarGearArt._line(b, [Vector3(0.045, 0.0, 0.04), Vector3(0, -0.03, 0.062), Vector3(-0.042, -0.062, 0.036)], 0.004, q.sash)
	else:
		# Petals opening down round the cuff, then up.
		var n := 6
		for k in n:
			var yaw := TAU * (k + 0.5) / n
			var turn := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI - 0.55)
			Couture.leaf(b, mid + Vector3(sin(yaw) * 0.062, 0.012, cos(yaw) * 0.066), turn, 0.05 + 0.002 * mini(t, 13), 0.068, [silk, q.blush], "round", -0.01, 0.14, 3)
		if t >= 10:
			for k in 6:
				var yaw := TAU * k / 6.0
				var turn := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.42)
				Couture.leaf(b, mid + Vector3(sin(yaw) * 0.063, 0.014, cos(yaw) * 0.067), turn, 0.042 + 0.0025 * (t - 10), 0.044, [q.blush if k % 2 == 0 else q.light, metal.lightened(0.25)], "leaf", 0.0, 0.14, 3)
		Art.emblem(b, Vector3(0, 0.006, 0.068), 0.022 + 0.0007 * t, q, false, 6)
	if t >= 12:
		for s: float in [-1.0, 1.0]:
			Art._loop(b, Vector3(s * 0.055, -0.012, -0.03), Basis(Vector3.UP, s * 0.9), s, 0.07 + 0.003 * (t - 12), q.sash if t != 13 else q.silk, metal)
	if t == 18:
		for s: float in [-1.0, 1.0]:
			ChaturGearArt._ga_kranok(b, Vector3(s * 0.062, -0.01, -0.02), 0.11, 0.055, -s * 0.5, metal, s, false, 0.007, Basis(Vector3.UP, s * 0.9))


static func _ring(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	Couture.bangle(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.024, 0.024), 0.006, q.metal, 12)
	var at := Vector3(0, 0, 0.027)
	if t < 4:
		Art.blossom(b, at, Basis.IDENTITY, 0.02 + 0.001 * t, q.flower, q.metal)
		return
	if t >= 8:
		for k in 8:
			var turn := Basis(Vector3.BACK, TAU * (k + 0.5) / 8.0)
			Couture.leaf(b, at - Vector3(0, 0, 0.004), turn, 0.026 + 0.0006 * t, 0.015, [q.metal, q.blush], "leaf", 0.0, 0.14, 3)
	Art.emblem(b, at, 0.018 + 0.0005 * t, q)


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var t: int = q.t
	StarGearArt._line(b, [Vector3(-0.075, 0.09, 0.06), Vector3(-0.045, 0.022, 0.116), Vector3(0, -0.012, 0.13), Vector3(0.045, 0.022, 0.116), Vector3(0.075, 0.09, 0.06)], 0.0038, q.metal)
	var at := Vector3(0, -0.02, 0.137)
	if t < 4:
		Art.blossom(b, at, Basis.IDENTITY, 0.024 + 0.001 * t, q.flower, q.metal)
	else:
		if t >= 8:
			for k in 8:
				var turn := Basis(Vector3.BACK, TAU * (k + 0.5) / 8.0)
				Couture.leaf(b, at - Vector3(0, 0, 0.004), turn, 0.038 + 0.0007 * t, 0.022, [q.metal, q.blush if k % 2 == 0 else q.light], "leaf", 0.0, 0.14, 3)
		Art.emblem(b, at, 0.024 + 0.0007 * t, q)
	Art.tassel(b, at - Vector3(0, 0.026 + 0.0005 * t, 0), 0.045, q.sash, q.metal)
