extends BossActs
## โพไซดอน ราชันสมุทรอสูร, the drowned king: he hurries for nobody, because the sea does the
## work. The trident in his right hand is a sceptre (it moves with his chest: he bows it,
## plants it, sweeps it); his free hand conducts. He stands on a swell that lifts him while he
## calls and drops him on the blow, and everything about him rolls like water.
##   maelstrom       stirs the air with his free hand, plants the trident: whirlpools open
##   glacial_bloom   folds up over a bud of ice, opens his arm: it flowers on the hero, then
##                   he stamps the trident and the waves round him freeze as they stand
##   tidal_tyrant:ult "เลวีอาธานกลืนสมุทร": a fin circles the hero, the beast's back breaks
##                   the ground behind him, and its jaws shut where he stood

const DEEP := Color("1c3f96")
const SEA := Color("2f6fd0")
const CREST := Color("62bdf2")
const FOAM := Color("eef8ff")
const ICE := Color("a9e6ff")
const CORAL := Color("d42848")
const GOLD := Color("f0b848")

const POSES := {
	# The swell under him rises and falls; the hand goes round over his head.
	"stir_l": {"arm_l": Vector3(-96, 34, 26), "hand_l": Vector3(-14, 0, 0), "chest": Vector3(-4, 26, 5), "head": Vector3(4, -14, -5), "up": 0.03, "roll": -5.0, "sway_cape": Vector3(16, 0, -8)},
	"stir_b": {"arm_l": Vector3(-34, 0, 84), "hand_l": Vector3(20, 0, 0), "chest": Vector3(-15, 4, 0), "head": Vector3(-16, 6, 0), "up": 0.07, "pitch": -5.0, "sway_cape": Vector3(24, 0, 0)},
	"stir_r": {"arm_l": Vector3(-128, -46, 6), "hand_l": Vector3(-10, 0, 0), "chest": Vector3(-4, -26, -5), "head": Vector3(2, 16, 5), "up": 0.09, "roll": 5.0, "sway_cape": Vector3(16, 0, 8)},
	"rise": {"arm_l": Vector3(-12, 0, 96), "hand_l": Vector3(10, 0, 0), "chest": Vector3(-24, 6, 0), "head": Vector3(-6, -6, 0), "up": 0.15, "pitch": -6.0, "squash": 1.07, "eyes": 1.2, "sway_cape": Vector3(34, 0, 0), "sway_hair": Vector3(24, 0, 0)},
	# The trident comes down with all of him behind it.
	"plant": {"arm_l": Vector3(-52, 0, 56), "hand_l": Vector3(24, 0, 0), "chest": Vector3(20, 16, 0), "head": Vector3(-20, -14, 0), "pitch": 7.0, "fwd": 0.04, "squash": 0.89, "eyes": 1.25, "sway_cape": Vector3(-22, 0, 0), "sway_beard": Vector3(-26, 0, 0)},
	"sweep_l": {"arm_l": Vector3(-74, 44, 26), "hand_l": Vector3(16, 0, 0), "chest": Vector3(8, 40, 6), "head": Vector3(-8, -30, 0), "yaw": 12.0, "roll": -4.0, "up": 0.03},
	"sweep_r": {"arm_l": Vector3(-78, -64, 4), "hand_l": Vector3(16, 0, 0), "chest": Vector3(16, -34, -6), "head": Vector3(-12, 26, 0), "yaw": -14.0, "roll": 5.0, "fwd": 0.03, "sway_cape": Vector3(10, 0, 16)},
	# The bud of ice, held to his heart; then the arm opens like a petal.
	"fold": {"arm_l": Vector3(-84, -66, 0), "hand_l": Vector3(-30, 0, 0), "chest": Vector3(24, -16, 0), "head": Vector3(20, 10, 0), "up": 0.01, "squash": 0.93, "eyes": 0.4, "sway_cape": Vector3(-14, 0, 0)},
	"fold_tight": {"arm_l": Vector3(-92, -76, -6), "hand_l": Vector3(-44, 0, 0), "chest": Vector3(33, -22, 0), "head": Vector3(26, 14, 0), "squash": 0.88, "eyes": 0.15, "shake": 0.5, "sway_cape": Vector3(-20, 0, 0)},
	"unfold": {"arm_l": Vector3(-88, 26, 40), "hand_l": Vector3(34, 0, 0), "chest": Vector3(-12, 26, 0), "head": Vector3(-8, -20, 0), "up": 0.06, "yaw": 8.0, "eyes": 1.3, "squash": 1.05, "sway_cape": Vector3(30, 0, 0)},
	# He calls down into the deep, draws it up, and shuts his fist on it.
	"call": {"arm_l": Vector3(-34, -14, 34), "hand_l": Vector3(44, 0, 0), "chest": Vector3(24, 14, 0), "head": Vector3(16, -8, 0), "up": 0.02, "eyes": 0.3, "squash": 0.95},
	"summon": {"arm_l": Vector3(-8, 0, 102), "hand_l": Vector3(24, 0, 0), "chest": Vector3(-28, 0, 0), "head": Vector3(-20, 0, 0), "up": 0.19, "pitch": -7.0, "squash": 1.08, "eyes": 1.3, "shake": 0.3, "sway_cape": Vector3(40, 0, 0), "sway_hair": Vector3(30, 0, 0), "sway": 2.0},
	"lead_l": {"arm_l": Vector3(-44, 26, 86), "hand_l": Vector3(10, 0, 0), "chest": Vector3(-8, 24, 5), "head": Vector3(-4, 0, 0), "up": 0.15, "yaw": 14.0, "roll": -5.0, "sway_cape": Vector3(24, 0, -10)},
	"lead_r": {"arm_l": Vector3(-128, -52, 6), "hand_l": Vector3(4, 0, 0), "chest": Vector3(-10, -24, -5), "head": Vector3(-4, 0, 0), "up": 0.17, "yaw": -14.0, "roll": 5.0, "sway_cape": Vector3(24, 0, 10)},
	"clench": {"arm_l": Vector3(-76, -30, 0), "hand_l": Vector3(-60, 0, 0), "chest": Vector3(27, 10, 0), "head": Vector3(-24, -6, 0), "pitch": 9.0, "fwd": 0.06, "squash": 0.89, "eyes": 1.3, "shake": 0.5, "sway_cape": Vector3(-26, 0, 0), "sway_beard": Vector3(-30, 0, 0)},
	# The plain blow: the trident brought down on somebody (the other is a slap of the sea).
	"chop_in": {"arm_l": Vector3(-20, 0, 50), "chest": Vector3(-26, -24, 0), "head": Vector3(8, 16, 0), "up": 0.05, "yaw": -12.0, "pitch": -5.0},
	"chop": {"arm_l": Vector3(20, 0, 54), "chest": Vector3(44, 34, 0), "head": Vector3(-34, -22, 0), "yaw": 10.0, "pitch": 12.0, "fwd": 0.12, "squash": 0.95, "sway_beard": Vector3(-30, 0, 0)},
	# Waking: two knocks of the sceptre (also when he is tired of waiting), and the sea stands up.
	"knock": {"chest": Vector3(-9, 0, 0), "head": Vector3(8, 0, 0), "up": 0.07, "eyes": 0.5, "arm_l": Vector3(-10, 0, 14)},
	"knocked": {"chest": Vector3(10, 0, 0), "head": Vector3(-8, 0, 0), "squash": 0.94, "arm_l": Vector3(-14, 0, 24), "sway_beard": Vector3(-16, 0, 0)},
	"reign": {"arm_l": Vector3(-12, 0, 92), "hand_l": Vector3(24, 0, 0), "chest": Vector3(-26, 0, 0), "head": Vector3(-26, 0, 0), "up": 0.17, "squash": 1.09, "shake": 0.8, "eyes": 1.35, "sway_cape": Vector3(44, 0, 0), "sway_hair": Vector3(30, 0, 0), "sway": 2.5},
	# At rest he strokes his beard.
	"stroke": {"arm_l": Vector3(-104, -84, 0), "hand_l": Vector3(-24, 0, 0), "chest": Vector3(3, -6, 0), "head": Vector3(6, 8, 4), "eyes": 0.5},
	"stroke2": {"arm_l": Vector3(-76, -80, 0), "hand_l": Vector3(-10, 0, 0), "chest": Vector3(5, -6, 0), "head": Vector3(-6, 8, 4), "eyes": 0.35, "sway_beard": Vector3(-14, 0, 0)},
	# The fall: the sea he is made of lets go of him, and he goes down into it.
	"reel": {"arm_l": Vector3(-20, 10, 92), "chest": Vector3(-28, -14, -8), "head": Vector3(-30, 0, 12), "pitch": -11.0, "eyes": 1.35, "sway_cape": Vector3(30, 0, 0)},
	"wane": {"arm_l": Vector3(-40, 0, 100), "hand_l": Vector3(30, 0, 0), "chest": Vector3(14, 8, 10), "head": Vector3(18, 0, 12), "up": -0.16, "roll": -7.0, "squash": 0.94, "eyes": 0.5},
	"drown": {"arm_l": Vector3(-50, 0, 118), "hand_l": Vector3(20, 0, 0), "chest": Vector3(8, 16, 14), "head": Vector3(-24, 0, 14), "up": -0.62, "roll": -10.0, "yaw": 26.0, "eyes": 0.08},
}

