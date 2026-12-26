extends BossActs
## จักรพรรดิแห่งห้วงวิบัติ, he who swallowed the stars: so heavy that space bends to his hands. He
## never strikes; he takes hold of the world and it gives way. Everything he does is slow, and
## everything near it falls inwards before it bursts.
##   rift_trail     both hands grip the air and part it: the tear runs on over the ground, six
##                  rifts gaping left and right of the way
##   event_horizon  a hole lifted between his hands, stones creeping towards the circles; crushed
##                  on his chest, it opens under everybody; the second breath throws a ring out
##   void_emperor:ult "ดาราจักรล่มสลาย": he leaves the ground, a galaxy open behind his back;
##                  its three arms fall in, outermost first, then its heart

const HOLE := Color("0e0624")
const DEEP := Color("2c1458")
const VIOLET := Color("8a2fb0")
const ROSE := Color("f050d0")
const PALE := Color("ffd8ff")
const GOLD := Color("ffb04a")
const HOT := Color("fff0b0")
const STONE := Color("a49ed2")
const STONE_LOW := Color("4a4486")

const POSES := {
	# The tear: he takes hold of the air before him, leans on it, and parts it like a curtain.
	"reach": {"arms": Vector3(-82, -14, 0), "chest": Vector3(8, 0, 0), "head": Vector3(6, 0, 0), "s:spin_stones": Vector3(0.9, 0.9, 0.9), "hand_r": Vector3(16, -23, 2), "hand_l": Vector3(18, -8, 1)},
	"grip": {"arms": Vector3(-88, -28, 0), "chest": Vector3(16, 0, 0), "head": Vector3(4, 0, 0), "pitch": 5.0, "squash": 0.96, "shake": 0.5, "s:spin_stones": Vector3(0.7, 0.7, 0.7), "spin": 2.5, "eyes": 0.7, "hand_r": Vector3(16, -9, 2), "hand_l": Vector3(16, -11, 2)},
	"tear": {"arms": Vector3(0, -24, 88), "chest": Vector3(-8, 0, 0), "head": Vector3(6, 0, 0), "pitch": 3.0, "fwd": 0.04, "up": 0.01, "squash": 1.04, "s:spin_stones": Vector3(1.25, 1.25, 1.25), "spin": 4.0, "eyes": 1.25, "sway": 2.0, "hand_r": Vector3(88, -63, 23), "hand_l": Vector3(61, 63, -0)},
	"tear_on": {"arms": Vector3(0, 16, 108), "chest": Vector3(-18, 0, 0), "head": Vector3(14, 0, 0), "pitch": 6.0, "fwd": 0.08, "up": 0.015, "squash": 1.05, "shake": 0.45, "s:spin_stones": Vector3(1.5, 1.5, 1.5), "spin": 4.0, "eyes": 1.3, "sway": 2.4, "hand_r": Vector3(94, -38, 8), "hand_l": Vector3(74, 39, -1)},
	# The horizon: a hole held up between his hands, then crushed to nothing against his chest.
	"lift": {"arms": Vector3(-164, 0, 24), "chest": Vector3(-10, 0, 0), "head": Vector3(-24, 0, 0), "up": 0.01, "squash": 1.05, "s:spin_stones": Vector3(0.62, 0.62, 0.62), "spin": 3.0, "sway": 1.5, "hand_r": Vector3(112, -36, -2), "hand_l": Vector3(100, 38, -7)},
	"weigh": {"arms": Vector3(-158, 0, 34), "chest": Vector3(-14, 0, 0), "head": Vector3(-28, 0, 0), "squash": 0.97, "shake": 0.35, "s:spin_stones": Vector3(0.42, 0.42, 0.42), "spin": 6.0, "eyes": 1.2, "sway": 2.0, "hand_r": Vector3(111, -34, 0), "hand_l": Vector3(102, 38, -2)},
	"crush": {"arms": Vector3(-96, -34, 0), "chest": Vector3(20, 0, 0), "head": Vector3(12, 0, 0), "pitch": 7.0, "squash": 0.93, "s:spin_stones": Vector3(0.36, 0.36, 0.36), "spin": 7.0, "eyes": 0.6, "hand_r": Vector3(32, -11, 1), "hand_l": Vector3(21, -20, -1)},
	"crushed": {"arms": Vector3(-76, -36, 0), "chest": Vector3(28, 0, 0), "head": Vector3(8, 0, 0), "pitch": 9.0, "squash": 0.89, "shake": 1.0, "s:spin_stones": Vector3(0.3, 0.3, 0.3), "spin": 8.0, "eyes": 0.4, "hand_r": Vector3(9, -10, -1), "hand_l": Vector3(-3, -25, 1)},
	"burst": {"arms": Vector3(0, -10, 104), "chest": Vector3(-20, 0, 0), "head": Vector3(-10, 0, 0), "up": 0.02, "squash": 1.07, "s:spin_stones": Vector3(1.85, 1.85, 1.85), "spin": 6.0, "eyes": 1.35, "sway": 3.0, "sway_cape": Vector3(26, 0, 0), "hand_r": Vector3(112, -12, 9), "hand_l": Vector3(88, 6, -17)},
	# The galaxy: his feet leave the ground, the worlds open round him; he closes his hands on them and brings it all down.
	"heavens": {"arms": Vector3(-14, 0, 122), "chest": Vector3(-16, 0, 0), "head": Vector3(-24, 0, 0), "legs": Vector3(12, 0, 3), "up": 0.12, "squash": 1.04, "s:spin_stones": Vector3(1.55, 1.55, 1.55), "p:spin_stones": Vector3(0, 0.06, 0), "spin": 3.5, "eyes": 1.2, "sway": 2.6, "sway_cape": Vector3(22, 0, 0), "hand_r": Vector3(95, -1, 0), "hand_l": Vector3(85, -2, 1)},
	"take": {"arms": Vector3(-168, 0, 4), "chest": Vector3(-12, 0, 0), "head": Vector3(-14, 0, 0), "legs": Vector3(12, 0, 3), "up": 0.13, "squash": 1.06, "s:spin_stones": Vector3(1.1, 1.1, 1.1), "p:spin_stones": Vector3(0, 0.14, 0), "spin": 6.0, "eyes": 1.35, "shake": 0.5, "sway": 2.6, "sway_cape": Vector3(26, 0, 0), "hand_r": Vector3(118, -1, 21), "hand_l": Vector3(123, -1, 16)},
	"draw_in": {"arms": Vector3(-118, -14, 4), "chest": Vector3(4, 0, 0), "head": Vector3(8, 0, 0), "legs": Vector3(10, 0, 3), "up": 0.09, "s:spin_stones": Vector3(0.6, 0.6, 0.6), "p:spin_stones": Vector3(0, 0.1, 0), "spin": 8.0, "eyes": 1.2, "shake": 0.7, "sway": 2.0, "sway_cape": Vector3(16, 0, 0), "hand_r": Vector3(66, -1, 23), "hand_l": Vector3(61, -3, 17)},
	"bring_down": {"arms": Vector3(-46, -12, 10), "chest": Vector3(30, 0, 0), "head": Vector3(-10, 0, 0), "legs": Vector3(0, 0, 10), "up": -0.01, "pitch": 9.0, "fwd": 0.05, "squash": 0.87, "s:spin_stones": Vector3(1.7, 1.7, 1.7), "spin": 1.0, "eyes": 1.3, "sway": 3.0, "sway_cape": Vector3(40, 0, 0), "hand_r": Vector3(-0, -14, 24), "hand_l": Vector3(-10, 15, 17)},
	# The plain blows: the sceptre let fall; the palm that pushes.
	"mace_in": {"arm_r": Vector3(-162, 0, -16), "arm_l": Vector3(-50, 0, 22), "chest": Vector3(-12, -24, 0), "head": Vector3(0, 18, 0), "pitch": -4.0, "spin": 2.0, "hand_r": Vector3(27, 1, 155), "hand_l": Vector3(16, 10, 18)},
	"mace": {"arm_r": Vector3(-70, 18, 0), "arm_l": Vector3(20, 0, 30), "chest": Vector3(24, 24, 0), "head": Vector3(-8, -18, 0), "pitch": 8.0, "fwd": 0.08, "squash": 0.94, "sway": 2.0, "hand_r": Vector3(26, -15, 115), "hand_l": Vector3(-4, 125, 17)},
	"palm_in": {"arm_l": Vector3(34, 0, 40), "arm_r": Vector3(-46, 0, -20), "chest": Vector3(0, 36, 0), "head": Vector3(4, -28, 0), "s:spin_hole": Vector3(1.3, 1.3, 1.3), "spin": 4.0, "eyes": 0.7, "hand_r": Vector3(-10, -15, 57), "hand_l": Vector3(-27, 76, 18)},
	"palm": {"arm_l": Vector3(-94, 4, 0), "arm_r": Vector3(24, 0, -30), "chest": Vector3(12, -32, 0), "head": Vector3(0, 26, 0), "fwd": 0.1, "pitch": 5.0, "s:spin_hole": Vector3(2.1, 2.1, 2.1), "spin": 6.0, "eyes": 1.2, "sway": 2.0, "hand_r": Vector3(-9, -78, 56), "hand_l": Vector3(78, 44, 20)},
	# He wakes: the weight of the world on his back, then none at all.
	"loom": {"arms": Vector3(-24, -10, 22), "chest": Vector3(28, 0, 0), "head": Vector3(22, 0, 0), "squash": 0.92, "s:spin_stones": Vector3(0.5, 0.5, 0.5), "spin": 0.3, "eyes": 0.2, "shake": 0.3, "hand_r": Vector3(-17, -56, 0), "hand_l": Vector3(-43, 44, 4)},
	"weightless": {"arms": Vector3(-8, 0, 126), "chest": Vector3(-20, 0, 0), "head": Vector3(-16, 0, 0), "legs": Vector3(14, 0, 3), "up": 0.1, "grow": 1.05, "squash": 1.04, "s:spin_stones": Vector3(1.8, 1.8, 1.8), "spin": 6.0, "eyes": 1.35, "sway": 3.0, "sway_cape": Vector3(30, 0, 0), "hand_r": Vector3(98, -1, -9), "hand_l": Vector3(88, 1, 10)},
	# At rest: he shuts the little hole in his palm and lets it open again; he stops the worlds, bored, and flicks them on.
	"ponder": {"arm_l": Vector3(-106, -14, 0), "chest": Vector3(2, 10, 0), "head": Vector3(12, 20, -6), "eyes": 0.7, "hand_l": Vector3(49, -10, 12)},
	"ponder_shut": {"arm_l": Vector3(-98, -14, 0), "chest": Vector3(4, 10, 0), "head": Vector3(16, 20, -6), "eyes": 0.35, "s:spin_hole": Vector3(0.08, 0.08, 0.08), "spin": 0.2, "hand_l": Vector3(39, -10, 12)},
	"ponder_open": {"arm_l": Vector3(-112, -10, 0), "chest": Vector3(-2, 10, 0), "head": Vector3(6, 20, -6), "eyes": 1.15, "s:spin_hole": Vector3(1.7, 1.7, 1.7), "spin": 4.0, "hand_l": Vector3(59, -10, 13)},
	"bored": {"arm_l": Vector3(-34, 0, 30), "chest": Vector3(8, 0, -4), "head": Vector3(8, -10, -16), "eyes": 0.35, "spin": 0.05, "roll": -2.0, "hand_l": Vector3(-18, 31, 12)},
	"bored_flick": {"arm_l": Vector3(-96, 26, 20), "chest": Vector3(0, -10, -2), "head": Vector3(-2, 14, -6), "eyes": 0.9, "spin": 7.0, "s:spin_stones": Vector3(1.2, 1.2, 1.2), "hand_l": Vector3(54, -0, 12)},
	# The fall: the hole he carried takes him, long and thin, last of all.
	"hurt": {"arms": Vector3(-40, 0, 84), "chest": Vector3(-26, 0, 0), "head": Vector3(-28, 0, 0), "pitch": -9.0, "s:spin_stones": Vector3(1.7, 1.7, 1.7), "spin": 7.0, "s:spin_hole": Vector3(2.4, 2.4, 2.4), "eyes": 1.35, "shake": 0.6, "sway": 3.0, "hand_r": Vector3(73, -28, 0), "hand_l": Vector3(60, 2, 0)},
	"gone": {"arms": Vector3(-160, -20, -4), "chest": Vector3(0, 0, 0), "head": Vector3(-30, 0, 0), "legs": Vector3(0, 0, -6), "squash": 2.0, "grow": 0.42, "turns": 0.75, "up": 0.12, "s:spin_stones": Vector3(0.05, 0.05, 0.05), "eyes": 0.1, "sway": 0.2, "hand_r": Vector3(102, -3, -6), "hand_l": Vector3(101, 2, 48)},
}

