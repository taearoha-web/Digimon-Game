extends BossActs
## มังกรเพลิงผู้พิทักษ์, the young guardian of the dark forest: light, quick and never still.
## It fights on the wing. It darts in and out, breathes with its whole neck so the fire is
## swept over the ground, cracks its burning tail like a whip, and flies rings round whoever
## comes to steal from its wood.
##   flame_breath  springs back with a mouthful of fire, darts in and sweeps it far ahead
##   flame_fan     loads its tail like a whip, one whole turn: three waves of flame run out
##   fire_dragon:ult "วงเวหาเพลิงพิทักษ์ไพร": up into the sky, one lap low over the ground
##                 with a barrel roll in it, a ring of fire left standing, a dive into its middle

const RED := Color("d8361c")
const FLAME := Color("ff7a1e")
const GOLD := Color("ffc93c")
const PALE := Color("fff0a0")
## The lap of the last resort: its middle ahead of the dragon and its radius, metres.
const LAP_AT := 6.3
const LAP_R := 5.9
const LAP_N := 9
const LAP_STEP := 0.17

const POSES := {
	# The breath: a hop back with the head thrown up, then the neck pours the fire out.
	"spring_back": {"up": 0.1, "fwd": -0.16, "pitch": -16.0, "wings": Vector3(0, -8, 34), "wings2": Vector3(0, 0, 20), "legs": Vector3(-34, 0, 8), "arms": Vector3(-30, 0, 12), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0), "tail": Vector3(-16, 0, 0)},
	"gulp": {"up": 0.2, "fwd": -0.28, "pitch": -20.0, "squash": 1.1, "wings": Vector3(0, 12, 56), "wings2": Vector3(0, 0, 26), "legs": Vector3(-46, 0, 10), "arms": Vector3(44, 0, 34), "neck": Vector3(-26, 0, 0), "head": Vector3(8, 0, 0), "jaw": Vector3(16, 0, 0), "tail": Vector3(-26, 0, 0), "tail2": Vector3(-20, 0, 0), "eyes": 0.55, "flap": 0.5, "sway": 1.8},
	"sweep_near": {"up": 0.0, "fwd": 0.1, "pitch": 16.0, "wings": Vector3(0, 26, 24), "wings2": Vector3(0, 14, -8), "legs": Vector3(40, 0, 6), "arms": Vector3(40, 0, 20), "neck": Vector3(38, 0, 0), "head": Vector3(16, 0, 0), "jaw": Vector3(44, 0, 0), "tail": Vector3(18, 0, 0), "eyes": 1.2, "shake": 0.5},
	"sweep_far": {"up": 0.08, "fwd": 0.2, "pitch": 6.0, "wings": Vector3(0, 10, 44), "wings2": Vector3(0, 6, 10), "legs": Vector3(22, 0, 8), "arms": Vector3(20, 0, 24), "neck": Vector3(10, 0, 0), "head": Vector3(-8, 0, 0), "jaw": Vector3(50, 0, 0), "tail": Vector3(6, 0, 0), "eyes": 1.2, "shake": 0.7},
	# The whip: side on, the tail curled up behind it, then once round on the wing.
	"load": {"yaw": 58.0, "up": 0.0, "roll": 6.0, "pitch": -4.0, "wings": Vector3(0, 10, 30), "neck": Vector3(0, -34, 0), "head": Vector3(0, -24, 0), "tail": Vector3(20, 10, 0), "tail2": Vector3(20, 0, 0), "tail3": Vector3(16, 0, 0), "legs": Vector3(-20, 0, 6)},
	"loaded": {"yaw": 96.0, "up": -0.06, "roll": 12.0, "pitch": 4.0, "squash": 0.92, "wings": Vector3(0, 20, 46), "wings2": Vector3(0, 10, 16), "neck": Vector3(4, -50, 0), "head": Vector3(0, -38, 0), "tail": Vector3(34, -6, 0), "tail2": Vector3(34, 0, 0), "tail3": Vector3(26, 0, 0), "legs": Vector3(-30, 0, 6), "flap": 0.4, "sway": 0.4, "eyes": 0.8},
	"whip": {"yaw": -372.0, "up": 0.06, "roll": 14.0, "wings": Vector3(0, -14, 40), "wings2": Vector3(0, -8, 16), "neck": Vector3(0, 24, 0), "head": Vector3(0, 16, 0), "jaw": Vector3(30, 0, 0), "tail": Vector3(6, -34, 0), "tail2": Vector3(4, -26, 0), "tail3": Vector3(4, -20, 0), "legs": Vector3(24, 0, 16), "arms": Vector3(-20, 0, 40), "sway": 0.3},
	# The last resort: down like a spring, up into the sky; after the lap, the dive.
	"spring": {"up": -0.14, "squash": 0.8, "pitch": 8.0, "wings": Vector3(0, 10, 62), "wings2": Vector3(0, 0, 22), "neck": Vector3(16, 0, 0), "head": Vector3(-30, 0, 0), "legs": Vector3(-30, 0, 14), "arms": Vector3(-20, 0, 20), "tail": Vector3(-20, 0, 0)},
	"soar": {"up": 0.52, "fwd": 0.16, "pitch": -48.0, "squash": 1.12, "wings": Vector3(0, 10, 30), "wings2": Vector3(0, 0, 18), "neck": Vector3(26, 0, 0), "head": Vector3(26, 0, 0), "legs": Vector3(54, 0, 4), "arms": Vector3(50, 0, 10), "tail": Vector3(-10, 0, 0), "flap": 1.6},
	"zoom": {"up": 0.8, "fwd": 1.38, "yaw": -350.0, "roll": 360.0, "pitch": -34.0, "wings": Vector3(0, 6, 52), "wings2": Vector3(0, 0, 24), "neck": Vector3(30, 0, 0), "head": Vector3(24, 0, 0), "legs": Vector3(-30, 0, 8), "tail": Vector3(-12, 0, 0)},
	"stoop": {"up": 0.62, "fwd": 1.05, "yaw": -360.0, "roll": 360.0, "pitch": 74.0, "wings": Vector3(0, 58, 10), "wings2": Vector3(0, 26, -20), "neck": Vector3(-20, 0, 0), "head": Vector3(-10, 0, 0), "jaw": Vector3(40, 0, 0), "legs": Vector3(50, 0, 0), "arms": Vector3(60, 0, 0), "tail": Vector3(-8, 0, 0)},
	"pounce": {"up": -0.17, "fwd": 1.44, "yaw": -360.0, "roll": 360.0, "squash": 0.76, "pitch": 6.0, "wings": Vector3(0, -6, 6), "wings2": Vector3(0, 0, -26), "neck": Vector3(24, 0, 0), "head": Vector3(-24, 0, 0), "jaw": Vector3(46, 0, 0), "legs": Vector3(-10, 0, 26), "arms": Vector3(-30, 0, 30), "tail": Vector3(30, 0, 0)},
	"landed": {"up": -0.17, "fwd": 1.44, "squash": 0.86, "pitch": 4.0, "wings": Vector3(0, -6, 30), "wings2": Vector3(0, 0, 0), "neck": Vector3(10, 0, 0), "head": Vector3(-30, 0, 0), "jaw": Vector3(52, 0, 0), "legs": Vector3(-10, 0, 22), "arms": Vector3(-24, 0, 34), "tail": Vector3(24, 0, 0), "shake": 0.8, "flap": 0.4},
	"hop_home": {"up": 0.34, "fwd": 0.6, "pitch": -14.0, "wings": Vector3(0, 0, 40), "legs": Vector3(-30, 0, 8), "neck": Vector3(10, 0, 0), "tail": Vector3(10, 0, 0)},
	# The plain blows: a snap that spits, a flick of the tail over its head.
	"snap_in": {"up": 0.06, "fwd": -0.14, "pitch": -12.0, "yaw": 14.0, "neck": Vector3(-30, 16, 0), "head": Vector3(10, 10, 0), "jaw": Vector3(10, 0, 0), "wings": Vector3(0, 0, 32), "legs": Vector3(-30, 0, 6)},
	"snap": {"up": -0.02, "fwd": 0.34, "pitch": 14.0, "yaw": -6.0, "neck": Vector3(24, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(48, 0, 0), "wings": Vector3(0, 40, 10), "legs": Vector3(50, 0, 4), "arms": Vector3(-50, 0, 20), "tail": Vector3(10, 0, 0)},
	"flick_in": {"up": 0.1, "pitch": -24.0, "wings": Vector3(0, 0, 40), "tail": Vector3(-30, 0, 0), "tail2": Vector3(-24, 0, 0), "neck": Vector3(-10, 0, 0), "head": Vector3(10, 0, 0), "legs": Vector3(-20, 0, 8)},
	"flick": {"up": 0.34, "fwd": 0.3, "pitch": 74.0, "wings": Vector3(0, 46, -16), "wings2": Vector3(0, 10, -16), "tail": Vector3(18, 0, 0), "tail2": Vector3(16, 0, 0), "tail3": Vector3(14, 0, 0), "neck": Vector3(-36, 0, 0), "head": Vector3(-30, 0, 0), "legs": Vector3(20, 0, 10), "arms": Vector3(20, 0, 20)},
	# It wakes: a somersault in the air, then a shriek with everything spread.
	"over_1": {"up": 0.52, "fwd": 0.41, "pitch": -90.0, "wings": Vector3(0, 0, 50), "neck": Vector3(-20, 0, 0), "legs": Vector3(-50, 0, 0), "tail": Vector3(30, 0, 0)},
	"over_2": {"up": 1.12, "fwd": 0.0, "pitch": -180.0, "wings": Vector3(0, 0, 30), "neck": Vector3(-26, 0, 0), "legs": Vector3(-60, 0, 0), "tail": Vector3(40, 0, 0), "tail2": Vector3(30, 0, 0)},
	"over_3": {"up": 0.6, "fwd": -0.41, "pitch": -270.0, "wings": Vector3(0, 0, 40), "neck": Vector3(-20, 0, 0), "legs": Vector3(-50, 0, 0), "tail": Vector3(30, 0, 0)},
	"over_4": {"up": 0.02, "pitch": -372.0, "wings": Vector3(0, -10, 44), "legs": Vector3(-20, 0, 16), "arms": Vector3(-30, 0, 40), "neck": Vector3(-20, 0, 0)},
	"shriek": {"up": 0.08, "pitch": -14.0, "squash": 1.08, "wings": Vector3(0, -14, 40), "wings2": Vector3(0, -8, 26), "neck": Vector3(-22, 0, 0), "head": Vector3(-8, 0, 0), "jaw": Vector3(60, 0, 0), "arms": Vector3(-40, 0, 50), "legs": Vector3(-24, 0, 20), "tail": Vector3(20, 0, 0), "tail2": Vector3(20, 0, 0), "shake": 1.0, "eyes": 1.3, "sway": 2.4, "flap": 0.4},
	# At rest: it chases its own burning tail; a tickle in the nose.
	"see_tail": {"yaw": 30.0, "neck": Vector3(16, 60, 0), "head": Vector3(10, 50, 0), "tail": Vector3(4, -30, 0), "tail2": Vector3(4, -36, 0), "tail3": Vector3(10, -36, 0), "eyes": 1.3, "roll": 6.0},
	"chase": {"yaw": 750.0, "up": 0.04, "neck": Vector3(16, 60, 0), "head": Vector3(10, 50, 0), "jaw": Vector3(30, 0, 0), "tail": Vector3(4, -34, 0), "tail2": Vector3(4, -40, 0), "tail3": Vector3(10, -40, 0), "roll": 12.0, "legs": Vector3(20, 0, 12)},
	"dizzy": {"yaw": 10.0, "roll": -10.0, "neck": Vector3(10, 0, 16), "head": Vector3(8, 0, 18), "eyes": 0.35, "legs": Vector3(10, 0, 14), "wings": Vector3(0, 0, -14)},
	"tickle": {"neck": Vector3(-14, 0, 0), "head": Vector3(-24, 6, 0), "jaw": Vector3(26, 0, 0), "eyes": 0.3, "pitch": -5.0, "arms": Vector3(-20, 0, 6)},
	"tickle2": {"neck": Vector3(-24, 0, 0), "head": Vector3(-34, -4, 0), "jaw": Vector3(40, 0, 0), "eyes": 0.1, "pitch": -9.0, "up": 0.03, "arms": Vector3(-30, 0, 10), "squash": 1.06},
	"sneeze": {"neck": Vector3(40, 0, 0), "head": Vector3(26, 0, 0), "jaw": Vector3(44, 0, 0), "eyes": 0.08, "pitch": 14.0, "fwd": -0.06, "up": 0.05, "wings": Vector3(0, -10, 50), "legs": Vector3(-40, 0, 14), "tail": Vector3(40, 0, 0), "squash": 0.9},
	# Shot out of the sky: it tumbles and ends on its back, feet in the air.
	"hit": {"up": 0.16, "pitch": -34.0, "roll": 10.0, "wings": Vector3(0, -20, 40), "neck": Vector3(-30, 0, 0), "head": Vector3(-30, 0, 0), "jaw": Vector3(50, 0, 0), "legs": Vector3(-40, 0, 20), "arms": Vector3(-50, 0, 40), "eyes": 1.3},
	"tumble": {"up": 0.3, "fwd": 0.12, "yaw": 190.0, "roll": 30.0, "pitch": -56.0, "wings": Vector3(0, 0, 60), "neck": Vector3(-20, 0, 20), "legs": Vector3(20, 0, 20), "tail": Vector3(-30, 20, 0), "jaw": Vector3(40, 0, 0), "eyes": 0.6},
	"on_back": {"up": -0.02, "fwd": 0.24, "side": -0.18, "yaw": 322.0, "pitch": -92.0, "wings": Vector3(0, 6, -20), "wings2": Vector3(0, 0, -8), "neck": Vector3(-6, 0, 0), "head": Vector3(-10, 22, 0), "jaw": Vector3(24, 0, 0), "legs": Vector3(-30, 0, 22), "arms": Vector3(-34, 0, 30), "tail": Vector3(-64, 0, 0), "tail2": Vector3(-14, 0, 0), "eyes": 0.08, "flap": 0.0, "sway": 0.2, "squash": 0.95},
}

