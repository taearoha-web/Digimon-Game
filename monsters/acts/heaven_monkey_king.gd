extends BossActs
## พญาวานรวายุ ผู้ท้าเทวาลัย, the wind's own monkey, who came to heaven to laugh at it. He is
## never still: he bounces, twirls his staff, scratches, somersaults, and fights as if it were
## a show. His staff grows as long as he likes, the wind spins with him, and every hair of his
## is another monkey.
##   :staff "พลองค้ำฟ้าฟาดสามภพ"   the staff grows over his head and falls three times, a line each
##   :whirl "วายุหมุนเก้าชั้นฟ้า"      winds himself up and spins like a top; whirlwinds close in,
##                                then he has to find his feet again
##   :ult   "เสกขนพันวานร"         on his cloud he plucks a hair and blows: small monkeys tumble
##                                down round the hero, and the staff falls from the sky on top

const WIND := Color("3cc8b4")
const PALE := Color("c4fbe8")
const DEEP := Color("0f7a74")
const RED := Color("c22f42")
const GOLD := Color("f2c04c")
const BRASS := Color("9a5a1c")
const FUR := Color("dfe5ec")
const FUR_LOW := Color("8795b4")
const SKIN := Color("eeb09a")
const TINT := Color("7fead0")

const POSES := {
	"squat": {"legs": Vector3(-34, 0, 12), "arm_r": Vector3(-30, 0, -16), "hand_r": Vector3(20, 0, 0), "arm_l": Vector3(-20, 0, 34), "chest": Vector3(22, 0, 0), "head": Vector3(-18, 0, 0), "up": -0.05, "squash": 0.86, "tail": Vector3(-20, 0, 0)},
	# The staff overhead in both hands, up on his toes; then down with all of him.
	"hoist": {"arm_r": Vector3(-158, 0, 8), "hand_r": Vector3(84, 0, 0), "arm_l": Vector3(-160, -16, -14), "chest": Vector3(-18, 0, 0), "head": Vector3(-14, 0, 0), "legs": Vector3(6, 0, 8), "up": 0.07, "pitch": -8.0, "squash": 1.1, "eyes": 1.25, "tail": Vector3(26, 0, 0)},
	"slam": {"arm_r": Vector3(-62, 0, 10), "hand_r": Vector3(118, 0, 0), "arm_l": Vector3(-66, -34, 0), "chest": Vector3(26, 0, 0), "head": Vector3(-28, 0, 0), "leg_l": Vector3(-34, 0, 6), "leg_r": Vector3(28, 0, -6), "pitch": 10.0, "fwd": 0.06, "squash": 0.87, "eyes": 1.2, "tail": Vector3(-30, 0, 0)},
	# Wound up like a spring; let go; and the world still turning when he has stopped.
	"wind_up": {"legs": Vector3(-30, 0, 10), "arm_r": Vector3(-44, 40, 10), "hand_r": Vector3(10, 0, 50), "arm_l": Vector3(30, 0, 44), "chest": Vector3(20, -44, 0), "head": Vector3(-12, 50, 0), "yaw": -70.0, "squash": 0.84, "tails": Vector3(0, -26, 0), "eyes": 0.7},
	"wind_tight": {"legs": Vector3(-38, 0, 8), "arm_r": Vector3(-44, 56, 14), "hand_r": Vector3(10, 0, 60), "arm_l": Vector3(40, 0, 36), "chest": Vector3(26, -60, 0), "head": Vector3(-14, 62, 0), "yaw": -150.0, "squash": 0.76, "shake": 0.8, "tails": Vector3(0, -36, 0), "eyes": 0.4},
	"top": {"legs": Vector3(-10, 0, -4), "arm_r": Vector3(-24, 0, -86), "hand_r": Vector3(0, 0, -8), "arm_l": Vector3(-24, 0, 92), "chest": Vector3(-4, 0, 0), "head": Vector3(-6, 0, 0), "up": 0.12, "turns": 1.0, "squash": 1.08, "spin": 5.0, "tails": Vector3(0, 30, 0), "sway": 2.5},
	"dizzy_l": {"legs": Vector3(-14, 0, 16), "arms": Vector3(-20, 0, 58), "hand_r": Vector3(0, 0, 40), "chest": Vector3(8, 0, 10), "head": Vector3(8, 0, 22), "roll": 7.0, "side": -0.03, "eyes": 0.3, "squash": 0.95},
	"dizzy_r": {"legs": Vector3(-14, 0, 16), "arms": Vector3(-20, 0, 58), "hand_r": Vector3(0, 0, 40), "chest": Vector3(8, 0, -10), "head": Vector3(10, 0, -24), "roll": -7.0, "side": 0.03, "eyes": 0.3, "squash": 0.95},
	# On his cloud: a hair off his own head, held up, blown away; and that is very funny.
	"pluck": {"arm_l": Vector3(-150, -34, -20), "hand_l": Vector3(-20, 0, 0), "arm_r": Vector3(-10, 0, -20), "chest": Vector3(-4, 0, -8), "head": Vector3(10, 0, -16), "leg_l": Vector3(-62, 0, 16), "up": 0.12, "eyes": 0.35, "tail": Vector3(20, 0, 0)},
	"show": {"arm_l": Vector3(-104, -44, 0), "hand_l": Vector3(-20, 0, 0), "arm_r": Vector3(-10, 0, -20), "chest": Vector3(-20, 10, 0), "s:chest": Vector3(1.1, 1.04, 1.14), "head": Vector3(-16, 8, 0), "leg_l": Vector3(-62, 0, 16), "up": 0.13, "eyes": 1.25, "tail": Vector3(30, 0, 0)},
	"puff": {"arm_l": Vector3(-92, 6, 8), "hand_l": Vector3(40, 0, 0), "arm_r": Vector3(24, 0, -34), "hand_r": Vector3(-20, 0, 0), "chest": Vector3(20, 12, 0), "head": Vector3(6, -4, 0), "leg_l": Vector3(-40, 0, 10), "leg_r": Vector3(18, 0, 0), "up": 0.12, "fwd": 0.04, "pitch": 6.0, "eyes": 0.5},
	"laugh": {"arm_l": Vector3(-46, -50, 0), "hand_l": Vector3(-60, 0, 0), "arm_r": Vector3(-6, 0, -30), "chest": Vector3(-14, 0, 4), "head": Vector3(-26, 0, 8), "legs": Vector3(-8, 0, 6), "up": 0.13, "squash": 1.04, "eyes": 0.2},
	"laugh2": {"arm_l": Vector3(-52, -54, 0), "hand_l": Vector3(-66, 0, 0), "arm_r": Vector3(-6, 0, -30), "chest": Vector3(12, 0, -4), "head": Vector3(-4, 0, -8), "legs": Vector3(-8, 0, 6), "up": 0.11, "squash": 0.95, "eyes": 0.2},
	"leap": {"arm_r": Vector3(-160, 0, 6), "hand_r": Vector3(154, 0, 0), "arm_l": Vector3(-162, -14, -10), "chest": Vector3(-20, 0, 0), "head": Vector3(6, 0, 0), "leg_l": Vector3(-84, 0, 8), "leg_r": Vector3(-30, 0, -8), "up": 0.38, "squash": 1.08, "eyes": 1.3, "sway": 2.0, "tail": Vector3(40, 0, 0)},
	"stake": {"arm_r": Vector3(-74, 0, 8), "hand_r": Vector3(74, 0, 0), "arm_l": Vector3(-70, -40, 0), "chest": Vector3(26, 0, 0), "head": Vector3(-34, 0, 0), "legs": Vector3(-38, 0, 18), "up": -0.05, "squash": 0.82, "eyes": 1.3, "tail": Vector3(-26, 0, 0)},
	# The plain blows: a lunge with the staff, a turning kick.
	"lunge_in": {"arm_r": Vector3(34, 0, -26), "hand_r": Vector3(66, 0, 0), "arm_l": Vector3(-78, 0, 6), "chest": Vector3(-4, -34, 0), "head": Vector3(0, 30, 0), "leg_r": Vector3(24, 0, 0), "fwd": -0.05, "squash": 0.94},
	"lunge": {"arm_r": Vector3(-70, 0, 0), "hand_r": Vector3(140, 0, 0), "arm_l": Vector3(44, 0, 30), "chest": Vector3(18, 38, 0), "head": Vector3(-12, -30, 0), "leg_l": Vector3(-46, 0, 0), "leg_r": Vector3(40, 0, 0), "fwd": 0.16, "pitch": 6.0, "squash": 0.93},
	"kick_in": {"arms": Vector3(-20, 0, 50), "chest": Vector3(12, 34, 0), "head": Vector3(-6, -28, 0), "legs": Vector3(-20, 0, 6), "yaw": 46.0, "squash": 0.88},
	"kick": {"arms": Vector3(-10, 0, 78), "chest": Vector3(-20, 10, 10), "head": Vector3(8, 0, 0), "leg_r": Vector3(-104, 0, -10), "leg_l": Vector3(14, 0, 6), "up": 0.12, "fwd": 0.1, "turns": -1.0, "sway": 2.0},
	# Come on, then: the free hand calls you.
	"dare": {"arm_l": Vector3(-88, 10, 16), "hand_l": Vector3(20, 0, 0), "arm_r": Vector3(-24, 0, -34), "chest": Vector3(-14, 16, 0), "head": Vector3(-14, -8, 10), "leg_l": Vector3(-24, 0, 10), "up": 0.03, "eyes": 0.75, "tail": Vector3(24, 0, 0)},
	# At rest: an itch over the ear and one under the arm; a twirl of the staff.
	"itch": {"arm_l": Vector3(-158, -30, 10), "hand_l": Vector3(-30, 0, 0), "chest": Vector3(6, 0, -10), "head": Vector3(6, 0, -20), "leg_l": Vector3(-20, 0, 10), "eyes": 0.3, "tail": Vector3(16, 0, 0)},
	"spin_in": {"arm_r": Vector3(-104, 0, -34), "hand_r": Vector3(104, 0, 0), "arm_l": Vector3(-10, 0, 36), "chest": Vector3(-6, -10, 0), "head": Vector3(-4, 14, 0), "leg_l": Vector3(-14, 0, 0)},
	# The fall: struck off his feet, down on his seat, stars round his head, over backward.
	"reel": {"arms": Vector3(-60, 0, 80), "chest": Vector3(-24, 0, 0), "head": Vector3(-28, 0, 0), "legs": Vector3(-30, 0, 14), "up": 0.1, "pitch": -16.0, "eyes": 1.35},
	"seat": {"arms": Vector3(-10, 0, 46), "chest": Vector3(12, 0, 8), "head": Vector3(12, 0, 22), "legs": Vector3(-86, 0, 14), "up": -0.13, "eyes": 0.35, "tail": Vector3(40, 0, 0)},
	"flat": {"arms": Vector3(-20, 0, 82), "chest": Vector3(-4, 0, 0), "head": Vector3(-14, 0, 0), "legs": Vector3(-40, 0, 20), "pitch": -84.0, "up": 0.13, "fwd": 0.16, "eyes": 0.08, "tail": Vector3(60, 0, 0)},
}
## What differs from a pose above in its second half: [that pose, the differences].
const VARIANTS := {
	"hoist_l": ["hoist", {"yaw": 36.0, "up": 0.16, "legs": Vector3(-50, 0, 10)}], "slam_l": ["slam", {"yaw": 36.0, "side": 0.03}],
	"hoist_r": ["hoist", {"yaw": -36.0, "up": 0.16, "legs": Vector3(-50, 0, 10)}], "slam_r": ["slam", {"yaw": -36.0, "side": -0.03}],
	"top_far": ["top", {"turns": 7.0}], "kicked": ["kick", {"turns": 0.0, "up": 0.07}], "spin_out": ["spin_in", {"hand_r": Vector3(104, 0, 1080)}],
	"itch2": ["itch", {"hand_l": Vector3(-64, 0, 0), "head": Vector3(6, 0, -24), "leg_l": Vector3(-34, 0, 10)}],
	"dare2": ["dare", {"hand_l": Vector3(-70, 0, 0), "head": Vector3(-8, -8, 14), "up": 0.0}],
	"seat2": ["seat", {"chest": Vector3(4, 0, -8), "head": Vector3(6, 0, -24)}],
}
## Rolled up, for the somersault.
const TUCK := {"legs": Vector3(-104, 0, 8), "arm_r": Vector3(-64, 0, 0), "hand_r": Vector3(40, 0, 0), "arm_l": Vector3(-70, 0, -8), "chest": Vector3(36, 0, 0), "head": Vector3(26, 0, 0), "tails": Vector3(-20, 0, 0), "squash": 0.9}

