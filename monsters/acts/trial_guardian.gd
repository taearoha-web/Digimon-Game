extends BossActs
## อนันตเทวะ, the golden statue that guards the last gate of heaven. It moves as a great
## clockwork does: notch by notch, a stop after every turn, nothing wasted. It does not rage;
## it draws an exact figure on the ground and asks whether you can read it.
##   trial_guardian:star  "ดาราหกเสาค้ำสวรรค์": the sword planted: a temple column rises where
##                        you stood, then three round it, then the other three: a six-point star
##   trial_guardian:dial  "นาฬิกาสุริยะเทวาลัย": the sword is the hand of a sundial: it turns
##                        from hour to hour round the statue, then noon falls at its feet
##   trial_guardian:ult   "จักรคู่สุริยันจันทรา": the sun and the moon leave its upper hands as
##                        two great stone wheels, roll round on either side and meet
## Beside them the story bosses' moves (StoryBoss: nova, lance, rain, veil) in the same hand.

const GOLD := Color("f6c850")
const BRASS := Color("8e5618")
const IVORY := Color("fff4d8")
const STONE := Color("a08a86")
const BLUE := Color("3f78c8")
const NIGHT := Color("28488e")
const MOON := Color("eaf4ff")

const POSES := {
	# The star: the sword before the face in two notches, then planted; the columns are
	# called up with the shield arm, one notch for each triangle.
	"notch": {"arm_r": Vector3(-34, 16, 0), "hand_r": Vector3(10, 0, 14), "arm_l": Vector3(-14, 0, 8), "chest": Vector3(-2, -10, 0), "head": Vector3(6, 6, 0), "squash": 1.01},
	"present": {"arm_r": Vector3(-74, 34, 0), "hand_r": Vector3(44, 0, 26), "arm_l": Vector3(8, 0, 18), "chest": Vector3(-10, 0, 0), "head": Vector3(-4, 0, 0), "sway_arm_l": Vector3(0, 0, 14), "sway_arm_r": Vector3(0, 0, -14), "squash": 1.04, "up": 0.01, "eyes": 1.2},
	"plant": {"arm_r": Vector3(-62, 30, 0), "hand_r": Vector3(208, 0, 0), "arm_l": Vector3(-20, 0, 26), "chest": Vector3(16, 0, 0), "head": Vector3(-10, 0, 0), "legs": Vector3(0, 0, 9), "squash": 0.93, "pitch": 3.0},
	"call_1": {"arm_r": Vector3(-62, 30, 0), "hand_r": Vector3(208, 0, 0), "arm_l": Vector3(-74, 0, 22), "sway_arm_l": Vector3(0, 0, 18), "sway_arm_r": Vector3(0, 0, -18), "chest": Vector3(2, 0, 0), "head": Vector3(-8, 0, 0), "legs": Vector3(0, 0, 9), "squash": 0.98},
	"call_2": {"arm_r": Vector3(-62, 30, 0), "hand_r": Vector3(208, 0, 0), "arm_l": Vector3(-136, 0, 24), "sway_arm_l": Vector3(0, 0, 36), "sway_arm_r": Vector3(0, 0, -36), "chest": Vector3(-14, 0, 0), "head": Vector3(-14, 0, 0), "legs": Vector3(0, 0, 9), "squash": 1.04, "eyes": 1.3},
	# The dial: turned back on its heel, the sword level, then round from hour to hour.
	"hour_1": {"arm_r": Vector3(-56, 0, -8), "hand_r": Vector3(92, 0, 0), "arm_l": Vector3(6, 0, 30), "chest": Vector3(0, 12, 0), "yaw": -66.0, "legs": Vector3(0, 0, 8)},
	"hour_0": {"arm_r": Vector3(-88, 0, 0), "hand_r": Vector3(150, 0, 0), "arm_l": Vector3(12, 0, 46), "chest": Vector3(4, 24, 0), "head": Vector3(-4, -10, 0), "sway_arm_l": Vector3(0, 0, -40), "sway_arm_r": Vector3(0, 0, 40), "yaw": -135.0, "legs": Vector3(0, 0, 12), "squash": 0.96, "eyes": 1.2},
	"hour_6": {"arm_r": Vector3(-88, 0, 0), "hand_r": Vector3(150, 0, 0), "arm_l": Vector3(12, 0, 46), "chest": Vector3(4, 24, 0), "head": Vector3(-4, -10, 0), "sway_arm_l": Vector3(0, 0, -40), "sway_arm_r": Vector3(0, 0, 40), "yaw": 135.0, "legs": Vector3(0, 0, 12), "squash": 0.96, "eyes": 1.2},
	"noon": {"arm_r": Vector3(-160, 0, -12), "hand_r": Vector3(132, 0, 0), "arm_l": Vector3(-150, 0, 14), "sway_arm_l": Vector3(0, 0, 40), "sway_arm_r": Vector3(0, 0, -40), "chest": Vector3(-18, 0, 0), "head": Vector3(-10, 0, 0), "up": 0.04, "squash": 1.07, "pitch": -5.0, "eyes": 1.25},
	"strike": {"arm_r": Vector3(-56, 26, 0), "hand_r": Vector3(196, 0, 0), "arm_l": Vector3(-44, 0, 20), "chest": Vector3(30, 0, 0), "head": Vector3(-24, 0, 0), "legs": Vector3(0, 0, 13), "squash": 0.86, "pitch": 7.0},
	# The two wheels: held up high, let go to either side, led round, brought together.
	"orbs": {"arms": Vector3(-20, 0, 30), "hand_r": Vector3(20, 0, 0), "sway_arm_l": Vector3(0, 0, 38), "sway_arm_r": Vector3(0, 0, -38), "s:sway_arm_l": Vector3(1.18, 1.18, 1.18), "s:sway_arm_r": Vector3(1.18, 1.18, 1.18), "chest": Vector3(-16, 0, 0), "head": Vector3(-18, 0, 0), "up": 0.02, "squash": 1.05, "eyes": 1.3},
	"part": {"arms": Vector3(-24, 0, 76), "hand_r": Vector3(20, 0, 0), "sway_arm_l": Vector3(0, 0, -74), "sway_arm_r": Vector3(0, 0, 74), "chest": Vector3(12, 0, 0), "head": Vector3(-14, 0, 0), "legs": Vector3(0, 0, 11), "squash": 0.93},
	"lead": {"arms": Vector3(-66, 0, 48), "hand_r": Vector3(60, 0, 0), "sway_arm_l": Vector3(0, -48, -52), "sway_arm_r": Vector3(0, 48, 52), "chest": Vector3(0, 0, 0), "head": Vector3(-8, 0, 0), "legs": Vector3(0, 0, 11), "squash": 0.97},
	"join": {"arm_l": Vector3(-86, -20, 0), "arm_r": Vector3(-86, 20, 0), "hand_r": Vector3(80, 0, 0), "sway_arm_l": Vector3(0, -92, -34), "sway_arm_r": Vector3(0, 92, 34), "chest": Vector3(20, 0, 0), "head": Vector3(-18, 0, 0), "legs": Vector3(0, 0, 11), "pitch": 7.0, "fwd": 0.04, "squash": 0.92, "eyes": 1.3},
	# The plain blows: a straight cut, and the shield driven forward.
	"cut_in": {"arm_r": Vector3(-152, 0, -20), "hand_r": Vector3(100, 0, 0), "arm_l": Vector3(-30, 0, 10), "chest": Vector3(-12, -22, 0), "head": Vector3(0, 16, 0), "pitch": -4.0},
	"cut": {"arm_r": Vector3(-52, 20, 0), "hand_r": Vector3(136, 0, 0), "arm_l": Vector3(18, 0, 24), "chest": Vector3(24, 22, 0), "head": Vector3(-16, -14, 0), "pitch": 6.0, "fwd": 0.07, "leg_l": Vector3(-20, 0, 0), "leg_r": Vector3(16, 0, 0)},
	"bash_in": {"arm_l": Vector3(20, 0, 34), "arm_r": Vector3(-10, 0, -14), "chest": Vector3(-4, 40, 0), "head": Vector3(0, -30, 0), "yaw": 14.0},
	"bash": {"arm_l": Vector3(-88, -16, -8), "hand_l": Vector3(60, 0, 0), "arm_r": Vector3(26, 0, -24), "chest": Vector3(14, -36, 0), "head": Vector3(-8, 26, 0), "yaw": -12.0, "fwd": 0.12, "leg_l": Vector3(-22, 0, 0), "leg_r": Vector3(16, 0, 0)},
	# The statue wakes: still as stone, the eyes light, all four arms open.
	"asleep": {"arm_r": Vector3(-30, 24, 0), "arm_l": Vector3(-30, -24, 0), "sway_arm_l": Vector3(0, -40, 26), "sway_arm_r": Vector3(0, 40, -26), "head": Vector3(18, 0, 0), "chest": Vector3(6, 0, 0), "eyes": 0.08, "sway": 0.0},
	"stir": {"arm_r": Vector3(-30, 24, 0), "arm_l": Vector3(-30, -24, 0), "sway_arm_l": Vector3(0, -40, 26), "sway_arm_r": Vector3(0, 40, -26), "head": Vector3(-4, 0, 0), "chest": Vector3(2, 0, 0), "eyes": 1.35, "shake": 0.9, "sway": 0.0},
	"open": {"arms": Vector3(-46, 0, 66), "hand_r": Vector3(30, 0, 0), "sway_arm_l": Vector3(0, 0, 22), "sway_arm_r": Vector3(0, 0, -22), "s:sway_arm_l": Vector3(1.15, 1.15, 1.15), "s:sway_arm_r": Vector3(1.15, 1.15, 1.15), "chest": Vector3(-20, 0, 0), "head": Vector3(-16, 0, 0), "legs": Vector3(0, 0, 9), "grow": 1.05, "up": 0.01, "eyes": 1.35},
	# At rest: the head turns by notches, like a lighthouse; day and night change hands.
	"look_l": {"head": Vector3(0, 38, 0), "chest": Vector3(0, 6, 0)},
	"look_r": {"head": Vector3(0, -38, 0), "chest": Vector3(0, -6, 0)},
	"day": {"sway_arm_l": Vector3(0, 0, 40), "sway_arm_r": Vector3(0, 0, 44), "head": Vector3(-6, 18, -4), "chest": Vector3(0, 0, 4)},
	"night": {"sway_arm_l": Vector3(0, 0, -44), "sway_arm_r": Vector3(0, 0, -40), "head": Vector3(-6, -18, 4), "chest": Vector3(0, 0, -4), "eyes": 0.5},
	# For the scripted casts: the shield lifted and dropped flat, the thrust, the arms shut.
	"weight": {"arm_l": Vector3(-150, 0, 16), "arm_r": Vector3(-20, 0, -20), "chest": Vector3(-16, 14, 0), "head": Vector3(-6, -8, 0), "leg_l": Vector3(-34, 0, 0), "up": 0.02, "pitch": -5.0},
	"fall": {"arm_l": Vector3(-46, 0, 8), "arm_r": Vector3(20, 0, -34), "chest": Vector3(32, -10, 0), "head": Vector3(-24, 6, 0), "legs": Vector3(0, 0, 13), "squash": 0.85, "pitch": 9.0},
	"aim": {"arm_r": Vector3(38, 0, -20), "hand_r": Vector3(30, 26, 0), "arm_l": Vector3(-84, 0, 4), "hand_l": Vector3(50, 0, 0), "chest": Vector3(0, -40, 0), "head": Vector3(0, 34, 0), "yaw": -10.0, "fwd": -0.04, "squash": 0.96, "leg_l": Vector3(-14, 0, 0), "leg_r": Vector3(16, 0, 0)},
	"pierce": {"arm_r": Vector3(-88, 10, 0), "hand_r": Vector3(150, 0, 0), "arm_l": Vector3(26, 0, 34), "chest": Vector3(12, 40, 0), "head": Vector3(-8, -30, 0), "yaw": 10.0, "pitch": 6.0, "fwd": 0.15, "leg_l": Vector3(-28, 0, 0), "leg_r": Vector3(24, 0, 0)},
	"shut": {"arm_r": Vector3(-96, 40, 0), "arm_l": Vector3(-96, -40, 0), "hand_r": Vector3(60, 0, 0), "sway_arm_l": Vector3(0, -84, 30), "sway_arm_r": Vector3(0, 84, -30), "chest": Vector3(14, 0, 0), "head": Vector3(14, 0, 0), "squash": 0.94, "eyes": 0.1},
	# The end: it cracks, goes down on one knee behind its sword, and is stone again.
	"crack": {"arms": Vector3(-14, 0, 52), "sway_arm_l": Vector3(0, 0, -50), "sway_arm_r": Vector3(0, 0, 20), "chest": Vector3(-22, 0, 6), "head": Vector3(-26, 0, 8), "pitch": -10.0, "eyes": 1.35, "shake": 1.0},
	"knee": {"arm_r": Vector3(-66, 28, 0), "hand_r": Vector3(204, 0, 0), "arm_l": Vector3(-20, 0, 10), "sway_arm_l": Vector3(0, 0, -96), "sway_arm_r": Vector3(0, 0, 70), "chest": Vector3(24, 0, 0), "head": Vector3(10, 0, 0), "leg_l": Vector3(-66, 0, 6), "leg_r": Vector3(66, 0, 0), "up": -0.1, "eyes": 0.6},
	"stone": {"arm_r": Vector3(-66, 28, 0), "hand_r": Vector3(204, 0, 0), "arm_l": Vector3(4, 0, 12), "sway_arm_l": Vector3(0, 0, -112), "sway_arm_r": Vector3(0, 0, 104), "chest": Vector3(34, 0, 0), "head": Vector3(34, 0, 0), "leg_l": Vector3(-66, 0, 6), "leg_r": Vector3(66, 0, 0), "up": -0.11, "eyes": 0.08, "sway": 0.0},
}