const ACTS := {
	"maelstrom": {"windup": [["stir_l", 0.28], ["stir_b", 0.22], ["stir_r", 0.22], ["rise", 0.28, BACK]], "release": [["plant", 0.1, IN], ["plant", 0.24], ["sweep_l", 0.28], ["sweep_r", 0.2, IN], ["sweep_r", 0.34], ["rest", 0.5]]},
	"glacial_bloom": {"windup": [["fold", 0.4], ["fold_tight", 0.6]], "release": [["unfold", 0.12, OUT], ["unfold", 0.26], ["stir_b", 0.32], ["plant", 0.1, IN], ["plant", 0.36], ["rest", 0.5]]},
	"tidal_tyrant:ult": {"windup": [["call", 0.35], ["summon", 0.65]], "release": [["lead_l", 0.24], ["lead_r", 0.7], ["summon", 0.45], ["clench", 0.11, IN], ["clench", 0.42], ["rest", 0.5]]},
	"attack": [
		{"windup": [["chop_in", 1.0]], "release": [["chop", 0.1, IN], ["chop", 0.18], ["rest", 0.42]]},
		{"windup": [["sweep_l", 1.0]], "release": [["sweep_r", 0.1, IN], ["sweep_r", 0.18], ["rest", 0.4]]},
	],
	"roar": {"play": [["knock", 0.16], ["knocked", 0.07, IN], ["knock", 0.16], ["knocked", 0.07, IN], ["reign", 0.34, BACK], ["reign", 0.6], ["rest", 0.45]]},
	"fidget": [
		{"play": [["stroke", 0.5], ["stroke2", 0.4], ["stroke", 0.35], ["stroke2", 0.4], ["rest", 0.5]]},
		{"play": [["knock", 0.24], ["knocked", 0.08, IN], ["knock", 0.22], ["knocked", 0.08, IN], ["knocked", 0.3], ["rest", 0.35]]},
	],
	"die": {"play": [["reel", 0.18, OUT], ["wane", 0.34], ["drown", 0.55, IN], ["drown", 0.12]]},
	"rear": {"windup": [["stir_l", 0.4], ["stir_b", 0.6]], "release": [["plant", 0.1, IN], ["plant", 0.32], ["rest", 0.45]]},
	"crouch": {"windup": [["fold", 0.4], ["fold_tight", 0.6]], "release": [["unfold", 0.12, OUT], ["unfold", 0.32], ["rest", 0.45]]},
	"raise": {"windup": [["call", 0.35], ["stir_b", 0.65]], "release": [["clench", 0.12, IN], ["clench", 0.34], ["rest", 0.45]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"tidal_tyrant:ult": {"th": "เลวีอาธานกลืนสมุทร", "style": "whirl", "slow": 2.0}}


## The beast swims round behind the hero, five times its back breaks the ground, then its
## jaws come up under the middle. The way toward the king stays open.
func plan(_key: String, _o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var way := 1.0 if rng.randf() < 0.5 else -1.0
	for i in 5:
		var d := f.rotated(Vector3.UP, way * (float(i) - 2.0) * 0.8)
		var hump := BossAttack._shot(h + d * 5.6, 1.9, 1.5 + 0.22 * float(i), 1.25, 0)
		hump["yaw"] = atan2(d.x, d.z) + way * PI * 0.5
		out.append(hump)
	out.append(BossAttack._shot(h, 3.3, 3.0, 1.5, 1))
	return out


## He is carried, not walking: the swell lifts him, tips him, sets him down.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var k := 0.35 + 0.65 * walk
	out["up"] = 0.012 + (0.012 + 0.014 * run) * sin(beat) * k
	out["roll"] = sin(beat + 0.9) * 0.07 * k
	out["pitch"] = cos(beat) * 0.04 * k + 0.07 * run
	out["chest"] = Vector3(0, sin(beat - 0.5) * 0.12, -sin(beat + 0.4) * 0.05) * k
	out["head"] = Vector3(0, -sin(beat - 0.9) * 0.1, 0) * k
	out["sway_cape"] = Vector3(0.22 * walk + 0.16 * run + sin(beat - 1.2) * 0.08, 0, 0)


## A curling wave in [param b]: 2 wide, 1 high, its lip toward +Z.
static func _wave_in(b: BossProps.Build, foot: Color, mid: Color, tip: Color, nx := 6) -> void:
	var line := [[-0.55, 0.0, foot], [-0.42, 0.36, foot.lerp(mid, 0.5)], [-0.16, 0.76, mid], [0.18, 1.0, mid.lerp(tip, 0.45)], [0.52, 0.92, tip], [0.66, 0.62, tip], [0.36, 0.74, mid.lerp(tip, 0.4)], [0.1, 0.46, mid], [0.08, 0.2, foot], [0.3, 0.0, foot]]
	var at := func(i: int, j: int) -> Vector3:
		var u := float(j) / float(nx) * 2.0 - 1.0
		var k := pow(maxf(cos(u * PI * 0.5), 0.0), 0.6)
		return Vector3(u, float(line[i][1]) * k, float(line[i][0]) * (0.35 + 0.65 * k) - 0.3 * u * u)
	for i in line.size() - 1:
		for j in nx:
			b._quad(at.call(i, j), at.call(i, j + 1), at.call(i + 1, j + 1), at.call(i + 1, j), line[i][2], line[i + 1][2])


## [param n] small waves in a ring of radius [param r], turned [param turn] from outward.
static func _ring_of_waves(b: BossProps.Build, n: int, r: float, size: Vector3, turn: float) -> void:
	for i in n:
		var a := TAU * float(i) / float(n)
		b.at = Transform3D(Basis(Vector3.UP, a + turn) * Basis.from_scale(size), Vector3(sin(a), 0, cos(a)) * r)
		_wave_in(b, DEEP, SEA, FOAM, 4)
	b.at = Transform3D.IDENTITY


static func _wave() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_wave", func(b: BossProps.Build) -> void:
		_wave_in(b, DEEP, SEA, FOAM)
		b._st.generate_normals())


## What lifts him: a hill of water with its crests running outward.
static func _swell() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_swell", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(1.0, 0.0), Vector2(0.86, 0.2), Vector2(0.6, 0.42), Vector2(0.0, 0.5)], [DEEP, SEA, CREST, FOAM], 14)
		_ring_of_waves(b, 6, 0.8, Vector3(0.42, 0.5, 0.42), 0.35)
		b._st.generate_normals())


## The whirlpool: a dark throat, streaks of foam wound into it, waves chasing round the rim.
static func _whirl() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_whirl", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(1.0, 0.0), Vector2(0.9, 0.2), Vector2(0.68, 0.13), Vector2(0.28, 0.05), Vector2(0.0, 0.04)], [DEEP, CREST, SEA, DEEP, Color("0c1f58")], 18)
		for i in 4:
			var path: Array = []
			for k in 6:
				var t := float(k) / 5.0
				var a := TAU * float(i) / 4.0 + 2.3 * t
				path.append(Vector3(sin(a), 0, cos(a)) * lerpf(0.8, 0.16, t) + Vector3(0, lerpf(0.17, 0.05, t), 0))
			b.limb(path, 0.055, 0.01, FOAM, CREST, 4)
		_ring_of_waves(b, 5, 0.82, Vector3(0.36, 0.46, 0.4), PI * 0.5 + 0.3)
		b._st.generate_normals())