const ACTS := {
	"heaven_monkey_king:staff": {"windup": [["squat", 0.25], ["hoist", 0.75, BACK]], "release": [["slam", 0.07, IN], ["slam", 0.14], ["hoist_l", 0.24, OUT], ["slam_l", 0.1, IN], ["slam_l", 0.16], ["hoist_r", 0.24, OUT], ["slam_r", 0.15, IN], ["slam_r", 0.36], ["rest", 0.45]]},
	"heaven_monkey_king:whirl": {"windup": [["wind_up", 0.45], ["wind_tight", 0.55]], "release": [["top", 0.16, IN], ["top_far", 1.5, LINE], [{"up": 0.0}, 0.001], ["dizzy_l", 0.12], ["dizzy_r", 0.24], ["dizzy_l", 0.22], ["rest", 0.4]]},
	"heaven_monkey_king:ult": {"windup": [["pluck", 0.34, BACK], ["pluck", 0.14], ["show", 0.32], ["puff", 0.2, IN]], "release": [["puff", 0.1], ["laugh", 0.14], ["laugh2", 0.12], ["laugh", 0.12], ["laugh2", 0.12], ["laugh", 0.12], ["squat", 0.16], ["leap", 0.4, OUT], ["leap", 0.1], ["stake", 0.12, IN], ["stake", 0.42], ["rest", 0.45]]},
	"attack": [
		{"windup": [["lunge_in", 1.0]], "release": [["lunge", 0.08, IN], ["lunge", 0.17], ["rest", 0.35]]},
		{"windup": [["kick_in", 1.0]], "release": [["kick", 0.15, OUT], ["kicked", 0.001], ["kicked", 0.14], ["rest", 0.35]]},
	],
	"roar": {"play": [["squat", 0.12], ["flip1", 0.1, LINE], ["flip2", 0.1, LINE], ["flip3", 0.1, LINE], ["flip4", 0.1, LINE], ["squat", 0.001], ["squat", 0.08], ["laugh", 0.16, BACK], ["laugh2", 0.11], ["laugh", 0.11], ["dare", 0.2, BACK], ["dare2", 0.11], ["dare", 0.11], ["dare2", 0.11], ["rest", 0.35]]},
	"fidget": [
		{"play": [["itch", 0.3, OUT], ["itch2", 0.09], ["itch", 0.09], ["itch2", 0.09], ["itch", 0.09], ["itch2", 0.09], ["itch", 0.09], ["itch2", 0.09], ["rest", 0.35]]},
		{"play": [["spin_in", 0.25], ["spin_out", 0.75, LINE], ["spin_in", 0.001], ["dare", 0.25, BACK], ["dare2", 0.14], ["dare", 0.14], ["dare2", 0.14], ["rest", 0.35]]},
	],
	"die": {"play": [["reel", 0.16, OUT], ["seat", 0.2, IN], ["seat2", 0.2], ["seat", 0.2], ["flat", 0.24, IN], ["flat", 0.22]]},
	"rear": {"windup": [["pluck", 0.5], ["show", 0.5]], "release": [["puff", 0.12, OUT], ["puff", 0.3], ["rest", 0.4]]},
	"crouch": {"windup": [["squat", 0.35], ["hoist", 0.65, BACK]], "release": [["slam", 0.08, IN], ["slam", 0.34], ["rest", 0.4]]},
	"raise": {"windup": [["squat", 0.3], ["leap", 0.7, OUT]], "release": [["stake", 0.1, IN], ["stake", 0.36], ["rest", 0.4]]},
}
const LINES := [0.0, 0.62, -0.62]