const ACTS := {
	"trial_guardian:star": {"windup": [["notch", 0.22, OUT], ["notch", 0.16], ["present", 0.24, OUT], ["present", 0.38]], "release": [["plant", 0.08, IN], ["plant", 0.32], ["call_1", 0.15, OUT], ["call_1", 0.4], ["call_2", 0.15, OUT], ["call_2", 0.42], ["rest", 0.5]]},
	"trial_guardian:dial": {"windup": [["hour_1", 0.28, OUT], ["hour_1", 0.14], ["hour_0", 0.32, OUT], ["hour_0", 0.26]], "release": [["hour_6", 1.32, LINE], ["hour_6", 0.06], ["noon", 0.36, OUT], ["strike", 0.16, IN], ["strike", 0.42], ["rest", 0.5]]},
	"trial_guardian:ult": {"windup": [["present", 0.25, OUT], ["present", 0.1], ["orbs", 0.3, BACK], ["orbs", 0.35]], "release": [["part", 0.14, OUT], ["part", 0.16], ["lead", 0.9, LINE], ["lead", 0.16], ["join", 0.14, IN], ["join", 0.5], ["rest", 0.5]]},
	"story_nova": {"windup": [["bash_in", 0.3, OUT], ["weight", 0.7, BACK]], "release": [["fall", 0.09, IN], ["fall", 0.4], ["rest", 0.45]]},
	"story_lance": {"windup": [["present", 0.35, OUT], ["present", 0.1], ["aim", 0.55, OUT]], "release": [["pierce", 0.07, IN], ["pierce", 0.4], ["rest", 0.45]]},
	"story_rain": {"windup": [["day", 0.4, OUT], ["day", 0.1], ["orbs", 0.5, OUT]], "release": [["part", 0.1, IN], ["part", 0.36], ["rest", 0.45]]},
	"story_veil": {"windup": [["shut", 1.0]], "release": [["open", 0.14, OUT], ["open", 0.45], ["rest", 0.45]]},
	"attack": [
		{"windup": [["cut_in", 1.0, OUT]], "release": [["cut", 0.08, IN], ["cut", 0.2], ["rest", 0.35]]},
		{"windup": [["bash_in", 1.0, OUT]], "release": [["bash", 0.08, IN], ["bash", 0.2], ["rest", 0.35]]},
	],
	"roar": {"play": [["asleep", 0.25], ["stir", 0.12, OUT], ["stir", 0.4], ["open", 0.18, BACK], ["open", 0.6], ["rest", 0.35]]},
	"fidget": [
		{"play": [["look_l", 0.16, OUT], ["look_l", 0.6], ["rest", 0.16, OUT], ["look_r", 0.16, OUT], ["look_r", 0.6], ["rest", 0.18, OUT]]},
		{"play": [["day", 0.4, OUT], ["day", 0.7], ["night", 0.5, OUT], ["night", 0.7], ["rest", 0.4, OUT]]},
	],
	"die": {"play": [["crack", 0.14, OUT], ["crack", 0.2], ["knee", 0.24, IN], ["knee", 0.12], ["stone", 0.16, OUT], ["stone", 0.42]]},
	"rear": {"windup": [["aim", 1.0, OUT]], "release": [["pierce", 0.08, IN], ["pierce", 0.3], ["rest", 0.4]]},
	"crouch": {"windup": [["weight", 1.0, BACK]], "release": [["fall", 0.09, IN], ["fall", 0.35], ["rest", 0.4]]},
	"raise": {"windup": [["present", 0.4, OUT], ["noon", 0.6, OUT]], "release": [["strike", 0.1, IN], ["strike", 0.35], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {
		"trial_guardian:star": {"th": "ดาราหกเสาค้ำสวรรค์", "style": "light", "slow": 0.0},
		"trial_guardian:dial": {"th": "นาฬิกาสุริยะเทวาลัย", "style": "light", "slow": 0.0},
		"trial_guardian:ult": {"th": "จักรคู่สุริยันจันทรา", "style": "heaven", "slow": 0.0},
	}


func kit(_template: Dictionary) -> Array[String]:
	return ["trial_guardian:star", "trial_guardian:dial", "trial_guardian:ult"]


func plan(key: String, o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match key:
		"trial_guardian:star":
			# The middle is safe once its column has risen.
			out.append(BossAttack._shot(h, 1.9, 1.2, 1.3, 0))
			for turn in 2:
				for k in 3:
					out.append(BossAttack._shot(h - f.rotated(Vector3.UP, TAU * float(k) / 3.0 + PI * float(turn)) * 3.5, 1.8, 1.75 + 0.55 * float(turn), 1.3, 1 + turn))
		"trial_guardian:dial":
			# Seven of the eight hours: the one behind it is never struck.
			for i in 7:
				out.append(BossAttack._shot(o + f.rotated(Vector3.UP, PI * 0.25 * float(i - 3)) * 6.0, 2.2, 1.2 + 0.22 * float(i), 1.4, i))
			out.append(BossAttack._shot(o, 3.2, 3.1, 1.5, 7))
		_:
			var far := clampf((h - o).length(), 4.5, 8.0)
			for i in 4:
				for side: float in [1.0, -1.0]:
					out.append(BossAttack._shot(o + f.rotated(Vector3.UP, side * deg_to_rad(115.0 - 32.0 * float(i))) * lerpf(5.0, far, float(i) / 3.0), 1.9, 1.4 + 0.3 * float(i), 1.3, i))
			out.append(BossAttack._shot(o + f * far, 3.0, 2.9, 1.5, 4))
	return out


## Turns by notches: it stays, goes over quickly, stays.
static func _notch(x: float) -> float:
	return signf(x) * smoothstep(0.2, 0.62, absf(x))


func live(v: ToonMonsterVisual, out: Dictionary, walk: float, _run: float, beat: float) -> void:
	var day := _notch(sin(v._breath * 0.6)) * 0.16 * (1.0 - walk)
	out["sway_arm_l"] = Vector3(0, 0, day)
	out["sway_arm_r"] = Vector3(0, 0, day)
	if walk > 0.0:
		var step := _notch(sin(beat)) * walk
		out["roll"] = step * 0.055
		out["yaw"] = step * 0.05
		out["chest"] = Vector3(0.02, -step * 0.09, -step * 0.03)
		out["head"] = Vector3(0, step * 0.05, step * -0.03)


## What it fights with, each one mesh.
static func _prop(thing: String) -> ArrayMesh:
	return BossProps.mesh("trial_guardian_" + thing, func(b: BossProps.Build) -> void: _shape(thing, b))


static func _shape(thing: String, b: BossProps.Build) -> void:
	match thing:
		"column":  # a temple column: a stepped foot, a fluted shaft, a lotus, a spire
			b.lathe([Vector2(0.86, -0.1), Vector2(0.86, 0.16), Vector2(0.7, 0.18), Vector2(0.7, 0.36), Vector2(0.4, 0.38)], [BRASS, GOLD, NIGHT, BLUE, BLUE], 4)
			b.lathe([Vector2(0.4, 0.36), Vector2(0.36, 1.5), Vector2(0.42, 1.54), Vector2(0.62, 1.76), Vector2(0.5, 1.92), Vector2(0.28, 1.94), Vector2(0.22, 2.2), Vector2(0.09, 2.4), Vector2(0.0, 3.1)], [STONE, IVORY, BRASS, GOLD, GOLD, BRASS, GOLD, GOLD, IVORY], 10)
		"star":  # two triangles laid over each other, drawn in light on the ground
			for i in 6:
				var a := Vector3(sin(TAU * float(i) / 6.0), 0.1, cos(TAU * float(i) / 6.0))
				var c := Vector3(sin(TAU * float(i + 2) / 6.0), 0.1, cos(TAU * float(i + 2) / 6.0))
				var side := (c - a).cross(Vector3.UP).normalized() * 0.17
				b.leaf(a, c, side, GOLD, Color("fff0b0"), 0.5)
			b.disc(0.27, 0.32, Color("fff0b0"), GOLD, 24, 0.1)
		"blade":  # a sword of the dial, point to the sky
			b.lathe([Vector2(0.8, -0.1), Vector2(0.8, 0.12), Vector2(0.5, 0.16), Vector2(0.4, 0.34), Vector2(0.0, 0.36)], [NIGHT, BLUE, GOLD, GOLD, BRASS], 8)
			b.at = Transform3D(Basis.from_scale(Vector3(1, 1, 0.34)), Vector3(0, 0.2, 0))
			b.shard(Vector3.ZERO, 0.46, 2.5, Color("d99a2c"), IVORY, Vector3.ZERO, 4, 0.7)
			b.shard(Vector3(0, 0.1, 0), 0.2, 1.9, Color("ff9a2a"), Color("fff2b0"), Vector3.ZERO, 4, 0.7)
			b.at = Transform3D.IDENTITY
		"hand":  # the hand of the dial: a blade of light lying from the statue out over the hours
			b.leaf(Vector3(0, 0.5, 1.4), Vector3(0, 0.5, 8.6), Vector3(1.9, 0, 0), Color(GOLD, 0.35), Color(GOLD, 0.95), 0.72)
			b.leaf(Vector3(0, 0.6, 1.8), Vector3(0, 0.7, 8.3), Vector3(0, 0.8, 0), Color(GOLD, 0.3), IVORY, 0.8)
			b.leaf(Vector3(0, 0.6, 1.8), Vector3(0, 0.6, 8.3), Vector3(0.8, 0, 0), Color(IVORY, 0.5), IVORY, 0.76)
		"dial":
			b.disc(0.975, 1.0, GOLD, BRASS, 48, 0.05)
			b.disc(0.4, 0.415, GOLD, BRASS, 32, 0.05)
			for i in 24:
				var a := TAU * float(i) / 24.0
				var out := Vector3(sin(a), 0, cos(a))
				b.leaf(out * (0.84 if i % 3 == 0 else 0.92) + Vector3(0, 0.05, 0), out * 0.97 + Vector3(0, 0.05, 0), Vector3(cos(a), 0, -sin(a)) * (0.05 if i % 3 == 0 else 0.02), GOLD, IVORY)
		"sun":
			_wheel(b, GOLD, BRASS, Color("ffb42a"))
			for i in 12:
				var a := TAU * float(i) / 12.0
				var out := Vector3(0, cos(a), sin(a))
				b.at = Transform3D(Basis(out.cross(Vector3.RIGHT), out, Vector3.RIGHT) * Basis.from_scale(Vector3(1, 1, 0.8)), out * 0.94)
				b.shard(Vector3.ZERO, 0.16, 0.36, BRASS, Color("fff0a0"), Vector3.ZERO, 4, 0.2)
				b.at = Transform3D.IDENTITY
				if i % 2 == 0:
					for face: float in [-0.24, 0.24]:
						b.leaf(Vector3(face, 0, 0) + out * 0.08, Vector3(face, 0, 0) + out * 0.62, out.cross(Vector3.RIGHT) * 0.2, IVORY, GOLD, 0.4)
		"moon":
			_wheel(b, MOON, Color("5f7fb8"), Color("35589c"))
			for face: float in [-0.24, 0.24]:
				var last: Array = []
				for i in 13:
					var a := lerpf(-2.5, 2.5, float(i) / 12.0)
					var edge := Vector3(0, sin(a), cos(a))
					var pair := [Vector3(face, 0, -0.05) + edge * 0.54, Vector3(face, 0, -0.05) + edge * (0.54 - 0.3 * cos(a * 0.62))]
					if not last.is_empty():
						b._quad(last[0], pair[0], pair[1], last[1], Color("ffffff"), MOON)
						b._quad(last[1], pair[1], pair[0], last[0], MOON, Color("ffffff"))
					last = pair
				for k in 2:
					b.leaf(Vector3(face, 0, -0.32), Vector3(face, 0, -0.32) + Vector3(0, 0.17, 0).rotated(Vector3.RIGHT, PI * float(k)), Vector3(0, 0, 0.12), IVORY, GOLD, 0.2)
		"slabs":  # paving stones thrown up round a blow
			for i in 8:
				var a := TAU * float(i) / 8.0
				var tall := 0.62 if i % 2 == 0 else 0.42
				b.at = Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.BACK, -0.55) * Basis.from_scale(Vector3(0.45, 1, 1)), Vector3(cos(a), -0.05, sin(a)) * 0.74)
				b.lathe([Vector2(0.34, 0.0), Vector2(0.3, tall), Vector2(0.0, tall + 0.03)], [STONE.darkened(0.25), IVORY, GOLD], 4)
				b.at = Transform3D.IDENTITY
		"bolt":  # the great sword of light that flies ahead of a thrust, leading +Z
			for wide: Vector3 in [Vector3(0.8, 0, 0), Vector3(0, 0.5, 0)]:
				b.leaf(Vector3(0, 0, -2.4), Vector3(0, 0, 2.2), wide, Color("d99a2c"), IVORY, 0.72)
			b.limb([Vector3(-0.75, 0, -1.6), Vector3(0, 0, -1.4), Vector3(0.75, 0, -1.6)], 0.12, 0.12, BRASS, GOLD, 5)


## A wheel that rolls along +Z: its rim, its face on either side.
static func _wheel(b: BossProps.Build, rim: Color, dark: Color, face: Color) -> void:
	b.at = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO)
	b.lathe([Vector2(0.0, -0.2), Vector2(0.62, -0.16), Vector2(0.66, -0.26), Vector2(0.94, -0.26), Vector2(1.0, -0.14), Vector2(1.0, 0.14), Vector2(0.94, 0.26), Vector2(0.66, 0.26), Vector2(0.62, 0.16), Vector2(0.0, 0.2)], [face, face.darkened(0.15), dark, rim, dark, dark, rim, dark, face.darkened(0.15), face], 18)
	b.at = Transform3D.IDENTITY


## A story move's shapes (StoryBoss warns of them on the ground) as the cast's circles; a
## lance's keeps its way in "dir".
static func _story(cast: BossCast) -> void:
	if not cast.key.begins_with("story_") or not cast.shots.is_empty():
		return
	var boss := StoryBoss.of(cast.mob)
	for s: Dictionary in (boss.telegraph.get("shapes", []) if boss != null else []):
		cast.shots.append({"pos": s.center, "r": float(s.get("radius", 0.0)), "at": cast.windup, "dir": s.get("dir", Vector3.ZERO)})
	if cast.shots.is_empty():
		cast.shots.append({"pos": cast.mob.global_position * Vector3(1, 0, 1), "r": StoryBoss.NOVA_RADIUS, "at": cast.windup, "dir": cast.mob.visual.global_basis.z.normalized()})


## Rolls a wheel from [param from] onto each of [param path] ([place, seconds] each).
static func _roll(host: Node, mesh_: ArrayMesh, from: Vector3, path: Array, size: float) -> void:
	var mi := BossProps.put(host, mesh_, from, {"size": size, "world": true})
	var t := mi.create_tween()
	var last := from
	var gone := 0.0
	var head := atan2(path[0][0].x - from.x, path[0][0].z - from.z)
	for i in path.size():
		var a := last
		var c: Vector3 = path[i][0] + Vector3(0, size, 0)
		var way := c - a
		var turn_from := head
		var turn_to := head + angle_difference(head, atan2(way.x, way.z))
		var rolled := gone
		var hop := 1.6 if i == 0 else 0.0
		t.tween_method(func(u: float) -> void:
			mi.position = a.lerp(c, u) + Vector3(0, hop * 4.0 * u * (1.0 - u), 0)
			mi.basis = Basis(Vector3.UP, lerpf(turn_from, turn_to, minf(u * 2.0, 1.0))) * Basis(Vector3.RIGHT, rolled + way.length() * u / size) * Basis.from_scale(Vector3.ONE * size), 0.0, 1.0, float(path[i][1]))
		gone += way.length() / size
		head = turn_to
		last = c
	t.tween_property(mi, "scale", Vector3.ONE * size * 0.05, 0.16)
	t.tween_callback(mi.queue_free)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var host := cast.get_parent()
	var over := func() -> Vector3: return v.bone_at("head") + Vector3(0, v.height * 0.4, 0)
	_story(cast)
	match cast.key:
		"trial_guardian:star":
			# It draws the figure in the air first.
			BossProps.follow(cast, _prop("star"), over, {"size": v.height * 0.17, "tilt": PI * 0.5, "rise": cast.windup * 0.6, "mat": BossProps.glow()})
		"trial_guardian:dial":
			BossProps.pop(host, _prop("dial"), cast.mob.global_position, {"size": 8.6, "flat": true, "rise": 0.4, "hold": cast.windup + 1.7, "world": true, "mat": BossProps.glow()})
			var hand := BossProps.put(host, _prop("hand"), cast.mob.global_position, {"world": true, "mat": BossProps.glow()})
			var facing := atan2(v.global_basis.z.x, v.global_basis.z.z)
			hand.rotation.y = facing - PI * 0.75
			hand.scale = Vector3(1, 1, 0.02)
			var t := hand.create_tween()
			t.tween_interval(cast.windup * 0.55)
			t.tween_property(hand, "scale", Vector3.ONE, cast.windup * 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_property(hand, "rotation:y", facing + PI * 0.75, 1.32)
			t.tween_property(hand, "scale", Vector3(0.05, 1, 1), 0.2)
			t.tween_callback(hand.queue_free)
		"trial_guardian:ult":
			# The sun and the moon grow over its upper hands, then come down as wheels.
			for s in 2:
				var palm: String = ["sway_arm_l", "sway_arm_r"][s]
				var wheel := _prop("sun") if s == 0 else _prop("moon")
				var where := func() -> Vector3: return v.bone_at(palm, Vector3(0.17 * (1.0 if palm.ends_with("l") else -1.0), 0.24, 0))
				var held := BossProps.follow(cast, wheel, where, {"size": v.height * 0.15, "yaw": PI * 0.5, "rise": cast.windup * 0.6})
				var path: Array = []
				for i in range(s, cast.shots.size() - 1, 2):
					path.append([cast.shots[i].pos, 0.42 if path.is_empty() else float(cast.shots[i].at) - float(cast.shots[i - 2].at)])
				if path.is_empty():
					continue
				var last: Dictionary = cast.shots.back()
				path.append([last.pos, float(last.at) - float(cast.shots[cast.shots.size() - 2].at)])
				var t := host.create_tween()
				t.tween_interval(cast.windup - 0.42)
				t.tween_callback(func() -> void:
					if is_instance_valid(held):
						held.hide()
					_roll(host, wheel, where.call(), path, 1.7))
		_:
			BossProps.follow(cast, _prop("star"), over, {"size": v.height * 0.13, "tilt": PI * 0.5, "rise": cast.windup * 0.6, "mat": BossProps.glow()})


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	var at := cast.mob.global_position
	match cast.key:
		"trial_guardian:star":
			BossProps.pop(parent, _prop("slabs"), at + v.global_basis.z.normalized() * v.height * 0.22, {"size": 1.5, "hold": 0.8, "rise": 0.1})
		"story_nova":
			var ring: Array = []
			for i in 11:
				var a := TAU * float(i) / 11.0
				ring.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * 0.8), Vector3(cos(a), 0, sin(a)) * StoryBoss.NOVA_RADIUS * 0.86))
			BossProps.crowd(parent, _prop("blade"), at, ring, 0.12, {"hold": 0.45, "rise": 0.12})
		"story_lance":
			var way: Vector3 = cast.shots[0].dir
			BossProps.throw(parent, _prop("bolt"), at + way * 2.0 + Vector3(0, 1.4, 0), at + way * StoryBoss.LANCE_LENGTH + Vector3(0, 1.0, 0), 0.24, 0.0, {"size": 1.7, "point": true})
		"story_rain":
			for shot: Dictionary in cast.shots:
				BossProps.pop(parent, _prop("column"), shot.pos, {"size": 1.2, "hold": 0.4, "rise": 0.12})
		"story_veil":
			BossProps.pop(parent, _prop("star"), at, {"size": StoryBoss.VEIL_RADIUS, "flat": true, "hold": 0.5, "spin": 0.2, "mat": BossProps.glow()})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"trial_guardian:star":
			BossProps.pop(parent, _prop("column"), pos, {"size": r * 0.62, "yaw": yaw if i == 0 else 0.0, "hold": [0.12, 0.8, 0.3][(i + 2) / 3], "rise": 0.1, "sink": 0.22})
			if i == 0:
				# The rest of the figure is drawn for whoever can read it.
				BossProps.pop(parent, _prop("star"), pos, {"size": 3.5, "yaw": yaw, "flat": true, "hold": 1.2, "mat": BossProps.glow()})
			else:
				BossProps.pop(parent, _prop("slabs"), pos, {"size": r * 0.85, "hold": 0.2, "rise": 0.1})
		"trial_guardian:dial":
			if r < 3.0:
				BossProps.pop(parent, _prop("blade"), pos, {"size": r * 0.66, "yaw": yaw, "hold": 0.45, "rise": 0.1, "sink": 0.25})
				BossProps.pop(parent, _prop("slabs"), pos, {"size": r * 0.9, "hold": 0.22, "rise": 0.1})
			else:
				BossProps.pop(parent, _prop("slabs"), pos, {"size": r * 0.95, "hold": 0.6, "rise": 0.1})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), GOLD, r)
		"trial_guardian:ult":
			if r < 2.5:
				BossProps.pop(parent, _prop("slabs"), pos, {"size": r * 0.92, "yaw": yaw, "hold": 0.3, "rise": 0.1})
			else:
				# The two wheels meet: noon and midnight at once.
				BossProps.pop(parent, _prop("slabs"), pos, {"size": r * 1.0, "hold": 0.6, "rise": 0.08})
				BossProps.pop(parent, _prop("star"), pos, {"size": r * 1.1, "flat": true, "hold": 0.6, "spin": 0.25, "mat": BossProps.glow()})
				VfxKit.pillar(parent, pos, GOLD, 11.0, r * 0.8, 0.5, MOON)
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), Color("9ad0ff"), r * 1.3)
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _prop("slabs"), at * Vector3(1, 0, 1), {"size": 0.95, "hold": 0.12, "rise": 0.08, "sink": 0.25})


## The figure it stands on lights up, a column at every point of it.
func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var far := mob.body_radius() + 3.0 + 0.6 * float(phase)
	var turned := (mob.visual as Node3D).rotation.y
	BossProps.pop(parent, _prop("star"), mob.global_position, {"size": far, "yaw": turned, "flat": true, "rise": 0.4, "hold": 1.0, "mat": BossProps.glow()})
	var places: Array = []
	for i in 6:
		var a := TAU * float(i) / 6.0 + turned
		places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (0.7 + 0.15 * float(phase))), Vector3(sin(a), 0, cos(a)) * far))
	BossProps.crowd(parent, _prop("column"), mob.global_position, places, 0.45, {"hold": 0.7, "rise": 0.14})
