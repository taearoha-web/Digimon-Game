extends RefCounted
## ลานพฤกษาแสง: the Tree of Light on its white and gold terrace, the four pavilions round the
## plaza (the elder's manor, the healing spring, the vault, the reward shop) and the plaza's
## gardens, lamps and garlands.

const Kit := preload("res://world/town/quarters/heart_kit.gd")
const Houses := preload("res://world/town/quarters/heart_houses.gd")

## The Tree of Light's crown: the main clouds of leaves (x, y, z, radius). They are wider than
## high (CROWN_FLAT); whoever hangs lights on the tree hangs them on these.
const CROWN: Array[Vector4] = [
	Vector4(10.6, 14.2, 3.4, 3.4), Vector4(6.4, 13.5, 8.4, 3.5), Vector4(0.5, 12.8, 10.5, 3.8), Vector4(-5.7, 13.8, 8.3, 3.8),
	Vector4(-10.8, 13.1, 1.6, 3.4), Vector4(-8.7, 13.7, -6.2, 4.0), Vector4(-2.1, 13.9, -10.2, 3.7), Vector4(4.1, 13.0, -10.0, 3.4),
	Vector4(9.5, 13.6, -5.3, 3.8), Vector4(6.9, 17.2, 3.7, 3.8), Vector4(1.9, 17.0, 7.6, 3.5), Vector4(-2.5, 18.2, 7.6, 4.4),
	Vector4(-7.6, 17.5, 3.1, 3.8), Vector4(-7.3, 17.4, -4.3, 3.5), Vector4(-2.2, 18.9, -8.5, 3.7), Vector4(4.1, 18.2, -8.2, 4.5),
	Vector4(8.4, 16.8, -3.9, 3.9), Vector4(5.4, 23.0, -0.4, 4.4), Vector4(1.7, 22.7, 5.4, 4.4), Vector4(-3.1, 23.5, 3.6, 3.8),
	Vector4(-4.4, 22.5, 0.1, 3.6), Vector4(-1.4, 22.0, -5.4, 3.5), Vector4(2.7, 22.7, -3.7, 4.2), Vector4(1.7, 27.1, 1.5, 3.2),
	Vector4(-2.4, 27.0, 0.7, 3.4), Vector4(1.1, 26.8, -2.0, 3.4), Vector4(0.2, 28.6, -0.2, 2.7),
]
## A crown cloud's height over its width.
const CROWN_FLAT := 0.74
## Where the trunk parts into its boughs.
const TRUNK_TOP := Vector3(0, 9.0, 0)
## The heart of light in the hollow of the trunk, facing south.
const HEART := Vector3(0, 4.2, 2.15)
## The top of the terrace.
const TERRACE_TOP := 0.72


static func build(t: TownBuild) -> void:
	t.solid_round(Vector3.ZERO, TownPlan.TERRACE)
	t.piece("TreeTrunk", Vector3.ZERO, 0.0, _trunk, {"view": TownBuild.SKYLINE})
	await t.pace()
	t.piece("TreeTerrace", Vector3.ZERO, 0.0, _terrace, {"shadow": false})
	await t.pace()
	t.piece("TreeCrown", Vector3.ZERO, 0.0, _crown, {"view": TownBuild.SKYLINE, "open": true, "shadow": false})
	await t.pace()
	var shade := t.piece("TreeShade", Vector3.ZERO, 0.0, _shade, {"view": TownBuild.FAR})
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	t.piece("TreeDrops", Vector3.ZERO, 0.0, _drops, {"open": true, "shadow": false})
	await t.pace()
	_pavilions(t)
	await t.pace()
	_plaza(t)