static var _all := {}


## The poses and the four quarters of a backward somersault, turned about his middle.
func poses() -> Dictionary:
	if _all.is_empty():
		_all = POSES.duplicate()
		for key: String in VARIANTS:
			_all[key] = (POSES[VARIANTS[key][0]] as Dictionary).merged(VARIANTS[key][1], true)
		for i in range(1, 5):
			var a := PI * 0.5 * float(i)
			var turn: Dictionary = TUCK.duplicate() if i < 4 else POSES.squat.duplicate()
			turn.merge({"pitch": -90.0 * float(i), "up": 0.44 * (1.0 - cos(a)) + 0.18 * sin(a * 0.5) if i < 4 else -0.05, "fwd": 0.44 * sin(a) if i < 4 else 0.0}, true)
			_all["flip%d" % i] = turn
	return _all


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {
		"heaven_monkey_king:staff": {"th": "พลองค้ำฟ้าฟาดสามภพ", "style": "light", "slow": 0.0},
		"heaven_monkey_king:whirl": {"th": "วายุหมุนเก้าชั้นฟ้า", "style": "heaven", "slow": 2.0, "color": TINT},
		"heaven_monkey_king:ult": {"th": "เสกขนพันวานร", "style": "heaven", "slow": 0.0, "color": GOLD},
	}


