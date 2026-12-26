extends BossActs
## อรุณศิลา ราชันมังกรพฤกษา, the king of the dawn forest: older than its trees and in no
## hurry. It fights with hooves and antlers, never with its mouth, and whatever it stamps on
## or digs into grows: roots, then stone, then blossom.
##   root_ring     paws twice, rears, both hooves down: roots leap up all round and close
##   stone_thorns  antlers into the earth, ploughs on, tosses: thorns run out, a stone flower
##   dawn_ancient_stag:ult "พันพฤกษาบานรับอรุณ": a bow, then it wheels round on the spot and
##                 a blossoming tree springs up wherever its antlers point, out in a spiral

const BARK := Color("8c5236")
const EARTH := Color("4c2a2c")
const MOSS := Color("7fa838")
const LIME := Color("d4d850")
const SHADE := Color("3c6a34")
const STONE := Color("ecc888")
const ROSE := Color("d8447e")
const PINK := Color("fba6c0")
const GOLD := Color("ffc850")
## The wheel of the last resort: trees, seconds and degrees from one to the next, where it starts.
const TREES := 12
const BEAT := 0.22
const TURN := 40.0
const FROM := -40.0

const POSES := {
	# One hoof tears at the ground, the nose down after it.
	"paw_out": {"leg_f_r": Vector3(-46, 0, 0), "neck": Vector3(20, 0, 0), "head": Vector3(12, 0, 0), "pitch": -3.0, "fwd": -0.02, "wings": Vector3(0, 0, -14), "tails": Vector3(6, 8, 0)},
	"paw_in": {"up": 0.015, "leg_f_r": Vector3(36, 0, 0), "neck": Vector3(34, 0, 0), "head": Vector3(14, 0, 0), "pitch": 4.0, "fwd": -0.03, "wings": Vector3(0, 0, -20), "tails": Vector3(10, -8, 0)},
	# Up on its hind legs, the wings open, and down with both hooves.
	"rise": {"pitch": -34.0, "up": 0.13, "legs_b": Vector3(20, 0, 0), "leg_f_l": Vector3(-34, 0, 0), "leg_f_r": Vector3(-62, 0, 0), "neck": Vector3(10, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(18, 0, 0), "wings": Vector3(0, 0, 36), "wings2": Vector3(0, 0, 22), "tails": Vector3(12, 0, 0)},
	"stamp": {"pitch": 8.0, "fwd": 0.04, "squash": 0.9, "legs_f": Vector3(-14, 0, 8), "neck": Vector3(26, 0, 0), "head": Vector3(-2, 0, 0), "jaw": Vector3(26, 0, 0), "wings": Vector3(0, 0, -30), "wings2": Vector3(0, 0, -18), "tails": Vector3(18, 0, 0)},
	# The antlers: shown, drawn back, driven in, pushed on, torn out again.
	"brow": {"neck": Vector3(50, 0, 0), "head": Vector3(26, 0, 0), "pitch": 5.0, "fwd": -0.03, "legs_f": Vector3(-16, 0, 6), "wings": Vector3(0, 0, 12), "eyes": 1.2},
	"draw": {"neck": Vector3(-26, 0, 0), "head": Vector3(-14, 0, 0), "pitch": -12.0, "up": 0.03, "fwd": -0.06, "legs_f": Vector3(-14, 0, 0), "legs_b": Vector3(10, 0, 0), "jaw": Vector3(12, 0, 0), "wings": Vector3(0, 0, 34), "wings2": Vector3(0, 0, 18), "tails": Vector3(14, 0, 0)},
	"gore": {"neck": Vector3(58, 0, 0), "head": Vector3(34, 0, 0), "pitch": 19.0, "up": -0.02, "fwd": 0.06, "legs_f": Vector3(-40, 0, 10), "s:leg_f_l": Vector3(1, 0.76, 1), "s:leg_f_r": Vector3(1, 0.76, 1), "wings": Vector3(0, 0, -22), "tails": Vector3(26, 0, 0), "eyes": 1.2},
	"plough": {"neck": Vector3(60, -8, 0), "head": Vector3(36, 0, 6), "pitch": 19.0, "up": -0.01, "fwd": 0.18, "legs_f": Vector3(-34, 0, 10), "s:leg_f_l": Vector3(1, 0.76, 1), "s:leg_f_r": Vector3(1, 0.76, 1), "legs_b": Vector3(16, 0, 0), "wings": Vector3(0, 0, -10), "tails": Vector3(26, 10, 0), "shake": 0.6, "eyes": 1.2},
	"toss": {"neck": Vector3(-30, 0, 0), "head": Vector3(-20, 0, 0), "pitch": -16.0, "up": 0.055, "fwd": 0.1, "legs_f": Vector3(-18, 0, 0), "legs_b": Vector3(12, 0, 0), "jaw": Vector3(30, 0, 0), "wings": Vector3(0, 0, 48), "wings2": Vector3(0, 0, 26), "tails": Vector3(16, 0, 0)},
	# The bow to the dawn, the wings thrown open, the slow wheel.
	"bow": {"neck": Vector3(56, 0, 0), "head": Vector3(6, 0, 0), "pitch": 14.0, "fwd": -0.04, "leg_f_l": Vector3(-52, 0, 0), "leg_f_r": Vector3(22, 0, 0), "s:leg_f_r": Vector3(1, 0.7, 1), "wings": Vector3(0, -20, -26), "tails": Vector3(20, 0, 0), "eyes": 0.2},
	"bloom": {"yaw": FROM, "pitch": -10.0, "up": 0.03, "neck": Vector3(-14, 0, 0), "head": Vector3(-20, 0, 0), "leg_f_l": Vector3(-44, 0, 0), "leg_f_r": Vector3(8, 0, 0), "legs_b": Vector3(8, 0, 0), "wings": Vector3(0, 0, 44), "wings2": Vector3(0, 0, 28), "jaw": Vector3(14, 0, 0), "tails": Vector3(14, 0, 0)},
	"step_l": {"squash": 0.98, "leg_f_l": Vector3(-46, 0, 0), "leg_b_r": Vector3(-22, 0, 0), "leg_f_r": Vector3(12, 0, 0), "leg_b_l": Vector3(12, 0, 0), "up": 0.012, "roll": 4.0, "neck": Vector3(-6, 0, 0), "head": Vector3(4, 0, 8), "wings": Vector3(0, 0, 40), "wings2": Vector3(0, 0, 24), "tails": Vector3(10, -14, 0)},
	"step_r": {"squash": 0.98, "leg_f_r": Vector3(-46, 0, 0), "leg_b_l": Vector3(-22, 0, 0), "leg_f_l": Vector3(12, 0, 0), "leg_b_r": Vector3(12, 0, 0), "up": 0.012, "roll": -4.0, "neck": Vector3(-6, 0, 0), "head": Vector3(4, 0, -8), "wings": Vector3(0, 0, 30), "wings2": Vector3(0, 0, 16), "tails": Vector3(10, -14, 0)},
	# The plain blows: a hoof from above, a hook of the antlers from below.
	"hoof_in": {"pitch": -18.0, "up": 0.06, "roll": 5.0, "legs_b": Vector3(12, 0, 0), "leg_f_l": Vector3(-6, 0, 0), "leg_f_r": Vector3(-84, 0, -10), "neck": Vector3(4, 14, 0), "head": Vector3(14, 0, 0), "wings": Vector3(0, 0, 24)},
	"hoof": {"up": 0.02, "pitch": 9.0, "fwd": 0.12, "roll": -4.0, "leg_f_r": Vector3(-34, 0, 0), "leg_f_l": Vector3(16, 0, 0), "neck": Vector3(24, -8, 0), "head": Vector3(0, 0, 0), "jaw": Vector3(20, 0, 0), "wings": Vector3(0, 0, -24), "tails": Vector3(16, 0, 0)},
	"hook_in": {"neck": Vector3(48, 24, 0), "head": Vector3(26, 0, -18), "yaw": 14.0, "pitch": 6.0, "fwd": -0.03, "legs_f": Vector3(-10, 0, 6), "wings": Vector3(0, 0, -16)},
	"hook": {"neck": Vector3(-12, -28, 0), "head": Vector3(-22, -10, 24), "yaw": -18.0, "pitch": -8.0, "up": 0.02, "fwd": 0.12, "leg_f_l": Vector3(-30, 0, 0), "jaw": Vector3(24, 0, 0), "wings": Vector3(0, 0, 30)},
	# Its voice: the long belling of a stag, head laid back.
	"bell": {"neck": Vector3(-34, 0, 0), "head": Vector3(-34, 0, 0), "jaw": Vector3(44, 0, 0), "pitch": -10.0, "up": 0.03, "legs_f": Vector3(-10, 0, 8), "legs_b": Vector3(8, 0, 0), "wings": Vector3(0, 0, 50), "wings2": Vector3(0, 0, 30), "tails": Vector3(18, 0, 0), "shake": 0.7, "eyes": 0.5},
	# At rest: it crops the grass; it shakes the petals from its antlers.
	"graze": {"neck": Vector3(66, 10, 0), "head": Vector3(8, 6, 0), "pitch": 6.0, "leg_f_l": Vector3(-24, 0, 0), "leg_f_r": Vector3(14, 0, 0), "jaw": Vector3(4, 0, 0), "eyes": 0.5, "wings": Vector3(0, 0, -20)},
	"chew": {"neck": Vector3(60, 10, 0), "head": Vector3(12, 6, 0), "pitch": 6.0, "leg_f_l": Vector3(-24, 0, 0), "leg_f_r": Vector3(14, 0, 0), "jaw": Vector3(24, 0, 0), "eyes": 0.35, "wings": Vector3(0, 0, -20)},
	"shed_l": {"neck": Vector3(10, 0, 12), "head": Vector3(8, 10, 18), "sway": 4.0, "wings": Vector3(0, 0, 18), "eyes": 0.2},
	"shed_r": {"neck": Vector3(10, 0, -12), "head": Vector3(8, -10, -18), "sway": 4.0, "wings": Vector3(0, 0, -6), "eyes": 0.2},
	# The fall: it lies down like a stag at evening, folds its legs, lays its head on the grass.
	"falter": {"pitch": -9.0, "up": 0.02, "neck": Vector3(-24, 0, 8), "head": Vector3(-24, 0, 10), "jaw": Vector3(34, 0, 0), "legs_f": Vector3(-16, 0, 0), "wings": Vector3(0, 0, 40), "eyes": 1.3},
	"knees": {"pitch": 15.0, "up": -0.02, "legs_f": Vector3(66, 0, 6), "neck": Vector3(20, 0, 0), "head": Vector3(14, 0, 0), "wings": Vector3(0, 0, -20), "wings2": Vector3(0, 0, -20), "eyes": 0.6},
	"laid": {"pitch": 2.0, "up": -0.1, "roll": 5.0, "legs_f": Vector3(86, 0, 12), "legs_b": Vector3(-82, 0, 12), "neck": Vector3(74, 22, 0), "head": Vector3(-6, 14, 12), "wings": Vector3(0, 0, -34), "wings2": Vector3(0, 0, -26), "tails": Vector3(-6, 16, 0), "sway": 0.0, "eyes": 0.08},
}

const ACTS := {
	"root_ring": {"windup": [["paw_out", 0.16], ["paw_in", 0.17, OUT], ["paw_out", 0.15], ["paw_in", 0.17, OUT], ["rise", 0.35, BACK]], "release": [["stamp", 0.09, IN], ["stamp", 0.45], ["rest", 0.5]]},
	"stone_thorns": {"windup": [["brow", 0.45], ["draw", 0.55, BACK]], "release": [["gore", 0.08, IN], ["plough", 0.94, LINE], ["toss", 0.16, OUT], ["toss", 0.4], ["rest", 0.45]]},
	"attack": [{"windup": [["hoof_in", 1.0]], "release": [["hoof", 0.08, IN], ["hoof", 0.18], ["rest", 0.35]]},
		{"windup": [["hook_in", 1.0]], "release": [["hook", 0.09, OUT], ["hook", 0.18], ["rest", 0.35]]}],
	"roar": {"play": [["paw_out", 0.18], ["paw_in", 0.16, OUT], ["draw", 0.2], ["bell", 0.2, OUT], ["bell", 0.7], ["rest", 0.4]]},
	"fidget": [{"play": [["graze", 0.6], ["chew", 0.2], ["graze", 0.18], ["chew", 0.2], ["graze", 0.18], ["chew", 0.2], ["graze", 0.2], ["rest", 0.6]]},
		{"play": [["shed_l", 0.2], ["shed_r", 0.12], ["shed_l", 0.12], ["shed_r", 0.12], ["shed_l", 0.12], ["rest", 0.4]]}],
	"die": {"play": [["falter", 0.2, OUT], ["knees", 0.36, IN], ["laid", 0.36], ["laid", 0.35]]},
	"rear": {"windup": [["brow", 0.4], ["draw", 0.6, BACK]], "release": [["gore", 0.1, IN], ["gore", 0.3], ["rest", 0.45]]},
	"crouch": {"windup": [["paw_out", 0.25], ["paw_in", 0.25, OUT], ["rise", 0.5, BACK]], "release": [["stamp", 0.09, IN], ["stamp", 0.35], ["rest", 0.45]]},
	"raise": {"windup": [["bow", 0.4], ["draw", 0.6]], "release": [["bell", 0.14, OUT], ["bell", 0.4], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	# The wheel: a step for every tree, then the same place without the whole turn it made.
	var turned := func(pose_: String, yaw: float) -> Dictionary: return POSES[pose_].merged({"yaw": yaw}, true)
	var wheel: Array = []
	for i in range(1, TREES):
		wheel.append([turned.call("step_l" if i % 2 == 0 else "step_r", FROM + TURN * float(i)), BEAT, LINE])
	var end := FROM + TURN * float(TREES - 1)
	wheel.append_array([[turned.call("bell", end), 0.16, OUT], [turned.call("bell", end), 0.35], [turned.call("bell", end - 360.0), 0.001], ["rest", 0.5]])
	var out := ACTS.duplicate()
	out["dawn_ancient_stag:ult"] = {"windup": [["bow", 0.5], ["bloom", 0.5, BACK]], "release": wheel}
	return out


func moves() -> Dictionary:
	return {"dawn_ancient_stag:ult": {"th": "พันพฤกษาบานรับอรุณ", "style": "verdant", "slow": 0.0, "color": PINK}}


## Out from its feet in a spiral, a turn and a bit.
func plan(_key: String, o: Vector3, f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in TREES:
		var way := f.rotated(Vector3.UP, deg_to_rad(FROM + TURN * float(i)))
		out.append(BossAttack._shot(o + way * (4.0 + 0.4 * float(i)), 1.75 + 0.03 * float(i), 1.4 + BEAT * float(i), 1.3, i / 3))
	return out


## High-stepping, the neck proud, the wings half open; at rest they breathe.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var c := cos(beat)
	var open := 0.12 * sin(beat) * (1.0 - walk) + (0.3 + 0.12 * sin(beat * 2.0)) * walk
	out["wing_l"] = Vector3(0, 0, open)
	out["wing_r"] = Vector3(0, 0, -open)
	if walk <= 0.0:
		return
	var step := 0.035 * walk * (1.0 + 0.4 * run)
	for leg: String in ["leg_f_l", "leg_b_r"]:
		out["p:" + leg] = Vector3(0, maxf(-c, 0.0) * step, 0)
	for leg: String in ["leg_f_r", "leg_b_l"]:
		out["p:" + leg] = Vector3(0, maxf(c, 0.0) * step, 0)
	out["neck"] = Vector3(-0.16 + 0.08 * sin(beat * 2.0), 0, 0) * walk
	out["head"] = Vector3(0.1, sin(beat) * 0.05, 0) * walk


## Five petals and a gold heart, open to +Y.
static func _bloom(b: BossProps.Build, at: Vector3, size: float, tilt := 0.0) -> void:
	for i in 5:
		var way := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 5.0)
		b.leaf(at, at + (way + Vector3(0, 0.34 + tilt, 0)) * size, way.cross(Vector3.UP) * size * 0.95, ROSE, PINK, 0.6, Vector3(0, -0.06, 0) * size)
	b.shard(at, size * 0.2, size * 0.32, Color("d8802a"), GOLD, Vector3.ZERO, 5)


## A root under the turf, creeping from 0 to z 1.
static func _creeper() -> ArrayMesh:
	return BossProps.mesh("dawn_ancient_stag_creeper", func(b: BossProps.Build) -> void:
		b.limb([Vector3(0, 0, 0.2), Vector3(0.045, 0.016, 0.38), Vector3(-0.045, 0.012, 0.56), Vector3(0.035, 0.018, 0.76), Vector3(0, 0.0, 1.0)], 0.032, 0.012, EARTH, BARK, 5)
		for i in 6:
			var side := 1.0 if i % 2 == 0 else -1.0
			var foot := Vector3(0, 0.02, 0.32 + 0.11 * float(i))
			if i < 4:
				b.limb([foot, foot + Vector3(side * 0.08, 0, 0.09), foot + Vector3(side * 0.1, -0.02, 0.22)], 0.014, 0.0, EARTH, BARK, 4)
			b.leaf(foot, foot + Vector3(side * 0.07, 0.035, 0.05), Vector3(0.02, 0, -0.04), SHADE, LIME))


## Roots that burst out in a ring, arch over and close like a hand round a bloom.
static func _roots() -> ArrayMesh:
	return BossProps.mesh("dawn_ancient_stag_roots", func(b: BossProps.Build) -> void:
		for i in 4:
			var a := TAU * float(i) / 4.0
			var tall := 0.7 + 0.3 * float((i * 2) % 3) / 2.0
			var at := func(turn: float, r: float, y: float) -> Vector3: return Vector3(cos(a + turn) * r, y * tall, sin(a + turn) * r)
			b.limb([at.call(0.0, 0.98, -0.12), at.call(0.05, 1.1, 0.42), at.call(0.22, 0.88, 0.9), at.call(0.55, 0.5, 1.0), at.call(1.0, 0.36, 0.7)], 0.14, 0.012, EARTH, BARK.lightened(0.15), 5)
			for k: Array in [[0.05, 1.12, 0.5, 1.34], [0.24, 0.88, 0.94, 1.02], [0.55, 0.5, 1.02, 0.6]]:
				b.leaf(at.call(k[0], k[1], k[2]), at.call(k[0] + 0.12, k[3], float(k[2]) + 0.3), at.call(PI * 0.5, 0.11, 0.0), MOSS, LIME)
		_bloom(b, Vector3(0, 0.05, 0), 0.48, -0.1)
		_bloom(b, Vector3(0, 0.12, 0), 0.24, 0.5))


## Stone thorns through the moss, leaning the way they run (+Z).
static func _thorns() -> ArrayMesh:
	return BossProps.mesh("dawn_ancient_stag_thorns", func(b: BossProps.Build) -> void:
		for k: Array in [[0.0, -0.1, 0.3, 1.75, 0.75], [0.42, 0.1, 0.2, 1.15, 0.5], [-0.42, 0.02, 0.22, 1.3, 0.55], [0.12, 0.5, 0.16, 0.8, 0.5]]:
			b.shard(Vector3(k[0], -0.1, k[1]), k[2], k[3], EARTH, STONE, Vector3(float(k[0]) * 0.75, 0, k[4]), 5, 0.5)
		for i in 7:
			var way := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 7.0)
			b.leaf(way * 0.3 + Vector3(0, 0.02, 0), way * 0.86 + Vector3(0, 0.3, 0), way.cross(Vector3.UP) * 0.3, SHADE, LIME))


## The stone flower: a ring of slabs thrown open, rose at the lip, gold inside.
static func _stone_flower() -> ArrayMesh:
	return BossProps.mesh("dawn_ancient_stag_stoneflower", func(b: BossProps.Build) -> void:
		for ring in 2:
			var n := 8 - 2 * ring
			for i in n:
				b.at = Transform3D(Basis(Vector3.UP, TAU * (float(i) + 0.5 * float(ring)) / float(n)) * Basis.from_scale(Vector3(1.5, 1.0, 0.55)), Vector3.ZERO)
				b.shard(Vector3(0, -0.1, 0.5 - 0.1 * float(ring)), 0.25, 0.62 + 0.14 * float(ring), BARK.lightened(0.12) if ring == 0 else ROSE.darkened(0.2), STONE if ring == 0 else PINK, Vector3(0, 0, 2.2 - 1.0 * float(ring)), 5, 0.55)
		b.at = Transform3D.IDENTITY
		b.shard(Vector3(0, 0, 0), 0.2, 0.5, Color("d8802a"), GOLD.lightened(0.3), Vector3.ZERO, 6, 0.6)
		for i in 7:
			var way := Vector3.BACK.rotated(Vector3.UP, TAU * (float(i) + 0.5) / 7.0)
			b.leaf(way * 0.6, way * 1.45 + Vector3(0, 0.12, 0), way.cross(Vector3.UP) * 0.34, SHADE, LIME))


## A young cherry in full bloom.
static func _tree() -> ArrayMesh:
	return BossProps.mesh("dawn_ancient_stag_tree", func(b: BossProps.Build) -> void:
		b.limb([Vector3(0, -0.1, 0), Vector3(0.1, 0.5, 0.02), Vector3(-0.04, 1.0, 0), Vector3(0.05, 1.45, 0)], 0.17, 0.07, EARTH, BARK.lightened(0.1), 6)
		b.limb([Vector3(0.05, 0.8, 0), Vector3(0.36, 1.1, 0.1), Vector3(0.5, 1.4, 0.14)], 0.07, 0.03, BARK, BARK.lightened(0.1), 5)
		for i in 4:
			var way := Vector3.BACK.rotated(Vector3.UP, 0.5 + TAU * float(i) / 4.0)
			b.limb([Vector3(0, 0.22, 0), way * 0.3 + Vector3(0, 0.06, 0), way * 0.62 + Vector3(0, -0.05, 0)], 0.08, 0.02, EARTH, BARK, 4)
		for k: Array in [[Vector3(0.0, 1.72, 0.0), 0.44], [Vector3(0.5, 1.5, 0.14), 0.28], [Vector3(-0.38, 1.44, 0.1), 0.3], [Vector3(0.02, 1.42, -0.36), 0.27]]:
			b.ball(k[0], Vector3(1.0, 0.78, 1.0) * float(k[1]), ROSE, PINK.lightened(0.25), 8, 5)
		for i in 5:
			var way := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 5.0)
			_bloom(b, way * (0.6 + 0.2 * float(i % 2)) + Vector3(0, 0.04, 0), 0.2))


## Grass and flowers that open round its hooves, radius 1.
static func _meadow() -> ArrayMesh:
	return BossProps.mesh("dawn_ancient_stag_meadow", func(b: BossProps.Build) -> void:
		for i in 26:
			var way := Vector3.BACK.rotated(Vector3.UP, 2.4 * float(i))
			var r := 0.24 + 0.68 * sqrt(float(i) / 26.0)
			b.leaf(way * r, way * (r + 0.2) + Vector3(0, 0.16, 0), way.cross(Vector3.UP) * 0.1, SHADE, LIME if i % 2 == 0 else MOSS)
			if i % 3 == 0:
				_bloom(b, way * (r + 0.06) + Vector3(0, 0.05, 0), 0.11))


## Loose petals adrift in a ring.
static func _petals() -> ArrayMesh:
	return BossProps.mesh("dawn_ancient_stag_petals", func(b: BossProps.Build) -> void:
		for i in 14:
			var way := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 14.0)
			var at := way * (0.86 + 0.2 * float((i * 3) % 4) / 3.0) + Vector3(0, 0.3 * float((i * 5) % 7) / 6.0, 0)
			b.leaf(at, at + (way.cross(Vector3.UP) + Vector3(0, 0.4 * sin(float(i) * 2.0), 0)) * 0.2, (way + Vector3.UP * cos(float(i))) * 0.13, ROSE, PINK.lightened(0.2), 0.55))


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	if cast.key == "root_ring":
		# The roots wake: they creep out under the turf to where they will rise.
		var places: Array = []
		for shot: Dictionary in cast.shots:
			var out := (shot.pos - cast.mob.global_position) * Vector3(1, 0, 1) as Vector3
			places.append(Transform3D(Basis(Vector3.UP, atan2(out.x, out.z)).scaled(Vector3.ONE * out.length()), Vector3(0, 0.02, 0)))
		BossProps.crowd(cast, _creeper(), Vector3.ZERO, places, 0.2, {"rise": cast.windup * 0.8, "hold": 2.0})
	elif cast.key == "stone_thorns":
		# Its antlers flower.
		for antler: String in ["sway_antler_l", "sway_antler_r"]:
			var side := 1.0 if antler.ends_with("l") else -1.0
			BossProps.follow(cast, _petals(), func() -> Vector3: return v.bone_at(antler, Vector3(side * 0.14, 0.14, 0)), {"size": v.height * 0.16, "rise": cast.windup * 0.7, "spin": side})
	elif cast.key == "dawn_ancient_stag:ult":
		# Spring opens round its hooves, petals circle the antlers.
		BossProps.pop(cast, _meadow(), Vector3.ZERO, {"size": Vector3(2.9, 2.2, 2.9), "flat": true, "rise": cast.windup * 0.9, "hold": 9.0, "must": true})
		BossProps.follow(cast, _petals(), func() -> Vector3: return v.bone_at("head", Vector3(0, 0.2, 0)), {"size": v.height * 0.36, "rise": cast.windup * 0.8, "spin": 1.0})


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var at := cast.mob.global_position
	if cast.key == "stone_thorns":
		var way := cast.mob.visual.global_basis.z
		BossProps.pop(parent, _thorns(), at + way * 2.0, {"size": 0.7, "yaw": atan2(way.x, way.z), "hold": 1.0})
		return true
	# The meadow opens under the stamp; the one of the last resort was there already.
	var stamp := cast.key == "root_ring"
	if stamp:
		VfxKit.shockwave(parent, at + Vector3(0, 0.08, 0), MOSS, 5.0)
	BossProps.pop(parent, _meadow(), at, {"size": Vector3(2.9, 2.2, 2.9), "flat": true, "rise": 0.2 if stamp else 0.01, "hold": 0.8 if stamp else 2.6, "sink": 0.5, "must": true})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"root_ring":
			BossProps.pop(parent, _roots(), pos, {"size": r * 0.78, "yaw": yaw + float(i) * 0.9, "rise": 0.18, "hold": 0.6, "sink": 0.45})
		"stone_thorns":
			if i == 8:
				BossProps.pop(parent, _stone_flower(), pos, {"size": r * 0.55, "yaw": yaw, "rise": 0.2, "hold": 0.7, "sink": 0.4})
				BossProps.pop(parent, _petals(), pos + Vector3(0, 0.5, 0), {"size": r, "flat": true, "rise": 0.35, "hold": 0.3, "spin": 0.4})
			else:
				BossProps.pop(parent, _thorns(), pos, {"size": r * 0.82, "yaw": yaw, "rise": 0.11, "hold": 0.8, "sink": 0.3})
		"dawn_ancient_stag:ult":
			# The outer ones stay low and go soon: they may stand between the hero and the eye.
			var outer := i >= TREES - 3
			BossProps.pop(parent, _tree(), pos, {"size": Vector3(1.0, 0.55 if outer else 1.0, 1.0) * r * 0.8, "yaw": yaw + float(i) * 1.3, "rise": 0.24, "hold": 0.3 if outer else 0.6 + BEAT * float(TREES - 1 - i) * 0.45, "sink": 0.4, "must": true})
			BossProps.pop(parent, _petals(), pos + Vector3(0, 0.3, 0), {"size": r, "flat": true, "rise": 0.3, "hold": 0.15, "sink": 0.3, "spin": 0.5})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	var out := (at - mob.global_position) * Vector3(1, 0, 1)
	BossProps.pop(mob.get_parent(), _thorns(), at * Vector3(1, 0, 1), {"size": 0.62, "yaw": atan2(out.x, out.z), "rise": 0.1, "hold": 0.15, "sink": 0.25})


## The clearing blossoms round it, a wider ring each time.
func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	BossProps.pop(parent, _meadow(), mob.global_position, {"size": Vector3(3.0 + phase, 2.4, 3.0 + phase), "flat": true, "rise": 0.5, "hold": 0.9, "sink": 0.5})
	var places: Array = []
	var n := 6 + 2 * phase
	for i in n:
		var a := TAU * (float(i) + 0.5) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a * 2.0).scaled(Vector3.ONE * (0.8 + 0.15 * float(phase) + 0.2 * float(i % 2))), Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 2.2 + 0.6 * float(phase))))
	BossProps.crowd(parent, _tree(), mob.global_position, places, 0.5, {"hold": 0.8, "rise": 0.25})