## A waterspout: three ropes of water wound upward, wider at the top.
static func _spout() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_spout", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(0.34, 0.0), Vector2(0.17, 0.14), Vector2(0.13, 0.4), Vector2(0.2, 0.68), Vector2(0.42, 0.92), Vector2(0.5, 1.0), Vector2(0.38, 0.94), Vector2(0.0, 0.7)], [CREST, DEEP, SEA, SEA, CREST, FOAM, CREST, DEEP], 10)
		for i in 3:
			var path: Array = []
			for k in 10:
				var t := float(k) / 9.0
				var a := TAU * float(i) / 3.0 + 5.0 * t
				path.append(Vector3(sin(a), 0, cos(a)) * (0.16 + 0.3 * pow(absf(t - 0.35) * 1.5, 2.0)) + Vector3(0, t * 0.98, 0))
			b.limb(path, 0.05, 0.03, CREST, FOAM, 4)
		b._st.generate_normals())


## A splash: a crown of small waves breaking outward.
static func _splash() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_splash", func(b: BossProps.Build) -> void:
		_ring_of_waves(b, 7, 0.66, Vector3(0.36, 0.62, 0.52), 0.0)
		b._st.generate_normals())


## A petal with a ridge down its back, both faces: leaning out along +Z of [param b].
static func _petal(b: BossProps.Build, lean: float, tall: float, wide: float, foot: Color, tip: Color) -> void:
	var f := Vector3(0, 0, 0.06)
	var t := Vector3(0, tall, lean)
	var l := Vector3(-wide, tall * 0.42, lean * 0.62)
	var r := Vector3(wide, tall * 0.42, lean * 0.62)
	var m := Vector3(0, tall * 0.36, lean * 0.78 + 0.05)
	var c := foot.lerp(tip, 0.45)
	for s: Array in [[f, r, m, foot, c, c], [f, m, l, foot, c, c], [m, r, t, c, c, tip], [m, t, l, c, tip, c]]:
		b._tri(s[0], s[1], s[2], s[3], s[4], s[5])
		b._tri(s[0], s[2], s[1], s[3], s[5], s[4])