## The four pavilions, each facing the tree.
static func _pavilions(t: TownBuild) -> void:
	var P := TownPlan
	var face := func(p: Vector3) -> float: return atan2(-p.x, -p.z)
	t.piece("ElderHouse", P.ELDER_HOUSE, face.call(P.ELDER_HOUSE), Houses.elder)
	t.piece("HealSpring", P.HEAL_SPRING, face.call(P.HEAL_SPRING), Houses.spring)
	t.piece("HealDome", P.HEAL_SPRING, face.call(P.HEAL_SPRING), Houses.spring_top, {"open": true})
	t.piece("Vault", P.VAULT, face.call(P.VAULT), Houses.vault)
	t.piece("RewardHouse", P.REWARD_HOUSE, face.call(P.REWARD_HOUSE), Houses.reward)
	t.piece("RewardAwning", P.REWARD_HOUSE, face.call(P.REWARD_HOUSE), Houses.reward_awning, {"open": true})
	for s: Array in [[P.ELDER_HOUSE, "บ้านผู้ใหญ่บ้าน", Vector3(-1.9, 3.1, 3.86), 0.85, Color("fff0c0")], [P.HEAL_SPRING, "น้ำพุรักษา", Vector3(0, 4.36, 4.72), 0.72, Color("fff6d8")],
			[P.VAULT, "คลังสมบัติ", Vector3(0, 4.76, 5.2), 0.85, Color("ffe28a")], [P.REWARD_HOUSE, "ร้านรางวัล", Vector3(0, 4.97, 4.12), 1.0, Color("ff6fa6")]]:
		var house: Vector3 = s[0]
		var turn: float = face.call(house)
		t.sign(s[1], house + (s[2] as Vector3).rotated(Vector3.UP, turn), turn, s[3], s[4])
	var yaw: float = face.call(P.ELDER_HOUSE)
	t.solid(P.ELDER_HOUSE + Vector3(0, 0, 0.2).rotated(Vector3.UP, yaw), Vector3(9.4, 5.0, 7.4), yaw)
	t.solid_round(P.HEAL_SPRING, 5.4)
	t.solid_round(P.VAULT, 5.4, 5.0)
	t.solid(P.REWARD_HOUSE + Vector3(0, 0, 0.3).rotated(Vector3.UP, face.call(P.REWARD_HOUSE)), Vector3(8.0, 5.0, 8.4), face.call(P.REWARD_HOUSE))



# --- The plaza --------------------------------------------------------------------------------

## Lamps in a ring with garlands of little lights before the pavilions, fountains beside the
## ways north and south, crystal gardens with benches beside those east and west.
static func _plaza(t: TownBuild) -> void:
	var lamps: Array[Transform3D] = []
	var wells: Array[Transform3D] = []
	var gardens: Array[Transform3D] = []
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var p := Vector3(sin(a), 0, cos(a)) * LAMP_RING
		lamps.append(TownBuild.put(p.x, p.z, 1.0, a + PI))
		t.solid_round(p, 0.35, 3.0)
	for i in 8:
		var axis := (i / 2) * PI * 0.5
		var a := axis + (0.36 if i % 2 else -0.36)
		var p := Vector3(sin(a), 0, cos(a)) * 24.0
		if (i / 2) % 2 == 0:
			wells.append(TownBuild.put(p.x, p.z, 1.0, a + PI))
		else:
			gardens.append(TownBuild.put(p.x, p.z, 1.0, a + PI))
		t.solid_round(p, 1.9, 1.4)
	t.scatter("PlazaLamp", _plaza_lamp, lamps, {"shadow": true})
	t.scatter("PlazaWell", _well, wells, {"shadow": true})
	t.scatter("PlazaGarden", _garden, gardens, {"shadow": true})
	t.piece("PlazaGarlands", Vector3.ZERO, 0.0, _garlands, {"open": true, "shadow": false, "view": TownBuild.NEAR + 15.0})


## How far from the tree the ring of lamps stands.
const LAMP_RING := 19.6


## A tall lamp, a banner of the town's tree on one side, a basket of flowers on the other.
static func _plaza_lamp(k: TownKit) -> void:
	k.lamp(Vector3.ZERO, 6.0, TownKit.WARM_LIGHT, Color("d9cdea"))
	Kit.cushion(k, Vector3(0, 0.18, 0), Vector3(1.5, 0.55, 1.5), [Color("ff8fb8"), Color("fff2f6"), Color("ffd35c")], 11, 0.2, 3)
	k.of(TownKit.GOLD, func() -> void:
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(0, 4.1, 0), Vector3(s * 0.45, 4.35, 0), Vector3(s * 0.95, 4.2, 0)], [0.04, 0.035, 0.03], TownKit.TRIM_GOLD, 4)
			k.ball(Vector3(s * 0.98, 4.18, 0), Vector3.ONE * 0.14, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 5, 4))
	k.banner(Vector3(0.6, 4.1, 0.0), Basis.IDENTITY, 0.75, 1.9, Color("3f78d6"))
	_crest(k, Vector3(0.6, 3.15, 0.05), Basis.IDENTITY, 0.36)
	k.of(TownKit.PAINT, func() -> void: k.post(Vector3(-0.8, 4.2, 0), Vector3(-0.8, 3.55, 0), 0.015, 0.015, TownKit.TIMBER_LOW, 3))
	Kit.cushion(k, Vector3(-0.8, 3.4, 0), Vector3(0.95, 0.7, 0.95), [Color("ff8fb8"), Color("c39bff"), Color("fff2f6")], 12, 0.18, 8)


