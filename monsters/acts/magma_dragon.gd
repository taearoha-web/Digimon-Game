extends BossActs
## มังกรแมกมาจ้าวภูเขาไฟ, a mountain that walks: it carries its own volcano on its back and
## has no wish to fly. It stands on four feet with its wings laid back, every step a thud,
## and fights with its weight: what it stamps, breaks, and lava comes out of the break.
##   lava_lines    rears up on its hind legs, comes down with both feet, then with its head:
##                 two walls of rock tear out of the ground, one behind the other
##   magma_geysers stamps left, right, left, right: at every stamp a column of lava
##   magma_dragon:ult "ภูผาอัคคีถล่มพสุธา": the volcano on its back goes off, its stones come
##                 down out of the sky one by one, and then the mountain itself jumps

const ROCK := Color("5a4450")
const LOW := Color("231a28")
const GLASS := Color("4a4258")
const LAVA := Color("f2561a")
const HOT := Color("ffb234")
const PALE := Color("ffe9a0")
const STAMPS := 6

const POSES := {
	# How it stands: four feet on the ground, the wings laid back, the head low.
	"stand": {"up": -0.165, "pitch": 11.0, "wings": Vector3(0, 52, 20), "wings2": Vector3(0, 34, 10), "neck": Vector3(-6, 0, 0), "head": Vector3(-4, 0, 0), "tail": Vector3(-2, 0, 0), "flap": 0.06},
	# The walls: up on the hind legs, both feet down, then the skull.
	"rear_low": {"up": -0.2, "pitch": 18.0, "squash": 0.92, "wings": Vector3(0, 60, 6), "wings2": Vector3(0, 34, 0), "neck": Vector3(20, 0, 0), "head": Vector3(-16, 0, 0), "arms": Vector3(-10, 0, 10), "tail": Vector3(-10, 0, 0), "flap": 0.05},
	"rear_up": {"up": -0.02, "fwd": 0.0, "pitch": -44.0, "squash": 1.06, "wings": Vector3(0, 14, 24), "wings2": Vector3(0, 4, 20), "neck": Vector3(-6, 0, 0), "head": Vector3(34, 0, 0), "jaw": Vector3(26, 0, 0), "arms": Vector3(-70, 0, 26), "legs": Vector3(38, 0, 10), "tail": Vector3(34, 0, 0), "tail2": Vector3(16, 0, 0), "flap": 0.08},
	"stomp": {"up": -0.2, "fwd": 0.1, "pitch": 20.0, "squash": 0.84, "wings": Vector3(0, 30, -14), "wings2": Vector3(0, 10, -22), "neck": Vector3(6, 0, 0), "head": Vector3(-26, 0, 0), "jaw": Vector3(40, 0, 0), "arms": Vector3(-26, 0, 22), "legs": Vector3(6, 0, 14), "tail": Vector3(20, 0, 0), "flap": 0.05},
	"head_up": {"up": -0.17, "fwd": 0.04, "pitch": -4.0, "wings": Vector3(0, 46, 24), "wings2": Vector3(0, 24, 10), "neck": Vector3(-46, 0, 0), "head": Vector3(-26, 0, 0), "jaw": Vector3(20, 0, 0), "arms": Vector3(-10, 0, 14), "flap": 0.05},
	"head_down": {"up": -0.2, "fwd": 0.12, "pitch": 26.0, "squash": 0.88, "wings": Vector3(0, 50, 0), "wings2": Vector3(0, 20, -20), "neck": Vector3(38, 0, 0), "head": Vector3(28, 0, 0), "arms": Vector3(-6, 0, 26), "legs": Vector3(16, 0, 10), "tail": Vector3(36, 0, 0), "tail2": Vector3(20, 0, 0), "eyes": 0.3, "flap": 0.05},
	# The stamps: one forefoot high, the whole body over the other; then down.
	"lift_l": {"up": -0.15, "pitch": -8.0, "roll": -13.0, "yaw": -8.0, "wings": Vector3(0, 44, 16), "wings2": Vector3(0, 24, 10), "neck": Vector3(10, 14, 0), "head": Vector3(10, 10, 0), "arm_l": Vector3(-84, 0, 20), "arm_r": Vector3(8, 0, 0), "tail": Vector3(0, 14, 0), "jaw": Vector3(12, 0, 0), "flap": 0.05},
	"lift_r": {"up": -0.15, "pitch": -8.0, "roll": 13.0, "yaw": 8.0, "wings": Vector3(0, 44, 16), "wings2": Vector3(0, 24, 10), "neck": Vector3(10, -14, 0), "head": Vector3(10, -10, 0), "arm_r": Vector3(-84, 0, -20), "arm_l": Vector3(8, 0, 0), "tail": Vector3(0, -14, 0), "jaw": Vector3(12, 0, 0), "flap": 0.05},
	"stamp_l": {"up": -0.19, "pitch": 18.0, "roll": 9.0, "yaw": 5.0, "squash": 0.88, "wings": Vector3(0, 40, -6), "wings2": Vector3(0, 20, -14), "neck": Vector3(0, 8, 0), "head": Vector3(-20, 6, 0), "jaw": Vector3(36, 0, 0), "arm_l": Vector3(-14, 0, 14), "arm_r": Vector3(4, 0, -8), "tail": Vector3(18, 10, 0), "flap": 0.05},
	"stamp_r": {"up": -0.19, "pitch": 18.0, "roll": -9.0, "yaw": -5.0, "squash": 0.88, "wings": Vector3(0, 40, -6), "wings2": Vector3(0, 20, -14), "neck": Vector3(0, -8, 0), "head": Vector3(-20, -6, 0), "jaw": Vector3(36, 0, 0), "arm_r": Vector3(-14, 0, -14), "arm_l": Vector3(4, 0, 8), "tail": Vector3(18, -10, 0), "flap": 0.05},
	# The eruption: it squats and swells, the crater goes off, it kicks at every stone.
	"strain": {"up": -0.22, "pitch": 14.0, "squash": 0.8, "wings": Vector3(0, 70, -10), "wings2": Vector3(0, 40, -10), "neck": Vector3(26, 0, 0), "head": Vector3(14, 0, 0), "arms": Vector3(-6, 0, 34), "legs": Vector3(0, 0, 26), "eyes": 0.12, "shake": 1.0, "s:sway_plume": Vector3(0.5, 0.4, 0.5), "flap": 0.03, "tail": Vector3(-10, 0, 0)},
	"erupt": {"up": -0.15, "pitch": 4.0, "squash": 1.12, "wings": Vector3(0, 6, -4), "wings2": Vector3(0, 0, 10), "neck": Vector3(-28, 0, 0), "head": Vector3(-8, 0, 0), "jaw": Vector3(56, 0, 0), "arms": Vector3(-20, 0, 20), "s:sway_plume": Vector3(2.0, 2.8, 2.0), "eyes": 1.3, "shake": 0.8, "sway": 2.0, "spin": 6.0, "flap": 0.05, "tail": Vector3(20, 0, 0)},
	"recoil": {"up": -0.2, "pitch": 9.0, "squash": 0.9, "wings": Vector3(0, 16, -12), "wings2": Vector3(0, 6, -8), "neck": Vector3(-20, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(40, 0, 0), "arms": Vector3(-12, 0, 26), "legs": Vector3(0, 0, 12), "s:sway_plume": Vector3(1.5, 1.6, 1.5), "shake": 0.8, "spin": 6.0, "flap": 0.05},
	"gather": {"up": -0.23, "pitch": 6.0, "squash": 0.74, "wings": Vector3(0, 20, 46), "wings2": Vector3(0, 0, 20), "neck": Vector3(14, 0, 0), "head": Vector3(-24, 0, 0), "arms": Vector3(-10, 0, 30), "legs": Vector3(0, 0, 24), "flap": 0.05, "s:sway_plume": Vector3(1.2, 1.2, 1.2)},
	"jump": {"up": 0.55, "fwd": 0.42, "pitch": -12.0, "squash": 1.12, "wings": Vector3(0, -6, -14), "wings2": Vector3(0, 0, -16), "neck": Vector3(10, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(30, 0, 0), "arms": Vector3(-40, 0, 50), "legs": Vector3(-40, 0, 30), "tail": Vector3(-20, 0, 0), "flap": 0.1, "eyes": 1.3},
	"crash": {"up": -0.23, "fwd": 0.72, "pitch": 6.0, "squash": 0.64, "wings": Vector3(0, -6, -34), "wings2": Vector3(0, 0, -20), "neck": Vector3(20, 0, 0), "head": Vector3(-16, 0, 0), "jaw": Vector3(30, 0, 0), "arms": Vector3(-40, 0, 66), "legs": Vector3(-20, 0, 56), "tail": Vector3(30, 0, 0), "eyes": 0.3, "flap": 0.05},
	"heap": {"up": -0.21, "fwd": 0.72, "pitch": 8.0, "squash": 0.84, "wings": Vector3(0, 10, -16), "wings2": Vector3(0, 0, -10), "neck": Vector3(6, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(20, 0, 0), "arms": Vector3(-24, 0, 34), "legs": Vector3(-10, 0, 26), "flap": 0.05},
	"trudge": {"up": -0.12, "fwd": 0.34, "pitch": 4.0, "roll": 8.0, "wings": Vector3(0, 50, 20), "wings2": Vector3(0, 30, 10), "arm_l": Vector3(24, 0, 0), "arm_r": Vector3(-30, 0, 0), "leg_l": Vector3(-24, 0, 0), "leg_r": Vector3(24, 0, 0), "flap": 0.06},
	# The plain blows: a paw, and the boulder on its tail, swung round behind its back.
	"paw_in": {"up": -0.165, "pitch": -16.0, "roll": 8.0, "yaw": -8.0, "legs": Vector3(14, 0, 6), "wings": Vector3(0, 44, 20), "wings2": Vector3(0, 24, 10), "arm_r": Vector3(-116, 0, -44), "arm_l": Vector3(8, 0, 0), "neck": Vector3(0, -16, 0), "head": Vector3(14, -10, 0), "jaw": Vector3(16, 0, 0), "flap": 0.05},
	"paw": {"up": -0.19, "fwd": 0.14, "pitch": 20.0, "roll": -10.0, "yaw": 12.0, "squash": 0.9, "wings": Vector3(0, 40, -4), "wings2": Vector3(0, 20, -10), "arm_r": Vector3(-34, 0, 6), "arm_l": Vector3(16, 0, 10), "head": Vector3(-26, 0, 0), "jaw": Vector3(44, 0, 0), "tail": Vector3(20, 0, 0), "flap": 0.05},
	"mace_in": {"up": -0.16, "yaw": 142.0, "pitch": -4.0, "wings": Vector3(0, 50, 20), "wings2": Vector3(0, 30, 10), "neck": Vector3(0, 40, 0), "head": Vector3(-10, 36, 0), "tail": Vector3(46, -10, 0), "tail2": Vector3(40, 0, 0), "tail3": Vector3(24, 0, 0), "flap": 0.05},
	"mace": {"up": -0.18, "yaw": 172.0, "pitch": -10.0, "squash": 0.94, "wings": Vector3(0, 40, 0), "wings2": Vector3(0, 20, -10), "neck": Vector3(0, 44, 0), "head": Vector3(-10, 36, 0), "jaw": Vector3(30, 0, 0), "tail": Vector3(-8, 6, 0), "tail2": Vector3(-16, 0, 0), "tail3": Vector3(-10, 0, 0), "flap": 0.05},
	# The bellow: the head goes up and the mountain answers.
	"bellow": {"up": -0.14, "pitch": -14.0, "squash": 1.08, "wings": Vector3(0, 0, 0), "wings2": Vector3(0, 0, 16), "neck": Vector3(-22, 0, 0), "head": Vector3(-4, 0, 0), "jaw": Vector3(60, 0, 0), "arms": Vector3(-6, 0, 26), "legs": Vector3(14, 0, 12), "tail": Vector3(24, 0, 0), "s:sway_plume": Vector3(2.0, 2.6, 2.0), "shake": 1.0, "eyes": 1.3, "sway": 2.0, "spin": 5.0, "flap": 0.05},
	# At rest (laid over how it stands): it shakes the ash off its back; it nods off.
	"shake_l": {"roll": 9.0, "yaw": 7.0, "neck": Vector3(14, 0, -14), "head": Vector3(8, 0, -16), "tail": Vector3(0, 20, 0), "eyes": 0.15, "sway": 3.0, "spin": 4.0},
	"shake_r": {"roll": -9.0, "yaw": -7.0, "neck": Vector3(14, 0, 14), "head": Vector3(8, 0, 16), "tail": Vector3(0, -20, 0), "eyes": 0.15, "sway": 3.0, "spin": 4.0},
	"nod": {"neck": Vector3(30, 0, 0), "head": Vector3(22, 0, 6), "eyes": 0.08, "squash": 0.95, "pitch": 3.0, "spin": 0.3},
	"nod2": {"neck": Vector3(40, 0, 0), "head": Vector3(28, 0, 9), "eyes": 0.08, "squash": 0.92, "pitch": 5.0, "spin": 0.2},
	"start": {"neck": Vector3(-24, 14, 0), "head": Vector3(-10, 12, 0), "eyes": 1.3, "squash": 1.05, "pitch": -4.0, "s:sway_plume": Vector3(1.6, 2.0, 1.6)},
	# The fall: the forelegs go first, then the whole mountain keels over and goes out.
	"stagger": {"up": -0.175, "pitch": -12.0, "legs": Vector3(10, 0, 6), "roll": 8.0, "wings": Vector3(0, 10, 10), "wings2": Vector3(0, 0, 10), "neck": Vector3(-34, 10, 0), "head": Vector3(-24, 0, 0), "jaw": Vector3(50, 0, 0), "arms": Vector3(-30, 0, 20), "eyes": 1.3, "flap": 0.1},
	"buckle": {"up": -0.24, "fwd": 0.06, "pitch": 30.0, "roll": -6.0, "squash": 0.9, "wings": Vector3(0, 20, -10), "wings2": Vector3(0, 10, -20), "neck": Vector3(-10, 0, 0), "head": Vector3(-10, 0, 0), "jaw": Vector3(20, 0, 0), "arms": Vector3(60, 0, 16), "eyes": 0.5, "flap": 0.0, "s:sway_plume": Vector3(0.6, 0.5, 0.6)},
	"keeled": {"up": 0.0, "side": 0.3, "pitch": 8.0, "roll": 82.0, "squash": 0.96, "wing_l": Vector3(0, 10, 30), "wing_r": Vector3(0, 20, 60), "neck": Vector3(10, 0, -14), "head": Vector3(10, 0, -10), "jaw": Vector3(16, 0, 0), "arms": Vector3(-20, 0, 6), "legs": Vector3(-16, 0, 6), "tail": Vector3(0, 10, 0), "eyes": 0.08, "flap": 0.0, "spin": 0.0, "sway": 0.1, "s:sway_plume": Vector3(0.05, 0.05, 0.05)},
}


func poses() -> Dictionary:
	return POSES


## Everything starts and ends on its four feet: "stand" is also how live() leaves it.
func acts() -> Dictionary:
	var stamps: Array = [["stamp_l", 0.06, IN]]
	for i in range(1, STAMPS):
		stamps.append(["lift_r" if i % 2 == 1 else "lift_l", 0.2, OUT])
		stamps.append(["stamp_r" if i % 2 == 1 else "stamp_l", 0.1, IN])
	var kicks: Array = []
	for i in 5:
		kicks.append_array([["erupt", 0.07, OUT], ["recoil", 0.13]])
	kicks.append_array([["gather", 0.3], ["gather", 0.1], ["jump", 0.34, OUT], ["jump", 0.12], ["crash", 0.12, IN], ["crash", 0.16], ["heap", 0.3], ["trudge", 0.3], ["stand", 0.3], ["rest", 0.001]])
	return {
		"lava_lines": {"windup": [["stand", 0.001], ["rear_low", 0.36], ["rear_up", 0.64, BACK]], "release": [["stomp", 0.09, IN], ["stomp", 0.16], ["head_up", 0.33, OUT], ["head_down", 0.11, IN], ["head_down", 0.35], ["stand", 0.5], ["rest", 0.001]]},
		"magma_geysers": {"windup": [["stand", 0.001], ["lift_l", 1.0, BACK]], "release": stamps + [["stamp_r", 0.25], ["stand", 0.45], ["rest", 0.001]]},
		"magma_dragon:ult": {"windup": [["stand", 0.001], ["strain", 0.62], ["erupt", 0.1, OUT], ["recoil", 0.12], ["erupt", 0.1, OUT], ["recoil", 0.12]], "release": kicks},
		"attack": [
			{"windup": [["stand", 0.001], ["paw_in", 1.0, OUT]], "release": [["paw", 0.09, IN], ["paw", 0.22], ["stand", 0.4], ["rest", 0.001]]},
			{"windup": [["stand", 0.001], ["mace_in", 1.0]], "release": [["mace", 0.1, IN], ["mace", 0.25], ["stand", 0.5], ["rest", 0.001]]},
		],
		"roar": {"play": [["stand", 0.001], ["lift_l", 0.24, OUT], ["stamp_l", 0.09, IN], ["lift_r", 0.24, OUT], ["stamp_r", 0.09, IN], ["bellow", 0.2, BACK], ["bellow", 0.7], ["stand", 0.38], ["rest", 0.001]]},
		"fidget": [
			{"play": [["shake_l", 0.2], ["shake_r", 0.12], ["shake_l", 0.12], ["shake_r", 0.12], ["shake_l", 0.12], ["shake_r", 0.12], ["rest", 0.35]]},
			{"play": [["nod", 1.0], ["nod2", 0.6], ["nod", 0.6], ["nod2", 0.6], ["start", 0.12, OUT], ["start", 0.4], ["rest", 0.5]]},
		],
		"die": {"play": [["stand", 0.001], ["stagger", 0.2, OUT], ["buckle", 0.3, IN], ["buckle", 0.08], ["keeled", 0.32, IN], ["keeled", 0.4]]},
		"rear": {"windup": [["stand", 0.001], ["rear_up", 1.0]], "release": [["stomp", 0.1, IN], ["stomp", 0.3], ["stand", 0.4], ["rest", 0.001]]},
		"crouch": {"windup": [["stand", 0.001], ["strain", 1.0]], "release": [["erupt", 0.1, OUT], ["erupt", 0.35], ["stand", 0.4], ["rest", 0.001]]},
		"raise": {"windup": [["stand", 0.001], ["bellow", 1.0]], "release": [["head_down", 0.12, IN], ["head_down", 0.35], ["stand", 0.4], ["rest", 0.001]]},
	}


func moves() -> Dictionary:
	return {"magma_dragon:ult": {"th": "ภูผาอัคคีถล่มพสุธา", "style": "fire", "slow": 0.0}}


## Seven stones on and round the hero, one after the other, then the mountain where it lands.
func plan(_key: String, o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = [BossAttack._shot(h, 1.9, 1.5, 1.25, 0)]
	var spots := BossAttack._around(h, 6, 3.2, 6.4, rng)
	for i in spots.size():
		out.append(BossAttack._shot(spots[i], 1.8, 1.7 + 0.2 * float(i), 1.25, 0))
	out.append(BossAttack._shot(o + f * 4.0, 3.6, 3.65, 1.5, 1))
	return out


## Four feet on the ground, whatever its wings think of it: the hover, the beat of the wings
## and the lean of a flier are taken back, and it walks, slowly, one side after the other.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var how := pose("stand", v._bone)
	for key: String in how:
		out[key] = how[key]
	var t := v._breath
	var step := sin(beat * 0.5)
	var fall := cos(beat * 0.5)
	out["up"] = float(how.up) - sin(t * 2.1) * 0.03 + absf(fall) * 0.022 * walk
	out["roll"] = -sin(t * 1.1) * 0.05 + step * 0.07 * walk
	out["pitch"] = float(how.pitch) - 0.12 * walk - 0.12 * run
	out["yaw"] = step * 0.06 * walk
	var wing := Quaternion(Vector3.BACK, -sin(t * 9.0 + v._clock * 3.0 * walk) * 0.42)
	var tip := Quaternion(Vector3.BACK, -sin(t * 9.0 + v._clock * 3.0 * walk - 0.9) * 0.336)
	for side: String in ["_l", "_r"]:
		out["wing" + side] = ((wing if side == "_l" else wing.inverse()) * Quaternion.from_euler(how["wing" + side])).get_euler()
		out["wing2" + side] = ((tip if side == "_l" else tip.inverse()) * Quaternion.from_euler(how["wing2" + side])).get_euler()
	var stride := (0.34 + 0.1 * run) * walk
	out["leg_l"] = Vector3(-0.25 * walk + step * stride, 0, 0)
	out["leg_r"] = Vector3(-0.25 * walk - step * stride, 0, 0)
	out["arm_l"] = Vector3(-step * stride, 0, 0)
	out["arm_r"] = Vector3(step * stride, 0, 0)
	out["neck"] = (how.neck as Vector3) + Vector3(absf(step) * 0.1 * walk, -step * 0.06 * walk, 0)


# ---------------------------------------------------------------------------
# Rock and lava
# ---------------------------------------------------------------------------

## A piece of the wall, broad across its way (+Z ahead): five slabs of basalt torn up, lava
## still standing in the joints between them.
static func _slabs() -> ArrayMesh:
	return BossProps.mesh("magma_dragon_slabs", func(b: BossProps.Build) -> void:
		for i in 5:
			var x := (float(i) - 2.0) * 0.42
			var tall: float = [1.15, 1.75, 2.2, 1.6, 1.25][i]
			b.shard(Vector3(x, -0.1, 0.1 * float(i % 2)), 0.33, tall, LOW, ROCK, Vector3(x * 0.18, 0, 0.32), 5, 0.74)
			if i < 4:
				for side: float in [-0.21, 0.27]:
					b.shard(Vector3(x + 0.21, -0.1, side), 0.12, minf(tall, 1.7) * (0.9 if side < 0.0 else 0.7), LAVA, HOT, Vector3(0, 0, 0.26), 4, 0.5)
		for i in 5:
			var a := float(i) * 1.9
			b.ball(Vector3(cos(a) * 0.95, 0.08, sin(a) * 0.75), Vector3(0.2, 0.17, 0.18), LOW, ROCK, 5, 3))


## Lava welling up round the break, dark at its rim.
static func _pool() -> ArrayMesh:
	return BossProps.mesh("magma_dragon_pool", func(b: BossProps.Build) -> void:
		b.disc(0.0, 0.5, PALE, HOT, 14, 0.07)
		b.disc(0.5, 0.82, HOT, LAVA, 14, 0.07)
		b.disc(0.82, 1.0, LAVA, Color(LOW, 0.0), 14, 0.07)
		for i in 7:
			var a := TAU * float(i) / 7.0
			var way := Vector3(cos(a), 0, sin(a))
			b.leaf(way * 0.7 + Vector3(0, 0.07, 0), way * (1.18 if i % 2 == 0 else 1.05) + Vector3(0, 0.07, 0), way.cross(Vector3.UP) * 0.2, HOT, LAVA, 0.3))


## A geyser: a column of lava that swells as it climbs, and falls back in heavy gouts.
static func _geyser() -> ArrayMesh:
	return BossProps.mesh("magma_dragon_geyser", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(0.56, 0.0), Vector2(0.32, 0.4), Vector2(0.27, 1.2), Vector2(0.36, 1.9), Vector2(0.29, 2.4), Vector2(0.4, 3.0), Vector2(0.27, 3.4), Vector2(0.0, 3.6)], [HOT, LAVA, LAVA.darkened(0.12), LAVA, LAVA, HOT, PALE, PALE], 8)
		var vein: Array = []
		for i in 7:
			var a := float(i) * 0.9
			vein.append(Vector3(cos(a), 0, sin(a)) * 0.3 + Vector3(0, 0.3 + 0.45 * float(i), 0))
		b.limb(vein, 0.09, 0.06, HOT, PALE, 4)
		for i in 6:
			var a := TAU * float(i) / 6.0
			var way := Vector3(cos(a), 0, sin(a))
			var high := 0.28 * float(i % 3)
			b.limb([way * 0.2 + Vector3(0, 3.0, 0), way * 0.55 + Vector3(0, 3.45 + high, 0), way * 0.82 + Vector3(0, 3.42 + high, 0), way * 0.98 + Vector3(0, 3.1 + high, 0)], 0.25, 0.1, HOT, LAVA, 5)
			b.ball(way * 1.0 + Vector3(0, 3.02 + high, 0), Vector3(0.13, 0.2, 0.13), LAVA, HOT, 6, 3)
			b.ball(way * 1.1 + Vector3(0, 2.3 - 0.75 * float(i % 3), 0), Vector3(0.09, 0.15, 0.09), LAVA, HOT, 5, 3))


## The mouth the geyser comes out of: a rim of broken ground, tipped outward.
static func _vent() -> ArrayMesh:
	return BossProps.mesh("magma_dragon_vent", func(b: BossProps.Build) -> void:
		for i in 9:
			var a := TAU * float(i) / 9.0
			var way := Vector3(cos(a), 0, sin(a))
			b.shard(way * 0.7, 0.24, 0.62 + 0.24 * float(i % 3), LOW, ROCK, way * 0.32, 5, 0.6))


## One of the volcano's stones: black, faceted, burning along its cracks (+Z leads).
static func _stone() -> ArrayMesh:
	return BossProps.mesh("magma_dragon_stone", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3(0.8, 0.74, 0.8), LAVA, HOT, 7, 4)
		for i in 9:
			var y := 1.0 - 2.0 * (float(i) + 0.5) / 9.0
			var a := float(i) * 2.39996
			var way := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
			b.ball(way * 0.52, Vector3(0.5, 0.46, 0.5), LOW, ROCK, 5, 3)
		# The fire it drags behind it.
		for i in 4:
			var a := TAU * float(i) / 4.0 + 0.4
			var way := Vector3(cos(a), sin(a), 0)
			b.limb([way * 0.55 + Vector3(0, 0, -0.3), way * 0.5 + Vector3(0, 0, -1.3), way * 0.15 + Vector3(0, 0, -2.5 - 0.4 * float(i % 2))], 0.36, 0.0, LAVA, HOT, 5))


## What a stone does where it falls: a crown of lava thrown up and outward, a drop on
## every point of it.
static func _crown() -> ArrayMesh:
	return BossProps.mesh("magma_dragon_crown", func(b: BossProps.Build) -> void:
		for i in 9:
			var a := TAU * float(i) / 9.0
			var way := Vector3(cos(a), 0, sin(a))
			var far := 0.92 if i % 2 == 0 else 0.78
			var high := 1.05 if i % 2 == 0 else 0.7
			b.limb([way * 0.36, way * (far * 0.62) + Vector3(0, high * 0.42, 0), way * (far * 0.84) + Vector3(0, high * 0.75, 0), way * far + Vector3(0, high, 0)], 0.2, 0.05, LAVA, HOT, 5)
			b.ball(way * far * 1.04 + Vector3(0, high + 0.1, 0), Vector3(0.08, 0.15, 0.08), HOT, PALE, 6, 3)
		b.ball(Vector3.ZERO, Vector3(0.52, 0.42, 0.52), LOW, ROCK, 7, 4))


## Cracks running out over the ground, white-hot at the foot; one metre, all round.
static func _cracks() -> ArrayMesh:
	return BossProps.mesh("magma_dragon_cracks", func(b: BossProps.Build) -> void:
		b.at = Transform3D(Basis.from_scale(Vector3(1, 0.02, 1)), Vector3(0, 0.07, 0))
		for i in 8:
			var a := TAU * float(i) / 8.0 + 0.24 * float(i % 2)
			var way := Vector3(cos(a), 0, sin(a))
			var side := way.cross(Vector3.UP)
			var line: Array = []
			for k in 5:
				line.append(way * (0.1 + (0.225 if i % 2 == 0 else 0.17) * float(k)) + side * 0.07 * (1.0 if (i + k) % 2 == 0 else -1.0))
			b.limb(line, 0.05, 0.004, PALE, LAVA, 4)
			b.limb([line[2], line[2] + way * 0.16 + side * 0.2], 0.03, 0.003, HOT, LAVA, 4))


## Where its forefeet stand.
static func _feet(v: ToonMonsterVisual) -> Vector3:
	return ((v.bone_at("arm_l") + v.bone_at("arm_r")) * 0.5 + v.global_basis.z * v.height * 0.08) * Vector3(1, 0, 1)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var parent := cast.mob.get_parent() as Node3D
	var glow := BossProps.glow()
	var grow := cast.windup * 0.75
	match cast.key:
		"lava_lines":
			# The ground gives before it has even come down.
			BossProps.pop(cast, _cracks(), _feet(v) - cast.global_position, {"size": 3.6, "flat": true, "rise": grow, "hold": cast.windup * 0.25 + 0.1, "mat": glow})
		"magma_geysers":
			var places: Array = []
			for i in 9:
				var a := TAU * float(i) / 9.0
				places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (0.32 + 0.1 * float(i % 3))), Vector3(cos(a), 0, sin(a)) * (cast.mob.body_radius() + 1.3 + 0.35 * float(i % 2))))
			BossProps.crowd(cast, _pool(), Vector3.ZERO, places, grow, {"hold": 0.9, "rise": 0.25, "mat": glow})
		"magma_dragon:ult":
			BossProps.pop(cast, _cracks(), Vector3.ZERO, {"size": 4.4, "flat": true, "rise": grow * 0.8, "hold": 0.9, "mat": glow})
			# Every stone leaves the crater so as to fall when its circle fills.
			var fly := 0.82
			for shot: Dictionary in cast.shots:
				if float(shot.r) > 3.0:
					continue
				var to: Vector3 = shot.pos
				var t := cast.create_tween()
				t.tween_interval(maxf(float(shot.at) - fly, 0.05))
				t.tween_callback(func() -> void:
					BossProps.throw(parent, _stone(), v.bone_at("sway_plume", Vector3(0, 0.03, 0)), to + Vector3(0, 0.3, 0), fly, 5.6, {"size": 0.62, "point": true}))


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	if cast.key == "lava_lines":
		VfxKit.shockwave(parent, _feet(v) + Vector3(0, 0.1, 0), HOT, 3.4)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var glow := BossProps.glow()
	match key:
		"lava_lines":
			# Shoulder to shoulder, across the way the dragon looks.
			BossProps.pop(parent, _slabs(), pos, {"size": r * Vector3(0.92, 0.9, 0.92), "yaw": mob.visual.rotation.y, "hold": 0.95, "rise": 0.13, "sink": 0.45})
			BossProps.pop(parent, _pool(), pos, {"size": r, "yaw": float(i), "flat": true, "hold": 1.0, "rise": 0.25, "sink": 0.45, "mat": glow})
		"magma_geysers":
			BossProps.pop(parent, _geyser(), pos, {"size": r * Vector3(0.62, 0.8, 0.62), "yaw": float(i), "hold": 0.2, "rise": 0.14, "sink": 0.35})
			BossProps.pop(parent, _vent(), pos, {"size": r * 0.98, "yaw": float(i), "hold": 0.9, "rise": 0.1, "sink": 0.4})
			BossProps.pop(parent, _pool(), pos, {"size": r * 0.95, "yaw": float(i), "flat": true, "hold": 0.85, "rise": 0.2, "sink": 0.4, "mat": glow})
		"magma_dragon:ult":
			if r > 3.0:
				# The mountain comes down: the ground stands up all round it.
				var places: Array = []
				for k in 10:
					var a := TAU * float(k) / 10.0
					places.append(Transform3D(Basis(Vector3.UP, PI * 0.5 - a).scaled(Vector3.ONE * (0.95 if k % 2 == 0 else 0.7)), Vector3(cos(a), 0, sin(a)) * r * 0.84))
				BossProps.crowd(parent, _slabs(), pos, places, 0.0, {"hold": 0.8, "rise": 0.14, "sink": 0.45})
				BossProps.pop(parent, _cracks(), pos, {"size": r * 1.3, "flat": true, "hold": 0.9, "rise": 0.15, "mat": glow})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), HOT, r * 1.15)
			else:
				BossProps.pop(parent, _crown(), pos, {"size": r, "yaw": float(i), "hold": 0.22, "rise": 0.14, "sink": 0.4})
				BossProps.pop(parent, _pool(), pos, {"size": r, "yaw": float(i), "flat": true, "hold": 0.7, "rise": 0.15, "sink": 0.4, "mat": glow})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	var away := (at - mob.global_position) * Vector3(1, 0, 1)
	BossProps.pop(mob.get_parent(), _crown(), at * Vector3(1, 0, 1), {"size": 0.8, "hold": 0.1, "sink": 0.25, "delay": clampf(away.length() / 13.0, 0.15, 0.6)})


## The rock breaks up round it, in time with its stamps, higher each time it rages.
func roar(mob: Mob, phase: int) -> void:
	var places: Array = []
	var n := 7 + 2 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, PI * 0.5 - a).scaled(Vector3.ONE * (0.6 + 0.2 * float(phase))), Vector3(cos(a), 0, sin(a)) * (mob.body_radius() + 2.2)))
	BossProps.crowd(mob.get_parent(), _slabs(), mob.global_position * Vector3(1, 0, 1), places, 0.7, {"hold": 0.75, "rise": 0.14})
	BossProps.pop(mob.get_parent(), _cracks(), mob.global_position * Vector3(1, 0, 1), {"size": 3.4 + 0.7 * float(phase), "flat": true, "rise": 0.5, "hold": 0.9, "mat": BossProps.glow()})