## The flower of ice: three crowns of petals round a spear.
static func _bloom() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_bloom", func(b: BossProps.Build) -> void:
		for ring: Array in [[9, 0.96, 0.42, 0.24, SEA, FOAM], [7, 0.62, 0.8, 0.2, DEEP, ICE], [5, 0.27, 1.05, 0.13, SEA, FOAM]]:
			for i: int in ring[0]:
				b.at = Transform3D(Basis(Vector3.UP, TAU * (float(i) + 0.4 * ring[1]) / float(ring[0])), Vector3.ZERO)
				_petal(b, ring[1], ring[2], ring[3], ring[4], ring[5])
		b.at = Transform3D.IDENTITY
		b.shard(Vector3.ZERO, 0.1, 1.35, SEA, FOAM))


## A wave frozen as it broke, icicles on its lip.
static func _frozen() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_frozen", func(b: BossProps.Build) -> void:
		_wave_in(b, Color("3f8fe0"), ICE, FOAM, 5)
		for i in 5:
			var x := (float(i) - 2.0) * 0.26
			b.limb([Vector3(x, 0.8 - 0.3 * absf(x), 0.54), Vector3(x, 0.42 - 0.2 * float(i % 2), 0.6)], 0.075, 0.0, FOAM, Color("5cb4f0"), 4)
		b.shard(Vector3(0.62, 0, 0.1), 0.15, 0.8, SEA, FOAM, Vector3(0.2, 0, 0.05))
		b.shard(Vector3(-0.66, 0, 0.0), 0.13, 0.62, SEA, ICE, Vector3(-0.2, 0, 0.05)))