## The town's crest: a shining tree in gold.
static func _crest(k: TownKit, centre: Vector3, turn: Basis, r: float) -> void:
	k.of(TownKit.GOLD, func() -> void:
		k.box(centre + turn * Vector3(0, -r * 0.55, 0), Vector3(r * 0.24, r * 0.9, 0.04), TownKit.TRIM_GOLD, turn, 0.0, 0.6)
		for p: Array in [[0.0, 0.42, 0.62], [-0.5, 0.05, 0.46], [0.5, 0.05, 0.46]]:
			Kit.medal(k, centre + turn * Vector3(float(p[0]) * r, float(p[1]) * r, 0.0), turn, Kit.round_line(float(p[2]) * r, 8), Vector2.ZERO, 0.07, TownKit.TRIM_GOLD, Color("fff0b0")))


## A small fountain: three bowls of marble, water that shines, flowers round it.
static func _well(k: TownKit) -> void:
	var white := TownKit.IVORY
	var shade := TownKit.MARBLE_LOW
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[1.75, 0.0], [1.75, 0.12], [1.55, 0.2], [1.62, 0.52], [1.5, 0.62], [1.36, 0.52], [1.3, 0.3]], shade, 18, white)
		Kit.lathe(k, Vector3.ZERO, [[0.3, 0.3], [0.2, 0.7], [0.24, 1.1], [0.78, 1.36], [0.8, 1.46], [0.62, 1.42]], shade, 12, white)
		Kit.lathe(k, Vector3(0, 1.4, 0), [[0.16, 0.0], [0.12, 0.4], [0.4, 0.62], [0.42, 0.7], [0.3, 0.66]], shade, 10, white))
	k.of(TownKit.GOLD, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[1.62, 0.5], [1.68, 0.57], [1.52, 0.64]], TownKit.TRIM_GOLD, 18)
		Kit.lathe(k, Vector3.ZERO, [[0.8, 1.38], [0.85, 1.44], [0.74, 1.49]], TownKit.TRIM_GOLD, 12))
	k.of(TownKit.MAGIC, func() -> void:
		Kit.ring(k, Vector3(0, 0.46, 0), 0.0, 1.42, Color("d8fff6"), Color("5fd0ee"), 14)
		Kit.ring(k, Vector3(0, 1.45, 0), 0.0, 0.72, Color("d8fff6"), Color("5fd0ee"), 12)
		Kit.ring(k, Vector3(0, 2.08, 0), 0.0, 0.36, Color("d8fff6"), Color("5fd0ee"), 8))
	Kit.arcs(k, Vector3.ZERO, 0.74, 1.46, 1.14, 0.47, 9)
	Kit.arcs(k, Vector3.ZERO, 0.38, 2.1, 0.6, 1.47, 6, 0.04)
	k.shard(Vector3(0, 2.55, 0), 0.2, 0.85, Color("7fe8ff"))
	k.light(Vector3(0, 2.5, 0), Color("9ff0ff"), 1.0)
	for i in 10:
		var a := TAU * i / 10.0
		Kit.cushion(k, Vector3(cos(a) * 2.05, 0.12, sin(a) * 2.05), Vector3(1.25, 0.62 + 0.12 * sin(i * 2.0), 0.95), [Color("ff8fb8"), Color("fff2f6")] if i % 2 else [Color("ffd35c"), Color("ffb08a")], 8, 0.2, i)


## A garden of crystals in a round bed, half ringed by a marble bench facing the tree (+z).
static func _garden(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void: Kit.lathe(k, Vector3.ZERO, [[1.7, 0.0], [1.7, 0.36], [1.55, 0.46], [1.4, 0.36]], TownKit.MARBLE_LOW, 18, TownKit.IVORY))
	k.of(TownKit.GOLD, func() -> void: Kit.lathe(k, Vector3.ZERO, [[1.71, 0.3], [1.76, 0.36], [1.68, 0.42]], TownKit.TRIM_GOLD, 18))
	k.crystal(Vector3(0, 0.3, 0), 0.52, 3.3, Color("9a8cff"), Basis(Vector3.BACK, 0.04))
	for c: Array in [[0.55, 0.1, 0.32, 2.0, -0.28, "6fd8ff"], [-0.55, 0.15, 0.34, 1.7, 0.3, "ff9ccb"], [0.15, 0.6, 0.26, 1.2, 0.05, "7ff0dc"], [-0.2, -0.6, 0.3, 1.9, 0.1, "6fd8ff"]]:
		k.crystal(Vector3(c[0], 0.3, c[1]), c[2], c[3], Color(String(c[5])), Basis(Vector3.BACK, c[4]))
	k.light(Vector3(0, 2.2, 0), Color("b8a8ff"), 1.5)
	for i in 8:
		var a := TAU * i / 8.0
		Kit.cushion(k, Vector3(cos(a) * 1.05, 0.4, sin(a) * 1.05), Vector3(0.95, 0.55, 0.9), [Color("c39bff"), Color("fff2f6"), Color("ffc8ec")], 5, 0.19, i)
	# The bench: a seat in an arc on five feet.
	k.of(TownKit.PAINT, func() -> void:
		var n := 9
		for i in n:
			var a := lerpf(-1.15, 1.15, float(i) / n)
			var b := lerpf(-1.15, 1.15, float(i + 1) / n)
			var pa := Vector3(sin(a), 0, cos(a))
			var pb := Vector3(sin(b), 0, cos(b))
			for part: Array in [[1.95, 2.5, 0.5], [1.84, 1.95, 0.98]]:
				var r0: float = part[0]
				var r1: float = part[1]
				var y: float = part[2]
				var up := Vector3(0, y, 0)
				var low := Vector3(0, y - 0.12 if y < 0.6 else 0.5, 0)
				k.quad(pa * r0 + up, pb * r0 + up, pb * r1 + up, pa * r1 + up, TownKit.IVORY)
				k.quad(pa * r1 + up, pb * r1 + up, pb * r1 + low, pa * r1 + low, TownKit.IVORY, TownKit.MARBLE)
			if i % 2 == 0:
				var c := (a + b) * 0.5
				k.box(Vector3(sin(c), 0, cos(c)) * 2.2 + Vector3(0, 0.19, 0), Vector3(0.16, 0.38, 0.42), TownKit.MARBLE_LOW, Basis(Vector3.UP, c)))