## All his own; the template's two belong to dragons.
func kit(_template: Dictionary) -> Array[String]:
	return ["heaven_monkey_king:staff", "heaven_monkey_king:whirl", "heaven_monkey_king:ult"]


func plan(key: String, o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match key.get_slice(":", 1):
		"staff":
			# Three lines from his feet: at the hero, to one side, to the other.
			for k in 3:
				for j in 2:
					out.append(BossAttack._shot(o + f.rotated(Vector3.UP, LINES[k]) * (3.7 + 3.6 * float(j)), 1.9, 1.1 + 0.55 * float(k), 1.3, k))
		"whirl":
			for p in BossAttack._ring(h, 5.5, 5, rng.randf() * TAU, []):
				out.append(BossAttack._shot(p, 1.7, 1.2, 1.3, 0))
			out.append(BossAttack._shot(h, 3.0, 2.0, 1.6, 1))
			for p in BossAttack._ring(h, 9.3, 4, rng.randf() * TAU, []):
				out.append(BossAttack._shot(p, 2.2, 2.7, 1.4, 2))
		_:
			var turn := rng.randf() * TAU
			for i in 8:
				# Four, then four more behind them, each looking at the hero.
				var far := i / 4
				var d := Vector3.BACK.rotated(Vector3.UP, turn + PI * (0.5 * float(i % 4) + 0.25 * float(far)))
				var imp := BossAttack._shot(h - d * (5.2 + 2.6 * float(far)), 1.7, 1.6 + 0.7 * float(far), 1.2, far)
				imp["yaw"] = atan2(d.x, d.z)
				out.append(imp)
			out.append(BossAttack._shot(h, 3.0, 3.1, 1.5, 2))
	return out


## Never still: on his toes at rest, a swagger on the move, his head cocked.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var rest := 1.0 - walk
	out["up"] = 0.014 * absf(sin(beat * 2.0)) * rest + 0.03 * absf(sin(beat)) * walk
	out["roll"] = sin(beat * 2.0) * 0.025 * rest + sin(beat) * 0.07 * walk
	out["chest"] = Vector3(0.1 * run, sin(beat) * (0.08 * rest + 0.24 * walk), -sin(beat) * 0.06)
	out["head"] = Vector3(-0.05 * walk, -sin(beat) * 0.2 * walk, sin(beat * 0.5) * 0.14 * rest)
	out["arm_l"] = Vector3(0, 0, 0.2 + 0.1 * walk)
	out["arm_r"] = Vector3(-0.1, 0, -0.12 - 0.12 * walk)
	out["tail"] = Vector3(0.15 * sin(beat * 2.0), 0.3 * sin(beat), 0)


## The staff, 1 long, standing on its foot, its three points up.
static func _staff() -> ArrayMesh:
	return BossProps.mesh("heaven_monkey_king_staff", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(0.0, 0.0), Vector2(0.075, 0.015), Vector2(0.075, 0.06), Vector2(0.05, 0.07), Vector2(0.05, 0.4), Vector2(0.066, 0.41), Vector2(0.066, 0.45), Vector2(0.05, 0.46), Vector2(0.05, 0.76), Vector2(0.09, 0.78), Vector2(0.09, 0.83), Vector2(0.04, 0.86)],
			[BRASS, GOLD, GOLD, RED.darkened(0.35), RED, BRASS, GOLD, RED, RED.lightened(0.12), BRASS, GOLD, GOLD], 9)
		b.limb([Vector3(0, 0.83, 0), Vector3(0, 0.94, 0), Vector3(0, 1.08, 0)], 0.05, 0.0, GOLD, Color("fff3c0"), 6)
		for side: float in [-1.0, 1.0]:
			b.limb([Vector3(side * 0.02, 0.83, 0), Vector3(side * 0.12, 0.87, 0), Vector3(side * 0.12, 0.99, 0)], 0.04, 0.0, GOLD, Color("fff3c0"), 5)
		b._st.generate_normals())


