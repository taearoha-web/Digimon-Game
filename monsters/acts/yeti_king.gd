extends BossActs
## ราชายักษ์หิมะ, the giant of the snow field: all shoulders and fists. It walks on its
## knuckles, beats its chest before anything else, and fights with what lies at hand: it
## punches the ice until it stands up round it, tears a slab out of the ground and hurls it,
## and last of all blows the winter itself out of its lungs.
##   freeze_ring   both fists over the head, down into the ice: a ring of crystals leaps up
##   avalanche     claws the snow, heaves: three rows of snow boulders come rolling
##   yeti_king:ult "พายุหิมะราชันยักษ์": a great breath in, then the blizzard, sweeping

const ICE := Color("9fe8ff")
const DEEP := Color("3f9fe0")
const SNOW := Color("f4fbff")

const POSES := {
	# Down on the knuckles: how it stands before it hits.
	"brace": {"arms": Vector3(-28, 0, 16), "hands": Vector3(-18, 0, 0), "chest": Vector3(16, 0, 0), "head": Vector3(-14, 0, 0), "legs": Vector3(0, 0, 8), "up": -0.03, "squash": 0.95},
	"fists_up": {"arms": Vector3(-172, 0, 14), "hands": Vector3(-30, 0, 0), "chest": Vector3(-24, 0, 0), "head": Vector3(-22, 0, 0), "jaw": Vector3(24, 0, 0), "up": 0.05, "squash": 1.1, "pitch": -7.0},
	"fists_down": {"arms": Vector3(-66, 0, 10), "hands": Vector3(-20, 0, 0), "chest": Vector3(28, 0, 0), "head": Vector3(-30, 0, 0), "jaw": Vector3(30, 0, 0), "legs": Vector3(0, 0, 14), "squash": 0.84, "pitch": 9.0, "fwd": 0.05},
	# The slab: hooks its hands under the snow, then heaves it overhead and lets go.
	"dig": {"arms": Vector3(-58, 0, 20), "hands": Vector3(-34, 0, 0), "chest": Vector3(32, 0, 0), "head": Vector3(-26, 0, 0), "legs": Vector3(-10, 0, 12), "squash": 0.84, "pitch": 9.0, "shake": 0.7},
	"heave": {"arms": Vector3(-160, 0, -8), "hands": Vector3(20, 0, 0), "chest": Vector3(-34, 0, 0), "head": Vector3(-10, 0, 0), "jaw": Vector3(20, 0, 0), "up": 0.04, "pitch": -13.0, "fwd": -0.06, "squash": 1.07},
	"hurl": {"arms": Vector3(-70, 0, 4), "hands": Vector3(-26, 0, 0), "chest": Vector3(28, 0, 0), "head": Vector3(-18, 0, 0), "jaw": Vector3(34, 0, 0), "leg_l": Vector3(-26, 0, 0), "leg_r": Vector3(18, 0, 0), "pitch": 11.0, "fwd": 0.13, "squash": 0.95},
	# The breath: the chest swells to twice its size, then empties.
	"inhale": {"arms": Vector3(34, 0, 40), "hands": Vector3(-30, 0, 0), "chest": Vector3(-34, 0, 0), "s:chest": Vector3(1.2, 1.12, 1.26), "head": Vector3(-34, 0, 0), "jaw": Vector3(8, 0, 0), "up": 0.03, "pitch": -10.0, "fwd": -0.05, "squash": 1.08, "eyes": 0.5},
	"blow_l": {"arms": Vector3(30, 0, 30), "chest": Vector3(28, 26, 0), "head": Vector3(-14, 20, 0), "jaw": Vector3(52, 0, 0), "s:chest": Vector3(1.05, 1.0, 1.08), "pitch": 9.0, "yaw": 14.0, "fwd": 0.07, "shake": 0.8, "eyes": 1.25},
	"blow_r": {"arms": Vector3(26, 0, 26), "chest": Vector3(30, -26, 0), "head": Vector3(-14, -20, 0), "jaw": Vector3(52, 0, 0), "pitch": 10.0, "yaw": -14.0, "fwd": 0.09, "shake": 0.8, "eyes": 1.25},
	# The plain blows: a hook, and a clap that shuts like a trap.
	"hook_in": {"arm_r": Vector3(30, 0, -70), "arm_l": Vector3(-50, 0, 10), "chest": Vector3(-6, -46, 0), "head": Vector3(0, 26, 0), "yaw": -16.0, "leg_r": Vector3(20, 0, 0)},
	"hook": {"arm_r": Vector3(-96, 40, -22), "arm_l": Vector3(36, 0, 24), "chest": Vector3(16, 52, 0), "head": Vector3(0, -30, 0), "yaw": 18.0, "fwd": 0.11, "leg_l": Vector3(-24, 0, 0), "jaw": Vector3(22, 0, 0)},
	"clap_in": {"arms": Vector3(-78, 0, 74), "chest": Vector3(-16, 0, 0), "head": Vector3(-8, 0, 0), "pitch": -6.0, "up": 0.02, "jaw": Vector3(18, 0, 0)},
	"clap": {"arms": Vector3(-88, 0, -16), "chest": Vector3(22, 0, 0), "head": Vector3(-14, 0, 0), "pitch": 9.0, "fwd": 0.1, "squash": 0.94},
	# The chest beaten: left, right, left.
	"beat_l": {"arm_l": Vector3(-92, 48, -34), "hand_l": Vector3(-50, 0, 0), "arm_r": Vector3(-46, 0, -52), "chest": Vector3(-22, 10, 0), "head": Vector3(-30, 6, 0), "jaw": Vector3(44, 0, 0), "roll": 3.0, "squash": 1.05},
	"beat_r": {"arm_r": Vector3(-92, -48, 34), "hand_r": Vector3(-50, 0, 0), "arm_l": Vector3(-46, 0, 52), "chest": Vector3(-22, -10, 0), "head": Vector3(-30, -6, 0), "jaw": Vector3(44, 0, 0), "roll": -3.0, "squash": 1.05},
	"bellow": {"arms": Vector3(-34, 0, 84), "hands": Vector3(-20, 0, 0), "chest": Vector3(-26, 0, 0), "head": Vector3(-38, 0, 0), "jaw": Vector3(56, 0, 0), "up": 0.03, "squash": 1.1, "shake": 1.0, "eyes": 1.3},
	# At rest: it scratches its side; it shakes the snow off.
	"scratch": {"arm_r": Vector3(-18, 0, -34), "hand_r": Vector3(-84, 0, 0), "chest": Vector3(4, 0, -9), "head": Vector3(6, 0, 10), "eyes": 0.45},
	"scratch2": {"arm_r": Vector3(-34, 0, -26), "hand_r": Vector3(-98, 0, 0), "chest": Vector3(4, 0, -11), "head": Vector3(6, 0, 12), "eyes": 0.3},
	"shiver_l": {"yaw": 12.0, "chest": Vector3(12, 10, 0), "head": Vector3(10, 14, 6), "arms": Vector3(8, 0, 22), "eyes": 0.2, "sway": 3.0},
	"shiver_r": {"yaw": -12.0, "chest": Vector3(12, -10, 0), "head": Vector3(10, -14, -6), "arms": Vector3(8, 0, 22), "eyes": 0.2, "sway": 3.0},
	# The fall: struck upright, down on its knees, then flat on its face in the snow.
	"reel": {"arms": Vector3(-20, 0, 70), "chest": Vector3(-30, 0, 0), "head": Vector3(-34, 0, 0), "jaw": Vector3(44, 0, 0), "pitch": -16.0, "eyes": 1.3},
	"kneel": {"arms": Vector3(10, 0, 18), "chest": Vector3(26, 0, 0), "head": Vector3(22, 0, 0), "legs": Vector3(-46, 0, 10), "up": -0.14, "pitch": 8.0, "eyes": 0.5},
	"flat": {"arms": Vector3(-150, 0, 34), "chest": Vector3(4, 0, 0), "head": Vector3(-20, 0, 0), "pitch": 84.0, "up": 0.09, "fwd": 0.1, "eyes": 0.08, "squash": 0.92},
}