const ACTS := {
	"rift_trail": {"windup": [["reach", 0.45], ["grip", 0.55]], "release": [["tear", 0.14, OUT], ["tear_on", 1.0, OUT], ["tear_on", 0.3], ["rest", 0.6]]},
	"event_horizon": {"windup": [["lift", 0.6], ["weigh", 0.4]], "release": [["crush", 0.12, IN], ["crushed", 0.56], ["burst", 0.13, OUT], ["burst", 0.45], ["rest", 0.6]]},
	"void_emperor:ult": {"windup": [["loom", 0.25], ["heavens", 0.75]], "release": [["take", 0.2, OUT], ["draw_in", 1.35, LINE], ["bring_down", 0.17, IN], ["bring_down", 0.5], ["rest", 0.65]]},
	"attack": [
		{"windup": [["mace_in", 1.0]], "release": [["mace", 0.12, IN], ["mace", 0.22], ["rest", 0.45]]},
		{"windup": [["palm_in", 1.0]], "release": [["palm", 0.11, OUT], ["palm", 0.24], ["rest", 0.45]]},
	],
	"roar": {"play": [["loom", 0.45], ["loom", 0.12], ["weightless", 0.4, BACK], ["weightless", 0.4], ["bring_down", 0.14, IN], ["rest", 0.45]]},
	"fidget": [
		{"play": [["ponder", 0.55], ["ponder_shut", 0.3], ["ponder_shut", 0.45], ["ponder_open", 0.18, BACK], ["ponder", 0.4], ["rest", 0.55]]},
		{"play": [["bored", 0.6], ["bored", 0.8], ["bored_flick", 0.16, OUT], ["bored_flick", 0.5], ["rest", 0.55]]},
	],
	"die": {"play": [["hurt", 0.2, OUT], ["crushed", 0.42, IN], ["crushed", 0.18], ["gone", 0.36, IN]]},
	"rear": {"windup": [["reach", 0.4], ["grip", 0.6]], "release": [["tear", 0.14, OUT], ["tear_on", 0.35], ["rest", 0.5]]},
	"crouch": {"windup": [["lift", 0.5], ["weigh", 0.5]], "release": [["bring_down", 0.13, IN], ["bring_down", 0.4], ["rest", 0.5]]},
	"raise": {"windup": [["heavens", 1.0]], "release": [["bring_down", 0.16, IN], ["bring_down", 0.35], ["rest", 0.5]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"void_emperor:ult": {"th": "ดาราจักรล่มสลาย", "style": "void", "slow": 0.0}}


## A galaxy with the hero at its heart: three arms, falling from the rim inwards, then the
## heart. Between two arms, and off the heart, the ground stays whole.
func plan(_key: String, _o: Vector3, _f: Vector3, h: Vector3, _heading: Vector3, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var turn := rng.randf() * TAU
	for step in 3:
		for arm in 3:
			var a := turn + TAU * float(arm) / 3.0 + 0.5 * float(step)
			out.append(BossAttack._shot(h + Vector3(cos(a), 0, sin(a)) * (7.8 - 1.6 * float(step)), 1.6, 1.6 + 0.42 * float(step), 1.3, 0))
	out.append(BossAttack._shot(h, 2.9, 3.3, 1.55, 1))
	return out


## He does not walk: the ground moves for him. Hands held out over it, the feet barely stir.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	if walk <= 0.0:
		return
	var k := walk * (0.8 + 0.4 * run)
	var step := sin(beat) * (0.4 + 0.15 * run) * walk
	out["up"] = 0.035 * k
	out["pitch"] = 0.07 * k
	out["leg_l"] = Vector3(step + 0.12 * k, 0, 0)
	out["leg_r"] = Vector3(-step + 0.12 * k, 0, 0)
	out["arm_l"] = Vector3(-step - 0.12 * k, 0, 0.5 * k)
	out["arm_r"] = Vector3(step - 0.12 * k, 0, -0.5 * k)
	out["sway_cape"] = Vector3(0.2 * k, 0, 0)
	out["spin"] = 1.0 + 1.5 * k


# ---------------------------------------------------------------------------
# What his moves are made of
# ---------------------------------------------------------------------------

## A tear in the world, two metres high, gaping along Z: night and stars inside, its lips alight.
static func _rift() -> ArrayMesh:
	return BossProps.mesh("void_emperor_rift", func(b: BossProps.Build) -> void:
		var n := 11
		var edge := func(i: int, side: float, wide: float) -> Vector3:
			var t := float(i) / float(n)
			var jag := 0.8 + 0.42 * absf(sin(float(i) * 2.7 + side * 1.3))
			return Vector3(side * wide * pow(sin(PI * t), 0.8) * jag + 0.07 * sin(float(i) * 1.9), 2.1 * t, 0)
		for layer: Array in [[0.8, Color(VIOLET, 0.0), Color(ROSE, 0.55), 0.52], [0.52, ROSE, PALE, 0.4]]:
			for side: float in [-1.0, 1.0]:
				for i in n:
					b._quad(edge.call(i, side, layer[0]), edge.call(i + 1, side, layer[0]), edge.call(i + 1, side, layer[3]), edge.call(i, side, layer[3]), layer[1], layer[2])
		for i in n:
			b._quad(edge.call(i, -1.0, 0.4), edge.call(i + 1, -1.0, 0.4), edge.call(i + 1, 0.0, 0.4), edge.call(i, 0.0, 0.4), DEEP, HOLE)
			b._quad(edge.call(i, 0.0, 0.4), edge.call(i + 1, 0.0, 0.4), edge.call(i + 1, 1.0, 0.4), edge.call(i, 1.0, 0.4), HOLE, DEEP)
		for k: Array in [[0.02, 1.3, 0.16], [-0.14, 0.85, 0.1], [0.17, 0.7, 0.08], [0.1, 1.68, 0.08], [-0.1, 1.55, 0.07]]:
			for turn in 2:
				var way := Vector3(1, 0, 0) if turn == 0 else Vector3(0, 1, 0)
				b.leaf(Vector3(k[0], k[1], 0) - way * float(k[2]), Vector3(k[0], k[1], 0) + way * float(k[2]), way.cross(Vector3.BACK) * float(k[2]) * 0.4, HOT, HOT, 0.5)
		# Cracks running out of it.
		for k: Array in [[0.4, 0.9, 1.0], [0.34, 1.35, 0.7], [-0.4, 1.1, -1.0], [-0.36, 0.6, -0.8]]:
			b.leaf(Vector3(k[0], k[1], 0), Vector3(float(k[0]) + float(k[2]) * 0.55, float(k[1]) + 0.22, 0), Vector3(0, 0.09, 0), PALE, ROSE, 0.2))


## A black hole: night in a ball, fire and rose light wheeling round it.
static func _hole() -> ArrayMesh:
	return BossProps.mesh("void_emperor_hole", func(b: BossProps.Build) -> void:
		b.at = Transform3D(Basis(Vector3(1, 0, 0.35).normalized(), 0.8), Vector3.ZERO)
		b.disc(1.6, 2.15, Color(ROSE, 0.75), Color(VIOLET, 0.0), 28, 0.0)
		b.disc(1.12, 1.6, HOT, Color(GOLD, 0.8), 28, 0.0)
		for i in 7:
			var a := TAU * float(i) / 7.0
			b.disc(1.3, 1.95, Color(PALE, 0.9), Color(ROSE, 0.0), 5, 0.02, a, 0.45)
		b.ball(Vector3.ZERO, Vector3.ONE, HOLE, DEEP, 16, 9)
		b.disc(1.0, 1.14, PALE, HOT, 28, 0.0))


## A piece of a broken world, a crystal grown through it.
static func _world() -> ArrayMesh:
	return BossProps.mesh("void_emperor_world", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3(1.0, 0.82, 0.92), STONE_LOW, STONE, 7, 4)
		b.ball(Vector3(0.55, 0.3, 0.35), Vector3(0.45, 0.4, 0.42), STONE_LOW, STONE, 6, 3)
		b.shard(Vector3(-0.1, 0.45, 0), 0.3, 1.25, VIOLET, PALE, Vector3(-0.25, 0, 0.1))
		b.shard(Vector3(0.4, 0.3, -0.35), 0.2, 0.8, VIOLET, ROSE, Vector3(0.3, 0, -0.25))
		b.shard(Vector3(-0.5, 0.1, 0.4), 0.18, 0.75, VIOLET, ROSE, Vector3(-0.4, 0, 0.3)))


## What bursts out where something fell in: crystals leaning out of one point.
static func _burst() -> ArrayMesh:
	return BossProps.mesh("void_emperor_burst", func(b: BossProps.Build) -> void:
		b.shard(Vector3.ZERO, 0.24, 1.7, DEEP, PALE, Vector3(0.05, 0, 0.05), 6)
		for i in 7:
			var a := TAU * float(i) / 7.0
			var out := Vector3(cos(a), 0, sin(a))
			var big := i % 2 == 0
			b.shard(out * 0.3, 0.17 if big else 0.13, 1.15 if big else 0.8, DEEP, ROSE if big else PALE, out * (0.62 if big else 0.75), 5))


## A galaxy seen from above: three arms of light winding out of a black heart. Lies flat.
static func _galaxy() -> ArrayMesh:
	return BossProps.mesh("void_emperor_galaxy", func(b: BossProps.Build) -> void:
		b.disc(0.2, 0.75, Color(ROSE, 0.6), Color(VIOLET, 0.0), 24, 0.0)
		for k in 42:
			var row := []
			for e in 2:
				var u := float(k % 14 + e) / 14.0
				var a := TAU * float(k / 14) / 3.0 + u * 2.7
				row.append([Vector3(cos(a), 0, sin(a)), lerpf(0.16, 1.0, u), 0.24 * sin(PI * minf(u + 0.12, 1.0))])
			var p: Array = row[0]
			var q: Array = row[1]
			var lit := Color(PALE.lerp(ROSE, float(k % 14) / 14.0), 0.95)
			b._quad(p[0] * (p[1] - p[2]), q[0] * (q[1] - q[2]), q[0] * q[1], p[0] * p[1], Color(VIOLET, 0.0), lit)
			b._quad(p[0] * p[1], q[0] * q[1], q[0] * (q[1] + q[2]), p[0] * (p[1] + p[2]), lit, Color(VIOLET, 0.0))
		b.ball(Vector3.ZERO, Vector3.ONE * 0.17, HOLE, DEEP, 12, 6)
		b.disc(0.175, 0.24, HOT, GOLD, 20, 0.0))


static func _flat(v: Vector3) -> Vector3:
	return v * Vector3(1, 0, 1)


## A rift opens like an eye, stays, and shuts to a line.
static func _open(parent: Node3D, pos: Vector3, yaw: float, size: Vector3, hold: float) -> void:
	BossProps.pop(parent, _rift(), pos, {"size": size, "yaw": yaw, "flat": true, "rise": 0.13, "hold": hold, "sink": 0.2, "mat": BossProps.glow(), "must": true})


## Loose stones slide into the middle of a circle, and are gone into it.
static func _pull(cast: BossCast, shot: Dictionary) -> void:
	var places: Array = []
	for i in 5:
		var a := TAU * float(i) / 5.0 + float(shot.pos.x)
		places.append(Transform3D(Basis(Vector3.UP, a * 2.0).scaled(Vector3.ONE * (0.2 + 0.07 * float(i % 3))), Vector3(sin(a), 0.1, cos(a)) * float(shot.r) * 1.2))
	var stones := BossProps.crowd(cast, _world(), Vector3.ZERO, places, 0.0, {"rise": 0.25, "hold": cast.windup, "sink": 0.1})
	if stones != null:
		stones.top_level = true
		stones.global_position = shot.pos
		var t := stones.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(stones, "scale", Vector3.ONE * 0.12, cast.windup)
		t.tween_property(stones, "rotation:y", 2.2, cast.windup)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var between := func() -> Vector3: return (v.bone_at("hand_l") + v.bone_at("hand_r")) * 0.5
	match cast.key:
		"rift_trail":
			# A thin line of light in the air, where his fingers have found the seam.
			var ahead := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)) * v.height * 0.1
			BossProps.follow(cast, _rift(), func() -> Vector3: return between.call() + ahead - Vector3(0, v.height * 0.16, 0), {"size": Vector3(0.35, 1.2, 1.0) * v.height * 0.16, "rise": cast.windup * 0.9, "yaw": v.rotation.y, "mat": BossProps.glow()})
		"event_horizon":
			# Over the crown while the hands are high; between them as they close.
			var held := func() -> Vector3:
				var mid: Vector3 = between.call()
				var high := smoothstep(0.12, 0.3, (mid.y - v.bone_at("chest").y) / v.height)
				return mid + Vector3(0, v.height * 0.4 * high, 0)
			BossProps.follow(cast, _hole(), held, {"size": v.height * 0.105, "rise": cast.windup * 0.85, "spin": 1.0, "mat": BossProps.glow()})
			for shot: Dictionary in cast.shots:
				if float(shot.at) < cast.windup + 0.1:
					_pull(cast, shot)
		"void_emperor:ult":
			# The galaxy he has gathered stands open behind his back.
			var back := Vector3(sin(v.rotation.y), -0.45, cos(v.rotation.y)) * v.height * 0.26
			var galaxy := BossProps.follow(cast, _galaxy(), func() -> Vector3: return v.bone_at("chest") - back, {"size": v.height * 0.58, "rise": cast.windup * 0.9, "yaw": v.rotation.y, "tilt": 1.2, "mat": BossProps.glow()})
			galaxy.name = "Galaxy"


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	var at := _flat(cast.mob.global_position)
	var yaw := v.rotation.y
	match cast.key:
		"rift_trail":
			var ahead := Vector3(sin(yaw), 0, cos(yaw)) * v.height * 0.24
			_open(parent, at + ahead + Vector3(0, v.height * 0.1, 0), yaw, Vector3(1.5, 1.0, 1.0) * v.height * 0.32, 0.35)
		"event_horizon":
			VfxKit.shockwave(parent, at + Vector3(0, 0.1, 0), ROSE, 3.6)
		_:
			# The heart of it leaves his hands and hangs over the place, growing, until it drops.
			var galaxy := cast.get_node_or_null("Galaxy") as Node3D
			if galaxy != null:
				galaxy.create_tween().tween_property(galaxy, "scale", Vector3.ONE * 0.02, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			if cast.shots.is_empty():
				return true
			var last: Dictionary = cast.shots.back()
			var wait := maxf(float(last.at) - float(cast.shots[0].at), 0.6)
			var heart := BossProps.put(parent, _hole(), v.bone_at("head") + Vector3(0, v.height * 0.3, 0), {"size": 0.5, "mat": BossProps.glow()})
			VfxBudget.track_decoration(heart)
			heart.create_tween().tween_property(heart, "rotation:y", -TAU * 2.5, wait + 0.2)
			var t := heart.create_tween()
			t.tween_property(heart, "global_position", last.pos + Vector3(0, 6.4, 0), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			t.parallel().tween_property(heart, "scale", Vector3.ONE * 0.8, 0.55)
			t.tween_property(heart, "scale", Vector3.ONE * 1.25, maxf(wait - 0.75, 0.05))
			t.tween_property(heart, "global_position", last.pos + Vector3(0, 0.5, 0), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(heart, "scale", Vector3.ONE * 0.05, 0.14)
			t.tween_callback(heart.queue_free)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := _flat(pos - mob.global_position)
	var yaw := atan2(out.x, out.z)
	match key:
		"rift_trail":
			_open(parent, pos, mob.visual.rotation.y + (0.3 if i % 2 == 0 else -0.3), Vector3(r * 1.0, r * 0.95, 1.0), 0.6)
			BossProps.pop(parent, _burst(), pos, {"size": Vector3(r * 0.75, r * 0.34, r * 0.75), "yaw": yaw + float(i), "rise": 0.1, "hold": 0.55, "sink": 0.3, "must": true})
		"event_horizon":
			# What fell in bursts out again; the second ring is taller.
			var first := float(shot.at) < 1.8
			if first:
				BossProps.pop(parent, _hole(), pos + Vector3(0, 0.2, 0), {"size": r * 0.34, "rise": 0.08, "hold": 0.2, "sink": 0.18, "spin": 1.0, "mat": BossProps.glow()})
			BossProps.pop(parent, _burst(), pos, {"size": Vector3(r * 0.95, r * (0.34 if first else 0.5), r * 0.95), "yaw": yaw + float(i), "rise": 0.1, "hold": 0.55, "sink": 0.3, "must": true})
		"void_emperor:ult":
			if i >= 9:
				BossProps.pop(parent, _galaxy(), pos + Vector3(0, 0.08, 0), {"size": r * 1.9, "flat": true, "rise": 0.18, "hold": 0.6, "sink": 0.45, "spin": -0.6, "mat": BossProps.glow()})
				var places: Array = []
				for k in 7:
					var a := TAU * float(k) / 7.0
					places.append(Transform3D((Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.35)).scaled(Vector3.ONE * (1.0 if k % 2 == 0 else 0.75)), Vector3(sin(a), 0, cos(a)) * r * 0.62))
				BossProps.crowd(parent, _burst(), pos, places, 0.0, {"yaw": yaw, "rise": 0.12, "hold": 0.6, "sink": 0.35, "must": true})
				VfxKit.pillar(parent, pos, VIOLET, 10.0, r * 0.7, 0.55, ROSE)
			else:
				# A world out of the sky, falling the way the arm turns.
				var way := out.normalized().cross(Vector3.UP)
				BossProps.throw(parent, _world(), pos + Vector3(0, 6.0, 0) + way * 2.4, pos + Vector3(0, r * 0.3, 0), 0.11, 0.0, {"size": r * 0.5, "yaw": yaw + float(i) * 1.7, "keep": 0.6})
				BossProps.pop(parent, _burst(), pos, {"size": Vector3(r, r * 0.4, r), "yaw": float(i), "delay": 0.09, "rise": 0.1, "hold": 0.5, "sink": 0.3})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _hole(), _flat(at) + Vector3(0, 1.0, 0), {"size": 0.5, "rise": 0.08, "hold": 0.1, "sink": 0.16, "spin": 0.6, "mat": BossProps.glow()})
	BossProps.pop(mob.get_parent(), _burst(), _flat(at), {"size": Vector3(0.9, 0.45, 0.9), "rise": 0.09, "hold": 0.2, "sink": 0.25})


## The ground lets go of its stones: worlds rise round him, more of them each time.
func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var at := _flat(mob.global_position)
	var places: Array = []
	var n := 7 + 3 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		var far := mob.body_radius() + 2.2 + 0.9 * float(i % 2)
		places.append(Transform3D(Basis(Vector3.UP, a * 2.3).scaled(Vector3.ONE * (0.3 + 0.1 * float(phase) + 0.12 * float(i % 3))), Vector3(sin(a) * far, 0.5, cos(a) * far)))
	var stones := BossProps.crowd(parent, _world(), at - Vector3(0, 0.8, 0), places, 0.3, {"rise": 0.4, "hold": 0.45, "sink": 0.3})
	if stones != null:
		stones.create_tween().tween_property(stones, "position:y", at.y + 1.6 + 0.6 * float(phase), 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		stones.create_tween().tween_property(stones, "rotation:y", 0.9, 1.5)
	BossProps.pop(parent, _galaxy(), at + Vector3(0, 0.08, 0), {"size": 3.6 + 1.1 * float(phase), "flat": true, "rise": 0.4, "hold": 0.6, "sink": 0.45, "spin": -0.5, "mat": BossProps.glow()})
