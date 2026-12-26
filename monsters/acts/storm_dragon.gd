extends BossActs
## มังกรสายฟ้าคำราม, the dragon that roars thunder: lightning that has put on a body. It never
## eases into anything: it holds a pose, trembling with the charge, and the next instant is in
## another one. It hurls bolts like javelins, one hand then the other; its wings meet and the
## sky cracks.
##   chain_lightning  four javelins of lightning, right, left, right, left, down the way you run
##   thunder_cage     wings wide open, a clap: six bolts stand up round you; then it points at
##                    the sky and brings the seventh down in the middle
##   storm_dragon:ult "อสุนีบาตเก้าชั้นฟ้า": it climbs out of a thunderhead, and three
##                    claps send nine bolts running over the ground: left, right, down the middle

const BOLT := Color("ffe14a")
const BOLT_LOW := Color("ff9a1e")
const HOT := Color("fffbd0")
const SPARK := Color("8af4ff")
const SPARK_LOW := Color("2f8cf0")
const NAVY := Color("2b2f96")
const CLOUD := Color("c4c6f4")
const CLOUD_LOW := Color("4e4a9e")

const POSES := {
	# The charge: everything drawn in, shaking.
	"coil": {"arms": Vector3(-50, -40, -10), "legs": Vector3(-46, 0, 8), "wings": Vector3(0, 46, 24), "wings2": Vector3(0, 30, -20), "neck": Vector3(26, 0, 0), "head": Vector3(-6, 0, 0), "tails": Vector3(8, 0, 6), "up": -0.05, "squash": 0.86, "shake": 1.0, "eyes": 0.6, "flap": 0.1},
	# The javelins: the whole body is the arm that throws.
	"cock_r": {"arm_r": Vector3(-150, 0, -56), "arm_l": Vector3(-64, 24, 14), "leg_r": Vector3(24, 0, -6), "leg_l": Vector3(-34, 0, 6), "wing_r": Vector3(0, 40, -36), "wing2_r": Vector3(0, 20, -14), "wing_l": Vector3(0, -24, 30), "wing2_l": Vector3(0, 0, 18), "neck": Vector3(-6, 16, 0), "head": Vector3(8, 30, 0), "yaw": -46.0, "roll": -10.0, "pitch": -10.0, "fwd": -0.06, "shake": 0.9, "flap": 0.0},
	"hurl_r": {"arm_r": Vector3(-34, 40, 14), "arm_l": Vector3(44, 0, 30), "leg_r": Vector3(-30, 0, -6), "leg_l": Vector3(34, 0, 6), "wing_r": Vector3(0, -44, -20), "wing2_r": Vector3(0, -20, -10), "wing_l": Vector3(0, 46, 34), "wing2_l": Vector3(0, 10, 10), "neck": Vector3(22, -10, 0), "head": Vector3(-26, -26, 0), "jaw": Vector3(36, 0, 0), "yaw": 40.0, "roll": 10.0, "pitch": 22.0, "fwd": 0.12, "flap": 0.0},
	"cock_l": {"arm_l": Vector3(-150, 0, 56), "arm_r": Vector3(-64, -24, -14), "leg_l": Vector3(24, 0, 6), "leg_r": Vector3(-34, 0, -6), "wing_l": Vector3(0, -40, 36), "wing2_l": Vector3(0, -20, 14), "wing_r": Vector3(0, 24, -30), "wing2_r": Vector3(0, 0, -18), "neck": Vector3(-6, -16, 0), "head": Vector3(8, -30, 0), "yaw": 46.0, "roll": 10.0, "pitch": -10.0, "fwd": -0.06, "shake": 0.9, "flap": 0.0},
	"hurl_l": {"arm_l": Vector3(-34, -40, -14), "arm_r": Vector3(44, 0, -30), "leg_l": Vector3(-30, 0, 6), "leg_r": Vector3(34, 0, -6), "wing_l": Vector3(0, -44, 20), "wing2_l": Vector3(0, -20, 10), "wing_r": Vector3(0, -46, -34), "wing2_r": Vector3(0, -10, -10), "neck": Vector3(22, 10, 0), "head": Vector3(-26, 26, 0), "jaw": Vector3(36, 0, 0), "yaw": -40.0, "roll": -10.0, "pitch": 22.0, "fwd": 0.12, "flap": 0.0},
	# The clap.
	"spread": {"arms": Vector3(-20, 0, 80), "legs": Vector3(10, 0, 20), "wings": Vector3(0, 40, 26), "wings2": Vector3(0, 16, 26), "neck": Vector3(-6, 0, 0), "head": Vector3(4, 0, 0), "jaw": Vector3(20, 0, 0), "tails": Vector3(-6, 0, 0), "pitch": -10.0, "up": 0.08, "squash": 1.08, "shake": 1.0, "eyes": 1.2, "flap": 0.0},
	"clap": {"arms": Vector3(-60, -50, -10), "legs": Vector3(-36, 0, 4), "wings": Vector3(0, -84, -6), "wings2": Vector3(0, -30, 0), "neck": Vector3(20, 0, 0), "head": Vector3(-24, 0, 0), "jaw": Vector3(50, 0, 0), "pitch": 16.0, "fwd": 0.08, "squash": 0.92, "flap": 0.0},
	"point": {"arm_r": Vector3(-168, 0, 6), "arm_l": Vector3(30, 0, 36), "legs": Vector3(8, 0, 8), "wings": Vector3(0, 30, 40), "wings2": Vector3(0, 10, 20), "neck": Vector3(-14, 0, 0), "head": Vector3(-16, 0, 0), "jaw": Vector3(30, 0, 0), "up": 0.12, "roll": 6.0, "squash": 1.1, "shake": 1.0, "flap": 0.0},
	"smite": {"arm_r": Vector3(-10, 20, 10), "arm_l": Vector3(50, 0, 40), "legs": Vector3(-40, 0, 12), "wings": Vector3(0, 20, -50), "wings2": Vector3(0, 0, -30), "neck": Vector3(26, 0, 0), "head": Vector3(-30, 0, 0), "jaw": Vector3(48, 0, 0), "up": -0.08, "pitch": 20.0, "fwd": 0.1, "squash": 0.86, "flap": 0.0},
	# Up into its own weather, and the claps thrown from there.
	"climb": {"arms": Vector3(-130, 0, 40), "legs": Vector3(20, 0, 6), "wings": Vector3(0, 10, 56), "wings2": Vector3(0, 0, 30), "neck": Vector3(-8, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(40, 0, 0), "tails": Vector3(-14, 0, 0), "up": 0.34, "pitch": -6.0, "squash": 1.12, "shake": 1.0, "eyes": 1.3, "flap": 0.2},
	"clap_l": {"arms": Vector3(-70, -40, -10), "legs": Vector3(-36, 0, 6), "wings": Vector3(0, -82, 0), "wings2": Vector3(0, -30, 0), "neck": Vector3(20, 0, 0), "head": Vector3(-22, 0, 0), "jaw": Vector3(52, 0, 0), "up": 0.24, "yaw": 34.0, "pitch": 20.0, "roll": 8.0, "fwd": 0.08, "flap": 0.0},
	"clap_r": {"arms": Vector3(-70, -40, -10), "legs": Vector3(-36, 0, 6), "wings": Vector3(0, -82, 0), "wings2": Vector3(0, -30, 0), "neck": Vector3(20, 0, 0), "head": Vector3(-22, 0, 0), "jaw": Vector3(52, 0, 0), "up": 0.24, "yaw": -34.0, "pitch": 20.0, "roll": -8.0, "fwd": 0.08, "flap": 0.0},
	"open": {"arms": Vector3(-60, 0, 70), "legs": Vector3(10, 0, 16), "wings": Vector3(0, 36, 40), "wings2": Vector3(0, 10, 24), "neck": Vector3(-8, 0, 0), "head": Vector3(0, 0, 0), "jaw": Vector3(24, 0, 0), "up": 0.36, "pitch": -8.0, "shake": 1.0, "eyes": 1.3, "flap": 0.0},
	"crash": {"arms": Vector3(-20, 0, 40), "legs": Vector3(-44, 0, 16), "wings": Vector3(0, 10, -44), "wings2": Vector3(0, 0, -34), "neck": Vector3(26, 0, 0), "head": Vector3(-34, 0, 0), "jaw": Vector3(58, 0, 0), "up": -0.1, "pitch": 18.0, "fwd": 0.12, "squash": 0.82, "eyes": 1.3, "flap": 0.0},
	# The roar, thrown at the sky and shaken to both sides.
	"howl": {"arms": Vector3(-30, 0, 76), "legs": Vector3(6, 0, 18), "wings": Vector3(0, 10, 46), "wings2": Vector3(0, 0, 26), "neck": Vector3(-14, 0, 0), "head": Vector3(-22, 0, 0), "jaw": Vector3(60, 0, 0), "up": 0.1, "squash": 1.12, "shake": 1.0, "eyes": 1.3, "flap": 0.0},
	"rage_l": {"arms": Vector3(-30, 0, 66), "legs": Vector3(-10, 0, 18), "wings": Vector3(0, 20, 20), "wings2": Vector3(0, 0, 20), "neck": Vector3(10, 26, 0), "head": Vector3(-24, 20, 10), "jaw": Vector3(56, 0, 0), "yaw": 22.0, "pitch": 10.0, "shake": 1.0, "eyes": 1.3, "flap": 0.0},
	"rage_r": {"arms": Vector3(-30, 0, 66), "legs": Vector3(-10, 0, 18), "wings": Vector3(0, 20, 20), "wings2": Vector3(0, 0, 20), "neck": Vector3(10, -26, 0), "head": Vector3(-24, -20, -10), "jaw": Vector3(56, 0, 0), "yaw": -22.0, "pitch": 10.0, "shake": 1.0, "eyes": 1.3, "flap": 0.0},
	# The plain blows: horns down like a bolt, and a rake that goes the other way.
	"butt_in": {"arms": Vector3(20, 0, 24), "legs": Vector3(20, 0, 6), "wings": Vector3(0, 30, 40), "neck": Vector3(-20, 0, 0), "head": Vector3(14, 0, 0), "pitch": -12.0, "fwd": -0.12, "shake": 0.7, "flap": 0.0},
	"butt": {"arms": Vector3(50, 0, 24), "legs": Vector3(40, 0, 6), "wings": Vector3(0, 60, 10), "wings2": Vector3(0, 30, 0), "neck": Vector3(34, 0, 0), "head": Vector3(30, 0, 0), "pitch": 34.0, "fwd": 0.26, "up": 0.02, "flap": 0.0},
	# At rest: a flea of a spark behind its ear, and a spark it snaps at.
	"itch": {"leg_l": Vector3(-96, 0, 34), "neck": Vector3(16, 16, 18), "head": Vector3(10, 10, 26), "roll": 12.0, "arm_l": Vector3(10, 0, 20), "eyes": 0.25, "ear_l": Vector3(0, 0, -20)},
	"itch2": {"leg_l": Vector3(-126, 0, 30), "neck": Vector3(18, 16, 22), "head": Vector3(12, 10, 30), "roll": 13.0, "arm_l": Vector3(10, 0, 20), "eyes": 0.1, "ear_l": Vector3(0, 0, 24)},
	"spy": {"neck": Vector3(-10, 34, 0), "head": Vector3(-20, 26, 14), "ears": Vector3(0, 0, 26), "yaw": 10.0, "eyes": 1.3, "arms": Vector3(-20, 0, 6)},
	"snap": {"neck": Vector3(16, 44, 0), "head": Vector3(6, 26, 0), "jaw": Vector3(-6, 0, 0), "yaw": 22.0, "fwd": 0.05, "eyes": 0.3, "arms": Vector3(-20, 0, 6)},
	# The fall: its own lightning goes through it, stiff as a board, over on its back.
	"jolt": {"arms": Vector3(-60, 0, 90), "legs": Vector3(-20, 0, 50), "wings": Vector3(0, 0, 60), "wings2": Vector3(0, 0, 40), "neck": Vector3(-20, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(56, 0, 0), "tails": Vector3(-20, 0, 0), "up": 0.1, "shake": 1.0, "eyes": 1.35, "flap": 0.0},
	"jolt2": {"arms": Vector3(-20, 0, 60), "legs": Vector3(-60, 0, 30), "wings": Vector3(0, 0, -30), "wings2": Vector3(0, 0, -20), "neck": Vector3(20, 0, 10), "head": Vector3(10, 0, 20), "jaw": Vector3(40, 0, 0), "up": 0.02, "squash": 0.86, "shake": 1.0, "eyes": 1.35, "flap": 0.0},
	"stiff": {"arms": Vector3(-90, 0, 14), "legs": Vector3(-80, 0, 10), "wings": Vector3(0, 0, 6), "wings2": Vector3(0, 0, 10), "neck": Vector3(-10, 0, 0), "head": Vector3(-16, 0, 14), "jaw": Vector3(30, 0, 0), "pitch": -86.0, "up": 0.06, "fwd": 0.2, "eyes": 0.08, "flap": 0.0},
}

const ACTS := {
	"chain_lightning": {"windup": [["coil", 0.42, OUT], ["cock_r", 0.1, OUT], ["cock_r", 0.48]], "release": [["hurl_r", 0.05, IN], ["hurl_r", 0.08], ["cock_l", 0.05, OUT], ["cock_l", 0.06], ["hurl_l", 0.05, IN], ["hurl_l", 0.1], ["cock_r", 0.05, OUT], ["cock_r", 0.09], ["hurl_r", 0.05, IN], ["hurl_r", 0.12], ["cock_l", 0.05, OUT], ["cock_l", 0.1], ["hurl_l", 0.05, IN], ["hurl_l", 0.4], ["rest", 0.35]]},
	"thunder_cage": {"windup": [["coil", 0.4, OUT], ["spread", 0.1, OUT], ["spread", 0.5]], "release": [["clap", 0.06, IN], ["clap", 0.24], ["point", 0.07, OUT], ["point", 0.38], ["smite", 0.05, IN], ["smite", 0.45], ["rest", 0.35]]},
	"storm_dragon:ult": {"windup": [["coil", 0.42, OUT], ["climb", 0.14, OUT], ["climb", 0.44]], "release": [["clap_l", 0.05, IN], ["clap_l", 0.24], ["open", 0.07, OUT], ["open", 0.29], ["clap_r", 0.05, IN], ["clap_r", 0.24], ["open", 0.07, OUT], ["open", 0.29], ["crash", 0.07, IN], ["crash", 0.5], ["rest", 0.4]]},
	"attack": [
		{"windup": [["butt_in", 0.3, OUT], ["butt_in", 0.7]], "release": [["butt", 0.06, IN], ["butt", 0.18], ["rest", 0.3]]},
		{"windup": [["cock_l", 0.3, OUT], ["cock_l", 0.7]], "release": [["hurl_l", 0.05, IN], ["hurl_l", 0.18], ["rest", 0.3]]},
	],
	"roar": {"play": [["coil", 0.12, OUT], ["coil", 0.32], ["howl", 0.07, OUT], ["howl", 0.4], ["rage_l", 0.06, OUT], ["rage_l", 0.16], ["rage_r", 0.06, OUT], ["rage_r", 0.2], ["rest", 0.3]]},
	"fidget": [
		{"play": [["itch", 0.3], ["itch2", 0.07], ["itch", 0.07], ["itch2", 0.07], ["itch", 0.07], ["itch2", 0.07], ["itch", 0.07], ["itch2", 0.07], ["itch", 0.16], ["rest", 0.3]]},
		{"play": [["spy", 0.12, OUT], ["spy", 0.6], ["snap", 0.06, IN], ["snap", 0.35], ["rest", 0.3]]},
	],
	"die": {"play": [["jolt", 0.05, OUT], ["jolt", 0.17], ["jolt2", 0.05, OUT], ["jolt2", 0.13], ["jolt", 0.05, OUT], ["jolt", 0.2], ["stiff", 0.3, IN], ["stiff", 0.3]]},
	"rear": {"windup": [["coil", 0.4, OUT], ["cock_r", 0.12, OUT], ["cock_r", 0.48]], "release": [["hurl_r", 0.05, IN], ["hurl_r", 0.4], ["rest", 0.35]]},
	"crouch": {"windup": [["coil", 0.3, OUT], ["coil", 0.7]], "release": [["crash", 0.06, OUT], ["crash", 0.4], ["rest", 0.35]]},
	"raise": {"windup": [["coil", 0.4, OUT], ["point", 0.12, OUT], ["point", 0.48]], "release": [["smite", 0.05, IN], ["smite", 0.35], ["rest", 0.35]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"storm_dragon:ult": {"th": "อสุนีบาตเก้าชั้นฟ้า", "style": "bolt", "slow": 0.0}}


## Three bolts of three: a fork on its left, one on its right, then through the hero.
func plan(_key: String, o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for wave in 2:
		var way := f.rotated(Vector3.UP, 0.66 if wave == 0 else -0.66)
		for j in 3:
			out.append(BossAttack._shot(o + way * (3.8 + 3.5 * float(j)), 1.9, 1.4 + 0.7 * float(wave) + 0.09 * float(j), 1.3, wave))
	for j in 3:
		out.append(BossAttack._shot(h + f * 4.4 * float(j), 2.5 if j == 0 else 2.0, 2.85 + 0.09 * float(j), 1.5, 2))
	return out


## Never quite still: it twitches from one bearing to the next, and darts when it runs.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var t := float(Time.get_ticks_msec()) * 0.001 + float(v.get_instance_id() % 97)
	var step := floorf(t * 1.4)
	var k := clampf((t * 1.4 - step) * 9.0, 0.0, 1.0)
	var way := lerpf(sin((step - 1.0) * 12.9898), sin(step * 12.9898), k)
	var tick_ := maxf(0.0, 1.0 - (t * 1.4 - step) * 5.0)
	out["neck"] = Vector3(-0.06, way * 0.24, 0)
	out["head"] = Vector3(-0.08 * walk, way * 0.2, way * 0.12)
	out["ear_l"] = Vector3(0, 0, 0.5 * tick_)
	out["ear_r"] = Vector3(0, 0, -0.5 * tick_)
	out["shake"] = 0.35 * tick_
	out["pitch"] = 0.12 * walk + 0.16 * run
	out["roll"] = signf(sin(beat)) * 0.07 * walk
	out["arm_l"] = Vector3(0.7, 0, 0.2) * walk
	out["arm_r"] = Vector3(0.7, 0, -0.2) * walk


## A flash as children draw it, between two points, the elbows to [param side].
static func _zig(b: BossProps.Build, from: Vector3, to: Vector3, side: Vector3, r0: float, r1: float, c0: Color, c1: Color, sides := 4) -> void:
	b.limb([from, from.lerp(to, 0.36) + side, from.lerp(to, 0.3) - side * 0.5, from.lerp(to, 0.7) + side * 0.8, from.lerp(to, 0.63) - side * 0.5, to], r0, r1, c0, c1, sides)


## Its props, sculpted once.
static func _prop(what: String) -> ArrayMesh:
	return BossProps.mesh("storm_dragon_" + what, func(b: BossProps.Build) -> void:
		match what:
			# A javelin of lightning, 2 m, its point at +Z.
			"javelin":
				_zig(b, Vector3(0, 0, 0.05), Vector3(0, 0, 1.2), Vector3(0.13, 0, 0), 0.12, 0.0, HOT, BOLT)
				_zig(b, Vector3(0, 0, 0.1), Vector3(0, 0, -1.0), Vector3(0.12, 0, 0), 0.12, 0.0, HOT, BOLT_LOW)
				for side: float in [-1.0, 1.0]:
					b.limb([Vector3(side * 0.06, 0, 0.3), Vector3(side * 0.3, 0, -0.1), Vector3(side * 0.2, 0, -0.16), Vector3(side * 0.42, 0, -0.6)], 0.06, 0.0, SPARK, SPARK_LOW, 4)
			# Lightning run aground: arcs hopping out over the ground to 1 m, and a thorn in the middle.
			"burst":
				for i in 8:
					var a := TAU * float(i) / 8.0
					var way := Vector3(cos(a), 0, sin(a))
					var side := way.cross(Vector3.UP) * 0.13
					var far := 1.0 if i % 2 == 0 else 0.72
					b.limb([way * 0.08 + Vector3(0, 0.1, 0), way * 0.4 * far + side + Vector3(0, 0.26, 0), way * 0.36 * far - side * 0.6 + Vector3(0, 0.1, 0), way * 0.74 * far + side * 0.7 + Vector3(0, 0.16, 0), way * far + Vector3(0, 0.03, 0)], 0.08, 0.01, HOT if i % 2 == 0 else SPARK, BOLT_LOW if i % 2 == 0 else SPARK_LOW, 4)
				for i in 4:
					var a := TAU * (float(i) + 0.5) / 4.0
					b.limb([Vector3.ZERO, Vector3(cos(a) * 0.2, 0.34, sin(a) * 0.2), Vector3(cos(a) * 0.1, 0.4, sin(a) * 0.1), Vector3(cos(a) * 0.4, 0.86, sin(a) * 0.4)], 0.08, 0.0, HOT, BOLT, 4)
			# A bolt standing from the ground (y 0) to y 1, forked; 1 m wide by its forks.
			"bolt":
				b.limb([Vector3(0, 0, 0), Vector3(0.2, 0.15, 0), Vector3(-0.08, 0.18, 0.02), Vector3(0.2, 0.36, 0.08), Vector3(-0.16, 0.39, 0), Vector3(0.1, 0.6, -0.08), Vector3(-0.2, 0.63, 0), Vector3(0.08, 0.84, 0.04), Vector3(-0.1, 0.86, 0), Vector3(0.02, 1.0, 0)], 0.075, 0.05, HOT, BOLT, 4)
				b.limb([Vector3(-0.16, 0.39, 0), Vector3(-0.36, 0.31, 0.08), Vector3(-0.3, 0.29, 0.08), Vector3(-0.56, 0.17, 0.16)], 0.05, 0.0, BOLT, BOLT_LOW, 4)
				b.limb([Vector3(0.1, 0.6, -0.08), Vector3(0.34, 0.52, -0.12), Vector3(0.26, 0.5, -0.12), Vector3(0.52, 0.36, -0.2)], 0.05, 0.0, BOLT, BOLT_LOW, 4)
				# Its cold shadow, winding round it.
				b.limb([Vector3(0.05, 0, 0.08), Vector3(-0.2, 0.22, 0.1), Vector3(0.12, 0.27, -0.06), Vector3(-0.12, 0.5, 0.12), Vector3(0.22, 0.54, 0), Vector3(-0.06, 0.78, -0.1), Vector3(0.14, 0.82, 0.05), Vector3(0, 1.0, 0)], 0.04, 0.02, SPARK, SPARK_LOW, 3)
			# A flash that runs along the ground from z 0 to z 1.
			"runner":
				_zig(b, Vector3(0, 0.12, 0), Vector3(0, 0.12, 1), Vector3(0.3, 0, 0), 0.14, 0.08, BOLT, HOT)
				_zig(b, Vector3(0.1, 0.08, 0.1), Vector3(-0.2, 0.08, 0.95), Vector3(-0.34, 0, 0), 0.07, 0.02, SPARK, SPARK_LOW)
			# A thunderhead: a ring of cloud, 1 m to its middle, bolts hanging out of its belly.
			"cloud":
				for i in 9:
					var a := TAU * float(i) / 9.0
					var big := 0.3 + 0.09 * sin(float(i) * 2.4)
					b.ball(Vector3(cos(a), 0.08 * sin(float(i) * 1.7), sin(a)) * Vector3(0.95, 1, 0.95), Vector3(big * 1.15, big * 0.8, big * 1.15), CLOUD_LOW, CLOUD, 7, 4)
					if i % 3 == 0:
						b.limb([Vector3(cos(a), -0.1, sin(a)) * 0.95, Vector3(cos(a), -0.36, sin(a)) * 0.86, Vector3(cos(a), -0.3, sin(a)) * 1.02, Vector3(cos(a), -0.72, sin(a)) * 0.92], 0.06, 0.0, BOLT, HOT, 4)
	)


static func _hand(v: ToonMonsterVisual, side: String) -> Vector3:
	return v.bone_at("arm_" + side, Vector3(0.05 if side == "l" else -0.05, -0.08, 0.1))


## A bolt thrown from a hand, at its mark after [param secs].
static func _hurl(parent: Node3D, v: ToonMonsterVisual, side: String, to: Vector3, secs: float) -> void:
	BossProps.throw(parent, _prop("javelin"), _hand(v, side), to + Vector3(0, 0.5, 0), secs, 0.3, {"size": v.height * 0.3, "point": true, "mat": BossProps.glow()})


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var glow := BossProps.glow()
	match cast.key:
		"chain_lightning":
			# The first javelin, beside its shoulder, aimed down at the mark.
			BossProps.follow(cast, _prop("javelin"), func() -> Vector3: return v.bone_at("arm_r") + v.global_basis * Vector3(-0.36, 0.16, 0.12) * v.height, {"size": v.height * 0.4, "yaw": v.global_basis.get_euler().y + 0.25, "tilt": 0.95, "rise": cast.windup * 0.6, "mat": glow})
			# The others leave its hands one by one, each to strike on its moment.
			var host := cast.get_parent()
			var parent := cast.mob.get_parent() as Node3D
			for i in range(1, cast.shots.size()):
				var shot: Dictionary = cast.shots[i]
				var t := host.create_tween()
				t.tween_interval(maxf(float(shot.at) - 0.1, 0.01))
				t.tween_callback(func() -> void: _hurl(parent, v, "l" if i % 2 == 1 else "r", shot.pos, 0.1))
		"thunder_cage":
			# A knot of sparks in each wing, waiting to meet.
			for side: String in ["wing2_l", "wing2_r"]:
				BossProps.follow(cast, _prop("burst"), func() -> Vector3: return v.bone_at(side), {"size": v.height * 0.17, "rise": cast.windup * 0.8, "spin": 3.0, "mat": glow})
		"storm_dragon:ult":
			BossProps.follow(cast, _prop("cloud"), func() -> Vector3: return v.global_position + Vector3(0, v.height * 0.4, 0), {"size": Vector3(1, 0.85, 1) * v.height * 0.42, "rise": cast.windup * 0.75, "spin": 0.5, "mat": glow})


func tick(cast: BossCast, _charge: float, held: bool) -> void:
	if held and Engine.get_process_frames() % 7 == 0:
		# It leaks: an arc between the horns and a wing.
		var v := cast.mob.visual as ToonMonsterVisual
		VfxArt.painted_lightning(cast.mob.get_parent() as Node3D, v.bone_at("head", Vector3(0, 0.16, 0)), v.bone_at("wing2_l" if Engine.get_process_frames() % 2 == 0 else "wing2_r"), BOLT)


func release(cast: BossCast) -> bool:
	# What it held goes with the blow.
	for held in cast.get_children():
		if held is MeshInstance3D:
			held.create_tween().tween_property(held, "scale", Vector3.ONE * 0.01, 0.45 if cast.key == "storm_dragon:ult" else 0.04)
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	if cast.key == "chain_lightning":
		if not cast.shots.is_empty():
			_hurl(parent, v, "r", cast.shots[0].pos, 0.05)
	else:
		VfxKit.impact_ring(parent, v.bone_at("body", Vector3(0, 0.2, 0.24)), BOLT, v.height * 0.5, 0.35)
		VfxKit.shockwave(parent, cast.mob.global_position + Vector3(0, 0.1, 0), SPARK, 4.0)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var glow := BossProps.glow()
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var way := out.normalized() if out.length() > 0.1 else Vector3.BACK
	match key:
		"chain_lightning":
			# The javelin stands in the ground a moment, and the ground is alive round it.
			BossProps.pop(parent, _prop("javelin"), pos + Vector3(0, r * 0.8, 0), {"size": r * 0.85, "tilt": 1.2, "yaw": atan2(way.x, way.z), "rise": 0.03, "hold": 0.3, "sink": 0.14, "mat": glow})
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), SPARK, r)
		"thunder_cage":
			if i < 6:
				BossProps.pop(parent, _prop("bolt"), pos, {"size": Vector3(1.6, 4.4, 1.6), "yaw": float(i) * 1.1, "rise": 0.05, "hold": 0.72, "sink": 0.12, "mat": glow, "must": true})
				BossProps.pop(parent, _prop("burst"), pos, {"size": r, "yaw": float(i), "rise": 0.05, "hold": 0.72, "sink": 0.12, "mat": glow})
				return true
			_sky(parent, pos, 2.6)
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), BOLT, r)
		"storm_dragon:ult":
			# It runs over the ground from its feet, circle to circle, and leaps at each.
			var step := 3.5 if i % 3 > 0 else minf(out.length(), 7.0)
			if i > 6:
				step = 4.4
			BossProps.pop(parent, _prop("runner"), pos - way * step, {"size": Vector3(1.5, 1.2, step), "yaw": atan2(way.x, way.z), "rise": 0.04, "hold": 0.3, "sink": 0.12, "mat": glow})
			if i == 6:
				_sky(parent, pos, 3.4)
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), BOLT, r)
			else:
				BossProps.pop(parent, _prop("bolt"), pos, {"size": Vector3(1.8, 5.5, 1.8), "yaw": float(i) * 1.7, "rise": 0.04, "hold": 0.16, "sink": 0.12, "mat": glow})
		_:
			return false
	BossProps.pop(parent, _prop("burst"), pos, {"size": r * 1.05, "yaw": float(i) * 0.7, "rise": 0.05, "hold": 0.32, "sink": 0.16, "mat": glow, "must": true})
	return true