## The beast's fin, cutting along +Z with a wake.
static func _fin() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_fin", func(b: BossProps.Build) -> void:
		b.limb([Vector3(0, -0.1, 0.5), Vector3(0, 0.55, 0.16), Vector3(0, 1.05, -0.36)], 0.24, 0.0, DEEP, CORAL, 4)
		b.limb([Vector3(0, -0.1, -0.1), Vector3(0, 0.36, -0.36), Vector3(0, 0.6, -0.72)], 0.2, 0.0, DEEP, CORAL, 4)
		for side: float in [-1.0, 1.0]:
			b.limb([Vector3(0, 0.02, 0.7), Vector3(side * 0.36, 0.14, -0.1), Vector3(side * 0.72, 0.02, -1.2)], 0.13, 0.0, FOAM, CREST, 4))


## A bend of its back, fins along the spine, the water standing up where it breaks through.
static func _back() -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_back", func(b: BossProps.Build) -> void:
		var path: Array = []
		for k in 9:
			var a := PI * float(k) / 8.0
			path.append(Vector3(0, sin(a) * 0.92 - 0.12, -cos(a) * 0.95))
		b.limb(path, 0.36, 0.3, DEEP, SEA, 8)
		for k in 5:
			var a := PI * (0.2 + 0.15 * float(k))
			var out := Vector3(0, sin(a), -cos(a))
			b.limb([Vector3(0, sin(a) * 0.92 - 0.12, -cos(a) * 0.95) + out * 0.22, Vector3(0, sin(a) * 0.92 - 0.12, -cos(a) * 0.95) + out * 0.78 - Vector3(0, 0, 0.18)], 0.15, 0.0, CORAL, Color("ff9a80"), 4)
		for end: float in [-1.0, 1.0]:
			b.at = Transform3D(Basis(Vector3.UP, 0.0 if end > 0.0 else PI) * Basis.from_scale(Vector3(0.62, 0.42, 0.5)), Vector3(0, 0, end * 1.12))
			_wave_in(b, DEEP, SEA, FOAM, 4)
		b._st.generate_normals())


