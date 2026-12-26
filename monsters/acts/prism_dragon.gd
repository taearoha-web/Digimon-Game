extends BossActs
## มังกรแก้วเจ็ดสี, the rare dragon of the sky isle: light that learned to stand still. It is a
## dancer and a jewel, never in a hurry: it bows, it turns on its toes, it opens like a fan. It
## fights with light itself, parted into its seven colours, and with splinters of its own glass.
##   prism_dragon:rays "เจ็ดรังสีหักเห": lifts a lens before its breast and breathes through it:
##                     seven colours in one ray, thrown on from crystal to crystal
##   prism_dragon:ring "วงแก้วหวนคืน": a pirouette flings seven splinters round you, a colour
##                     each; it closes its hands and they come back, through you
##   prism_dragon:ult  "อัญมณีเจ็ดสีแตกฟ้า": folds itself up into a crystal, turns, and shatters
##                     open: seven spires round it, and a rainbow that comes down on you

const SEVEN: Array[Color] = [Color("f2486a"), Color("ff9a3c"), Color("ffd84a"), Color("4fd87e"), Color("35cdf0"), Color("4f7cff"), Color("a95cf4")]
const PEARL := Color("f2f0ff")
const LILAC := Color("7a6ad8")

const POSES := {
	# The lens held to its breast, the long neck drawn back over it.
	"focus": {"arms": Vector3(-34, -44, -8), "legs": Vector3(-20, 0, 4), "wings": Vector3(0, 40, 10), "wings2": Vector3(0, 40, 0), "neck": Vector3(-24, 0, 0), "head": Vector3(40, 0, 0), "tails": Vector3(-10, 0, 0), "up": 0.04, "pitch": -8.0, "eyes": 0.35, "spin": 3.0, "flap": 0.2},
	"breathe": {"arms": Vector3(-34, -36, -6), "legs": Vector3(-20, 0, 4), "wings": Vector3(0, 46, 24), "wings2": Vector3(0, 36, 14), "neck": Vector3(-34, 0, 0), "head": Vector3(22, 0, 0), "jaw": Vector3(10, 0, 0), "tails": Vector3(-14, 0, 0), "up": 0.08, "pitch": -12.0, "squash": 1.08, "eyes": 0.6, "spin": 6.0, "flap": 0.1},
	"ray": {"arms": Vector3(-30, 0, 60), "legs": Vector3(24, 0, 6), "wings": Vector3(0, 0, 36), "wings2": Vector3(0, 0, 20), "neck": Vector3(24, 0, 0), "head": Vector3(-14, 0, 0), "jaw": Vector3(46, 0, 0), "pitch": 10.0, "fwd": 0.08, "eyes": 1.25, "spin": 4.0, "flap": 0.1},
	"ray_l": {"arm_l": Vector3(-70, 0, 70), "arm_r": Vector3(-10, 0, -30), "legs": Vector3(24, 0, 6), "wing_l": Vector3(0, -10, 50), "wing_r": Vector3(0, -20, -16), "wings2": Vector3(0, 0, 20), "neck": Vector3(20, 20, 0), "head": Vector3(-14, 16, 8), "jaw": Vector3(46, 0, 0), "yaw": 16.0, "roll": 8.0, "pitch": 8.0, "fwd": 0.07, "spin": 4.0, "flap": 0.1},
	"ray_r": {"arm_r": Vector3(-70, 0, -70), "arm_l": Vector3(-10, 0, 30), "legs": Vector3(24, 0, 6), "wing_r": Vector3(0, 10, -50), "wing_l": Vector3(0, 20, 16), "wings2": Vector3(0, 0, 20), "neck": Vector3(20, -20, 0), "head": Vector3(-14, -16, -8), "jaw": Vector3(46, 0, 0), "yaw": -16.0, "roll": -8.0, "pitch": 8.0, "fwd": 0.07, "spin": 4.0, "flap": 0.1},
	# The pirouette.
	"gather": {"arms": Vector3(-50, -60, -14), "legs": Vector3(-14, 0, -4), "wings": Vector3(0, -50, -14), "wings2": Vector3(0, -40, 0), "neck": Vector3(10, 0, 0), "head": Vector3(8, 24, 0), "tails": Vector3(0, 16, 0), "yaw": -50.0, "up": 0.02, "squash": 0.94, "eyes": 0.3, "spin": 8.0, "flap": 0.0},
	"twirl": {"arm_l": Vector3(-150, 0, 20), "arm_r": Vector3(-20, 0, -80), "leg_l": Vector3(30, 0, 10), "leg_r": Vector3(-40, 0, 0), "wings": Vector3(0, 0, 24), "wings2": Vector3(0, 0, 16), "neck": Vector3(-12, 0, 0), "head": Vector3(2, 0, 10), "tails": Vector3(0, -14, 0), "turns": 1.0, "up": 0.16, "squash": 1.1, "spin": 10.0, "flap": 0.0},
	"poised": {"arm_l": Vector3(-150, 0, 20), "arm_r": Vector3(-20, 0, -80), "leg_l": Vector3(30, 0, 10), "leg_r": Vector3(-40, 0, 0), "wings": Vector3(0, 0, 24), "wings2": Vector3(0, 0, 16), "neck": Vector3(-12, 0, 0), "head": Vector3(2, 0, 10), "tails": Vector3(0, -14, 0), "up": 0.16, "squash": 1.1, "spin": 6.0, "flap": 0.0},
	"beckon": {"arms": Vector3(-86, 0, 40), "legs": Vector3(6, 0, 6), "wings": Vector3(0, 30, 44), "wings2": Vector3(0, 10, 20), "neck": Vector3(-16, 0, 0), "head": Vector3(0, 0, 0), "jaw": Vector3(16, 0, 0), "up": 0.1, "pitch": -8.0, "spin": 6.0, "flap": 0.0},
	"recall": {"arms": Vector3(-40, -60, -20), "legs": Vector3(-34, 0, 0), "wings": Vector3(0, -58, -6), "wings2": Vector3(0, -40, 0), "neck": Vector3(26, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(36, 0, 0), "pitch": 12.0, "fwd": 0.05, "squash": 0.9, "spin": 10.0, "flap": 0.0},
	# Folding up into a crystal, and out of it.
	"fold": {"arms": Vector3(-46, -56, -20), "legs": Vector3(-60, 0, -6), "wings": Vector3(0, -70, -16), "wings2": Vector3(0, -60, 0), "neck": Vector3(44, 0, 0), "head": Vector3(50, 0, 0), "tail": Vector3(30, 0, 0), "tail2": Vector3(40, 0, 0), "tail3": Vector3(40, 0, 0), "tail4": Vector3(30, 0, 0), "up": 0.08, "grow": 0.8, "eyes": 0.1, "spin": 5.0, "flap": 0.0},
	"jewel": {"arms": Vector3(-46, -60, -24), "legs": Vector3(-70, 0, -8), "wings": Vector3(0, -76, -20), "wings2": Vector3(0, -70, 0), "neck": Vector3(50, 0, 0), "head": Vector3(56, 0, 0), "tail": Vector3(40, 0, 0), "tail2": Vector3(50, 0, 0), "tail3": Vector3(50, 0, 0), "tail4": Vector3(40, 0, 0), "turns": 1.0, "up": 0.2, "grow": 0.6, "eyes": 0.08, "spin": 10.0, "shake": 0.5, "flap": 0.0},
	"shatter": {"arms": Vector3(-60, 0, 80), "legs": Vector3(16, 0, 20), "wings": Vector3(0, 0, 34), "wings2": Vector3(0, 0, 22), "neck": Vector3(-14, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(50, 0, 0), "tail": Vector3(-20, 0, 0), "tail2": Vector3(-14, 0, 0), "turns": 1.0, "up": 0.2, "grow": 1.12, "eyes": 1.3, "spin": 12.0, "flap": 0.0},
	"fan_out": {"arms": Vector3(-60, 0, 80), "legs": Vector3(16, 0, 20), "wings": Vector3(0, 0, 34), "wings2": Vector3(0, 0, 22), "neck": Vector3(-14, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(50, 0, 0), "tail": Vector3(-20, 0, 0), "tail2": Vector3(-14, 0, 0), "up": 0.2, "grow": 1.12, "eyes": 1.2, "spin": 8.0, "flap": 0.2},
	"bow": {"arm_r": Vector3(-110, 0, -10), "arm_l": Vector3(20, 0, 60), "leg_l": Vector3(30, 0, 6), "leg_r": Vector3(-20, 0, 0), "wings": Vector3(0, 40, 40), "wings2": Vector3(0, 10, 20), "neck": Vector3(34, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(30, 0, 0), "tail": Vector3(-26, 0, 0), "pitch": 24.0, "up": 0.04, "fwd": 0.08, "spin": 5.0, "flap": 0.0},
	# The plain blows: a flick of one wing's glass, and a peck like a swan's.
	"flick_in": {"wing_l": Vector3(0, 60, 40), "wing2_l": Vector3(0, 20, 20), "wing_r": Vector3(0, -20, 10), "arm_l": Vector3(-30, 0, 60), "neck": Vector3(-8, -20, 0), "head": Vector3(6, -14, 8), "yaw": 34.0, "roll": -6.0, "flap": 0.0},
	"flick": {"wing_l": Vector3(0, -80, 10), "wing2_l": Vector3(0, -40, 0), "wing_r": Vector3(0, -40, -20), "arm_l": Vector3(-70, -40, 0), "neck": Vector3(10, 20, 0), "head": Vector3(-8, 20, 0), "jaw": Vector3(16, 0, 0), "yaw": -34.0, "roll": 8.0, "fwd": 0.08, "flap": 0.0},
	"peck_in": {"neck": Vector3(-44, 0, 0), "head": Vector3(46, 0, 0), "wings": Vector3(0, 30, 30), "arms": Vector3(10, 0, 20), "pitch": -8.0, "fwd": -0.05, "eyes": 0.6},
	"peck": {"neck": Vector3(50, 0, 0), "head": Vector3(-30, 0, 0), "jaw": Vector3(44, 0, 0), "wings": Vector3(0, 50, 30), "arms": Vector3(40, 0, 20), "legs": Vector3(30, 0, 0), "pitch": 18.0, "fwd": 0.2},
	# At rest: it admires a wing against the light; it curtsies.
	"admire": {"wing_l": Vector3(0, -46, 26), "wing2_l": Vector3(0, -30, 10), "arm_l": Vector3(-50, 0, 40), "neck": Vector3(-4, 30, 0), "head": Vector3(-6, 28, 12), "roll": -4.0, "eyes": 0.6, "flap": 0.1},
	"admire2": {"wing_l": Vector3(0, -30, 44), "wing2_l": Vector3(0, -10, 24), "arm_l": Vector3(-70, 0, 50), "neck": Vector3(-14, 34, 0), "head": Vector3(-14, 30, -8), "roll": -6.0, "eyes": 0.35, "flap": 0.1},
	"curtsy": {"arms": Vector3(-20, 0, 70), "leg_l": Vector3(34, 0, 0), "leg_r": Vector3(-24, 0, 0), "wings": Vector3(0, 20, -20), "wings2": Vector3(0, 10, 10), "neck": Vector3(38, 0, 0), "head": Vector3(14, 0, 8), "pitch": 12.0, "up": -0.05, "eyes": 0.15, "flap": 0.1},
	# The fall: it rings, cracks, folds, and goes out like a lamp.
	"crack": {"arms": Vector3(-40, 0, 60), "legs": Vector3(10, 0, 14), "wings": Vector3(0, 0, 50), "wings2": Vector3(0, 0, 40), "neck": Vector3(-30, 0, 0), "head": Vector3(-20, 0, 16), "jaw": Vector3(40, 0, 0), "shake": 1.0, "eyes": 1.3, "spin": 0.0, "flap": 0.0},
	"swoon": {"arm_l": Vector3(-130, 0, 20), "arm_r": Vector3(20, 0, -20), "legs": Vector3(20, 0, 0), "wing_l": Vector3(0, 10, 30), "wing_r": Vector3(0, 0, 60), "wings2": Vector3(0, 0, -30), "neck": Vector3(-30, 20, 20), "head": Vector3(-20, 0, 24), "up": -0.02, "roll": -24.0, "yaw": 60.0, "eyes": 0.3, "spin": 0.3, "flap": 0.0},
	"laid": {"arm_l": Vector3(-150, 0, 10), "arm_r": Vector3(-60, 0, 10), "legs": Vector3(20, 0, 0), "wings": Vector3(0, 40, 10), "wings2": Vector3(0, 0, 0), "neck": Vector3(-20, 0, 26), "head": Vector3(-10, 0, 30), "up": 0.02, "roll": -80.0, "yaw": 80.0, "eyes": 0.08, "spin": 0.0, "flap": 0.0},
}

const ACTS := {
	"prism_dragon:rays": {"windup": [["focus", 0.5], ["breathe", 0.5]], "release": [["ray", 0.08, OUT], ["ray", 0.16], ["ray_l", 0.2], ["ray_l", 0.1], ["ray_r", 0.24], ["ray_r", 0.08], ["ray", 0.2], ["ray", 0.3], ["rest", 0.5]]},
	"prism_dragon:ring": {"windup": [["gather", 1.0]], "release": [["twirl", 0.3, OUT], ["poised", 0.001, LINE], ["poised", 0.1], ["beckon", 0.24], ["recall", 0.14, IN], ["recall", 0.4], ["rest", 0.5]]},
	"prism_dragon:ult": {"windup": [["fold", 0.45], ["jewel", 0.55]], "release": [["shatter", 0.1, BACK], ["fan_out", 0.001, LINE], ["fan_out", 0.55], ["bow", 0.24, IN], ["bow", 0.5], ["rest", 0.5]]},
	"attack": [
		{"windup": [["flick_in", 1.0]], "release": [["flick", 0.1, IN], ["flick", 0.14], ["rest", 0.4]]},
		{"windup": [["peck_in", 1.0]], "release": [["peck", 0.08, IN], ["peck", 0.12], ["rest", 0.4]]},
	],
	"roar": {"play": [["fold", 0.4], ["fan_out", 0.2, BACK], ["fan_out", 0.8], ["rest", 0.4]]},
	"fidget": [
		{"play": [["admire", 0.5], ["admire", 0.3], ["admire2", 0.5], ["admire2", 0.4], ["rest", 0.5]]},
		{"play": [["curtsy", 0.5], ["curtsy", 0.5], ["rest", 0.5]]},
	],
	"die": {"play": [["crack", 0.1, OUT], ["crack", 0.24], ["swoon", 0.36], ["laid", 0.3, IN], ["laid", 0.25]]},
	"rear": {"windup": [["focus", 0.4], ["breathe", 0.6]], "release": [["ray", 0.08, OUT], ["ray", 0.35], ["rest", 0.45]]},
	"crouch": {"windup": [["gather", 1.0]], "release": [["twirl", 0.3, OUT], ["poised", 0.001, LINE], ["poised", 0.15], ["rest", 0.45]]},
	"raise": {"windup": [["beckon", 1.0]], "release": [["bow", 0.16, IN], ["bow", 0.35], ["rest", 0.45]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {
		"prism_dragon:rays": {"th": "เจ็ดรังสีหักเห", "style": "glacier", "slow": 0.0, "color": Color("a8ecff")},
		"prism_dragon:ring": {"th": "วงแก้วหวนคืน", "style": "lotus", "slow": 0.0, "color": Color("ffb8ea")},
		"prism_dragon:ult": {"th": "อัญมณีเจ็ดสีแตกฟ้า", "style": "lotus", "slow": 0.0, "color": Color("d9b8ff")},
	}


func kit(_template: Dictionary) -> Array[String]:
	return ["prism_dragon:rays", "prism_dragon:ring", "prism_dragon:ult"]


func plan(key: String, o: Vector3, f: Vector3, h: Vector3, heading: Vector3, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match key:
		"prism_dragon:rays":
			# On the hero, then bent left and right down the way it was going.
			var way := heading.normalized() if heading.length() > 0.5 else f
			var bend := 0.85 * (1.0 if rng.randi() % 2 == 0 else -1.0)
			var at := h
			for i in 4:
				out.append(BossAttack._shot(at, 1.9, 1.1 + 0.3 * float(i), 1.4, i))
				at += way.rotated(Vector3.UP, bend if i % 2 == 0 else -bend) * 3.9
		"prism_dragon:ring":
			for p in BossAttack._ring(h, 5.2, 7, rng.randf() * TAU, []):
				out.append(BossAttack._shot(p, 1.5, 1.3, 1.2, 0))
			out.append(BossAttack._shot(h, 2.4, 2.1, 1.5, 1))
		_:
			for p in BossAttack._ring(o, 5.8, 7, atan2(f.z, f.x) + PI / 7.0, []):
				out.append(BossAttack._shot(p, 2.0, 1.5, 1.3, 0))
			out.append(BossAttack._shot(h, 2.7, 2.45, 1.5, 1))
	return out


## It glides: a slow wave from the neck to the tail, the wings barely asked.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, _beat: float) -> void:
	var t := float(Time.get_ticks_msec()) * 0.001
	var s := sin(t * 1.3)
	out["neck"] = Vector3(-0.14 + 0.05 * s + 0.2 * walk, 0.1 * sin(t * 0.7), 0.06 * s)
	out["head"] = Vector3(0.12 - 0.05 * s - 0.1 * walk, 0, -0.08 * s)
	out["pitch"] = 0.1 * walk + 0.14 * run
	out["roll"] = 0.07 * sin(t * 2.0) * walk
	out["up"] = 0.02 * sin(t * 2.0) * walk
	for side: String in ["l", "r"]:
		var k := 1.0 if side == "l" else -1.0
		out["wing_" + side] = Vector3(0, 0.3 * walk * k, 0.12 * k)
		out["arm_" + side] = Vector3(0.6 * walk, 0, 0.12 * k)
		out["leg_" + side] = Vector3(0.45 * walk + 0.08 * s * k, 0, 0)


## A cut stone from [param foot] to [param tip]: widest at [param belly] of the way.
static func _gem(b: BossProps.Build, foot: Vector3, tip: Vector3, r: float, c: Color, belly := 0.4, sides := 5) -> void:
	var way := (tip - foot).normalized()
	var u := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := u.cross(way)
	var mid := foot.lerp(tip, belly)
	for s in sides:
		var a := TAU * float(s) / float(sides)
		var e := TAU * float(s + 1) / float(sides)
		var p := mid + (u * cos(a) + w * sin(a)) * r
		var q := mid + (u * cos(e) + w * sin(e)) * r
		var tone := c.lightened(0.28) if s % 2 == 0 else c
		b._tri(foot, q, p, c.darkened(0.35), tone, tone)
		b._tri(p, q, tip, tone, tone, c.lightened(0.55))


## Its props, sculpted once.
static func _prop(what: String, hue := 0) -> ArrayMesh:
	return BossProps.mesh("prism_dragon_" + what + str(hue), func(b: BossProps.Build) -> void:
		match what:
			# A spire of glass of one colour, 1 m, three splinters at its foot.
			"spire":
				_gem(b, Vector3(0, -0.12, 0), Vector3(0.05, 1.0, 0), 0.17, SEVEN[hue], 0.55, 6)
				for k in 4:
					var way := Vector3(cos(TAU * float(k) / 4.0 + 0.5), 0, sin(TAU * float(k) / 4.0 + 0.5))
					_gem(b, way * 0.1, way * 0.42 + Vector3(0, 0.5 - 0.1 * float(k % 2), 0), 0.09, SEVEN[hue], 0.5)
			# A splinter that flies, 1 m, its point at +Z.
			"splinter":
				_gem(b, Vector3(0, 0, -0.5), Vector3(0, 0, 0.5), 0.15, SEVEN[hue], 0.65)
			# Seven stones opening like a flower, a colour each, round a clear one; 1 m to the tips.
			"bloom":
				for i in 7:
					var a := TAU * float(i) / 7.0
					var way := Vector3(cos(a), 0, sin(a))
					_gem(b, way * 0.08, way * 0.92 + Vector3(0, 0.62, 0), 0.17, SEVEN[i], 0.6)
					_gem(b, way.rotated(Vector3.UP, 0.45) * 0.2, way.rotated(Vector3.UP, 0.45) * 1.0 + Vector3(0, 0.12, 0), 0.08, SEVEN[i], 0.5, 4)
				_gem(b, Vector3(0, -0.05, 0), Vector3(0, 0.62, 0), 0.2, Color("cfd4ff"), 0.5, 6)
			# The seven splinters on their round, 1 m from the middle, points up.
			"round":
				for i in 7:
					var way := Vector3(cos(TAU * float(i) / 7.0), 0, sin(TAU * float(i) / 7.0))
					_gem(b, way - Vector3(0, 0.26, 0), way + Vector3(0, 0.34, 0), 0.1, SEVEN[i], 0.6)
			# The crystal it folds up into: a stone of seven faces, a colour each; 2 m tall round 0.
			"shell":
				for s in 7:
					var p := Vector3(cos(TAU * float(s) / 7.0), 0, sin(TAU * float(s) / 7.0)) * 0.62
					var q := Vector3(cos(TAU * float(s + 1) / 7.0), 0, sin(TAU * float(s + 1) / 7.0)) * 0.62
					var c := Color(SEVEN[s], 0.62)
					var up := Vector3(0, 0.36, 0)
					b._tri(Vector3(0, -1, 0), q - up, p - up, Color(SEVEN[s].darkened(0.25), 0.85), c, c)
					b._quad(p - up, q - up, q + up, p + up, c, Color(SEVEN[s].lightened(0.35), 0.62))
					b._tri(p + up, q + up, Vector3(0, 1, 0), Color(SEVEN[s].lightened(0.35), 0.62), Color(SEVEN[s].lightened(0.35), 0.62), Color(PEARL, 0.9))
					b.limb([Vector3(0, -1, 0), p - up, p + up, Vector3(0, 1, 0)], 0.014, 0.014, PEARL, PEARL, 3)
			# White light at z 0, seven colours side by side at z 1 (1 m wide there).
			"ray":
				for i in 7:
					var x := (float(i) - 3.0) / 7.0
					b.limb([Vector3(x * 0.12, 0, 0), Vector3(x * 0.5, 0, 0.4), Vector3(x, 0, 1)], 0.03, 0.075, SEVEN[i].lerp(PEARL, 0.6), SEVEN[i], 4)
			# A rainbow from z 0 over to z 1, 1 m wide, its colours side by side and one above another.
			"rainbow":
				for i in 7:
					for s in 14:
						var p: Array = []
						for j in 2:
							var a := PI * float(s + j) / 14.0
							for k in 2:
								var on := float(i + k) / 7.0
								p.append(Vector3(on - 0.5, sin(a) * (0.42 + 0.12 * (1.0 - on)), 0.5 - 0.5 * cos(a)))
						b._quad(p[0], p[1], p[3], p[2], Color(SEVEN[i], 0.92), Color(SEVEN[i], 0.92))
			# Seven rings of light, one in another, facing +Z; 1 m to the outer one.
			"halo":
				b.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
				for i in 7:
					b.disc(0.93 - 0.06 * float(i), 1.0 - 0.06 * float(i), Color(SEVEN[i], 0.9), Color(SEVEN[i], 0.9), 32, 0.0)
	)


## Where the lens hangs: before its breast.
static func _lens_at(v: ToonMonsterVisual) -> Vector3:
	return v.bone_at("body", Vector3(0, 0.24, 0.2))


## A ray of seven colours from [param from] to [param to], for a moment.
static func _shine(parent: Node3D, from: Vector3, to: Vector3, wide: float) -> void:
	var mi := BossProps.put(parent, _prop("ray"), from, {"mat": BossProps.glow()})
	VfxBudget.track_decoration(mi)
	var way := to - from
	var turn := Basis.looking_at(-way.normalized(), Vector3.UP if absf(way.normalized().y) < 0.98 else Vector3.RIGHT)
	var t := mi.create_tween()
	t.tween_method(func(u: float) -> void: mi.basis = turn * Basis.from_scale(Vector3(wide * minf(u * 2.0, 1.0), wide * 0.6, maxf(way.length() * minf(u * 2.0, 1.0), 0.01))), 0.05, 1.0, 0.1)
	t.tween_interval(0.16)
	t.tween_method(func(u: float) -> void: mi.basis = turn * Basis.from_scale(Vector3(wide * u, wide * 0.6 * u, way.length())), 1.0, 0.02, 0.14)
	t.tween_callback(mi.queue_free)


## The halo of seven colours behind the body.
static func _crown(mob: Mob, size: float, hold: float) -> void:
	var v := mob.visual as ToonMonsterVisual
	var z := v.global_basis.z.normalized()
	BossProps.pop(mob.get_parent(), _prop("halo"), v.bone_at("body", Vector3(0, 0.36, 0)) - z * v.height * 0.24, {"size": size, "yaw": atan2(z.x, z.z), "rise": 0.2, "hold": hold, "sink": 0.3, "mat": BossProps.glow(), "must": true})


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var parent := cast.mob.get_parent() as Node3D
	var host := cast.get_parent()
	match cast.key:
		"prism_dragon:rays":
			BossProps.follow(cast, _prop("shell"), func() -> Vector3: return _lens_at(v), {"size": v.height * 0.16, "rise": cast.windup * 0.7, "spin": 1.0, "mat": BossProps.glow()})
			# Each ray goes on from the last crystal to the next.
			for i in cast.shots.size():
				var from: Vector3 = Vector3.ZERO if i == 0 else cast.shots[i - 1].pos + Vector3(0, 1.3, 0)
				var to: Vector3 = cast.shots[i].pos + Vector3(0, 0.4, 0)
				var t := host.create_tween()
				t.tween_interval(maxf(float(cast.shots[i].at) - 0.06, 0.01))
				t.tween_callback(func() -> void: _shine(parent, _lens_at(v) if i == 0 else from, to, 1.5))
		"prism_dragon:ring":
			BossProps.follow(cast, _prop("round"), func() -> Vector3: return v.bone_at("body", Vector3(0, 0.16, 0)), {"size": v.height * 0.36, "rise": cast.windup * 0.8, "spin": 1.0})
			if cast.shots.size() < 8:
				return
			# Seven fly out, stand where they fell, and come back through the middle.
			var lift := Vector3(0, 0.8, 0)
			var spots := cast.shots.map(func(shot: Dictionary) -> Vector3: return shot.pos + lift)
			var t := host.create_tween()
			t.tween_interval(maxf(float(cast.shots[0].at) - 0.16, 0.01))
			t.tween_callback(func() -> void:
				for i in 7:
					BossProps.throw(parent, _prop("splinter", i), v.bone_at("body", Vector3(0, 0.16, 0)), spots[i], 0.16, 0.4, {"size": 1.8, "point": true}))
			t.tween_interval(maxf(float(cast.shots[7].at) - float(cast.shots[0].at) - 0.04, 0.01))
			t.tween_callback(func() -> void:
				for i in 7:
					BossProps.throw(parent, _prop("splinter", i), spots[i], spots[7], 0.2, 0.4, {"size": 1.8, "point": true}))
		"prism_dragon:ult":
			BossProps.follow(cast, _prop("shell"), func() -> Vector3: return v.bone_at("body", Vector3(0, 0.16, 0)), {"size": Vector3(0.52, 0.46, 0.52) * v.height, "rise": cast.windup * 0.75, "spin": 1.0, "mat": BossProps.glow()})
			if cast.shots.size() >= 8:
				var spot: Vector3 = cast.shots[7].pos
				var t := host.create_tween()
				t.tween_interval(maxf(float(cast.shots[7].at) - 0.26, 0.01))
				t.tween_callback(func() -> void: _arc(parent, _lens_at(v), spot))


## The rainbow, from its breast over to [param to]: 0.26 s to come down.
static func _arc(parent: Node3D, from: Vector3, to: Vector3) -> void:
	var mi := BossProps.put(parent, _prop("rainbow"), from, {"mat": BossProps.glow()})
	VfxBudget.track_decoration(mi)
	var way := to - from
	var side := Vector3.UP.cross(way).normalized()
	var span := func(on: float, wide: float) -> void:
		mi.basis = Basis(side * wide, Vector3.UP * maxf(way.length() * on, 0.01), way * maxf(on, 0.01))
	span.call(0.05, 2.0)
	var t := mi.create_tween()
	t.tween_method(func(u: float) -> void: span.call(u, 2.6), 0.05, 1.0, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.55)
	t.tween_method(func(u: float) -> void: span.call(1.0, u), 2.6, 0.02, 0.3)
	t.tween_callback(mi.queue_free)


func release(cast: BossCast) -> bool:
	# What it held goes with the blow.
	for held in cast.get_children():
		if held is MeshInstance3D:
			held.create_tween().tween_property(held, "scale", Vector3.ONE * 0.01, 0.5 if cast.key == "prism_dragon:rays" else 0.03)
	var v := cast.mob.visual as ToonMonsterVisual
	var parent := cast.mob.get_parent() as Node3D
	if cast.key == "prism_dragon:ult":
		_crown(cast.mob, v.height * 0.62, 0.7)
		VfxKit.flash(parent, v.bone_at("body", Vector3(0, 0.2, 0)), PEARL, v.height * 0.7, 0.25)
		# The shell in pieces, over the spires and away.
		for i in 7:
			var way := Vector3.BACK.rotated(Vector3.UP, TAU * (float(i) + 0.5) / 7.0)
			BossProps.throw(parent, _prop("splinter", i), v.bone_at("body", Vector3(0, 0.2, 0)), cast.mob.global_position + way * 9.0, 0.5, 1.6, {"size": 1.5, "point": true})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"prism_dragon:rays":
			BossProps.pop(parent, _prop("bloom"), pos, {"size": r * 0.92, "yaw": yaw + float(i), "rise": 0.1, "hold": 0.45, "sink": 0.22, "spin": 0.12, "must": true})
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), SEVEN[(i * 2 + 4) % 7], r)
		"prism_dragon:ring", "prism_dragon:ult":
			var last := i == 7
			if not last:
				var big := key == "prism_dragon:ult"
				BossProps.pop(parent, _prop("spire", i % 7), pos, {"size": Vector3(r * 1.9, 3.8 if big else 2.3, r * 1.9), "yaw": yaw, "rise": 0.1, "hold": 0.75 if big else 0.42, "sink": 0.3 if big else 0.08, "must": true})
				return true
			BossProps.pop(parent, _prop("bloom"), pos, {"size": r, "yaw": yaw, "rise": 0.12, "hold": 0.35, "sink": 0.25, "spin": 0.25, "must": true})
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), Color("ffd6f6"), r)
			if key == "prism_dragon:ring":
				# And home to it, all seven together.
				var v := mob.visual as ToonMonsterVisual
				BossProps.throw(parent, _prop("round"), pos + Vector3(0, 1.0, 0), v.bone_at("body", Vector3(0, 0.1, 0)), 0.45, 1.2, {"size": 1.3})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	var from := (mob.visual as ToonMonsterVisual).bone_at("jaw")
	for i in 3:
		var side := Vector3(at.z - from.z, 0, from.x - at.x).normalized() * (float(i) - 1.0) * 0.6
		BossProps.throw(mob.get_parent(), _prop("splinter", i * 3), from + side, at + side + Vector3(0, 0.7, 0), 0.16 + 0.05 * float(i), 0.5, {"size": 1.1, "point": true, "keep": 0.15})


## It opens like a fan: seven rings of light behind it, seven splinters wide round it.
func roar(mob: Mob, phase: int) -> void:
	var v := mob.visual as ToonMonsterVisual
	var t := mob.create_tween()
	t.tween_interval(0.4)
	t.tween_callback(func() -> void:
		_crown(mob, v.height * (0.56 + 0.08 * float(phase)), 0.75)
		for k in phase + 1:
			BossProps.pop(mob.get_parent(), _prop("round"), mob.global_position + Vector3(0, 0.9, 0), {"size": Vector3(3.2 + 1.3 * float(k), 3.0, 3.2 + 1.3 * float(k)), "spin": 0.35 if k % 2 == 0 else -0.35, "rise": 0.2, "hold": 0.7, "sink": 0.3}))