const ACTS := {
	"freeze_ring": {"windup": [["brace", 0.25], ["fists_up", 0.75, BACK]], "release": [["fists_down", 0.09, IN], ["fists_down", 0.55], ["rest", 0.45]]},
	"avalanche": {"windup": [["dig", 0.55], ["heave", 0.45, BACK]], "release": [["hurl", 0.12, IN], ["hurl", 0.35], ["rest", 0.5]]},
	"yeti_king:ult": {"windup": [["brace", 0.2], ["inhale", 0.8]], "release": [["blow_l", 0.14, OUT], ["blow_r", 0.85, LINE], ["blow_r", 0.25], ["rest", 0.5]]},
	"attack": [
		{"windup": [["hook_in", 1.0]], "release": [["hook", 0.08, IN], ["hook", 0.16], ["rest", 0.35]]},
		{"windup": [["clap_in", 1.0]], "release": [["clap", 0.07, IN], ["clap", 0.18], ["rest", 0.35]]},
	],
	"roar": {"play": [["brace", 0.2], ["beat_l", 0.13, OUT], ["beat_r", 0.13, OUT], ["beat_l", 0.13, OUT], ["beat_r", 0.13, OUT], ["bellow", 0.16, BACK], ["bellow", 0.55], ["rest", 0.3]]},
	"fidget": [
		{"play": [["scratch", 0.35], ["scratch2", 0.14], ["scratch", 0.14], ["scratch2", 0.14], ["scratch", 0.14], ["scratch2", 0.14], ["rest", 0.4]]},
		{"play": [["shiver_l", 0.16], ["shiver_r", 0.1], ["shiver_l", 0.1], ["shiver_r", 0.1], ["shiver_l", 0.1], ["shiver_r", 0.1], ["rest", 0.3]]},
	],
	"die": {"play": [["reel", 0.16, OUT], ["kneel", 0.32, IN], ["flat", 0.3, IN], ["flat", 0.35]]},
	"rear": {"windup": [["inhale", 1.0]], "release": [["blow_l", 0.12, OUT], ["blow_l", 0.3], ["rest", 0.4]]},
	"crouch": {"windup": [["brace", 0.4], ["fists_up", 0.6, BACK]], "release": [["fists_down", 0.09, IN], ["fists_down", 0.4], ["rest", 0.4]]},
	"raise": {"windup": [["bellow", 1.0]], "release": [["fists_down", 0.12, IN], ["fists_down", 0.3], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"yeti_king:ult": {"th": "พายุหิมะราชันยักษ์", "style": "ice", "slow": 3.0}}


## The blizzard sweeps from its left to its right, three rows deep; the ground right at its
## feet stays clear.
func plan(_key: String, o: Vector3, f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in 5:
		var way := f.rotated(Vector3.UP, 0.86 - 0.43 * float(i))
		for row in 2:
			out.append(BossAttack._shot(o + way * (4.6 + 3.9 * float(row)), 1.95, 1.5 + 0.2 * float(i) + 0.08 * float(row), 1.35, i))
	return out


## On its knuckles: the arms swing long and low, the shoulders roll.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	if walk <= 0.0:
		return
	var k := walk * (0.8 + 0.5 * run)
	out["chest"] = Vector3(0.3, sin(beat) * 0.12, 0) * k
	out["head"] = Vector3(-0.24, 0, 0) * k
	out["arm_l"] = Vector3(-0.35 + sin(beat) * 0.3, 0, 0.16) * k
	out["arm_r"] = Vector3(-0.35 - sin(beat) * 0.3, 0, -0.16) * k
	out["roll"] = sin(beat) * 0.06 * k


static func _crystal() -> ArrayMesh:
	return BossProps.mesh("yeti_king_crystal", func(b: BossProps.Build) -> void:
		b.shard(Vector3.ZERO, 0.34, 2.0, DEEP, SNOW, Vector3(0.12, 0, 0.1))
		b.shard(Vector3(0.36, 0, 0.1), 0.2, 1.15, DEEP, ICE, Vector3(0.34, 0, 0.05))
		b.shard(Vector3(-0.3, 0, 0.16), 0.22, 1.3, DEEP, SNOW, Vector3(-0.3, 0, 0.12))
		b.shard(Vector3(0.02, 0, -0.34), 0.2, 0.95, DEEP, ICE, Vector3(0, 0, -0.3)))


static func _boulder() -> ArrayMesh:
	return BossProps.mesh("yeti_king_boulder", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3(1.0, 0.92, 0.96), Color("bfe2f6"), SNOW, 8, 5)
		b.shard(Vector3(0.5, 0.35, 0.2), 0.24, 0.7, DEEP, ICE, Vector3(0.4, 0, 0.1))
		b.shard(Vector3(-0.4, 0.5, -0.2), 0.2, 0.6, DEEP, SNOW, Vector3(-0.2, 0, -0.1)))


static func _puff() -> ArrayMesh:
	return BossProps.mesh("yeti_king_puff", func(b: BossProps.Build) -> void:
		for i in 7:
			var a := TAU * float(i) / 7.0
			b.ball(Vector3(cos(a) * 0.75, 0.22, sin(a) * 0.75), Vector3(0.36, 0.3, 0.36), Color("d8eefb"), SNOW, 6, 3))


## A gust: streaks of snow torn along the ground, leading +Z.
static func _gust() -> ArrayMesh:
	return BossProps.mesh("yeti_king_gust", func(b: BossProps.Build) -> void:
		for i in 5:
			var x := (float(i) - 2.0) * 0.42
			var y := 0.5 + 0.35 * float((i * 2) % 3)
			b.leaf(Vector3(x * 0.4, y, -1.4), Vector3(x, y + 0.1, 1.8 - 0.2 * absf(float(i) - 2.0)), Vector3(0, 0.34, 0.0), Color(ICE, 0.25), Color(SNOW, 0.95), 0.7))


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	if cast.key == "freeze_ring":
		# Its fists freeze over.
		for hand: String in ["hand_l", "hand_r"]:
			BossProps.follow(cast, _crystal(), func() -> Vector3: return v.bone_at(hand) - Vector3(0, 0.1, 0), {"size": v.height * 0.11, "rise": cast.windup * 0.8, "spin": 0.5})
	elif cast.key == "avalanche":
		# The slab it tears out, over its head until it lets go.
		var hold := func() -> Vector3: return (v.bone_at("hand_l") + v.bone_at("hand_r")) * 0.5 + Vector3(0, 0.45, 0)
		BossProps.follow(cast, _boulder(), hold, {"size": v.height * 0.24, "rise": cast.windup * 0.7})
	elif cast.key == "yeti_king:ult":
		# The air itself goes into its mouth.
		var mouth := func() -> Vector3: return v.bone_at("jaw") + Vector3(0, 0.1, 0)
		BossProps.follow(cast, _puff(), mouth, {"size": v.height * 0.12, "rise": cast.windup * 0.8, "spin": 2.0, "mat": BossProps.glow()})


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var at := cast.mob.global_position
	if cast.key == "freeze_ring":
		VfxKit.slam(parent, at + Vector3(0, 0.05, 0), ICE, 3.2)
	elif cast.key == "avalanche":
		# The slab flies to the nearest row and breaks into the boulders of the slide.
		var v := cast.mob.visual as ToonMonsterVisual
		if not cast.shots.is_empty():
			BossProps.throw(parent, _boulder(), (v.bone_at("hand_l") + v.bone_at("hand_r")) * 0.5, cast.shots[0].pos + Vector3(0, 0.6, 0), 0.16, 0.4, {"size": v.height * 0.24, "spin": 0.5})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"freeze_ring":
			BossProps.pop(parent, _crystal(), pos, {"size": r * 0.62, "yaw": yaw + float(i), "hold": 0.85, "rise": 0.12})
			if i % 2 == 0:
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), ICE, r)
		"avalanche":
			BossProps.throw(parent, _boulder(), pos - out.normalized() * 2.6 + Vector3(0, r * 0.45, 0), pos + Vector3(0, r * 0.4, 0), 0.22, 0.5, {"size": r * 0.5, "spin": 0.7, "yaw": yaw, "keep": 0.35})
			BossProps.pop(parent, _puff(), pos, {"size": r * 0.95, "flat": true, "hold": 0.25, "sink": 0.4})
		"yeti_king:ult":
			BossProps.throw(parent, _gust(), pos - out.normalized() * 2.2, pos + out.normalized() * 1.6, 0.4, 0.0, {"size": r * 0.75, "point": true, "mat": BossProps.glow()})
			BossProps.pop(parent, _crystal(), pos, {"size": r * 0.42, "yaw": yaw + float(i) * 1.7, "tilt": 0.0, "hold": 1.0, "delay": 0.1})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _puff(), at * Vector3(1, 0, 1), {"size": 0.9, "flat": true, "hold": 0.1, "sink": 0.3})


func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var places: Array = []
	var n := 6 + 3 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (0.55 + 0.18 * float(phase))), Vector3(cos(a), 0, sin(a)) * (mob.body_radius() + 1.6)))
	BossProps.crowd(parent, _crystal(), mob.global_position, places, 0.5, {"hold": 0.9, "rise": 0.14})