## Half of its head standing on end, opening toward -Z: hide outside, red inside, teeth on
## the rim; the upper half has the eyes and a crest.
static func _jaw(upper: bool) -> ArrayMesh:
	return BossProps.mesh("tidal_tyrant_jaw_%s" % ("up" if upper else "low"), func(b: BossProps.Build) -> void:
		var wide := [0.6, 0.68, 0.7, 0.64, 0.5, 0.3, 0.05]
		var at := func(i: int, j: int, k: float) -> Vector3:
			var a := (float(j) / 6.0 - 0.5) * PI
			return Vector3(sin(a) * float(wide[i]) * k, 1.6 * float(i) / 6.0, cos(a) * float(wide[i]) * 0.8 * k)
		for i in 6:
			var c0: Color = DEEP.lerp(SEA, float(i) / 6.0)
			for j in 6:
				b._quad(at.call(i, j + 1, 1.0), at.call(i, j, 1.0), at.call(i + 1, j, 1.0), at.call(i + 1, j + 1, 1.0), c0, DEEP.lerp(CREST, float(i + 1) / 8.0))
				b._quad(at.call(i, j, 0.86), at.call(i, j + 1, 0.86), at.call(i + 1, j + 1, 0.86), at.call(i + 1, j, 0.86), Color("6a1030"), CORAL)
		for i in range(1, 6):
			for side: float in [-1.0, 1.0]:
				var root := Vector3(side * float(wide[i]) * 0.93, 1.6 * float(i) / 6.0, 0.02)
				b.limb([root, root + Vector3(-side * 0.1, 0.05, -0.34)], 0.085, 0.0, Color("c8d4e8"), Color.WHITE, 4)
		for side: float in ([-1.0, 1.0] if upper else []):
			b.ball(Vector3(side * 0.44, 0.86, 0.42), Vector3(0.13, 0.17, 0.12), Color("ff8a1c"), Color("ffe25a"), 7, 4)
			b.ball(Vector3(side * 0.47, 0.88, 0.53), Vector3(0.035, 0.12, 0.03), Color("20102c"), Color("20102c"), 5, 3)
			b.limb([Vector3(side * 0.24, 0.98, 0.52), Vector3(side * 0.6, 0.72, 0.5), Vector3(side * 0.86, 0.3, 0.34)], 0.1, 0.0, CORAL, Color("ff9a80"), 4)
		if upper:
			b.limb([Vector3(0, 1.05, 0.44), Vector3(0, 0.7, 0.86), Vector3(0, 0.2, 1.0)], 0.13, 0.0, CORAL, Color("ff9a80"), 5)
		b._st.generate_normals())