static var _all := {}


func poses() -> Dictionary:
	if _all.is_empty():
		_all = POSES.duplicate()
		# The lap: low over the ground, leaning into the turn, over once on its far side.
		for i in LAP_N:
			var a := TAU * (float(i) + 0.5) / float(LAP_N)
			var over := 30.0 if i < 4 else (210.0 if i == 4 else 390.0)
			var yaw := 90.0 - rad_to_deg(a)
			# Rolled over, the body would hang below its feet: it is carried round its heart.
			var heart := Vector2(-sin(deg_to_rad(over)), cos(deg_to_rad(over)) - 1.0) * 0.4
			var across := Vector3(-heart.x, 0, 0).rotated(Vector3.UP, deg_to_rad(yaw))
			_all["lap_%d" % i] = {"fwd": (LAP_AT - LAP_R * cos(a)) / 4.3 + across.z, "side": LAP_R * sin(a) / 4.3 + across.x, "up": -heart.y - 0.02,
				"yaw": yaw, "roll": over, "pitch": 12.0, "wings": Vector3(0, 24, 22), "wings2": Vector3(0, 16, 4), "neck": Vector3(-6, 0, 0), "head": Vector3(-10, 0, 0),
				"jaw": Vector3(34, 0, 0), "legs": Vector3(60, 0, 4), "arms": Vector3(56, 0, 8), "tail": Vector3(6, 0, 0), "sway": 0.5, "eyes": 1.2}
	return _all