## Garlands and little lights from lamp to lamp before each pavilion; the ways stay open.
static func _garlands(k: TownKit) -> void:
	for i in 4:
		var a := TAU * (i * 2 + 0.5) / 8.0
		var b := TAU * (i * 2 + 1.5) / 8.0
		var from := Vector3(sin(a) * LAMP_RING, 6.15, cos(a) * LAMP_RING)
		var to := Vector3(sin(b) * LAMP_RING, 6.15, cos(b) * LAMP_RING)
		Kit.flags(k, from, to, [Color("ffd35c"), Color("ff8fb8"), Color("7fe8ff"), Color("fff2f6"), Color("c39bff")], 0.5)
		Kit.bulbs(k, from + Vector3(0, 0.25, 0), to + Vector3(0, 0.25, 0), [Color("ffd98a"), Color("fff0c0")], 0.15)


# --- The Tree of Light ------------------------------------------------------------------------

## The crown's colours at height `y`: under, side and top of a cloud there: fresh jade, then
## gold-green, blossom gold, and pink at the very top.
static func _tones(y: float) -> Array:
	var under := [Color("3cb89a"), Color("74cc88"), Color("b8dc6c"), Color("ffd27e"), Color("ffb2b4"), Color("f48ac0")]
	var side := [Color("74dcaa"), Color("a8e67e"), Color("e4ea70"), Color("ffe590"), Color("ffcac4"), Color("ffaad4")]
	var at := clampf((y - 11.0) / 18.5, 0.0, 1.0) * (side.size() - 1)
	var low := int(minf(at, side.size() - 2))
	var mid: Color = (side[low] as Color).lerp(side[low + 1], at - low)
	var foot: Color = (under[low] as Color).lerp(under[low + 1], at - low)
	var next := mini(low + 1, side.size() - 1)
	var top: Color = (side[next] as Color).lerp(side[mini(low + 2, side.size() - 1)], at - low)
	return [foot, mid, top.lightened(0.16)]


## The knots of one strand of the trunk: from a root's tip up through the trunk into a bough.
static func _strand(i: int) -> Array:
	var a0 := TAU * (i + 0.5) / 8.0
	var wave := sin(i * 2.7)
	var knots := []
	# [distance from the middle, height, thickness]
	var form := [[6.5 + 0.3 * wave, 0.35, 0.14], [5.4, 1.05 + 0.35 * wave, 0.40], [4.2, 1.15 + 0.25 * wave, 0.60], [3.0, 1.7, 0.92], [2.25, 3.0, 0.98], [1.75, 4.6, 0.86],
		[1.35, 6.4, 0.80], [1.4, 8.2, 0.74], [2.3, 9.9, 0.64], [4.3, 11.2 + 0.4 * wave, 0.50], [6.8, 12.4 + 0.5 * wave, 0.34], [9.2, 13.2 + 0.4 * wave, 0.12]]
	for f: Array in form:
		var y: float = f[1]
		var a := a0 + 0.115 * (y - 4.2) + 0.10 * sin(i * 1.9 + y * 0.8)
		if y < 1.6:
			a += (1.6 - y) * 0.14 * wave
		# The strands in front part round the heart's hollow.
		var off := wrapf(a - PI * 0.5, -PI, PI)
		if absf(off) < 0.75:
			var open := clampf(1.0 - absf(y - 4.2) / 2.9, 0.0, 1.0) if y > 2.5 else 0.75
			a = PI * 0.5 + signf(off) * lerpf(absf(off), 0.80, open)
		knots.append([Vector3(cos(a) * float(f[0]), y, sin(a) * float(f[0])), float(f[2])])
	return knots