## A whirlwind, 1 high, 1 wide at the top: ribbons of wind, curls of dust at its foot.
static func _twister() -> ArrayMesh:
	return BossProps.mesh("heaven_monkey_king_twister", func(b: BossProps.Build) -> void:
		for i in 4:
			var last: Array = []
			for k in 19:
				var t := float(k) / 18.0
				var a := TAU * float(i) / 4.0 + 6.6 * t
				var low := Vector3(sin(a), 0, cos(a)) * (0.18 + 0.78 * pow(t, 1.5)) + Vector3(0, t * 0.86, 0)
				# A ribbon as thin as a hair at both ends.
				var high := low * Vector3(1.05, 1, 1.05) + Vector3(0, 0.2 * pow(sin(PI * t), 0.7), 0)
				if k > 0:
					b._quad(last[0], low, high, last[1], Color(DEEP.lerp(WIND, t), 0.95), Color(PALE, 0.95))
				last = [low, high]
		_curls(b, 4, 0.5))


## [param n] streaks of wind running out round a middle, each ending in a curl; they reach
## radius [param r].
static func _curls(b: BossProps.Build, n: int, r: float) -> void:
	for i in n:
		b.at = Transform3D(Basis(Vector3.UP, TAU * float(i) / float(n)).scaled(Vector3.ONE * r), Vector3.ZERO)
		var path: Array = []
		for k in 9:
			var a := 1.9 * float(k) / 8.0
			path.append(Vector3(sin(a), 0, cos(a)) * lerpf(0.3, 0.86, pow(a / 1.9, 0.8)) + Vector3(0, 0.05, 0))
		for k in range(1, 8):
			# The curl: over and back on itself, standing up.
			var a := 0.72 * float(k)
			path.append(path[8] + Vector3(-0.32, 0, -0.95) * 0.17 * sin(a) + Vector3(0, 0.17 * (1.0 - cos(a)), 0) * (1.0 - 0.05 * float(k)))
		b.limb(path, 0.05, 0.03, Color(DEEP, 0.95), Color(PALE.lerp(WIND, 0.35), 0.95), 5)
	b.at = Transform3D.IDENTITY


