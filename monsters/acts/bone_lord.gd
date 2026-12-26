extends BossActs
## ราชาโครงกระดูกเลือด, the dead king of the graveyard. Nothing in him is soft: a limb is
## still, then it is somewhere else, and one hears it. He fights as a conductor leads: the
## sword is the baton, the graveyard is the orchestra, and every bone in it plays.
##   bone_spikes    drives the sword into the ground: the ribs of a giant close round him
##   bone_rain      beats time with the sword, once and once more: skulls and thigh bones
##                  that hung over his crown come down on the beat
##   bone_lord:ult  "หัตถ์ยักษ์ขย้ำสุสาน": he drags his empty hand up out of the ground and a
##                  giant's hand comes up round the hero; he makes a fist, and so does it

const BONE := Color("efe0c8")
const SHADE := Color("7c5266")
const GRAVE := Color("3c2c40")
const BLOOD := Color("e0304a")
const EMBER := Color("ff8a7a")

## The hand: four fingers and a thumb round the hero (degrees from the king's line; none right
## behind him, where the camera looks from), how far out, the seconds until it closes.
const FINGERS := [-106.0, -66.0, -25.0, 25.0, 84.0]
const SPAN := 4.3
const CLOSE := 0.95

const POSES := {
	# The sword held up straight before the skull, then high, then point down in both fists.
	"salute": {"arm_r": Vector3(-88, 30, 0), "hand_r": Vector3(72, 0, -36), "arm_l": Vector3(16, 0, 10), "chest": Vector3(-8, -10, 0), "head": Vector3(8, 6, 0), "legs": Vector3(0, 0, 5), "eyes": 1.2},
	"hoist": {"arm_r": Vector3(-120, 30, 0), "hand_r": Vector3(-76, 0, -48), "arm_l": Vector3(-124, -46, 0), "hand_l": Vector3(-20, 0, 0), "chest": Vector3(-14, 0, 0), "head": Vector3(-14, 0, 0), "jaw": Vector3(16, 0, 0), "up": 0.03, "squash": 1.05, "pitch": -5.0, "eyes": 1.3},
	"plunge": {"arm_r": Vector3(-84, 30, 0), "hand_r": Vector3(-156, 0, -24), "arm_l": Vector3(-84, -46, 0), "hand_l": Vector3(-20, 0, 0), "chest": Vector3(30, 0, 0), "head": Vector3(10, 0, 0), "leg_l": Vector3(-38, 0, 12), "leg_r": Vector3(34, 0, -8), "up": -0.05, "pitch": 6.0, "fwd": 0.04, "eyes": 0.5},
	"glare": {"arm_r": Vector3(-84, 30, 0), "hand_r": Vector3(-156, 0, -24), "arm_l": Vector3(-84, -46, 0), "hand_l": Vector3(-20, 0, 0), "chest": Vector3(30, 0, 0), "head": Vector3(-38, 0, 12), "jaw": Vector3(34, 0, 0), "leg_l": Vector3(-38, 0, 12), "leg_r": Vector3(34, 0, -8), "up": -0.05, "pitch": 6.0, "fwd": 0.04, "eyes": 1.35},
	# The conductor.
	"beat_up": {"arm_r": Vector3(-128, 0, -34), "hand_r": Vector3(124, 0, -60), "arm_l": Vector3(-128, 0, 34), "hand_l": Vector3(-24, 0, 0), "chest": Vector3(-14, 0, 0), "head": Vector3(-14, 0, 0), "up": 0.03, "eyes": 1.2},
	"beat_l": {"arm_r": Vector3(-82, 46, 0), "hand_r": Vector3(40, 0, -20), "arm_l": Vector3(-70, 0, 74), "hand_l": Vector3(-30, 0, 0), "chest": Vector3(-4, 34, 0), "head": Vector3(-4, -20, 14), "jaw": Vector3(14, 0, 0), "roll": -4.0},
	"beat_r": {"arm_r": Vector3(-70, 0, -78), "hand_r": Vector3(40, 0, -20), "arm_l": Vector3(-82, -46, 0), "hand_l": Vector3(-30, 0, 0), "chest": Vector3(-4, -34, 0), "head": Vector3(-4, 20, -14), "jaw": Vector3(14, 0, 0), "roll": 4.0},
	"beat_down": {"arm_r": Vector3(-34, 0, -26), "hand_r": Vector3(88, 0, -44), "arm_l": Vector3(-34, 0, 30), "hand_l": Vector3(20, 0, 0), "chest": Vector3(28, 0, 0), "head": Vector3(-26, 0, 0), "jaw": Vector3(36, 0, 0), "legs": Vector3(0, 0, 10), "squash": 0.93, "fwd": 0.05, "eyes": 1.35},
	"beat_down2": {"arm_r": Vector3(-20, 30, 0), "hand_r": Vector3(20, 0, 0), "arm_l": Vector3(20, 0, 62), "hand_l": Vector3(10, 0, 0), "chest": Vector3(26, 40, 0), "head": Vector3(-24, -32, 0), "jaw": Vector3(40, 0, 0), "leg_l": Vector3(-26, 0, 8), "leg_r": Vector3(24, 0, 0), "squash": 0.92, "fwd": 0.06, "yaw": 10.0, "eyes": 1.35},
	# The empty hand: into the ground, up against a great weight, open, shut.
	"grip": {"arm_l": Vector3(-46, 0, 14), "hand_l": Vector3(-10, 0, 0), "arm_r": Vector3(30, 0, -30), "chest": Vector3(40, -20, 12), "head": Vector3(-18, 10, 0), "leg_l": Vector3(-40, 0, 14), "leg_r": Vector3(36, 0, -6), "up": -0.06, "pitch": 8.0, "eyes": 0.8},
	"drag": {"arm_l": Vector3(-66, 0, 24), "hand_l": Vector3(-36, 0, 0), "arm_r": Vector3(38, 0, -44), "chest": Vector3(14, -28, 6), "head": Vector3(-20, 18, 0), "jaw": Vector3(20, 0, 0), "legs": Vector3(-8, 0, 16), "up": -0.02, "pitch": -2.0, "squash": 0.95, "shake": 1.0, "eyes": 1.2},
	"claw": {"arm_l": Vector3(-136, 0, 26), "hand_l": Vector3(-40, 0, 0), "s:hand_l": Vector3(1.35, 1.35, 1.35), "arm_r": Vector3(34, 0, -56), "chest": Vector3(-24, -14, 0), "head": Vector3(-20, 8, 0), "jaw": Vector3(44, 0, 0), "up": 0.04, "squash": 1.07, "pitch": -7.0, "eyes": 1.35, "shake": 0.35},
	"fist": {"arm_l": Vector3(-76, -26, 0), "hand_l": Vector3(26, 0, 0), "s:hand_l": Vector3(1.2, 1.2, 1.2), "arm_r": Vector3(44, 0, -34), "chest": Vector3(28, 26, 0), "head": Vector3(-24, -18, 0), "leg_l": Vector3(-30, 0, 8), "leg_r": Vector3(24, 0, 0), "squash": 0.93, "fwd": 0.06, "eyes": 1.35},
	# The plain blows: a cut from the shoulder, and the point.
	"cut_in": {"arm_r": Vector3(-150, 0, -40), "hand_r": Vector3(152, 0, -52), "arm_l": Vector3(-50, 0, 20), "chest": Vector3(-10, -44, 0), "head": Vector3(0, 30, 0), "leg_r": Vector3(16, 0, 0), "yaw": -8.0},
	"cut": {"arm_r": Vector3(-70, 40, 0), "hand_r": Vector3(116, 0, -12), "arm_l": Vector3(40, 0, 50), "chest": Vector3(18, 58, 0), "head": Vector3(-10, -48, 0), "jaw": Vector3(24, 0, 0), "leg_l": Vector3(-30, 0, 0), "leg_r": Vector3(20, 0, 0), "fwd": 0.1, "yaw": 10.0},
	"stab_in": {"arm_r": Vector3(36, 0, -20), "hand_r": Vector3(16, 0, -60), "arm_l": Vector3(-80, 0, 6), "chest": Vector3(-4, -38, 0), "head": Vector3(0, 34, 0), "legs": Vector3(0, 0, 8), "squash": 0.95, "fwd": -0.05},
	"stab": {"arm_r": Vector3(-86, 14, 0), "hand_r": Vector3(124, 0, 12), "arm_l": Vector3(44, 0, 26), "chest": Vector3(14, 36, 0), "head": Vector3(-10, -30, 0), "jaw": Vector3(20, 0, 0), "leg_l": Vector3(-36, 0, 0), "leg_r": Vector3(28, 0, 0), "fwd": 0.14},
	# The laugh: the jaw claps, the shoulders jump with it.
	"laugh": {"head": Vector3(-34, 0, 7), "jaw": Vector3(46, 0, 0), "chest": Vector3(-14, 0, 0), "arms": Vector3(-10, 0, 34), "p:arm_l": Vector3(0, 0.03, 0), "p:arm_r": Vector3(0, 0.03, 0), "up": 0.015, "eyes": 0.7},
	"clack": {"head": Vector3(-26, 0, -5), "chest": Vector3(-6, 0, 0), "arms": Vector3(-6, 0, 24), "eyes": 0.7},
	"crowned": {"arm_r": Vector3(-150, 0, -36), "hand_r": Vector3(148, 0, -60), "arm_l": Vector3(-30, 0, 78), "hand_l": Vector3(-30, 0, 0), "chest": Vector3(-24, 0, 0), "head": Vector3(-30, 0, 0), "jaw": Vector3(56, 0, 0), "up": 0.03, "squash": 1.08, "eyes": 1.35, "shake": 0.8, "sway": 3.0},
	# At rest: the head goes all the way round; he takes it off and has a look at it.
	"turned": {"head": Vector3(0, 185, 8), "eyes": 1.2},
	"round": {"head": Vector3(0, 360, 0), "jaw": Vector3(24, 0, 0), "eyes": 1.2},
	"doff": {"arm_l": Vector3(-140, -34, 0), "hand_l": Vector3(-30, 0, 0), "p:head": Vector3(0.02, 0.15, 0.03), "head": Vector3(0, 0, 12), "eyes": 1.3},
	"doff2": {"arm_l": Vector3(-140, -34, 0), "hand_l": Vector3(-30, 0, 0), "p:head": Vector3(0.02, 0.17, 0.03), "head": Vector3(-6, -50, -10), "jaw": Vector3(30, 0, 0), "eyes": 1.3},
	# The fall: every joint lets go, and there is a heap with a crown on top.
	"jolt": {"arms": Vector3(-30, 0, 84), "chest": Vector3(-24, 0, 0), "head": Vector3(-40, 0, 16), "jaw": Vector3(56, 0, 0), "up": 0.02, "eyes": 1.35, "shake": 1.0},
	"unstrung": {"p:head": Vector3(0.0, 0.1, 0.02), "head": Vector3(-20, 40, 20), "jaw": Vector3(50, 0, 0), "p:arm_l": Vector3(0.14, -0.06, 0), "arm_l": Vector3(20, 0, 40), "p:arm_r": Vector3(-0.14, -0.04, 0), "arm_r": Vector3(-20, 0, -50), "chest": Vector3(10, 14, 6), "legs": Vector3(0, 0, 20), "eyes": 0.6},
	"heap": {"p:chest": Vector3(0, -0.2, -0.02), "chest": Vector3(24, 24, 10), "p:leg_l": Vector3(0.05, -0.18, 0.08), "leg_l": Vector3(-88, 0, 32), "p:leg_r": Vector3(-0.05, -0.18, 0.06), "leg_r": Vector3(-86, 0, -46), "p:arm_l": Vector3(0.12, -0.3, 0.06), "arm_l": Vector3(-40, 0, 76), "p:arm_r": Vector3(-0.12, -0.28, 0.08), "arm_r": Vector3(-40, 0, -66), "p:head": Vector3(0.04, -0.1, 0.18), "head": Vector3(-24, -34, 22), "jaw": Vector3(6, 0, 0), "eyes": 0.08},
}

