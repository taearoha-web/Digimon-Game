extends RefCounted
## The archer's Chatur set (ClassSuit): the king's ranger, in forest green, ivory, tan hide and
## bronze leaves. He: a hood cut in leaves with a hawk's feather at his temple. She: a wreath of
## leaves and two feathers, a skirt of leaves. Both: a guard of hide on the bow arm's shoulder, a
## quiver slung low behind the hip, and a bow of living wood whose limbs are two long leaves.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const Bow := preload("res://characters/regalia/arms/bow_arms.gd")

const PALETTE := {"metal": Color("b98a3e"), "edge": Color("e6c676"), "cloth": Color("2f8f3f"), "gem": Color("3fbf62"),
	"dark": Color("17502a"), "glow": Color("d8f0b8"), "moss": Color("7cc46a"), "ivory": Color("f1e6c8"), "tan": Color("b07a45"),
	"hide": Color("6d4526"), "wood": Color("7c4a26")}
const PARTS := {"armor": ["chest", "belt", "pauldron"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"bow": 1.0}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _wreath(b, p) if girl else _browband(b, p)
		"chest":
			if not girl:
				_cowl(b, p)
				_hood(b, p)
		"pauldron":
			if side > 0.0:
				_guard(b, p, 0.84 if girl else 0.96)
		"belt":
			if girl:
				_petals(b, p)
				_quiver(b, p, Vector3(-0.066, 0.125, -0.128), Vector3(-0.86, 0.5, -0.1))
			else:
				_tails(b, p)
				_quiver(b, p, Vector3(-0.088, 0.1, -0.126), Vector3(-0.66, 0.74, -0.14))


## The hair where a circlet lies, a little inside ClassSuit's skull.
static func _hair(deg: float, y: float, out := 0.0) -> Vector3:
	return ClassSuit.skull(deg, y, out - 0.008 - 0.018 * smoothstep(95.0, 130.0, absf(deg)))


# --- On the head ------------------------------------------------------------------------

## His browband: blades of bronze leaf swept back from a stone, a hawk's feathers at the temple.
static func _browband(b: Dictionary, p: Dictionary) -> void:
	var low := func(deg: float) -> float: return 0.212 - 0.024 * maxf(0.0, cos(deg_to_rad(deg)))
	for lift: float in [0.0, 0.0125]:
		var line := []
		for k in 33:
			var deg := lerpf(-150.0, 150.0, k / 32.0)
			line.append(_hair(deg, low.call(deg) + lift * (1.0 - smoothstep(60.0, 150.0, absf(deg))), 0.004))
		K.tube(b, line, [0.004 if lift == 0.0 else 0.003], [p.metal, p.edge, p.metal] if lift == 0.0 else [p.hide, p.metal, p.hide], 5)
	for s: float in [1.0, -1.0]:
		for k in 4:
			var deg := 13.0 + 17.0 * k
			var at := _hair(s * deg, low.call(deg) + 0.005, 0.006)
			var out := Vector3(at.x, 0, at.z).normalized()
			var ahead := (_hair(s * (deg + 10.0), low.call(deg), 0.006) - _hair(s * deg, low.call(deg), 0.006)).normalized()
			var long: float = [0.05, 0.062, 0.07, 0.06][k]
			S.petal(b, at, S.aim(ahead + Vector3.UP * (0.62 - 0.1 * k) + out * 0.05, out), long, 0.021, [p.metal, p.edge], p.edge, {"rows": 5, "band": 0.0022, "round": 0.2, "bend": -0.35})
			S.petal(b, at - Vector3(0, 0.004, 0), S.aim(ahead - Vector3.UP * 0.34, out), long * 0.6, 0.015, [p.cloth, p.moss], p.metal, {"rows": 4, "band": 0.0018, "round": 0.2, "bend": -0.25})
	var brow := _hair(0, 0.192, 0.008)
	S.petal(b, brow + Vector3(0, 0.008, 0), S.aim(Vector3(0, 1, 0.08), Vector3(0, -0.1, 1)), 0.05, 0.024, [p.metal, p.edge], p.edge, {"rows": 5, "band": 0.0024, "round": 0.24})
	S.petal(b, brow + Vector3(0, -0.006, 0.001), S.aim(Vector3(0, -1, 0.05), Vector3(0, 0.1, 1)), 0.03, 0.018, [p.metal, p.edge], p.edge, {"rows": 4, "band": 0.002, "round": 0.24})
	K.stone(b, brow + Vector3(0, 0, 0.006), Basis.IDENTITY, Vector3(0.0105, 0.0135, 0.011), p.gem, p.metal, "kite")
	_feathers(b, p, _hair(84.0, 0.208, 0.012), 1.12)


## His hood, thrown back: rolled about the neck, its point down between the shoulders.
static func _hood(b: Dictionary, p: Dictionary) -> void:
	var green: Color = p.cloth
	for k in 2:
		var line := []
		var radii := []
		for j in 25:
			var deg := lerpf(47.0, 313.0, j / 24.0)
			var back := 0.5 - 0.5 * cos(deg_to_rad(deg))
			var a := deg_to_rad(deg)
			var r := 0.1 + 0.018 * k
			line.append(Vector3(sin(a) * r, 0.172 - 0.018 * k + (0.01 - 0.014 * k) * back + 0.003 * sin(j * 1.9 + k), cos(a) * (r - 0.006) - 0.02))
			radii.append(0.011 + 0.012 * back + 0.002 * sin(j * 1.3 + k * 2.0))
		K.tube(b, line, radii, [green.lightened(0.05), green, green.lightened(0.08), green, green.lightened(0.05)] if k == 0 else [green.darkened(0.08), (p.dark as Color).lerp(green, 0.5), green.darkened(0.08)], 7)
	S.petal(b, Vector3(0, 0.166, -0.13), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.1), 0.148, 0.165, [green.lightened(0.06), green, (p.dark as Color).lerp(green, 0.45)], p.metal, {"cut": "ogee", "rows": 8, "band": 0.005, "round": 0.16, "bend": -0.22})
	S.petal(b, Vector3(0, 0.145, -0.163), Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.04), 0.1, 0.044, [p.metal, p.edge], null, {"rows": 6, "round": 0.1, "bend": -0.22, "vein": p.dark, "rib": 0.1})