## The swell that carries him: up by the blow, still there for [param stay] seconds after it,
## then it bursts under him and runs out.
static func _lift(host: Node, at: Vector3, size: float, secs: float, stay: float) -> void:
	var swell := BossProps.put(host, _swell(), at, {"size": Vector3(size * 0.7, 0.05, size * 0.7), "world": true})
	swell.create_tween().tween_property(swell, "rotation:y", 1.4 * (secs + stay), secs + stay + 0.3)
	var t := swell.create_tween()
	t.tween_property(swell, "scale", Vector3(size, size * 0.62, size), secs * 0.85).set_trans(Tween.TRANS_SINE)
	t.tween_interval(secs * 0.15 + stay)
	t.tween_property(swell, "scale", Vector3(size * 1.7, 0.05, size * 1.7), 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_callback(swell.queue_free)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	if v == null:
		return
	var tall := v.height
	var hand := func() -> Vector3: return v.bone_at("hand_l", Vector3(0.02, 0.1, 0.05))
	match cast.key:
		"maelstrom":
			_lift(cast.get_parent(), cast.mob.global_position, tall * 0.4, cast.windup, 0.0)
			# A waterspout stands on his palm.
			BossProps.follow(cast, _spout(), hand, {"size": Vector3(0.24, 0.24, 0.24) * tall, "rise": cast.windup * 0.85, "spin": 3.0})
		"glacial_bloom":
			BossProps.follow(cast, _bloom(), hand, {"size": tall * 0.2, "rise": cast.windup * 0.9, "spin": 0.5})
		"tidal_tyrant:ult":
			_lift(cast.get_parent(), cast.mob.global_position, tall * 0.5, cast.windup, 1.4)
			if cast.shots.size() < 2:
				return
			# The fin comes round the hero to where the back will break first.
			var c: Vector3 = cast.shots.back().pos
			var first: Vector3 = cast.shots[0].pos - c
			var way := signf(first.cross(cast.shots[1].pos - c).y)
			var fin := BossProps.put(cast, _fin(), c + first, {"size": 1.5, "world": true})
			fin.create_tween().tween_method(func(u: float) -> void:
				var d := first.rotated(Vector3.UP, -way * (1.0 - u) * 3.6)
				fin.global_position = c + d - Vector3(0, 1.6 * maxf(0.0, 1.0 - u * 6.0), 0)
				fin.rotation = Vector3(0, atan2(d.x, d.z) + way * PI * 0.5, 0), 0.0, 1.0, cast.windup)
			fin.create_tween().tween_property(fin, "scale", Vector3.ONE * 0.05, 0.12).set_delay(cast.windup)


func release(cast: BossCast) -> bool:
	var v := cast.mob.visual as ToonMonsterVisual
	if v != null and cast.key == "maelstrom":
		BossProps.pop(cast.mob.get_parent(), _splash(), v.bone_at("chest", Vector3(-0.25, -0.3, 0.14)) * Vector3(1, 0, 1), {"size": 1.6, "flat": true, "hold": 0.12, "sink": 0.3})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"maelstrom":
			# The great one drags at the hero's feet; the lesser three stand up as waterspouts.
			BossProps.pop(parent, _whirl(), pos, {"size": Vector3(r, r * 0.8, r), "yaw": float(i), "spin": 1.4, "hold": 0.75, "rise": 0.14, "flat": true})
			if r > 3.5:
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), FOAM, r)
			else:
				BossProps.pop(parent, _spout(), pos, {"size": Vector3(r * 0.8, 1.4 + r, r * 0.8), "spin": 2.6, "hold": 0.55, "rise": 0.2})
		"glacial_bloom":
			if i == 0:
				BossProps.pop(parent, _bloom(), pos, {"size": Vector3(r, r * 0.72, r), "hold": 0.5, "rise": 0.16})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), ICE, r)
			else:
				BossProps.pop(parent, _frozen(), pos, {"size": Vector3(r * 0.92, r * 0.95, r * 0.9), "yaw": yaw, "hold": 0.9, "rise": 0.13})
		"tidal_tyrant:ult":
			if r < 2.5:
				BossProps.pop(parent, _back(), pos, {"size": r * 1.05, "yaw": float(shot.get("yaw", yaw + PI * 0.5)), "hold": 0.3, "rise": 0.14, "sink": 0.28, "must": true})
				return true
			BossProps.pop(parent, _splash(), pos, {"size": Vector3(r, r * 0.9, r), "flat": true, "hold": 0.25, "sink": 0.4})
			for half in 2:
				_bite(parent, _jaw(half == 0), pos, r * 0.98, yaw + PI * float(half))
		_:
			return false
	return true