const ACTS := {
	"bone_spikes": {"windup": [["salute", 0.07, OUT], ["salute", 0.4], ["hoist", 0.09, OUT], ["hoist", 0.44]], "release": [["plunge", 0.06, IN], ["plunge", 0.3], ["glare", 0.05, OUT], ["glare", 0.3], ["rest", 0.35]]},
	"bone_rain": {"windup": [["beat_up", 0.08, OUT], ["beat_up", 0.22], ["beat_l", 0.07, OUT], ["beat_l", 0.16], ["beat_r", 0.07, OUT], ["beat_r", 0.16], ["beat_up", 0.08, OUT], ["beat_up", 0.16]], "release": [["beat_down", 0.06, IN], ["beat_down", 0.3], ["beat_up", 0.08, OUT], ["beat_up", 0.3], ["beat_down2", 0.06, IN], ["beat_down2", 0.36], ["rest", 0.35]]},
	"bone_lord:ult": {"windup": [["grip", 0.1, OUT], ["grip", 0.26], ["drag", 0.64]], "release": [["claw", 0.07, OUT], ["claw", CLOSE - 0.14], ["fist", 0.07, IN], ["fist", 0.42], ["rest", 0.4]]},
	"attack": [
		{"windup": [["cut_in", 0.2, OUT], ["cut_in", 0.8]], "release": [["cut", 0.06, IN], ["cut", 0.2], ["rest", 0.3]]},
		{"windup": [["stab_in", 0.2, OUT], ["stab_in", 0.8]], "release": [["stab", 0.05, IN], ["stab", 0.2], ["rest", 0.3]]},
	],
	"roar": {"play": [["laugh", 0.07, OUT], ["clack", 0.07, IN], ["clack", 0.05], ["laugh", 0.07, OUT], ["clack", 0.07, IN], ["clack", 0.05], ["laugh", 0.07, OUT], ["clack", 0.07, IN], ["clack", 0.12], ["crowned", 0.08, OUT], ["crowned", 0.7], ["rest", 0.3]]},
	"fidget": [
		{"play": [["turned", 0.12, OUT], ["turned", 0.7], ["round", 0.12, OUT], ["round", 0.16], [{"jaw": Vector3(24, 0, 0)}, 0.001], ["rest", 0.06, IN], ["rest", 0.2]]},
		{"play": [["doff", 0.12, OUT], ["doff", 0.35], ["doff2", 0.07, OUT], ["doff2", 0.4], ["doff", 0.07, OUT], ["doff", 0.2], ["rest", 0.09, IN], ["rest", 0.1]]},
	],
	"die": {"play": [["jolt", 0.08, OUT], ["jolt", 0.18], ["unstrung", 0.1, OUT], ["unstrung", 0.06], ["heap", 0.26, IN], ["heap", 0.5]]},
	"rear": {"windup": [["salute", 0.1, OUT], ["salute", 0.4], ["cut_in", 0.1, OUT], ["cut_in", 0.4]], "release": [["cut", 0.07, IN], ["cut", 0.3], ["rest", 0.35]]},
	"crouch": {"windup": [["grip", 0.1, OUT], ["grip", 0.4], ["hoist", 0.1, OUT], ["hoist", 0.4]], "release": [["plunge", 0.07, IN], ["plunge", 0.35], ["rest", 0.35]]},
	"raise": {"windup": [["beat_l", 0.1, OUT], ["beat_l", 0.3], ["beat_up", 0.1, OUT], ["beat_up", 0.5]], "release": [["beat_down", 0.07, IN], ["beat_down", 0.35], ["rest", 0.35]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"bone_lord:ult": {"th": "หัตถ์ยักษ์ขย้ำสุสาน", "style": "bone", "slow": 2.0}}


## Five of them round the hero, open on the king's side; then the palm shuts.
func plan(_key: String, _o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in FINGERS.size():
		out.append(BossAttack._shot(h + f.rotated(Vector3.UP, deg_to_rad(FINGERS[i])) * SPAN, 1.45, 1.5, 1.2, 0))
	out.append(BossAttack._shot(h, 3.0, 1.5 + CLOSE, 1.5, 1))
	return out


## A clockwork walk: each limb jumps to where it is going and waits there. At rest the
## skull ticks from side to side.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var idle := 1.0 - walk
	var tick := roundf(sin(v._breath * 0.7) * 2.0) * 0.5
	var snap := smoothstep(0.0, 0.08, fposmod(v._breath * 0.7, 1.0))
	out["head"] = Vector3(0.0, tick * 0.24, tick * 0.1 * snap) * idle
	if walk <= 0.0:
		return
	var k := walk * (0.8 + 0.4 * run)
	var step := clampf(sin(beat) * 2.6, -1.0, 1.0)
	out["roll"] = step * 0.07 * k
	out["chest"] = Vector3(0.12, step * 0.2, 0) * k
	out["head"] = Vector3(-0.1, -step * 0.2, step * 0.12) * k
	out["arm_l"] = Vector3(step * 0.4, 0, 0.12) * k
	out["arm_r"] = Vector3(-step * 0.25 + 0.2, 0, -0.16) * k


## One rib of a giant, 1 m tall, bending over towards +Z, small bones broken up at its foot.
static func _rib() -> ArrayMesh:
	return BossProps.mesh("bone_lord_rib", func(b: BossProps.Build) -> void:
		b.limb([Vector3(0, -0.1, 0), Vector3(0, 0.25, -0.16), Vector3(0, 0.55, -0.16), Vector3(0, 0.82, 0.0), Vector3(0, 1.0, 0.26), Vector3(0, 1.04, 0.5)], 0.105, 0.012, SHADE, BONE, 7)
		for i in 5:
			var a := TAU * float(i) / 5.0 + 0.5
			var out := Vector3(cos(a), 0, sin(a))
			b.shard(out * 0.26, 0.055, 0.2 + 0.1 * float(i % 3), GRAVE, BONE, out * 0.14, 4))


## A thigh bone, 1 m long, standing on one head.
static func _femur() -> ArrayMesh:
	return BossProps.mesh("bone_lord_femur", func(b: BossProps.Build) -> void:
		b.limb([Vector3(0, 0.1, 0), Vector3(0.015, 0.5, 0), Vector3(0, 0.9, 0)], 0.085, 0.085, SHADE, BONE, 7)
		for x: float in [-1.0, 1.0]:
			b.ball(Vector3(0.09 * x, 0.08, 0), Vector3(0.13, 0.12, 0.12), SHADE.darkened(0.15), SHADE, 7, 4)
			b.ball(Vector3(0.09 * x, 0.94, 0), Vector3(0.13, 0.12, 0.12), BONE, BONE.lightened(0.3), 7, 4))


## A skull as wide as 1 m, looking +Z, its eyes alight.
static func _skull() -> ArrayMesh:
	return BossProps.mesh("bone_lord_skull", func(b: BossProps.Build) -> void:
		b.ball(Vector3(0, 0.12, 0), Vector3(0.52, 0.46, 0.5), SHADE.lightened(0.1), BONE, 14, 9)
		b.lathe([Vector2(0.22, -0.52), Vector2(0.3, -0.46), Vector2(0.32, -0.2)], [SHADE, BONE, BONE], 9)
		for x: float in [-1.0, 1.0]:
			b.ball(Vector3(0.2 * x, 0.06, 0.4), Vector3(0.15, 0.15, 0.1), GRAVE, GRAVE, 8, 4)
			b.ball(Vector3(0.2 * x, 0.05, 0.47), Vector3(0.07, 0.07, 0.05), BLOOD, EMBER, 6, 4)
		for i in 5:
			b.shard(Vector3((float(i) - 2.0) * 0.1, -0.44, 0.3 - 0.03 * absf(float(i) - 2.0)), 0.045, 0.2, GRAVE, BONE, Vector3.ZERO, 4))


## A finger of the great hand, 1 m tall: three joints and a claw, curling towards +Z.
static func _finger() -> ArrayMesh:
	return BossProps.mesh("bone_lord_finger", func(b: BossProps.Build) -> void:
		var j := [Vector3(0, -0.15, 0.0), Vector3(0, 0.36, -0.14), Vector3(0, 0.7, -0.06), Vector3(0, 0.92, 0.14), Vector3(0, 0.98, 0.42)]
		var wide := [0.1, 0.085, 0.068]
		for i in 3:
			var a: Vector3 = j[i]
			var c: Vector3 = j[i + 1]
			var w: float = wide[i]
			b.limb([a, a.lerp(c, 0.2), a.lerp(c, 0.8), c], w, w * 0.85, SHADE.lerp(BONE, 0.25 * float(i)), BONE, 7)
			b.ball(c, Vector3(1.2, 0.95, 1.2) * w * 1.15, SHADE, BONE.lightened(0.1), 10, 6)
		b.limb([j[3], (j[3] as Vector3).lerp(j[4], 0.5) + Vector3(0, 0.05, 0), j[4]], 0.075, 0.004, GRAVE, BLOOD, 6)
		for i in 6:
			var a := TAU * float(i) / 6.0
			var out := Vector3(cos(a), 0, sin(a))
			b.shard(out * 0.2, 0.07, 0.12 + 0.07 * float(i % 2), GRAVE, SHADE, out * 0.12, 4))


## Splinters and grave earth thrown up round a hole.
static func _burst() -> ArrayMesh:
	return BossProps.mesh("bone_lord_burst", func(b: BossProps.Build) -> void:
		for i in 9:
			var a := TAU * float(i) / 9.0
			var out := Vector3(cos(a), 0, sin(a))
			b.shard(out * 0.6, 0.07, 0.3 + 0.13 * float((i * 2) % 3), GRAVE, BONE if i % 3 != 0 else BLOOD, out * 0.38, 4)
		for i in 7:
			var a := TAU * float(i) / 7.0 + 0.2
			b.ball(Vector3(cos(a) * 0.62, 0.05, sin(a) * 0.62), Vector3(0.25, 0.12, 0.25), GRAVE, SHADE, 8, 4))


## Cold red fire round a hand.
static func _flame() -> ArrayMesh:
	return BossProps.mesh("bone_lord_flame", func(b: BossProps.Build) -> void:
		for i in 7:
			var a := TAU * float(i) / 7.0
			var out := Vector3(cos(a), 0, sin(a))
			b.leaf(out * 0.5 + Vector3(0, -0.5, 0), out * 0.3 + Vector3(0, 0.75 + 0.35 * float(i % 3), 0), Vector3(-sin(a), 0, cos(a)) * 0.42, Color(BLOOD, 0.85), Color(EMBER, 0.15), 0.35, out * 0.22))


## A thigh bone sticks in the ground beside the middle, where nobody's face is.
static func _aside(i: int, r: float) -> Vector3:
	return Vector3(cos(float(i) * 1.9), 0, sin(float(i) * 1.9)) * r * 0.45 + Vector3(0, -0.15, 0)


static func _from_sky(parent: Node3D, shot: Dictionary, i: int, from: Vector3, secs: float) -> void:
	var skull := i % 4 == 1
	var r: float = shot.r
	# A skull comes down on its teeth, a thigh bone turning over and over.
	BossProps.throw(parent, _skull() if skull else _femur(), from, shot.pos + (Vector3(0, r * 0.42, 0) if skull else _aside(i, r)), secs, 1.6, {"size": r * (1.0 if skull else 1.25), "spin": 0.0 if skull else 2.0, "yaw": atan2((shot.pos - from).x, (shot.pos - from).z) if skull else float(i) * 1.9})


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var parent := cast.mob.get_parent() as Node3D
	var h := v.height
	match cast.key:
		"bone_spikes":
			# The blade burns; the earth round him already moves.
			BossProps.follow(cast, _flame(), func() -> Vector3: return v.bone_at("hand_r"), {"size": h * 0.13, "rise": cast.windup * 0.6, "spin": 1.0, "mat": BossProps.glow()})
			BossProps.crowd(cast, _burst(), Vector3.ZERO, _circle(7, h * 0.42, 0.34), cast.windup * 0.55, {"hold": 0.4, "rise": 0.1})
		"bone_rain":
			# They leave the graves for a place over his crown, and wait for the beat.
			for i in cast.shots.size():
				var shot: Dictionary = cast.shots[i]
				var a := TAU * float(i) / float(cast.shots.size())
				var over := cast.mob.global_position + Vector3(cos(a), 0, sin(a)) * h * 0.52
				var up := over + Vector3(0, h * (1.06 + 0.12 * float(i % 2)), 0)
				var skull := i % 4 == 1
				var leave := maxf(float(shot.at) - 0.42, 0.25)
				var bone := BossProps.put(cast, _skull() if skull else _femur(), Vector3.ZERO, {"world": true, "size": float(shot.r) * (0.62 if skull else 0.8), "yaw": a, "lean": 0.7})
				bone.global_position = over
				bone.set_meta("waits", true)
				var t := bone.create_tween()
				t.tween_property(bone, "global_position", up, 0.32 + 0.04 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				var turn := bone.create_tween()
				turn.tween_property(bone, "rotation:y", a + 5.0, leave)
				turn.tween_callback(func() -> void:
					_from_sky(parent, shot, i, up, float(shot.at) - leave)
					bone.queue_free())
		_:
			BossProps.follow(cast, _flame(), func() -> Vector3: return v.bone_at("hand_l") - Vector3(0, 0.1, 0), {"size": h * 0.15, "rise": cast.windup * 0.7, "spin": 1.0, "mat": BossProps.glow()})
			BossProps.crowd(cast, _burst(), Vector3.ZERO, _circle(6, h * 0.36, 0.3), cast.windup * 0.4, {"hold": 0.5, "rise": 0.1})


## The blood in him lights up between the bones.
func tick(cast: BossCast, charge: float, _held: bool) -> void:
	cast.mob.visual.cast_glow(BLOOD, 0.4 * charge)


static func _circle(n: int, radius: float, size: float) -> Array:
	var out: Array = []
	for i in n:
		var a := TAU * float(i) / float(n)
		out.append(Transform3D(Basis(Vector3.UP, a * 2.0).scaled(Vector3.ONE * size), Vector3(cos(a), 0, sin(a)) * radius))
	return out


func release(cast: BossCast) -> bool:
	# What had gathered goes with the blow; a short red flash instead of a white body.
	for c in cast.get_children():
		if c is GeometryInstance3D and not c is Label3D and not c.has_meta("waits"):
			c.queue_free()
	cast.mob.visual.flash.call_deferred(Color("5a1220"), 0.22)
	if cast.key == "bone_spikes":
		VfxKit.slam(cast.mob.get_parent() as Node3D, cast.mob.global_position + Vector3(0, 0.05, 0), BLOOD, 3.0)
	return true


## Which way finger [param i] looks (to the middle of the hand), from where it stands
## (from the king) alone: a mirror knows no more than that.
static func _inward(out: Vector3, i: int) -> float:
	var a := deg_to_rad(FINGERS[i])
	var across := SPAN * sin(a)
	var reach := sqrt(maxf(out.length_squared() - across * across, 0.0))
	var f := atan2(out.x, out.z) - atan2(across, reach)
	return f + a + PI


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"bone_spikes":
			var tall := r * (2.5 + 0.35 * float(i % 2))
			BossProps.pop(parent, _rib(), pos + out.normalized() * r * 0.3, {"size": Vector3(r * 2.1, tall, r * 2.1), "yaw": yaw + PI, "rise": 0.12, "hold": 0.75, "sink": 0.3})
			BossProps.pop(parent, _burst(), pos, {"size": r * 0.8, "yaw": yaw, "rise": 0.1, "hold": 0.12, "sink": 0.35})
		"bone_rain":
			BossProps.pop(parent, _burst(), pos, {"size": r * 0.95, "yaw": float(i), "rise": 0.1, "hold": 0.15, "sink": 0.35})
			var skull := i % 4 == 1
			BossProps.pop(parent, _skull() if skull else _femur(), pos + (Vector3(0, r * 0.4, 0) if skull else _aside(i, r)), {"size": r * (1.0 if skull else 1.25), "yaw": yaw if skull else float(i) * 1.9, "lean": 0.16 if skull else 0.3, "rise": 0.03, "hold": 0.3, "sink": 0.3})
		"bone_lord:ult":
			if i < FINGERS.size():
				var size: float = SPAN * [0.94, 1.08, 1.12, 1.02, 0.8][i]
				var finger := BossProps.pop(parent, _finger(), pos, {"size": size, "yaw": _inward(out, i), "tilt": -0.2, "rise": 0.16, "hold": CLOSE + 0.3, "sink": 0.35, "must": true})
				var grip := finger.create_tween()
				grip.tween_property(finger, "rotation:x", -0.3, CLOSE - 0.12).set_delay(0.03)
				grip.tween_property(finger, "rotation:x", 0.62, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				BossProps.pop(parent, _burst(), pos, {"size": r * 0.9, "yaw": float(i), "rise": 0.1, "hold": 0.2, "sink": 0.35})
			else:
				VfxKit.slam(parent, pos + Vector3(0, 0.05, 0), BLOOD, r)
				BossProps.pop(parent, _burst(), pos, {"size": Vector3(r, r * 0.8, r), "yaw": yaw, "rise": 0.1, "hold": 0.25, "sink": 0.4})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	var parent := mob.get_parent() as Node3D
	var p := at * Vector3(1, 0, 1)
	var way := p - mob.global_position
	VfxKit.slash_arc(parent, p + Vector3(0, 1.1, 0), atan2(way.x, way.z), BLOOD, 2.0)
	BossProps.pop(parent, _burst(), p, {"size": 0.7, "rise": 0.08, "hold": 0.08, "sink": 0.25})


func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	for ring in mini(phase, 1) + 1:
		var n := 7 + 2 * ring
		var places: Array = []
		for i in n:
			var a := TAU * float(i) / float(n) + 0.3 * float(ring)
			var s := 1.6 + 0.5 * float(ring * phase) + 0.35 * float(i % 2)
			places.append(Transform3D(Basis(Vector3.UP, PI * 0.5 - a).scaled(Vector3.ONE * s), Vector3(cos(a), 0, sin(a)) * (mob.body_radius() + 1.7 + 2.0 * float(ring))))
		BossProps.crowd(parent, _finger(), mob.global_position, places, 0.45, {"rise": 0.12, "hold": 0.9, "sink": 0.3})