static func _trunk(k: TownKit) -> void:
	var low := Color("85604a")
	var high := Color("e6bf92")
	for i in 8:
		var knots := _strand(i)
		var pts := Kit.smooth(knots.map(func(e: Array) -> Vector3: return e[0]), 3)
		var rad := Kit.smooth(knots.map(func(e: Array) -> float: return e[1]), 3)
		Kit.limb(k, pts, rad, 9, 0.85, low, high)
		# A vein of light climbs every strand, out on its skin.
		var line := []
		for j in range(7, 27):
			var p: Vector3 = pts[j]
			var out := Vector3(p.x, 0, p.z).normalized()
			var side := out.cross(Vector3.UP)
			line.append(p + (out * cos(0.5 * sin(j * 0.55 + i)) + side * 0.55 * sin(j * 0.55 + i)).normalized() * float(rad[j]) * 1.02)
		Kit.vein(k, line, 0.075, Color("6ff2dc"), Color("fff0a0"))
		# A bough forks off into the crown's second storey.
		var a := TAU * (i + 0.9) / 8.0
		var from: Vector3 = pts[25]
		Kit.limb(k, Kit.smooth([from, Vector3(cos(a) * 4.2, 13.4, sin(a) * 4.2), Vector3(cos(a) * 6.0, 16.6, sin(a) * 6.0)], 3), [0.42, 0.40, 0.36, 0.32, 0.26, 0.18, 0.08], 6, 0.6, low, high)
	# The roots between them, smaller, arching over the water.
	for i in 8:
		var a := TAU * i / 8.0 + 0.12 * sin(i * 3.0)
		if i == 2:
			continue
		var bend := 0.22 * sin(i * 4.1)
		var high_up := 1.15 + 0.3 * sin(i * 2.2)
		var spots := [[2.4, 1.5, 0.0], [3.6, high_up, 0.3], [4.8, high_up * 0.92, 0.7], [5.7, 0.62, 1.0], [6.05, 0.3, 1.1]]
		var pts := spots.map(func(e: Array) -> Vector3: return Vector3(cos(a + bend * float(e[2])) * float(e[0]), e[1], sin(a + bend * float(e[2])) * float(e[0])))
		Kit.limb(k, Kit.smooth(pts, 3), Kit.smooth([0.5, 0.36, 0.28, 0.2, 0.1], 3), 6, 1.0, low, high)
	# The heart wood, up to the top of the crown.
	Kit.limb(k, Kit.smooth([Vector3(0, 0.4, -0.4), Vector3(0, 2.4, -0.7), Vector3(0, 4.4, -1.0), Vector3(0, 6.6, -0.3), Vector3(0.2, 10.0, 0), Vector3(-0.3, 15.0, 0.2), Vector3(0.3, 20.5, 0), Vector3(0.2, 26.0, 0)], 2),
		Kit.smooth([2.4, 1.3, 1.0, 1.0, 1.0, 0.7, 0.45, 0.12], 2), 8, 0.0, low.darkened(0.25), high.darkened(0.2))
	_hollow(k, low, high)


## The hollow in the trunk with the heart of light in it.
static func _hollow(k: TownKit, low: Color, high: Color) -> void:
	var facing := Basis(Vector3.RIGHT, PI * 0.5)
	var tall := Basis.from_scale(Vector3(1.0, 1.32, 1.0))
	k.of(TownKit.MAGIC, func() -> void:
		Kit.lathe(k, HEART + Vector3(0, 0, -0.35), [[0.0, -0.8], [0.7, -0.62], [1.1, -0.2], [1.24, 0.25]], Color("ffcf7a"), 14, Color("5c2f2a"), false, tall * facing))
	# The lip: two gnarled boughs grown round it.
	var pts := []
	var rad := []
	for i in 17:
		var a := TAU * i / 16.0
		pts.append(HEART + Vector3(sin(a) * 1.34, cos(a) * 1.78, -0.12 - 0.28 * absf(sin(a)) + 0.10 * sin(a * 3.0)))
		rad.append(0.30 + 0.09 * sin(a * 2.0 + 0.6) + 0.05 * sin(a * 5.0))
	Kit.limb(k, pts, rad, 7, 0.9, low.lightened(0.06), high, 2, 0.8)
	k.of(TownKit.CRYSTAL, func() -> void:
		Kit.medal(k, HEART, Basis.IDENTITY, Kit.heart_line(1.75), Vector2(0, 0.1), 0.52, Color("e8407f"), Color("ff9cc4")))
	k.light(HEART + Vector3(0, 0, 0.6), Color("ff8fc0"), 1.5)
	# Small crystals grown at its foot.
	for c: Array in [[-0.62, -1.42, 0.2, 0.75, 0.35], [0.0, -1.62, 0.22, 0.62, 0.0], [0.58, -1.45, 0.18, 0.85, -0.3], [0.95, -1.05, 0.13, 0.5, -0.7], [-0.98, -1.05, 0.13, 0.45, 0.7]]:
		k.crystal(HEART + Vector3(c[0], c[1], 0.05), c[2], c[3], Color("7fe8ff"), Basis(Vector3.BACK, c[4]), 5)