## The hood's cowl: laid over the shoulders, open at the throat, its hem cut in leaves.
static func _cowl(b: Dictionary, p: Dictionary) -> void:
	var rows := [[0.168, 0.096, 0.094, 26.0], [0.158, 0.11, 0.104, 27.0], [0.138, 0.124, 0.111, 31.0], [0.112, 0.136, 0.115, 37.0], [0.09, 0.143, 0.117, 43.0]]
	var leaves := 9
	var n := leaves * 4
	var spot := func(u: float, f: float) -> Vector3:
		var k := mini(int(u), rows.size() - 2)
		var q: Array = rows[k]
		var r: Array = rows[k + 1]
		var t := u - k
		var open := lerpf(q[3], r[3], t)
		var a := deg_to_rad(lerpf(open, 360.0 - open, f))
		var roll := 0.004 * cos(f * TAU * 4.5) * u / (rows.size() - 1.0)
		return Vector3(sin(a) * (lerpf(q[1], r[1], t) + roll), lerpf(q[0], r[0], t), cos(a) * (lerpf(q[2], r[2], t) + roll) - 0.018)
	var pts := []
	var cols := []
	var outs := []
	var last := rows.size() - 1.0
	for s: Array in [[0.0, 1, 0.0], [0.5, 1, 0.0], [1.0, 0, 0.0], [2.0, 0, 0.0], [3.0, 0, 0.0], [last, 0, 0.006], [last, 2, 0.006], [last, 2, 0.0]]:
		var line := []
		var tint := []
		var out := []
		for j in n + 1:
			var f := float(j) / n
			var q: Vector3 = spot.call(float(s[0]), f)
			if float(s[0]) == last:
				# Each leaf of the hem comes to its point.
				var tip := 1.0 - absf(fposmod(f * leaves, 1.0) * 2.0 - 1.0)
				q += Vector3(q.x * 0.05, -0.042, q.z * 0.05) * pow(tip, 0.8) + Vector3(0, float(s[2]), 0)
			line.append(q)
			out.append(Vector3(q.x, 0.08, q.z))
			tint.append([(p.cloth as Color).lerp(p.dark, 0.12 * (last - float(s[0]))).darkened(0.1 * (0.5 - 0.5 * cos(f * TAU * 4.5))), p.dark, p.metal][s[1]])
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)
	# A bronze leaf clasps it at either side of the throat, a cord between them.
	var ends := []
	for side: float in [1.0, -1.0]:
		var at := Vector3(side * 0.071, 0.128, 0.082)
		ends.append(at + Vector3(-side * 0.008, -0.006, 0.004))
		S.petal(b, at, S.aim(Vector3(side * 0.55, 0.75, -0.3), Vector3(side * 0.35, 0.2, 1)), 0.046, 0.026, [p.metal, p.edge], p.metal, {"rows": 5, "band": 0.0025, "round": 0.2, "vein": p.edge})
		K.stone(b, at + Vector3(0, 0, 0.004), Basis(Vector3.UP, side * 0.4), Vector3(0.009, 0.009, 0.008), p.gem, p.metal, "round")
	K.tube(b, T.curve([ends[0], Vector3(0, 0.108, 0.098), ends[1]], 4), [0.0035], [p.metal, p.edge, p.metal], 5)