func acts() -> Dictionary:
	# After a whole turn the same pose, the turn taken off it.
	var home: Dictionary = POSES.whip.merged({"yaw": -12.0}, true)
	var lap: Array = [["lap_0", 0.06, OUT]]
	for i in range(1, LAP_N):
		lap.append(["lap_%d" % i, LAP_STEP, LINE])
	lap.append_array([["zoom", 0.3, OUT], ["stoop", 0.2], ["pounce", 0.13, IN], ["pounce", 0.1], ["landed", 0.001], ["landed", 0.4], ["hop_home", 0.24, OUT], ["rest", 0.4]])
	return {
		"flame_breath": {"windup": [["spring_back", 0.4, OUT], ["gulp", 0.6, BACK]], "release": [["sweep_near", 0.09, OUT], ["sweep_far", 0.7], ["sweep_far", 0.18], ["rest", 0.4]]},
		"flame_fan": {"windup": [["load", 0.45], ["loaded", 0.55]], "release": [["whip", 0.34, OUT], [home, 0.001], [home, 0.3], ["rest", 0.4]]},
		"fire_dragon:ult": {"windup": [["spring", 0.38], ["soar", 0.62, OUT]], "release": lap},
		"attack": [
			{"windup": [["snap_in", 1.0, OUT]], "release": [["snap", 0.08, IN], ["snap", 0.14], ["rest", 0.3]]},
			{"windup": [["flick_in", 1.0]], "release": [["flick", 0.12, IN], ["flick", 0.12], ["rest", 0.34]]},
		],
		"roar": {"play": [["spring", 0.18], ["over_1", 0.12, LINE], ["over_2", 0.12, LINE], ["over_3", 0.12, LINE], ["over_4", 0.13, OUT], ["shriek", 0.001], ["shriek", 0.75], ["rest", 0.3]]},
		"fidget": [
			{"play": [["see_tail", 0.4], ["see_tail", 0.25], ["chase", 1.1], ["dizzy", 0.001], ["dizzy", 0.5], ["rest", 0.4]]},
			{"play": [["tickle", 0.35], ["tickle", 0.2], ["tickle2", 0.35], ["sneeze", 0.09, IN], ["sneeze", 0.2], ["rest", 0.4]]},
		],
		"die": {"play": [["hit", 0.14, OUT], ["tumble", 0.3, LINE], ["on_back", 0.28, IN], ["on_back", 0.4]]},
		"rear": {"windup": [["spring_back", 0.4], ["gulp", 0.6, BACK]], "release": [["sweep_near", 0.1, OUT], ["sweep_far", 0.35], ["rest", 0.4]]},
		"crouch": {"windup": [["spring", 1.0]], "release": [["shriek", 0.12, OUT], ["shriek", 0.3], ["rest", 0.4]]},
		"raise": {"windup": [["shriek", 1.0]], "release": [["sweep_near", 0.12, IN], ["sweep_near", 0.3], ["rest", 0.4]]},
	}