## The great bolt, out of the sky.
static func _sky(parent: Node3D, pos: Vector3, wide: float) -> void:
	BossProps.pop(parent, _prop("bolt"), pos, {"size": Vector3(wide, 12.0, wide), "rise": 0.04, "hold": 0.26, "sink": 0.14, "mat": BossProps.glow(), "must": true})


func blow(mob: Mob, at: Vector3) -> void:
	var v := mob.visual as ToonMonsterVisual
	_hurl(mob.get_parent() as Node3D, v, "l", at + Vector3(0, 0.4, 0), 0.12)
	BossProps.pop(mob.get_parent(), _prop("burst"), at * Vector3(1, 0, 1), {"size": 0.9, "delay": 0.12, "rise": 0.05, "hold": 0.12, "sink": 0.14, "mat": BossProps.glow()})


## Bolts stand up in a ring round it, and one comes down on its horns.
func roar(mob: Mob, phase: int) -> void:
	var places: Array = []
	var n := 5 + 2 * phase
	for i in n:
		var a := TAU * (float(i) + 0.5) / float(n)
		var tall := 3.2 + 0.8 * float(phase) + 0.7 * float(i % 2)
		places.append(Transform3D(Basis(Vector3.UP, a * 2.0).scaled(Vector3(1.4, tall, 1.4)), Vector3(cos(a), 0, sin(a)) * (mob.body_radius() + 2.2)))
	var t := mob.create_tween()
	t.tween_interval(0.44)
	t.tween_callback(func() -> void:
		BossProps.crowd(mob.get_parent(), _prop("bolt"), mob.global_position, places, 0.35, {"rise": 0.04, "hold": 0.3, "sink": 0.12, "mat": BossProps.glow()})
		BossProps.pop(mob.get_parent(), _prop("bolt"), mob.top_point() - Vector3(0, 0.6, 0), {"size": Vector3(2.0, 7.0, 2.0), "rise": 0.03, "hold": 0.3, "sink": 0.12, "mat": BossProps.glow()}))