static func _terrace(k: TownKit) -> void:
	var top := TERRACE_TOP
	k.tower(Vector3.ZERO, [[7.2, 0.0], [7.05, 0.5]], TownKit.MARBLE, TownKit.STONE, 32)
	k.of(TownKit.PAINT, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[7.05, 0.5], [7.24, 0.56], [7.24, 0.68], [7.16, top], [6.86, top], [6.84, 0.6]], TownKit.MARBLE.darkened(0.06), 32, TownKit.IVORY)
		Kit.lathe(k, Vector3.ZERO, [[6.18, 0.6], [6.16, top + 0.06], [5.92, top + 0.06], [5.9, 0.4]], TownKit.MARBLE.darkened(0.04), 32, TownKit.IVORY)
		Kit.ring(k, Vector3(0, 0.6, 0), 6.1, 6.9, Color("6b4a3a"), Color("6b4a3a"), 32)
		# The mound the tree grows from.
		Kit.lathe(k, Vector3.ZERO, [[3.7, 0.45], [3.2, 0.85], [2.2, 1.25], [1.2, 1.5]], Color("4f8a48"), 16, Color("8bc766")))
	k.of(TownKit.GOLD, func() -> void:
		Kit.lathe(k, Vector3.ZERO, [[7.12, 0.42], [7.2, 0.46], [7.1, 0.5]], TownKit.TRIM_GOLD, 32)
		Kit.lathe(k, Vector3.ZERO, [[6.2, top + 0.02], [6.04, top + 0.12], [5.9, top + 0.02]], TownKit.TRIM_GOLD, 32))
	k.of(TownKit.MAGIC, func() -> void:
		Kit.ring(k, Vector3(0, 0.58, 0), 3.2, 4.6, Color("d8fff0"), Color("7ff0e2"), 24)
		Kit.ring(k, Vector3(0, 0.58, 0), 4.6, 5.95, Color("7ff0e2"), Color("46b8e6"), 24))
	# Lotus lights on the water.
	for i in 9:
		var a := TAU * (i + 0.3) / 9.0
		var p := Vector3(cos(a), 0, sin(a)) * (5.2 + 0.35 * sin(i * 2.6)) + Vector3(0, 0.62, 0)
		k.of(TownKit.PAINT, func() -> void: Kit.ring(k, p, 0.0, 0.42, Color("7fd07a"), Color("4fa862"), 8))
		k.of(TownKit.MAGIC, func() -> void:
			for j in 6:
				var b := TAU * j / 6.0
				var out := Vector3(cos(b), 0, sin(b))
				k.tri(p + out * 0.06, p + out * 0.18 + Vector3(-out.z * 0.12, 0.16, out.x * 0.12), p + out * 0.34 + Vector3(0, 0.26, 0), Color("ff8fc4"), Color("ffc4e0"), Color("fff2fa"))
				k.tri(p + out * 0.06, p + out * 0.34 + Vector3(0, 0.26, 0), p + out * 0.18 + Vector3(out.z * 0.12, 0.16, -out.x * 0.12), Color("ff8fc4"), Color("fff2fa"), Color("ffc4e0")))
		k.light(p + Vector3(0, 0.25, 0), Color("ffc4e0"), 0.5)
	# The border of flowers, open at the four steps.
	var n := 36
	for i in n:
		var a := TAU * (i + 0.5) / n
		if minf(fposmod(a, PI * 0.5), PI * 0.5 - fposmod(a, PI * 0.5)) < 0.2:
			continue
		var cols: Array = [[Color("ff8fb8"), Color("fff2f6")], [Color("ffd35c"), Color("fff7e0")], [Color("c39bff"), Color("ffc8ec")]][(i / 2) % 3]
		Kit.cushion(k, Vector3(cos(a) * 6.52, 0.7, sin(a) * 6.52), Vector3(1.25, 0.62 + 0.14 * sin(i * 2.2), 1.0), cols, 7, 0.23, i)
	# Four flights of three marble steps, a gold orb either side.
	for i in 4:
		k.on(Vector3.ZERO, i * PI * 0.5, func() -> void:
			for s in 3:
				k.of(TownKit.PAINT, func() -> void: k.box(Vector3(0, 0.12 + 0.24 * s, 6.92 - 0.36 * s), Vector3(2.5, 0.25 + 0.0 * s, 1.36 - 0.3 * s), TownKit.IVORY, Basis.IDENTITY, 0.14))
				k.of(TownKit.GOLD, func() -> void: k.box(Vector3(0, 0.235 + 0.24 * s, 7.6 - 0.51 * s), Vector3(2.5, 0.04, 0.05), TownKit.TRIM_GOLD))
			for s: float in [-1.0, 1.0]:
				k.of(TownKit.PAINT, func() -> void: Kit.lathe(k, Vector3(s * 1.5, 0, 7.12), [[0.3, 0.0], [0.24, 0.12], [0.2, 0.8], [0.3, 0.92], [0.3, 1.0]], TownKit.MARBLE, 8, TownKit.IVORY))
				k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(s * 1.5, 1.2, 7.12), Vector3.ONE * 0.42, Color("fff4c8"), Color("ffd98a"), 8, 6))
				k.light(Vector3(s * 1.5, 1.2, 7.12), TownKit.WARM_LIGHT, 0.9))