## A hawk's feathers pinned at the left temple, swept back along the head.
static func _feathers(b: Dictionary, p: Dictionary, at: Vector3, size: float) -> void:
	for k in 2:
		var dir := [Vector3(0.1, 0.52, -0.85), Vector3(0.2, 0.16, -0.97)][k] as Vector3
		var long: float = [0.2, 0.15][k] * size
		var path := T.curve([at, at + dir * long * 0.35 + Vector3(0.012, 0.006, 0), at + dir * long * 0.72 + Vector3(0.018, 0.006, 0), at + dir * long + Vector3(0.016, -0.006, 0)], 3)
		S.plume(b, path, [0.05, 0.04][k] * size, [F.feather(p.ivory), F.feather(p.ivory), F.feather(p.tan if k == 0 else p.cloth), F.feather(p.hide if k == 0 else p.dark)], Vector3(0, 1, 0.4), p.hide, 8.0)
	for k in 3:
		var a := deg_to_rad(30.0 + 62.0 * k)
		S.petal(b, at + Vector3(0.002, 0, 0), S.aim(Vector3(0.1, cos(a), sin(a)), Vector3(1, 0, 0.25)), 0.04 * size, 0.021 * size, [p.metal, p.edge], p.metal, {"rows": 4, "band": 0.0025, "round": 0.2})
	K.stone(b, at + Vector3(0.006, 0, 0), Basis(Vector3.UP, 1.3), Vector3(0.0105, 0.0105, 0.009) * size, p.gem, p.metal, "round")