## The ground's answer: curls of wind bowling outward and a low roll of dust.
static func _gust() -> ArrayMesh:
	return BossProps.mesh("heaven_monkey_king_gust", func(b: BossProps.Build) -> void:
		b.disc(0.2, 0.98, Color(GOLD, 0.6), Color(GOLD, 0.0), 24, 0.04)
		for i in 7:
			var a := TAU * (float(i) + 0.5) / 7.0
			b.ball(Vector3(sin(a) * 0.62, 0.06, cos(a) * 0.62), Vector3(0.21, 0.13, 0.21), Color("c98f3e"), Color("fff4d4"), 8, 4)
		_curls(b, 5, 1.0))


## His cloud.
static func _cloud() -> ArrayMesh:
	return BossProps.mesh("heaven_monkey_king_cloud", func(b: BossProps.Build) -> void:
		b.ball(Vector3(0, 0.1, 0), Vector3(0.8, 0.26, 0.62), WIND, FUR, 10, 4)
		for i in 7:
			var a := TAU * float(i) / 7.0
			b.ball(Vector3(sin(a) * 0.72, 0.14, cos(a) * 0.52), Vector3(0.34, 0.25 + 0.05 * float(i % 3), 0.32), WIND, Color.WHITE, 8, 5)
		b._st.generate_normals())