static func _crown(k: TownKit) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in CROWN.size():
		var c := CROWN[i]
		var centre := Vector3(c.x, c.y, c.z)
		var size := Vector3(c.w * 2.0, c.w * 2.0 * CROWN_FLAT, c.w * 2.0)
		var tones := _tones(c.y + 1.7 * sin(i * 2.4))
		Kit.cloud(k, centre, size, tones, 11, 7, i * 1.3, 2.1)
		var gold := (tones[1] as Color).lerp(Color("ffe88a"), 0.45)
		Kit.fringe(k, centre, size, 55, 1.0, [tones[1], tones[1], tones[2], tones[2], gold], rng, -0.5, 12)
		# Smaller clouds bud out of it, away from the trunk and upward.
		var a := atan2(c.z, c.x)
		for j in 2:
			var b := a + (0.95 if j else -0.8) + rng.randf_range(-0.25, 0.25)
			# Larger ones toward the top, so the crown is a dome and not a cone.
			var full := smoothstep(17.0, 23.0, c.y)
			var r := c.w * (rng.randf_range(0.42, 0.6) + 0.2 * full)
			var p := centre + Vector3(cos(b), 0, sin(b)) * c.w * (0.84 + 0.18 * full) + Vector3(0, rng.randf_range(-0.5, 1.7) - 0.6 * full, 0)
			var small := _tones(p.y + 1.2)
			var s := Vector3(r * 2.0, r * 1.6, r * 2.0)
			Kit.cloud(k, p, s, small, 8, 5, i + j * 2.1, 2.1)
			Kit.fringe(k, p, s, 14, 0.85, [small[1], small[2], small[2]], rng, -0.4, 8)
		# Fruit of light under its edge: golden, and at night the crown's own stars.
		var toward := a + 0.25 * sin(i * 5.0)
		var fruit := centre + Vector3(cos(toward), 0, sin(toward)) * c.w * 0.98 + Vector3(0, -0.62 * c.w * CROWN_FLAT * 0.55, 0)
		k.of(TownKit.MAGIC, func() -> void: k.ball(fruit, Vector3(0.62, 0.78, 0.62), Color("fff6c0"), Color("ffc84a"), 6, 4))
		k.light(fruit, Color("ffe08a"), 1.1)
	# Low boughs hang into the picture on both sides, leaving the heart free in front.
	for e: Array in [[0.35, 11.9, 10.2, 2.5], [0.02, 12.6, 9.6, 1.9], [-0.55, 12.2, 10.3, 2.3], [2.72, 12.0, 10.1, 2.5], [3.12, 12.7, 9.5, 1.9], [3.7, 12.1, 10.4, 2.4], [4.72, 11.6, 10.2, 2.4]]:
		var p := Vector3(cos(e[0]) * float(e[1]), e[2], sin(e[0]) * float(e[1]))
		var tones := _tones(12.6 + sin(float(e[0]) * 7.0))
		var s := Vector3(2.0, 1.7, 2.0) * float(e[3])
		Kit.cloud(k, p, s, tones, 9, 5, float(e[0]) * 3.0, 2.2)
		Kit.fringe(k, p, s, 20, 0.9, [tones[1], tones[2], tones[1]], rng, -0.6, 10)
	# The dark inside, so no sky shows through between the storeys.
	Kit.cloud(k, Vector3(0, 15.4, 0), Vector3(14.0, 8.0, 14.0), [Color("2a8a78"), Color("4aa870"), Color("7cc46c")], 10, 5, 0.4, 0.9)
	Kit.cloud(k, Vector3(0, 21.6, 0), Vector3(7.6, 8.6, 7.6), [Color("8fae58"), Color("d8c060"), Color("ffcf80")], 8, 5, 1.4, 0.9)