## Her wreath: leaves laid one over the next from behind the ears to a stone on her brow.
static func _wreath(b: Dictionary, p: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		var line := []
		for k in 13:
			var deg := lerpf(138.0, 5.0, k / 12.0)
			line.append(_hair(s * deg, 0.213 - 0.022 * maxf(0.0, cos(deg_to_rad(deg))), 0.003))
		K.tube(b, line, [0.0042], [p.hide, p.metal], 5)
		for k in 9:
			var deg := lerpf(132.0, 17.0, k / 8.0)
			var y := 0.213 - 0.022 * maxf(0.0, cos(deg_to_rad(deg)))
			var at := _hair(s * deg, y, 0.006)
			var ahead := _hair(s * (deg - 12.0), y, 0.006) - at
			var out := Vector3(at.x, 0, at.z).normalized()
			var long := lerpf(0.034, 0.05, k / 8.0)
			for v: float in [1.0, -1.0]:
				if v < 0.0 and k == 8:
					continue
				var fill: Array = [p.cloth, p.moss] if (k + int(v < 0.0)) % 2 == 0 else [p.metal, p.edge]
				S.petal(b, at, S.aim(ahead.normalized() * 0.86 + Vector3.UP * v * (0.5 if v > 0.0 else 0.42) + out * 0.16, out + Vector3.UP * v * 0.2), long * (1.0 if v > 0.0 else 0.72), long * 0.46, fill, p.metal, {"rows": 4, "band": 0.0022, "round": 0.2, "bend": 0.3})
	# Three leaves and a stone over the brow.
	var brow := _hair(0, 0.192, 0.008)
	for k in 3:
		var a := (k - 1) * 0.72
		S.petal(b, brow, S.aim(Vector3(sin(a), cos(a), 0.1), Vector3(0, -0.1, 1)), 0.06 if k == 1 else 0.046, 0.026, [p.metal, p.edge], p.edge, {"rows": 5, "band": 0.0025, "round": 0.22})
	K.stone(b, brow + Vector3(0, -0.002, 0.006), Basis.IDENTITY, Vector3(0.0115, 0.015, 0.011), p.gem, p.metal, "drop")
	_feathers(b, p, _hair(82.0, 0.205, 0.012), 0.95)


# --- On the body --------------------------------------------------------------------------

## The shoulder guard: lames of hide down the arm, each cut to a leaf's point, and a leaf laid
## on the topmost. (Along the arm by [i]s[/i], round it by [i]a[/i]: 0 outward, + to the front.)
static func _guard(b: Dictionary, p: Dictionary, size: float) -> void:
	var down := Vector3(0.5, -0.866, 0)
	var out := Vector3(0.866, 0.5, 0)
	var spot := func(s: float, a: float, lift: float) -> Vector3:
		var r := sqrt(maxf(0.0, 1.0 - pow(minf(s, 0.0) / 0.075, 2.0))) * (1.0 - 1.4 * maxf(s, 0.0))
		return Vector3(0, 0, -0.016) + down * s * size + (out * cos(a) * (0.067 * r + lift) + Vector3.BACK * sin(a) * (0.054 * r + lift)) * size
	for k in 3:
		var s0: float = [0.022, -0.004, -0.05][k]
		var s1: float = [0.052, 0.024, -0.008][k]
		var wide := deg_to_rad([56.0, 64.0, 72.0][k])
		var lift := 0.0035 * k
		var hide := (p.tan as Color).darkened([0.34, 0.1, 0.22][k])
		var pts := []
		var cols := []
		var outs := []
		for u: float in [0.0, 0.02, 0.35, 0.68, 1.0, 1.0, 1.08, 1.18]:
			var line := []
			var tint := []
			var face := []
			for j in 15:
				# (The first and last column are turned in to the arm: no gap under the hide.)
				var x := clampf((j - 1) / 6.0 - 1.0, -1.0, 1.0)
				var foot := s1 + 0.027 * pow(1.0 - absf(x), 1.25)
				var s := lerpf(s0, foot, minf(u, 1.0)) + maxf(0.0, u - 1.0) * 0.045
				var q: Vector3 = spot.call(s, x * wide, lift + (0.0018 if u > 1.0 and u < 1.1 else 0.0) - ((0.04 if k == 2 else 0.016) if u == 0.0 else 0.0) - (0.028 if j == 0 or j == 14 else 0.0))
				line.append(q)
				face.append(out * cos(x * wide) + Vector3.BACK * sin(x * wide))
				tint.append(p.metal if pts.size() >= 5 else hide.lightened(0.16 * (1.0 - absf(x)) * (1.0 - u * 0.5)).darkened(0.12 * absf(x)))
			pts.append(line)
			cols.append(tint)
			outs.append(face)
		H.grid(b, pts, cols, outs)
	var path := []
	var faces := []
	for k in 7:
		path.append(spot.call(lerpf(-0.036, 0.022, k / 6.0), 0.0, 0.0085))
		faces.append(((path[-1] as Vector3) - Vector3(0, 0, -0.016) - down * minf(0.0, lerpf(-0.036, 0.022, k / 6.0)) * 0.2).normalized())
	S.lay(b, path, faces, 0.036 * size, "leaf", [p.cloth, p.moss], p.metal, {"band": 0.003, "round": 0.1, "vein": p.edge, "rib": 0.12})


## A quiver from its middle [param at] up along [param dir], its arrows fletched in ivory
## and green, hung from the belt by two straps.
static func _quiver(b: Dictionary, p: Dictionary, at: Vector3, dir: Vector3) -> void:
	var y := dir.normalized()
	var z := Vector3(-0.35, 0.1, -1.0)
	z = (z - y * z.dot(y)).normalized()
	var ax := Basis(y.cross(z), y, z)
	var hide: Color = p.tan
	var dark: Color = p.hide
	K.lathe(b, at, ax, [[0.092, 0.029, dark.darkened(0.45)], [0.1, 0.0375, p.edge], [0.096, 0.0405, p.metal], [0.086, 0.0395, p.metal], [0.083, 0.037, p.metal], [0.083, 0.0365, p.cloth], [0.06, 0.036, p.cloth], [0.06, 0.038, p.metal], [0.054, 0.038, p.metal], [0.054, 0.0352, hide.lightened(0.1)],
		[-0.03, 0.031, hide], [-0.072, 0.0285, hide.darkened(0.14)], [-0.072, 0.031, p.metal], [-0.09, 0.0295, p.metal], [-0.106, 0.02, p.edge], [-0.116, 0.0, p.metal]], 11)
	K.lathe(b, at, ax, [[0.0905, 0.0, dark.darkened(0.6)], [0.09, 0.032, dark.darkened(0.6)]], 9)
	S.petal(b, at + ax * Vector3(0, -0.06, 0.03), S.aim(y, z), 0.1, 0.036, [p.cloth, p.moss], p.metal, {"rows": 6, "band": 0.0035, "round": 0.2, "vein": p.edge})
	# The arrows.
	for k in 6:
		var a := TAU * k / 6.0 + 0.3
		var off := Vector3(sin(a), 0, cos(a)) * (0.019 if k < 5 else 0.0)
		var lean := Vector3(off.x * 2.2, 1, off.z * 2.2).normalized()
		var foot := at + ax * (off + Vector3(0, 0.085, 0))
		var up := ax * lean
		var tall: float = [0.082, 0.096, 0.088, 0.1, 0.08, 0.108][k]
		K.tube(b, [foot, foot + up * tall], [0.0028], [p.ivory], 4)
		for v in 3:
			var t := TAU * v / 3.0 + k
			var out := ax * Vector3(sin(t), 0, cos(t))
			var flat := up.cross(out)
			var vane: Color = F.feather(p.ivory if (k + v) % 3 > 0 else p.moss) if k % 2 == 0 else F.feather(p.cloth if v > 0 else p.ivory)
			var root := foot + up * (tall - 0.05)
			H.grid(b, [[root, root + up * 0.018, root + up * 0.046, root + up * 0.05], [root + up * 0.002, root + up * 0.014 + out * 0.013, root + up * 0.055 + out * 0.0145, root + up * 0.05]], [[vane, vane, vane, vane], [vane.darkened(0.1), vane, vane.lightened(0.1), vane]], flat)
	# The straps.
	for s: float in [0.045, -0.045]:
		var root := at + ax * Vector3(0, s, 0)
		var belt := Vector3(clampf(root.x + 0.05 * s / 0.045, -0.1, 0.05), 0.15, -0.088)
		K.sash(b, [belt, belt.lerp(root, 0.5) + Vector3(0, 0, -0.018), root + Vector3(0, 0, -0.03)], 0.018, 0.018, [dark, dark], p.metal, Vector3(0, 0.3, -1), 0.0025)


## His jerkin's tails: two leaves behind, lined in tan hide.
static func _tails(b: Dictionary, p: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		var yaw := 180.0 - s * 27.0
		var a := deg_to_rad(yaw)
		var at := Vector3(sin(a) * 0.108, 0.13, cos(a) * 0.1)
		for face: float in [1.0, -1.0]:
			S.petal(b, at, S.facing(yaw, 9.0, s * 5.0) * Basis.from_scale(Vector3(1, 1, face)), 0.205, 0.094, [p.cloth, p.cloth, (p.cloth as Color).lightened(0.06)] if face > 0.0 else [p.hide, p.tan], p.metal, {"rows": 7, "band": 0.0045, "round": 0.12, "bend": -0.16 * face, "cut": "petal", "vein": p.metal if face > 0.0 else null, "rib": 0.06})


## Her skirt's train: broad leaves behind and at the sides, nothing before.
static func _petals(b: Dictionary, p: Dictionary) -> void:
	for k: int in [0, 4, 1, 3, 2]:
		var yaw := 180.0 + (k - 2) * 40.0
		var far := absf(k - 2.0)
		var a := deg_to_rad(yaw)
		var lay := 0.004 * (2.0 - far)
		var at := Vector3(sin(a) * (0.118 + lay), 0.135, cos(a) * (0.1 + lay) - 0.004)
		var fill: Array = [p.cloth, (p.cloth as Color).lightened(0.06), (p.cloth as Color).lerp(p.moss, 0.45)]
		S.petal(b, at, S.facing(yaw, [11.0, 15.0, 18.0][int(far)], (k - 2) * -3.0), [0.23, 0.205, 0.165][int(far)], [0.108, 0.1, 0.09][int(far)], fill, p.metal, {"rows": 8, "band": 0.0038, "round": 0.13, "bend": [-0.3, -0.38, -0.5][int(far)], "cut": "petal", "vein": p.metal, "rib": 0.05})


# --- The bow ------------------------------------------------------------------------------

const UP := 0.81   ## the string's nocks over and under the hand
const LOW := 0.67


## The bow, drawn flat as BowArms does (the limbs along Y, their back to -x) and turned into the
## hand by its own take(): the string stays where the draw looks for it.
static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	var flat := StarGearArt._builder()
	for side: float in [-1.0, 1.0]:
		var tall := UP if side > 0.0 else LOW
		var path := T.curve([Vector3(0.0, 0.05, 0), Vector3(-0.035, 0.19, 0), Vector3(-0.15, 0.37, 0), Vector3(-0.24, 0.58, 0), Vector3(-0.205, 0.8, 0), Vector3(-0.07, 0.98, 0), Vector3(-0.015, 1.07, 0), Vector3(-0.045, 1.17, 0), Vector3(-0.135, 1.215, 0), Vector3(-0.19, 1.15, 0)].map(func(v: Vector3) -> Vector3: return Vector3(v.x, v.y * side * tall, 0)), 4)
		_limb(flat, p, path, side)
	_riser(flat, p)
	Bow.take(b, flat)
	Bow.cord(b, Vector3(-0.02, -LOW * 1.06, 0), Vector3(-0.02, UP * 1.06, 0), Color("fbf4dc"), true)


static func _limb(b: Dictionary, p: Dictionary, path: Array, side: float) -> void:
	var n := path.size()
	var wood: Color = p.wood
	# The heartwood, drawn out fine and curling over at the tip.
	var radii := []
	for i in n:
		radii.append(lerpf(0.05, 0.011, pow(float(i) / (n - 1), 0.85)))
	K.tube(b, path, radii, [wood.darkened(0.1), wood, wood.lightened(0.16), wood.lightened(0.3)], 7)
	# The leaf the limb has grown into: green edged in bronze, along its back.
	var blade := path.slice(3, 25)
	var back := []
	for i in blade.size():
		back.append((blade[i] as Vector3) + (_on(blade, i, side)[1] as Vector3) * 0.045)
	S.twice(b, back, Vector3.BACK, 0.2, "leaf", [p.dark, p.cloth, p.cloth, p.moss], p.metal, {"band": 0.014, "round": 0.1, "vein": p.edge, "rib": 0.1})
	# A bronze shoot wound about it, putting out three leaves.
	var vine := []
	var thin := []
	for i in 30:
		var u := i / 29.0
		var spot := _on(path, i, side)
		var a := u * TAU * 1.9 + 0.6
		var r := float(radii[i]) + 0.012
		vine.append((path[i] as Vector3) + (spot[1] as Vector3) * sin(a) * r + Vector3(0, 0, cos(a) * r))
		thin.append(lerpf(0.016, 0.007, u))
	K.tube(b, vine, thin, [p.metal, p.edge], 5)
	for k in 3:
		var i: int = [10, 17, 24][k]
		var spot := _on(path, i, side)
		S.twice(b, [path[i], (path[i] as Vector3) + ((spot[1] as Vector3) * -0.25 + (spot[0] as Vector3)) * 0.05, (path[i] as Vector3) + ((spot[1] as Vector3) * -0.5 + (spot[0] as Vector3)) * 0.1, (path[i] as Vector3) + ((spot[1] as Vector3) * -0.5 + (spot[0] as Vector3)) * 0.135], Vector3.BACK, 0.06 - 0.006 * k, "leaf", [p.cloth, p.moss], p.metal, {"band": 0.006, "round": 0.2})
	_collar(b, p, path, 25, 0.024)
	_collar(b, p, path, 4, 0.052)
	# A leaf of bronze springs from the curl.
	var tip: Vector3 = path[29]
	S.twice(b, [tip, tip + Vector3(0.012, side * 0.05, 0), tip + Vector3(0.004, side * 0.11, 0), tip + Vector3(-0.03, side * 0.165, 0)], Vector3.BACK, 0.066, "leaf", [p.cloth, p.moss], p.metal, {"band": 0.007, "round": 0.2, "vein": p.edge})
	T.turn(b, path[-1], Basis.IDENTITY, [Vector2(0.0, 0.024), Vector2(0.02, 0.012), Vector2(0.024, 0.0), Vector2(0.02, -0.012), Vector2(0.0, -0.024)], [p.edge, p.metal, p.edge], 7)


## Along a limb at point [param i]: [towards its tip, out from the string].
static func _on(path: Array, i: int, side: float) -> Array:
	var along: Vector3 = ((path[mini(i + 1, path.size() - 1)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
	return [along, Vector3(-along.y * side, along.x * side, 0)]


static func _collar(b: Dictionary, p: Dictionary, path: Array, i: int, r: float) -> void:
	var along: Vector3 = ((path[i + 1] as Vector3) - path[i - 1]).normalized()
	var at: Vector3 = path[i]
	K.tube(b, [at - along * 0.032, at - along * 0.026, at - along * 0.01, at + along * 0.01, at + along * 0.026, at + along * 0.032], [r * 0.9, r * 1.18, r * 1.04, r * 1.04, r * 1.18, r * 0.9], [p.edge, p.metal, p.metal, p.edge], 8)


## The grip in tan hide, a long leaf of bronze closing over it from either end.
static func _riser(b: Dictionary, p: Dictionary) -> void:
	var hide: Color = p.tan
	var rows := [[0.19, 0.036, p.edge], [0.18, 0.056, p.metal], [0.155, 0.058, p.metal], [0.145, 0.047, p.metal], [0.145, 0.047, hide]]
	for k in 7:
		rows.append([0.12 - 0.04 * k, 0.046 if k % 2 == 0 else 0.0415, hide if k % 2 == 0 else (p.hide as Color)])
	rows.append_array([[-0.145, 0.047, hide], [-0.145, 0.047, p.metal], [-0.155, 0.058, p.metal], [-0.18, 0.056, p.metal], [-0.19, 0.036, p.edge]])
	K.lathe(b, Vector3.ZERO, Basis.IDENTITY, rows, 10)
	for side: float in [-1.0, 1.0]:
		for f: float in [1.0, -1.0]:
			S.petal(b, Vector3(0.0, side * 0.165, 0.045 * f), S.aim(Vector3(-0.28, side, 0), Vector3(0, 0, f)), 0.2, 0.1, [p.metal, p.edge], p.metal, {"rows": 6, "band": 0.008, "round": 0.18, "bend": -0.25, "vein": p.edge})
			K.stone(b, Vector3(-0.014, side * 0.2, 0.068 * f), Basis.IDENTITY if f > 0.0 else Basis(Vector3.UP, PI), Vector3(0.02, 0.028, 0.018), p.gem, p.metal, "oval")