## One of the thousand: a small monkey with a staff of his own, 1 high.
static func _imp() -> ArrayMesh:
	return BossProps.mesh("heaven_monkey_king_imp", func(b: BossProps.Build) -> void:
		b.ball(Vector3(0, 0.34, 0), Vector3(0.17, 0.2, 0.15), DEEP, WIND, 7, 4)
		b.ball(Vector3(0, 0.7, 0), Vector3(0.24, 0.21, 0.21), FUR_LOW, FUR, 8, 5)
		b.ball(Vector3(0, 0.66, 0.1), Vector3(0.17, 0.14, 0.15), SKIN.darkened(0.1), SKIN, 7, 4)
		b.shard(Vector3(0, 0.86, 0), 0.11, 0.3, BRASS, GOLD)
		for side: float in [-1.0, 1.0]:
			b.ball(Vector3(side * 0.24, 0.7, 0), Vector3(0.08, 0.1, 0.04), FUR_LOW, SKIN, 5, 3)
			b.ball(Vector3(side * 0.075, 0.73, 0.225), Vector3(0.034, 0.05, 0.03), Color("20303c"), Color("20303c"), 4, 3)
			b.limb([Vector3(side * 0.08, 0.22, 0), Vector3(side * 0.16, 0.1, 0.06), Vector3(side * 0.14, 0, 0.08)], 0.075, 0.06, RED, FUR, 5)
			b.limb([Vector3(side * 0.14, 0.46, 0), Vector3(side * 0.3, 0.5, 0.08), Vector3(side * 0.32, 0.72, 0.12)], 0.055, 0.06, FUR_LOW, FUR, 5)
		b.limb([Vector3(-0.62, 0.62, 0.14), Vector3(0.0, 0.74, 0.3), Vector3(0.62, 0.86, 0.14)], 0.035, 0.035, RED, GOLD, 4)
		b.limb([Vector3(0, 0.24, -0.12), Vector3(0.08, 0.2, -0.32), Vector3(0.24, 0.4, -0.4), Vector3(0.14, 0.56, -0.36)], 0.045, 0.03, FUR_LOW, FUR, 5)
		b._st.generate_normals())