## What throws the crown's shadow: the clouds with few faces.
static func _shade(k: TownKit) -> void:
	for c in CROWN:
		k.ball(Vector3(c.x, c.y, c.z), Vector3(1.75, 1.75 * CROWN_FLAT, 1.75) * c.w, TownKit.GRASS, TownKit.GRASS, 6, 3)


## What hangs from the crown: curtains of wisteria, crystals and lanterns on long threads.
static func _drops(k: TownKit) -> void:
	for i in 15:
		var a := TAU * (i + 0.25) / 15.0
		var r := 9.6 + 1.5 * sin(i * 2.3)
		var along := Vector3(-sin(a), 0, cos(a))
		var mid := Vector3(cos(a) * r, 11.6, sin(a) * r)
		for j in 4:
			var long := 3.4 + 1.5 * sin(i * 1.7 + j * 1.1) + (0.8 if j == 1 else 0.0)
			var pink := i % 3 == 0
			Kit.strand(k, mid + along * (j - 1.5) * 0.62 + Vector3(cos(a), 0, sin(a)) * 0.3 * sin(j * 2.0), long, Color("ff9ccb") if pink else Kit.LILAC, Color("fff0f6") if pink else Kit.LILAC_TIP, 0.55)
	for i in 16:
		var a := TAU * (i + 0.7) / 16.0
		var r := 5.4 + 3.4 * absf(sin(i * 1.9))
		var drop := 6.6 + 1.7 * sin(i * 2.9)
		var p := Vector3(cos(a) * r, drop, sin(a) * r)
		k.of(TownKit.PAINT, func() -> void: k.post(Vector3(p.x, 12.0, p.z), p + Vector3(0, 0.3, 0), 0.02, 0.02, Color("e8d8a0"), 3))
		if i % 3 == 0:
			k.lantern(p + Vector3(0, 0.4, 0), TownKit.WARM_LIGHT, 1.7)
		else:
			var col: Color = [Color("7fe8ff"), Color("ffd98a"), Color("ff9ccb")][i % 3]
			k.shard(p, 0.24, 1.15, col, Basis.IDENTITY, 5)
			k.light(p, col, 0.6)


# --- What moves -------------------------------------------------------------------------------

## A ring of crystals and leaves of light turns slowly round the trunk; so do the coin on the
## vault and the star on the reward shop.
static func life(t: TownBuild) -> void:
	var halo := t.piece("TreeHalo", Vector3(0, 6.6, 0), 0.0, _halo, {"open": true, "shadow": false})
	var turn := halo.create_tween().set_loops()
	turn.tween_property(halo, "rotation:y", TAU, 48.0).from(0.0)
	# The vault's great coin and the star over the reward shop.
	for s: Array in [["VaultCoin", TownPlan.VAULT + Vector3(0, 9.95, 0), Houses.vault_coin, 14.0], ["RewardStar", TownPlan.REWARD_HOUSE + Vector3(0, 9.3, 0), Houses.reward_star, 18.0]]:
		var node := t.piece(s[0], s[1], 0.0, s[2])
		node.create_tween().set_loops().tween_property(node, "rotation:y", TAU, float(s[3])).from(0.0)


static func _halo(k: TownKit) -> void:
	for i in 40:
		var f := i / 40.0
		var a := TAU * f * 2.0
		var r := 3.6 + 0.5 * sin(TAU * f * 5.0)
		var p := Vector3(cos(a) * r, -1.6 + 3.6 * f, sin(a) * r)
		var out := Vector3(cos(a), 0.4, sin(a)).normalized()
		var along := Vector3(-sin(a), 0.35, cos(a)).normalized()
		k.kind = TownKit.MAGIC
		Kit.leaf(k, p, out, along, 0.62, 0.22, Color("ffd76a") if i % 3 else Color("8ff5dc"), Color("fff8d8"), Vector2.ZERO, 0.0)
	k.kind = TownKit.PAINT
	for i in 6:
		var a := TAU * i / 6.0
		k.shard(Vector3(cos(a) * 4.3, 0.35 * sin(i * 2.0), sin(a) * 4.3), 0.2, 0.95, [Color("7fe8ff"), Color("ffd98a"), Color("ff9ccb")][i % 3], Basis.IDENTITY, 5)