## One half of the jaws: up out of the ground wide open, shut, and down again.
func _bite(parent: Node3D, mesh_: ArrayMesh, pos: Vector3, size: float, yaw: float) -> void:
	var jaw := BossProps.put(parent, mesh_, pos - Vector3(0, size * 1.1, 0), {"size": size, "yaw": yaw, "tilt": 0.75})
	VfxBudget.track_decoration(jaw)
	var t := jaw.create_tween()
	t.tween_property(jaw, "position:y", pos.y - size * 0.12, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(jaw, "rotation:x", -0.06, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.3)
	t.tween_property(jaw, "position:y", pos.y - size * 1.75, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(jaw.queue_free)


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _splash(), at * Vector3(1, 0, 1), {"size": 1.0, "flat": true, "hold": 0.1, "sink": 0.3})


## The sea stands up round him, and spouts with it once he rages.
func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	_lift(parent, mob.global_position, mob.body_radius() * 1.6, 0.75, 0.6)
	var places: Array = []
	var n := 6 + 2 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (1.3 + 0.3 * float(phase))), Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 1.9 + 0.3 * float(phase))))
	BossProps.crowd(parent, _wave(), mob.global_position, places, 0.45, {"hold": 0.7, "rise": 0.2, "sink": 0.4})
	for i in phase * 2:
		var a := TAU * (float(i) + 0.5) / float(phase * 2)
		BossProps.pop(parent, _spout(), mob.global_position + Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 3.0), {"size": Vector3(1.6, 4.2, 1.6), "spin": 3.0, "hold": 0.7, "rise": 0.3})
