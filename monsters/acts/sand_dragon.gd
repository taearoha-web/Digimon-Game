extends BossActs
## มังกรทะเลทราย, the serpent of the pharaohs: half cobra, half djinn, the sun on its brow. The
## desert is its water: it never stamps, it stirs the sand with open hands, spins like a
## dancer, sways like a charmed snake, and swims under the dunes to come up beneath you.
##   quicksand       stirs the ground left and right, calls it up, clutches: jaws of sand shut
##   sand_cross      winds itself up inside its wings, then whirls: dust devils run out four ways
##   sand_dragon:ult "มังกรผงาดสมุทรทราย": dives into the desert, breaches three times like a
##                   dolphin, and rises at home with the noon sun behind it

const PALE := Color("ffeebb")
const SAND := Color("eebb5c")
const DARK := Color("8a4f1e")
const SUN := Color("ffd25a")
const EMBER := Color("ff6a20")
const LAPIS := Color("2c4cae")
const TURQ := Color("1fa8a4")

const POSES := {
	# Stirring the sand with flat hands, the whole coil turning with them.
	"stir_l": {"arm_l": Vector3(-30, -10, 58), "arm_r": Vector3(-46, 44, 6), "hands": Vector3(28, 0, 0), "chest": Vector3(14, 26, 12), "neck": Vector3(6, 0, -10), "head": Vector3(8, -16, -8), "wings": Vector3(0, 16, -14), "yaw": 24.0, "up": -0.04, "eyes": 0.7},
	"stir_r": {"arm_r": Vector3(-30, 10, -58), "arm_l": Vector3(-46, -44, -6), "hands": Vector3(28, 0, 0), "chest": Vector3(14, -26, -12), "neck": Vector3(6, 0, 10), "head": Vector3(8, 16, 8), "wings": Vector3(0, 16, -14), "yaw": -24.0, "up": -0.04, "eyes": 0.7},
	# Palms to the sky: the desert answers.
	"call": {"arms": Vector3(-104, 0, 46), "hands": Vector3(-34, 0, 0), "chest": Vector3(-14, 0, 0), "neck": Vector3(-6, 0, 0), "head": Vector3(-12, 0, 0), "jaw": Vector3(26, 0, 0), "wings": Vector3(0, 0, 40), "wings2": Vector3(0, 0, 22), "up": 0.1, "squash": 1.08, "shake": 0.4, "flap": 0.3},
	"clutch": {"arms": Vector3(-22, -30, -4), "hands": Vector3(40, 0, 0), "chest": Vector3(34, 0, 0), "neck": Vector3(10, 0, 0), "head": Vector3(-36, 0, 0), "jaw": Vector3(40, 0, 0), "wings": Vector3(0, -34, -30), "wings2": Vector3(0, -20, -16), "up": -0.1, "squash": 0.88, "flap": 0.2},
	"drag": {"arms": Vector3(-46, -40, -6), "hands": Vector3(-20, 0, 0), "chest": Vector3(20, 0, 0), "neck": Vector3(6, 0, 0), "head": Vector3(-24, 0, 0), "jaw": Vector3(18, 0, 0), "wings": Vector3(0, -30, -24), "wings2": Vector3(0, -16, -12), "up": -0.05, "squash": 0.95, "shake": 0.6, "flap": 0.2},
	# Wound up in its own wings, then the whirl.
	"wrap": {"arms": Vector3(-60, -60, -14), "hands": Vector3(-30, 0, 0), "chest": Vector3(10, -34, 0), "neck": Vector3(16, 0, 0), "head": Vector3(14, 30, 0), "wings": Vector3(0, -72, -20), "wings2": Vector3(0, -46, -10), "yaw": -80.0, "up": -0.06, "squash": 0.9, "eyes": 0.45, "flap": 0.0},
	"whirl": {"arms": Vector3(-20, 0, 78), "hands": Vector3(-10, 0, 0), "chest": Vector3(-6, 20, 0), "head": Vector3(-14, 0, 0), "jaw": Vector3(34, 0, 0), "wings": Vector3(0, 10, 16), "wings2": Vector3(0, 0, 10), "turns": 2.0, "up": 0.08, "squash": 1.06, "flap": 0.0},
	"unwound": {"arms": Vector3(-20, 0, 78), "hands": Vector3(-10, 0, 0), "chest": Vector3(-6, 20, 0), "head": Vector3(-14, 0, 0), "jaw": Vector3(34, 0, 0), "wings": Vector3(0, 10, 16), "wings2": Vector3(0, 0, 10), "up": 0.08, "squash": 1.06, "flap": 0.0},
	# The swim: a leap, the nose down, under; then up out of the sand, arched, and in again.
	"leap": {"arms": Vector3(30, 0, 30), "chest": Vector3(-20, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(-10, 0, 0), "wings": Vector3(0, 20, 44), "tails": Vector3(-8, 0, 0), "pitch": -24.0, "up": 0.34, "fwd": 0.05, "squash": 1.12},
	"plunge": {"arms": Vector3(50, 0, 10), "chest": Vector3(20, 0, 0), "head": Vector3(-6, 0, 0), "wings": Vector3(0, 56, 10), "wings2": Vector3(0, 30, 0), "pitch": 104.0, "up": 0.1, "fwd": 0.3, "squash": 1.1, "eyes": 0.4},
	"under": {"arms": Vector3(50, 0, 10), "wings": Vector3(0, 56, 0), "pitch": 104.0, "up": -1.4, "fwd": 0.75},
	"burst": {"arms": Vector3(-150, 0, 30), "hands": Vector3(-20, 0, 0), "chest": Vector3(-20, 0, 0), "neck": Vector3(-10, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(54, 0, 0), "wings": Vector3(0, 30, -34), "wings2": Vector3(0, 10, -20), "pitch": -16.0, "up": 0.3, "squash": 1.16, "eyes": 1.25, "flap": 0.0},
	"arch": {"arms": Vector3(-60, 0, 40), "chest": Vector3(26, 0, 0), "neck": Vector3(16, 0, 0), "head": Vector3(-10, 0, 0), "jaw": Vector3(24, 0, 0), "wings": Vector3(0, 20, 30), "wings2": Vector3(0, 0, 16), "pitch": 40.0, "up": 0.42, "squash": 1.06, "flap": 0.0},
	"noon": {"arms": Vector3(-70, 0, 76), "hands": Vector3(-30, 0, 0), "chest": Vector3(-14, 0, 0), "neck": Vector3(-2, 0, 0), "head": Vector3(-4, 0, 0), "jaw": Vector3(50, 0, 0), "wings": Vector3(0, 0, 34), "wings2": Vector3(0, 0, 26), "up": 0.16, "squash": 1.1, "grow": 1.06, "eyes": 1.3, "shake": 0.5, "flap": 0.2},
	# The plain blows: a cobra's bite, and a wing that throws sand.
	"cobra": {"arms": Vector3(-20, 0, 20), "chest": Vector3(-24, 0, 0), "neck": Vector3(-26, 0, 0), "head": Vector3(34, 0, 0), "wings": Vector3(0, 20, 20), "pitch": -8.0, "fwd": -0.06, "up": 0.05, "eyes": 0.6},
	"fang": {"arms": Vector3(20, 0, 30), "chest": Vector3(36, 0, 0), "neck": Vector3(30, 0, 0), "head": Vector3(-46, 0, 0), "jaw": Vector3(56, 0, 0), "wings": Vector3(0, 40, 10), "pitch": 14.0, "fwd": 0.24, "up": -0.04, "squash": 0.95},
	"fan_in": {"chest": Vector3(0, -40, 0), "head": Vector3(0, 30, 0), "wing_r": Vector3(0, 40, -50), "wing2_r": Vector3(0, 0, -20), "wing_l": Vector3(0, -20, -10), "arm_r": Vector3(-20, 0, -50), "yaw": -26.0, "roll": -6.0},
	"fan": {"chest": Vector3(12, 50, 0), "head": Vector3(-8, -36, 0), "wing_r": Vector3(0, -80, 20), "wing2_r": Vector3(0, -30, 10), "wing_l": Vector3(0, 30, 20), "arm_r": Vector3(-80, 40, 0), "jaw": Vector3(24, 0, 0), "yaw": 30.0, "roll": 8.0, "fwd": 0.08},
	# At rest: it sways to a flute only it can hear; it basks.
	"charm_l": {"chest": Vector3(-4, 10, 13), "neck": Vector3(0, 0, -16), "head": Vector3(6, 8, -14), "arms": Vector3(-14, 0, 14), "tails": Vector3(0, 6, 0), "eyes": 0.4},
	"charm_r": {"chest": Vector3(-4, -10, -13), "neck": Vector3(0, 0, 16), "head": Vector3(6, -8, 14), "arms": Vector3(-14, 0, 14), "tails": Vector3(0, -6, 0), "eyes": 0.4},
	"bask": {"arms": Vector3(-30, 0, 60), "hands": Vector3(-40, 0, 0), "chest": Vector3(-14, 0, 0), "neck": Vector3(-12, 0, 0), "head": Vector3(-26, 0, 0), "wings": Vector3(0, 0, 26), "wings2": Vector3(0, 0, 20), "up": 0.04, "eyes": 0.12, "flap": 0.15},
	# The fall: struck, it sways, and the sand takes it back.
	"stung": {"arms": Vector3(-60, 0, 70), "chest": Vector3(-30, 0, 0), "neck": Vector3(-20, 0, 0), "head": Vector3(-30, 0, 10), "jaw": Vector3(50, 0, 0), "wings": Vector3(0, 0, 40), "pitch": -10.0, "eyes": 1.3, "flap": 0.0},
	"wilt": {"arms": Vector3(6, 0, 10), "chest": Vector3(20, 14, 16), "neck": Vector3(26, 0, 10), "head": Vector3(26, 0, 14), "wings": Vector3(0, 10, -54), "wings2": Vector3(0, 0, -30), "up": -0.24, "roll": 14.0, "eyes": 0.35, "flap": 0.0},
	"swallowed": {"arm_l": Vector3(-160, 0, 20), "arm_r": Vector3(-120, 0, -10), "hands": Vector3(-30, 0, 0), "chest": Vector3(-10, 30, 10), "neck": Vector3(-20, 0, 10), "head": Vector3(-34, 0, 16), "jaw": Vector3(20, 0, 0), "wings": Vector3(0, 0, 50), "wings2": Vector3(0, 0, 30), "up": -0.62, "roll": 22.0, "yaw": 40.0, "eyes": 0.08, "flap": 0.0},
}

const ACTS := {
	"quicksand": {"windup": [["stir_l", 0.28], ["stir_r", 0.34], ["call", 0.38, BACK]], "release": [["clutch", 0.09, IN], ["clutch", 0.16], ["drag", 0.3], ["drag", 0.2], ["rest", 0.45]]},
	"sand_cross": {"windup": [["stir_l", 0.25], ["wrap", 0.75]], "release": [["whirl", 0.7, OUT], ["unwound", 0.001, LINE], ["unwound", 0.12], ["rest", 0.45]]},
	# The breaches are laid out on the circles as the cast begins (_swim).
	"sand_dragon:ult": {"windup": [["noon", 0.4, BACK], ["leap", 0.24, OUT], ["plunge", 0.18], ["under", 0.18, IN]], "release": [["burst", 0.1, OUT], ["noon", 0.2], ["noon", 0.5], ["rest", 0.5]]},
	"attack": [
		{"windup": [["cobra", 1.0]], "release": [["fang", 0.07, IN], ["fang", 0.16], ["rest", 0.35]]},
		{"windup": [["fan_in", 1.0]], "release": [["fan", 0.09, IN], ["fan", 0.16], ["rest", 0.38]]},
	],
	"roar": {"play": [["wrap", 0.3], ["noon", 0.22, BACK], ["noon", 0.75], ["rest", 0.35]]},
	"fidget": [
		{"play": [["charm_l", 0.45], ["charm_r", 0.6], ["charm_l", 0.6], ["charm_r", 0.6], ["rest", 0.4]]},
		{"play": [["bask", 0.5], ["bask", 1.1], ["rest", 0.4]]},
	],
	"die": {"play": [["stung", 0.14, OUT], ["wilt", 0.4], ["swallowed", 0.4, IN], ["swallowed", 0.25]]},
	"rear": {"windup": [["cobra", 0.5], ["cobra", 0.5]], "release": [["fang", 0.09, IN], ["fang", 0.3], ["rest", 0.4]]},
	"crouch": {"windup": [["wrap", 1.0]], "release": [["whirl", 0.45, OUT], ["unwound", 0.001, LINE], ["unwound", 0.1], ["rest", 0.4]]},
	"raise": {"windup": [["call", 1.0, BACK]], "release": [["clutch", 0.1, IN], ["clutch", 0.3], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"sand_dragon:ult": {"th": "มังกรผงาดสมุทรทราย", "style": "sand", "slow": 1.5}}


## Three breaches (under the hero, on one side, on the other), then the sun at home and its
## four rays.
func plan(_key: String, o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var side := Vector3(-f.z, 0, f.x) * (1.0 if rng.randi() % 2 == 0 else -1.0)
	var out: Array[Dictionary] = [
		BossAttack._shot(h, 2.6, 1.5, 1.35, 0),
		BossAttack._shot(h + side * 5.2, 2.4, 2.2, 1.35, 1),
		BossAttack._shot(h - side * 5.2, 2.4, 2.9, 1.35, 2),
		BossAttack._shot(o, 3.2, 3.6, 1.4, 3),
	]
	for k in 4:
		out.append(BossAttack._shot(o + f.rotated(Vector3.UP, PI * (0.25 + 0.5 * float(k))) * 6.2, 1.8, 3.7, 1.25, 3))
	return out


## The way of the swim: up through each circle, over, in again towards the next one, and home.
func _swim(cast: BossCast, v: ToonMonsterVisual) -> Array:
	var out: Array = []
	var into := v.global_transform.affine_inverse()
	var spots: Array = []
	for i in 3:
		spots.append(into * (cast.shots[i].pos as Vector3) / v.height)
	spots.append(Vector3.ZERO)
	for i in 3:
		var at: Vector3 = spots[i]
		var way: Vector3 = (spots[i + 1] - at) * Vector3(1, 0, 1)
		var ahead := way.normalized()
		var turn := {"yaw": rad_to_deg(atan2(way.x, way.z))}
		var leg := func(name_: String, on: float, more: Dictionary) -> Dictionary:
			var p := (POSES[name_] as Dictionary).duplicate()
			p.merge(turn, true)
			p.merge({"side": at.x + ahead.x * on, "fwd": at.z + ahead.z * on}, true)
			p.merge(more, true)
			return p
		out.append([leg.call("burst", -0.2, {"up": -1.4}), 0.001, LINE])
		out.append([leg.call("burst", 0.0, {}), 0.12, OUT])
		out.append([leg.call("arch", 0.3, {}), 0.19])
		out.append([leg.call("under", 0.75, {}), 0.17, IN])
		out.append([leg.call("under", 0.75, {}), 0.16 if i < 2 else 0.18])
	out.append([{"up": -1.4}, 0.001, LINE])
	out.append(["noon", 0.14, OUT])
	out.append(["noon", 0.6])
	out.append(["rest", 0.5])
	return out


## A charmed snake: it sways where it stands and slithers through the air as it goes.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var t := float(Time.get_ticks_msec()) * 0.001
	var s := sin(t * 1.5) * (1.0 - walk)
	var w := sin(beat) * walk
	out["chest"] = Vector3(0.16 * walk + 0.12 * run, w * 0.2, s * 0.09 + w * 0.12)
	out["neck"] = Vector3(0, -w * 0.12, -s * 0.1 - w * 0.12)
	out["head"] = Vector3(-0.2 * walk, -w * 0.1, -s * 0.05)
	out["roll"] = w * 0.09
	out["yaw"] = w * 0.16
	out["side"] = w * 0.03
	out["arm_l"] = Vector3(0.5, 0, 0.1) * walk
	out["arm_r"] = Vector3(0.5, 0, -0.1) * walk


## Its props, sculpted once.
static func _prop(what: String) -> ArrayMesh:
	return BossProps.mesh("sand_dragon_" + what, func(b: BossProps.Build) -> void:
		match what:
			# A ring of sand fangs bent over a pit.
			"maw":
				for i in 9:
					var way := Vector3(cos(TAU * float(i) / 9.0), 0, sin(TAU * float(i) / 9.0))
					var tall := 1.0 if i % 2 == 0 else 0.74
					b.limb([way * 0.98, way * 1.06 + Vector3(0, 0.36 * tall, 0), way * 0.86 + Vector3(0, 0.78 * tall, 0), way * 0.4 + Vector3(0, 1.0 * tall, 0)], 0.19, 0.0, DARK, PALE, 5)
				b.lathe([Vector2(1.22, 0.0), Vector2(1.02, 0.17), Vector2(0.8, 0.02)], [SAND, PALE, DARK], 18)
			# Sand running in along spiral furrows to a dark throat.
			"pit":
				b.disc(0.0, 0.62, Color(DARK.darkened(0.45), 0.95), Color(DARK, 0.0), 20, 0.05)
				for k in 5:
					var path: Array = []
					for i in 7:
						var u := float(i) / 6.0
						var a := TAU * float(k) / 5.0 + u * 2.2
						path.append(Vector3(cos(a), 0, sin(a)) * lerpf(1.0, 0.1, u) + Vector3(0, 0.07, 0))
					b.limb(path, 0.11, 0.02, PALE, DARK, 4)
			# A dust devil, 1 m tall and 1 m wide at the top: ribbons of sand wound up a funnel.
			"devil":
				for k in 5:
					var top := 1.0 - 0.13 * float(k % 3)
					for i in 16:
						var p: Array = []
						for j in 2:
							var u := float(i + j) / 16.0
							var a := TAU * (float(k) / 5.0 + u * 1.7)
							var wide := 0.13 * sin(PI * clampf(u * 0.9 + 0.08, 0.0, 1.0))
							for up: float in [0.0, wide]:
								var y := u * top * 0.88 + up
								p.append(Vector3(cos(a), 0, sin(a)) * (0.06 + 0.42 * pow(y, 1.7)) + Vector3(sin(y * 5.0) * 0.05, y, 0))
						var tone := DARK.lerp(SAND, 0.2 + 0.6 * float(i) / 16.0)
						b._quad(p[0], p[2], p[3], p[1], Color(tone, 0.8), Color(PALE, 0.95))
			# A crown of sand thrown up by something that broke through: tongues and drops.
			"spout":
				for i in 7:
					var a := TAU * float(i) / 7.0
					var way := Vector3(cos(a), 0, sin(a))
					var tall := 1.0 - 0.26 * float(i % 2)
					b.limb([way * 0.62, way * 0.72 + Vector3(0, 0.5 * tall, 0), way * 0.98 + Vector3(0, 0.95 * tall, 0), way * 1.3 + Vector3(0, 0.98 * tall, 0)], 0.34, 0.05, DARK.lerp(SAND, 0.25), PALE, 6)
					if i % 3 != 2:
						b.ball(way * (1.34 - 0.2 * float(i % 2)) + Vector3(0, 1.22 * tall, 0), Vector3(0.1, 0.13, 0.1), SAND, PALE, 6, 4)
				b.lathe([Vector2(1.12, 0.0), Vector2(0.8, 0.22), Vector2(0.4, 0.04)], [DARK.lerp(SAND, 0.4), PALE, DARK], 14)
			# The ridge that runs over something swimming under the sand, leading +Z.
			"wake":
				for i in 4:
					b.ball(Vector3(0, 0, -0.75 * float(i)), Vector3(0.75 - 0.13 * float(i), 0.6 - 0.12 * float(i), 0.62), DARK, SAND.lerp(PALE, 0.6), 8, 6)
				for side: float in [-1.0, 1.0]:
					b.limb([Vector3(side * 0.4, 0.04, 0.5), Vector3(side * 0.95, 0.24, -0.5), Vector3(side * 1.3, 0.04, -1.9)], 0.16, 0.02, SAND, PALE, 5)
			# The sun of the old temples: a disc with rays, facing +Z.
			"sun":
				b.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
				b.disc(0.0, 0.56, Color("fff0a0"), Color("ff8a24"), 24, 0.0)
				b.disc(0.56, 0.63, LAPIS, TURQ, 24, 0.0)
				for i in 16:
					var a := TAU * float(i) / 16.0
					var way := Vector3(cos(a), 0, sin(a))
					b.leaf(way * 0.65, way * (1.12 if i % 2 == 0 else 0.86), way.cross(Vector3.UP) * 0.17, SUN, EMBER, 0.25)
	)


## The sun behind the body, for [param hold] seconds.
static func _sunrise(mob: Mob, size: float, hold: float) -> void:
	var v := mob.visual as ToonMonsterVisual
	var yaw := v.global_rotation.y
	var mi := BossProps.pop(mob.get_parent(), _prop("sun"), mob.global_position + Vector3(0, v.height * 0.66, 0) - Vector3(sin(yaw), 0, cos(yaw)) * v.height * 0.32, {"size": size, "yaw": yaw, "rise": 0.22, "hold": hold, "sink": 0.3, "mat": BossProps.glow(), "must": true})
	mi.create_tween().tween_property(mi, "rotation:z", 0.8, hold + 0.5)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var ground := func() -> Vector3: return v.global_position + Vector3(0, 0.03, 0)
	match cast.key:
		"quicksand":
			# The sand begins to turn under it, and stands up in its palms.
			BossProps.follow(cast, _prop("pit"), ground, {"size": v.height * 0.62, "rise": cast.windup * 0.9, "spin": -1.0, "mat": BossProps.glow()})
			for hand: String in ["hand_l", "hand_r"]:
				BossProps.follow(cast, _prop("devil"), func() -> Vector3: return v.bone_at(hand) + Vector3(0, 0.12, 0), {"size": v.height * 0.17, "rise": cast.windup * 0.85, "spin": -2.0, "mat": BossProps.glow()})
		"sand_cross":
			BossProps.follow(cast, _prop("devil"), ground, {"size": Vector3(1.0, 0.62, 1.0) * v.height, "rise": cast.windup * 0.9, "spin": -2.0, "mat": BossProps.glow()})
		"sand_dragon:ult":
			_sunrise(cast.mob, v.height * 0.5, cast.windup * 0.28)
			if cast.shots.size() >= 4:
				v._release = _swim(cast, v)
			# The ridge over its back, wherever it is, while it is under. The circles are laid: it
			# keeps its bearing until it is under its own place again.
			var ridge := BossProps.put(v, _prop("wake"), v.global_position, {"world": true, "size": 0.01})
			var was := [v.global_position]
			var bearing := v.rotation.y
			var cast_secs := cast.windup
			var t := ridge.create_tween()
			t.tween_method(func(age: float) -> void:
				if age < cast_secs + 2.0 and v.act_key in ["cast", "strike"]:
					v.rotation.y = bearing
				var p := v.model.global_position
				var way: Vector3 = (p - was[0]) * Vector3(1, 0, 1)
				var deep := clampf((-0.25 - p.y / v.height) * 1.6, 0.0, 1.0)
				ridge.global_transform = Transform3D((Basis(Vector3.UP, atan2(way.x, way.z)) if way.length() > 0.02 else ridge.global_basis.orthonormalized()) * Basis.from_scale(Vector3.ONE * maxf(1.25 * deep, 0.01)), Vector3(p.x, 0.0, p.z))
				was[0] = p, 0.0, cast_secs + 2.4, cast_secs + 2.4)
			t.tween_callback(ridge.queue_free)


func release(cast: BossCast) -> bool:
	# What it held goes with the blow.
	for held in cast.get_children():
		if held is MeshInstance3D:
			held.create_tween().tween_property(held, "scale", Vector3.ONE * 0.01, 0.5)
	if cast.key == "sand_cross":
		VfxKit.shockwave(cast.mob.get_parent() as Node3D, cast.mob.global_position + Vector3(0, 0.1, 0), SAND, 3.4)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	match key:
		"quicksand":
			BossProps.pop(parent, _prop("pit"), pos, {"size": r * 1.05, "flat": true, "spin": -1.2, "hold": 0.9, "sink": 0.4, "mat": BossProps.glow()})
			_bite(parent, pos, r, float(i))
		"sand_cross":
			# Each runs out from the dancer and stays to spin itself out.
			var mi := BossProps.pop(parent, _prop("devil"), pos - out.normalized() * 2.4, {"size": Vector3(r * 1.5, r * 1.75, r * 1.5), "spin": -3.0, "rise": 0.12, "hold": 0.5, "sink": 0.35, "mat": BossProps.glow()})
			if mi != null:
				mi.create_tween().tween_property(mi, "position", pos, 0.14).set_ease(Tween.EASE_OUT)
			BossProps.pop(parent, _prop("pit"), pos, {"size": r * 0.95, "flat": true, "spin": -1.2, "hold": 0.6, "mat": BossProps.glow()})
		"sand_dragon:ult":
			if i == 3:
				_sunrise(mob, 3.1, 0.6)
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), SUN, r)
			elif i > 3:
				VfxKit.pillar(parent, pos, EMBER, 7.0, r * 0.75, 0.5, PALE)
			BossProps.pop(parent, _prop("spout"), pos, {"size": Vector3(r * 0.8, r * 0.62, r * 0.8), "yaw": float(i), "rise": 0.12, "hold": 0.12, "sink": 0.4, "must": i < 4})
		_:
			return false
	return true


## The jaws open round the circle and shut over it.
static func _bite(parent: Node3D, pos: Vector3, r: float, yaw: float) -> void:
	var mi := BossProps.put(parent, _prop("maw"), pos, {"yaw": yaw})
	VfxBudget.track_decoration(mi)
	mi.scale = Vector3(r * 1.05, 0.02, r * 1.05)
	var t := mi.create_tween()
	t.tween_property(mi, "scale", Vector3(r * 0.96, r * 0.46, r * 0.96), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(mi, "scale", Vector3(r * 0.64, r * 0.56, r * 0.64), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.25)
	t.tween_property(mi, "position:y", -r * 0.7, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(mi.queue_free)


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _prop("spout"), at * Vector3(1, 0, 1), {"size": 0.75, "rise": 0.1, "delay": 0.12, "hold": 0.08, "sink": 0.25})


func roar(mob: Mob, phase: int) -> void:
	_sunrise(mob, (mob.visual as ToonMonsterVisual).height * (0.5 + 0.1 * float(phase)), 0.9)
	# Dust devils get up and circle round it.
	var places: Array = []
	var n := 5 + 2 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (1.7 + 0.4 * float(phase))), Vector3(cos(a), 0, sin(a)) * (mob.body_radius() + 2.0)))
	var ring := BossProps.crowd(mob.get_parent(), _prop("devil"), mob.global_position, places, 0.3, {"hold": 0.7, "rise": 0.2, "sink": 0.4, "mat": BossProps.glow()})
	if ring != null:
		ring.create_tween().tween_property(ring, "rotation:y", -2.6, 1.6)