func moves() -> Dictionary:
	return {"fire_dragon:ult": {"th": "วงเวหาเพลิงพิทักษ์ไพร", "style": "fire", "slow": 0.0}}


## The lap round the middle of the field, then the middle itself: whoever stays near the
## edge inside the ring, or runs out of it, is safe.
func plan(_key: String, o: Vector3, f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var left := Vector3.UP.cross(f)
	for i in LAP_N:
		var a := TAU * (float(i) + 0.5) / float(LAP_N)
		out.append(BossAttack._shot(o + f * (LAP_AT - LAP_R * cos(a)) + left * LAP_R * sin(a), 1.7, 1.4 + LAP_STEP * float(i), 1.25, 0))
	out.append(BossAttack._shot(o + f * LAP_AT, 2.5, 3.45, 1.45, 1))
	return out


## Never still: it bounds along, dipping and swinging, and hangs in the air like a kite.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var still := 1.0 - walk
	var t := v._breath
	out["up"] = absf(sin(beat)) * 0.07 * walk + sin(t * 4.2) * 0.012 * still
	out["roll"] = sin(beat) * 0.16 * walk + sin(t * 2.1) * 0.05 * still
	out["yaw"] = sin(beat) * 0.12 * walk
	out["pitch"] = (0.14 + 0.16 * run) * walk
	out["neck"] = Vector3(-0.22 * walk, sin(t * 0.9) * 0.16 * still, 0)
	out["leg_l"] = Vector3(0.5 * walk + sin(beat) * 0.3 * walk, 0, 0)
	out["leg_r"] = Vector3(0.5 * walk - sin(beat) * 0.3 * walk, 0, 0)
	out["tail"] = Vector3(0.1 * walk, sin(t * 2.6) * 0.18 * still, 0)


# ---------------------------------------------------------------------------
# Its fire
# ---------------------------------------------------------------------------

## One lick of flame from [param foot] to [param tip]: white-hot at the foot, fat a little
## above it, then a thin red tip that the wind bends ([param curl]).
static func _lick(b: BossProps.Build, foot: Vector3, tip: Vector3, wide: float, curl := Vector3.ZERO, core := GOLD, rim := RED) -> void:
	var bend := [Vector3.ZERO, curl * 0.8, curl, curl * 0.1, curl * -0.7]
	var girth := [0.5, 1.0, 0.72, 0.3, 0.0]
	var tone := [core, core, core.lerp(FLAME, 0.75), FLAME.lerp(rim, 0.55), Color(rim, 0.6)]
	var up := [0.0, 0.2, 0.48, 0.76, 1.0]
	for i in 4:
		b.limb([foot.lerp(tip, up[i]) + bend[i], foot.lerp(tip, up[i + 1]) + bend[i + 1]], wide * girth[i], wide * girth[i + 1], tone[i], tone[i + 1], 6)


## A mouthful: small licks round a pale one, about one metre high.
static func _spark() -> ArrayMesh:
	return BossProps.mesh("fire_dragon_spark", func(b: BossProps.Build) -> void:
		for i in 4:
			var a := TAU * float(i) / 4.0
			var way := Vector3(cos(a), 0, sin(a))
			_lick(b, way * 0.16 - Vector3(0, 0.34, 0), way * 0.3 + Vector3(0, 0.6 + 0.2 * float(i % 2), 0), 0.24, way * 0.12)
		_lick(b, Vector3(0, -0.3, 0), Vector3(0, 0.66, 0), 0.2, Vector3.ZERO, PALE, GOLD))


## A blaze on the ground, blown away from the dragon (+Z), on a glowing hearth.
static func _blaze() -> ArrayMesh:
	return BossProps.mesh("fire_dragon_blaze", func(b: BossProps.Build) -> void:
		b.disc(0.0, 0.5, Color(GOLD, 0.9), Color(FLAME, 0.7), 14)
		b.disc(0.5, 1.0, Color(FLAME, 0.7), Color(RED, 0.0), 14)
		for i in 6:
			var x: float = [-0.6, 0.58, -0.36, 0.32, 0.0, -0.08][i]
			var tall: float = [0.75, 0.9, 1.3, 1.1, 1.8, 0.7][i]
			var z: float = [0.0, 0.05, -0.3, -0.25, -0.05, 0.4][i]
			_lick(b, Vector3(x, 0, z), Vector3(x * 1.35, tall, z + 0.2 + tall * 0.2), 0.17 + 0.05 * tall, Vector3(0.1 if i % 2 == 0 else -0.1, 0, -0.14))
		_lick(b, Vector3(0.05, 0, 0.32), Vector3(0.0, 0.85, 0.62), 0.2, Vector3(0, 0, -0.1), PALE, FLAME))


## What it breathes: one metre of roaring fire (+Z), thin at the teeth, torn at the end.
static func _stream() -> ArrayMesh:
	return BossProps.mesh("fire_dragon_stream", func(b: BossProps.Build) -> void:
		b.limb([Vector3.ZERO, Vector3(0, 0, 0.45), Vector3(0, 0, 0.8)], 0.07, 0.2, PALE, Color(GOLD, 0.7), 7)
		for i in 9:
			var a := 2.4 * float(i)
			var way := Vector3(cos(a), sin(a), 0)
			var from := 0.06 + 0.055 * float(i)
			var side := Vector3(-way.y, way.x, 0)
			b.limb([way * 0.05 + Vector3(0, 0, from), way * 0.2 + side * 0.08 + Vector3(0, 0, from + 0.2)], 0.05, 0.15, Color(GOLD, 0.85), Color(FLAME, 0.85), 5)
			b.limb([way * 0.2 + side * 0.08 + Vector3(0, 0, from + 0.2), way * 0.34 + side * 0.02 + Vector3(0, 0, from + 0.38), way * 0.52 - side * 0.12 + Vector3(0, 0, from + 0.52)], 0.15, 0.0, Color(FLAME, 0.85), Color(RED, 0.3), 5))


## The wave its tail throws: a crescent of flame running along the ground (+Z), its crest
## blown back, thinning out to the horns.
static func _wave() -> ArrayMesh:
	return BossProps.mesh("fire_dragon_wave", func(b: BossProps.Build) -> void:
		b.at.origin.z = -1.2
		b.disc(0.9, 1.6, Color(FLAME, 0.0), Color(GOLD, 0.9), 14, 0.06, PI * 0.5 - 1.15, 2.3)
		for i in 9:
			var a := (float(i) - 4.0) * 0.27
			var at := Vector3(sin(a), 0, cos(a)) * 1.45
			var tall := 1.25 - 0.21 * absf(float(i) - 4.0) + 0.22 * float(i % 2)
			_lick(b, at, at + Vector3(0, tall, 0) - at.normalized() * 0.75, 0.24 - 0.02 * absf(float(i) - 4.0), at.normalized() * 0.2))


## A length of the ring it flies: licks of every height, all blown the way it went (+Z).
static func _wall() -> ArrayMesh:
	return BossProps.mesh("fire_dragon_wall", func(b: BossProps.Build) -> void:
		b.disc(0.0, 1.0, Color(GOLD, 0.8), Color(RED, 0.0), 14)
		for i in 7:
			var z := (float(i) - 3.0) * 0.5
			var tall: float = [1.1, 1.9, 1.3, 2.5, 1.5, 2.1, 1.0][i]
			var x: float = [0.0, -0.12, 0.16, 0.0, -0.18, 0.12, 0.0][i]
			_lick(b, Vector3(x, 0, z), Vector3(x * 0.3, tall, z + 0.35 + tall * 0.3), 0.2 + 0.07 * tall, Vector3(0.06 if i % 2 == 0 else -0.06, 0, -0.2)))


## The dive: a flower of fire thrown out from where it lands.
static func _burst() -> ArrayMesh:
	return BossProps.mesh("fire_dragon_burst", func(b: BossProps.Build) -> void:
		b.disc(0.0, 1.0, Color(PALE, 0.95), Color(FLAME, 0.0), 18)
		for i in 9:
			var a := TAU * float(i) / 9.0
			var way := Vector3(cos(a), 0, sin(a))
			_lick(b, way * 0.36, way * (0.98 if i % 2 == 0 else 0.8) + Vector3(0, 0.62 if i % 2 == 0 else 0.95, 0), 0.17, way * 0.06 - Vector3(0, 0.12, 0)))


## Fire poured from the jaws for [param secs], the far end led along [param spots].
static func _pour(parent: Node3D, v: ToonMonsterVisual, spots: Array, secs: float, wait := 0.0) -> void:
	var jet := BossProps.put(parent, _stream(), Vector3.ZERO, {"mat": BossProps.glow(), "world": true})
	jet.scale = Vector3.ONE * 0.01
	var t := jet.create_tween()
	if wait > 0.0:
		t.tween_interval(wait)
	t.tween_method(func(u: float) -> void:
		jet.visible = is_instance_valid(v) and v.is_inside_tree() and v.act_key != "die"
		if not jet.visible:
			return
		var along := clampf(u * 1.12, 0.0, 1.0) * float(spots.size() - 1)
		var i := mini(int(along), maxi(spots.size() - 2, 0))
		var goal: Vector3 = (spots[i] as Vector3).lerp(spots[mini(i + 1, spots.size() - 1)], along - float(i)) + Vector3(0, 0.3, 0)
		var mouth := v.bone_at("jaw", Vector3(0, 0.01, 0.07))
		var way := goal - mouth
		var wide := 1.5 * minf(u * 9.0, 1.0) * (1.0 - smoothstep(0.86, 1.0, u)) + 0.02
		jet.global_transform = Transform3D(Basis.looking_at(-way.normalized(), Vector3.UP) * Basis(Vector3.BACK, u * 9.0) * Basis.from_scale(Vector3(wide, wide, way.length() * minf(0.35 + u * 8.0, 1.0))), mouth), 0.0, 1.0, secs)
	t.tween_callback(jet.queue_free)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var grow := cast.windup * 0.8
	match cast.key:
		"flame_breath":
			BossProps.follow(cast, _spark(), func() -> Vector3: return v.bone_at("jaw", Vector3(0, 0.0, 0.12)), {"size": v.height * 0.12, "rise": grow, "spin": 3.0, "mat": BossProps.glow()})
		"flame_fan":
			BossProps.follow(cast, _spark(), func() -> Vector3: return v.bone_at("tail3", Vector3(0.03, 0.13, -0.08)), {"size": v.height * 0.36, "rise": grow, "spin": 3.0, "mat": BossProps.glow()})
		"fire_dragon:ult":
			for tip: String in ["wing2_l", "wing2_r", "tail3"]:
				var off := Vector3(0.03, 0.12, -0.08) if tip == "tail3" else Vector3(0, 0.03, 0)
				BossProps.follow(cast, _spark(), func() -> Vector3: return v.bone_at(tip, off), {"size": v.height * 0.2, "rise": grow, "spin": 3.0, "mat": BossProps.glow()})


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	var at := cast.mob.global_position * Vector3(1, 0, 1)
	match cast.key:
		"flame_breath":
			_pour(parent, v, cast.shots.map(func(s: Dictionary) -> Vector3: return s.pos), 0.92)
		"flame_fan":
			# Three waves run through the three circles of their line.
			for k in cast.shots.size() / 3:
				var far: Vector3 = cast.shots[k * 3 + 2].pos
				var way := (far - at).normalized()
				BossProps.throw(parent, _wave(), at + way * 2.6, far + way * 1.4, 0.52, 0.0, {"size": 1.25, "point": true, "mat": BossProps.glow()})
			VfxKit.slash_arc(parent, at + Vector3(0, v.height * 0.35, 0), v.rotation.y, FLAME, v.height * 0.8)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	var fire := {"mat": BossProps.glow()}
	match key:
		"flame_breath":
			BossProps.pop(parent, _blaze(), pos, fire.merged({"size": r * 0.98, "yaw": yaw, "hold": 0.35, "rise": 0.12}))
		"flame_fan":
			BossProps.pop(parent, _blaze(), pos, fire.merged({"size": r * Vector3(0.7, 0.42, 0.7), "yaw": yaw, "hold": 0.25, "rise": 0.12}))
		"fire_dragon:ult":
			if i >= LAP_N:
				BossProps.pop(parent, _burst(), pos, fire.merged({"size": r * 1.05, "flat": true, "hold": 0.3, "rise": 0.2, "sink": 0.4}))
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), FLAME, r * 1.1)
			else:
				# Along the ring, the way the dragon goes.
				var a := TAU * (float(i) + 0.5) / float(LAP_N)
				BossProps.pop(parent, _wall(), pos, fire.merged({"size": r * 0.62, "yaw": mob.visual.rotation.y + PI * 0.5 - a, "hold": 1.15, "rise": 0.2}))
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	var away := (at - mob.global_position) * Vector3(1, 0, 1)
	BossProps.pop(mob.get_parent(), _blaze(), at * Vector3(1, 0, 1), {"size": 0.7, "yaw": atan2(away.x, away.z), "hold": 0.12, "sink": 0.25, "delay": clampf(away.length() / 13.0, 0.15, 0.6), "mat": BossProps.glow()})


## The shriek is fire poured into the sky, swept from one side to the other; little fires
## spring up under the somersault, more of them as it rages.
func roar(mob: Mob, phase: int) -> void:
	var v := mob.visual as ToonMonsterVisual
	var at := mob.global_position * Vector3(1, 0, 1)
	var sky: Array = []
	for i in 5:
		sky.append(at + Vector3(0, 7.5 + float(phase), 5.0).rotated(Vector3.UP, v.rotation.y + 0.8 - 0.4 * float(i)))
	_pour(mob.get_parent(), v, sky, 0.8, 0.68)
	var places: Array = []
	var n := 5 + 4 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (0.8 + 0.15 * float(phase))), Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 1.7)))
	BossProps.crowd(mob.get_parent(), _blaze(), at, places, 0.55, {"hold": 0.8, "rise": 0.16, "mat": BossProps.glow()})