## The staff grown to [param size] metres behind his back, swung over him along [param yaw]: up at
## [param due] - [param swing], down flat at [param due], then small again. It ends with the move.
static func _swing(host: Node, at: Vector3, yaw: float, size: float, due: float, swing: float, grow: float) -> void:
	var back := Vector3.BACK.rotated(Vector3.UP, yaw) * -1.6
	var staff := BossProps.put(host, _staff(), at + back + Vector3(0, 1.2, 0), {"size": 0.05, "yaw": yaw, "tilt": -0.3, "world": true})
	staff.hide()
	var t := staff.create_tween()
	t.tween_interval(maxf(due - swing - grow, 0.0))
	t.tween_callback(staff.show)
	t.tween_property(staff, "scale", Vector3(size * 0.8, size, size * 0.8), grow).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(staff, "rotation:x", PI * 0.5 - 0.02, swing).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(staff, "position", at + Vector3(0, 0.5, 0), swing).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_interval(0.22)
	t.tween_property(staff, "scale", Vector3.ONE * 0.05, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(staff.queue_free)


## A hair becomes a monkey on the way: off his palm, head over heels, down at [param due].
static func _tumble(host: Node, from: Callable, to: Vector3, due: float, size: float, yaw: float) -> void:
	var imp := BossProps.put(host, _imp(), to, {"size": 0.05, "yaw": yaw, "world": true})
	imp.hide()
	var t := imp.create_tween()
	t.tween_interval(maxf(due - 0.55, 0.0))
	t.tween_callback(func() -> void:
		imp.set_meta("from", from.call())
		imp.show())
	t.tween_method(func(u: float) -> void:
		var a: Vector3 = imp.get_meta("from", to)
		imp.global_position = a.lerp(to, u) + Vector3(0, 9.0 * u * (1.0 - u), 0)
		imp.rotation.x = TAU * 2.0 * u
		imp.scale = Vector3.ONE * size * minf(0.15 + 1.6 * u, 1.0), 0.0, 1.0, minf(due, 0.55))
	t.tween_callback(imp.queue_free)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	if v == null:
		return
	var host := cast.get_parent()
	var at := cast.mob.global_position * Vector3(1, 0, 1)
	match cast.key.get_slice(":", 1):
		"staff":
			for i in range(0, cast.shots.size(), 2):
				var out: Vector3 = (cast.shots[i].pos - at) * Vector3(1, 0, 1)
				var due := float(cast.shots[i].at)
				_swing(host, at + out.normalized() * 0.9, atan2(out.x, out.z), 7.9, due, 0.13 if i == 0 else 0.16, cast.windup * 0.75 if i == 0 else 0.16)
		"whirl":
			BossProps.follow(cast, _twister(), func() -> Vector3: return cast.mob.global_position, {"size": Vector3(2.6, 2.4, 2.6), "rise": cast.windup, "spin": 3.0, "mat": BossProps.glow()})
		"ult":
			var last := float(cast.shots.back().at) if not cast.shots.is_empty() else cast.windup
			var cloud := BossProps.put(host, _cloud(), at + Vector3(0, 0.05, 0), {"size": 0.05, "yaw": 0.0, "world": true})
			var t := cloud.create_tween()
			t.tween_property(cloud, "scale", Vector3(2.3, 2.0, 2.3), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_interval(last - 0.95)
			t.tween_property(cloud, "scale", Vector3(3.6, 0.05, 3.6), 0.3)
			t.tween_callback(cloud.queue_free)
			var palm := func() -> Vector3: return v.bone_at("hand_l", Vector3(0, 0.05, 0.05))
			for i in cast.shots.size() - 1:
				_tumble(host, palm, cast.shots[i].pos, float(cast.shots[i].at), 2.0, float(cast.shots[i].get("yaw", 0.0)))
			if not cast.shots.is_empty():
				# The staff itself, out of the sky.
				var staff := BossProps.put(host, _staff(), cast.shots.back().pos + Vector3(0, 16, 0), {"size": Vector3(12.5, 9, 12.5), "world": true})
				staff.hide()
				var d := staff.create_tween()
				d.tween_interval(last - 0.2)
				d.tween_callback(staff.show)
				d.tween_property(staff, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				d.tween_callback(staff.queue_free)


func release(cast: BossCast) -> bool:
	if cast.key.ends_with(":whirl"):
		# The whirlwind he spins in.
		BossProps.pop(cast.mob.get_parent(), _twister(), cast.mob.global_position * Vector3(1, 0, 1), {"size": Vector3(3.4, 4.6, 3.4), "spin": 5.0, "hold": 1.2, "rise": 0.2, "must": true, "mat": BossProps.glow()})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, _mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	match key.get_slice(":", 1):
		"staff":
			BossProps.pop(parent, _gust(), pos, {"size": r, "flat": true, "yaw": float(i), "spin": 0.25, "hold": 0.22, "sink": 0.35, "mat": BossProps.glow()})
			if i % 2 == 1:
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), GOLD, r)
		"whirl":
			BossProps.pop(parent, _twister(), pos, {"size": Vector3(r, 1.9 + r * 0.85, r), "yaw": float(i) * 1.3, "spin": 3.4, "hold": 0.6, "rise": 0.16, "mat": BossProps.glow()})
			BossProps.pop(parent, _gust(), pos, {"size": r, "flat": true, "spin": 0.6, "hold": 0.4, "sink": 0.4, "mat": BossProps.glow()})
		"ult":
			BossProps.pop(parent, _gust(), pos, {"size": r, "flat": true, "yaw": float(i), "spin": 0.25, "hold": 0.25, "sink": 0.35, "mat": BossProps.glow()})
			if r < 2.5:
				BossProps.pop(parent, _imp(), pos, {"size": 2.0, "yaw": float(shot.get("yaw", 0.0)), "rise": 0.12, "hold": 0.55, "sink": 0.18, "must": true})
			else:
				BossProps.pop(parent, _staff(), pos, {"size": Vector3(12.5, 9, 12.5), "rise": 0.02, "hold": 0.34, "sink": 0.18, "must": true})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), GOLD, r)
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _gust(), at * Vector3(1, 0, 1), {"size": 1.0, "flat": true, "spin": 0.3, "hold": 0.08, "sink": 0.28, "mat": BossProps.glow()})


## Wind round his feet; from the second phase on his small ones turn up to laugh with him.
func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var at := mob.global_position
	BossProps.pop(parent, _gust(), at, {"size": mob.body_radius() + 2.0 + 0.6 * float(phase), "flat": true, "spin": 1.2, "hold": 0.8, "sink": 0.4, "mat": BossProps.glow()})
	var places: Array = []
	for i in phase * 3:
		var a := TAU * (float(i) + 0.5) / float(phase * 3)
		places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * 1.8), Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 2.4)))
	BossProps.crowd(parent, _imp(), at, places, 0.4, {"hold": 0.7, "rise": 0.16, "sink": 0.2})
