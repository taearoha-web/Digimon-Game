extends BossActs
## The blood king of the party raid: a berserker in a crown. No stance, no plan: he pounds with
## both fists till the floor gives, howls the blood up into the sky and tears it down again,
## shuts himself in his wings and goes off like a wound. RaidBoss runs the fight (its circles
## and its hits); here is how he does it.
##   raid_buster   fists clad in clotted blood, over the head and down: three blows, and fangs
##                 race over the ground to the one he hates
##   raid_rain     he howls; drops of blood climb out of the ground; he hooks the sky and
##                 rips it down, a lance on every circle
##   raid_nova     blood crawls home from the rim while he curls up; it leaves him all at once

const CLOT := Color("3a0a18")
const BLOOD := Color("c81f34")
const HOT := Color("ff5a3a")
const EMBER := Color("ffc46a")
const BONE := Color("fff0c8")
const TALL := 2.92

const POSES := {
	# How he waits: bent over his own weight, claws open, the sword dragging.
	"hunch": {"arms": Vector3(-22, 0, 34), "hand_l": Vector3(-20, 0, 0), "chest": Vector3(26, 0, 0), "head": Vector3(-22, 0, 0), "legs": Vector3(0, 0, 9), "wings": Vector3(0, 34, -14), "squash": 0.93, "pitch": 6.0, "hand_r": Vector3(93, 4, -2)},
	# The buster: both fists over the head, down on the ground, then again, and again.
	"fists_up": {"arms": Vector3(-170, 0, 2), "chest": Vector3(-22, 0, 0), "head": Vector3(-6, 0, 0), "legs": Vector3(0, 0, 6), "wings": Vector3(0, 14, 30), "wings2": Vector3(0, 0, 22), "up": 0.035, "squash": 1.1, "pitch": -9.0, "eyes": 1.3, "shake": 0.5, "s:sway_fire": Vector3(1.5, 1.5, 1.5), "hand_r": Vector3(106, 6, -15)},
	"pound": {"arms": Vector3(-64, -8, 4), "chest": Vector3(36, 0, 0), "head": Vector3(-32, 0, 0), "legs": Vector3(-4, 0, 15), "wings": Vector3(0, -10, -22), "up": -0.01, "squash": 0.83, "pitch": 13.0, "fwd": 0.15, "eyes": 1.3, "hand_r": Vector3(62, -5, -2)},
	"raise_l": {"arm_l": Vector3(-168, 0, 8), "arm_r": Vector3(-52, 0, -12), "chest": Vector3(6, 26, 6), "head": Vector3(-18, -20, 0), "legs": Vector3(-4, 0, 14), "wings": Vector3(0, 10, 14), "squash": 0.97, "pitch": 4.0, "fwd": 0.13, "eyes": 1.35, "s:sway_fire": Vector3(1.5, 1.5, 1.5), "hand_r": Vector3(76, -7, 26)},
	"pound_l": {"arm_l": Vector3(-62, -12, 0), "arm_r": Vector3(-96, 0, -26), "chest": Vector3(36, -26, 0), "head": Vector3(-28, 22, 0), "legs": Vector3(-4, 0, 15), "wings": Vector3(0, -6, -20), "up": -0.01, "squash": 0.83, "pitch": 13.0, "fwd": 0.17, "eyes": 1.35, "hand_r": Vector3(57, -2, 3)},
	"raise_r": {"arm_r": Vector3(-168, 0, -8), "arm_l": Vector3(-52, 0, 14), "chest": Vector3(6, -26, -6), "head": Vector3(-18, 20, 0), "legs": Vector3(-4, 0, 14), "wings": Vector3(0, 10, 14), "squash": 0.98, "pitch": 4.0, "fwd": 0.14, "eyes": 1.35, "s:sway_fire": Vector3(1.6, 1.6, 1.6), "hand_r": Vector3(77, -7, 7)},
	"pound_r": {"arm_r": Vector3(-58, 10, 0), "arm_l": Vector3(-20, 0, 46), "chest": Vector3(38, 28, 0), "head": Vector3(-30, -22, 0), "legs": Vector3(-4, 0, 16), "wings": Vector3(0, -14, -26), "up": -0.012, "squash": 0.8, "pitch": 14.0, "fwd": 0.18, "eyes": 1.35, "shake": 0.4, "hand_r": Vector3(56, -15, 8)},
	# The rain: he howls at the sky until it answers, hooks his claws in it and tears it down.
	"howl": {"arms": Vector3(34, 0, 58), "hand_l": Vector3(-40, 0, 0), "chest": Vector3(-20, 0, 0), "head": Vector3(-36, 0, 0), "legs": Vector3(0, 0, 12), "wings": Vector3(0, 20, 24), "wings2": Vector3(0, 0, 18), "squash": 1.07, "pitch": -6.0, "eyes": 0.15, "shake": 0.7, "sway": 2.5, "s:sway_fire": Vector3(1.8, 1.8, 1.8), "hand_r": Vector3(156, -15, -29)},
	"hook_sky": {"arms": Vector3(-172, 0, 28), "hand_l": Vector3(30, 0, 0), "chest": Vector3(-18, 0, 0), "head": Vector3(-28, 0, 0), "legs": Vector3(0, 0, 12), "wings": Vector3(0, 10, 36), "wings2": Vector3(0, 0, 28), "up": 0.03, "squash": 1.12, "pitch": -5.0, "eyes": 1.35, "shake": 0.8, "s:sway_fire": Vector3(1.6, 1.6, 1.6), "hand_r": Vector3(151, -14, -30)},
	"tear_down": {"arms": Vector3(-34, 0, 30), "hand_l": Vector3(-30, 0, 0), "chest": Vector3(36, 0, 0), "head": Vector3(-26, 0, 0), "legs": Vector3(-4, 0, 16), "wings": Vector3(0, -6, -30), "squash": 0.82, "pitch": 10.0, "fwd": 0.06, "up": -0.01, "eyes": 1.35, "hand_r": Vector3(79, -11, -11)},
	# The nova: shut like a fist in his own wings, shaking; then everything opens.
	"curl": {"arms": Vector3(-88, -52, 0), "chest": Vector3(14, 0, 0), "head": Vector3(26, 0, 0), "legs": Vector3(-18, 0, 6), "wings": Vector3(0, -92, -24), "wings2": Vector3(0, -30, -14), "squash": 0.88, "pitch": 2.0, "up": -0.02, "eyes": 0.1, "shake": 0.4, "s:sway_fire": Vector3(0.6, 0.6, 0.6), "hand_r": Vector3(76, 35, -12)},
	"curl_tight": {"arms": Vector3(-96, -66, 0), "chest": Vector3(20, 0, 0), "head": Vector3(34, 0, 0), "legs": Vector3(-34, 0, 8), "wings": Vector3(0, -108, -34), "wings2": Vector3(0, -46, -18), "squash": 0.78, "grow": 0.95, "pitch": 3.0, "up": -0.045, "eyes": 0.08, "shake": 1.0, "s:sway_fire": Vector3(0.35, 0.35, 0.35), "hand_r": Vector3(92, 41, -17)},
	"explode": {"arms": Vector3(12, 0, 112), "chest": Vector3(-20, 0, 0), "head": Vector3(-26, 0, 0), "legs": Vector3(0, 0, 20), "wings": Vector3(0, 4, 44), "wings2": Vector3(0, 0, 34), "up": 0.07, "grow": 1.1, "squash": 1.12, "pitch": -5.0, "eyes": 1.35, "shake": 0.6, "sway": 3.0, "s:sway_fire": Vector3(1.8, 1.8, 1.8), "hand_r": Vector3(150, 40, -6)},
	# The plain blows: a haymaker and its brother; both claws and the forehead.
	"hay_in": {"arm_l": Vector3(34, 0, 72), "arm_r": Vector3(-44, 0, -18), "chest": Vector3(4, 50, 0), "head": Vector3(-6, -40, 0), "yaw": 12.0, "legs": Vector3(0, 0, 8), "wings": Vector3(0, 26, 4), "eyes": 1.2, "squash": 0.95, "hand_r": Vector3(17, -35, -1)},
	"hay": {"arm_l": Vector3(-92, -42, 14), "arm_r": Vector3(36, 0, -34), "chest": Vector3(20, -52, 0), "head": Vector3(-14, 34, 0), "yaw": -16.0, "leg_l": Vector3(-30, 0, 6), "leg_r": Vector3(26, 0, -6), "wings": Vector3(0, 10, -8), "fwd": 0.13, "pitch": 7.0, "eyes": 1.35, "hand_r": Vector3(64, -37, 25)},
	"hay_2": {"arm_r": Vector3(-92, 40, -10), "arm_l": Vector3(34, 0, 36), "chest": Vector3(22, 50, 0), "head": Vector3(-14, -34, 0), "yaw": 14.0, "leg_r": Vector3(-30, 0, -6), "leg_l": Vector3(26, 0, 6), "wings": Vector3(0, 10, -8), "fwd": 0.17, "pitch": 9.0, "eyes": 1.35, "hand_r": Vector3(71, 2, 6)},
	"claws_in": {"arms": Vector3(-146, 0, 50), "hand_l": Vector3(24, 0, 0), "chest": Vector3(-24, 0, 0), "head": Vector3(-24, 0, 0), "legs": Vector3(0, 0, 8), "wings": Vector3(0, 18, 28), "wings2": Vector3(0, 0, 14), "up": 0.02, "pitch": -7.0, "eyes": 1.25, "hand_r": Vector3(127, 3, -36)},
	"claws": {"arms": Vector3(-58, -28, 0), "hand_l": Vector3(-30, 0, 0), "chest": Vector3(34, 0, 0), "head": Vector3(14, 0, 0), "leg_l": Vector3(-32, 0, 8), "leg_r": Vector3(26, 0, -8), "wings": Vector3(0, -8, -22), "fwd": 0.18, "pitch": 12.0, "squash": 0.92, "hand_r": Vector3(81, -1, -20)},
	# The rage: he swings at nothing, left and right, then screams it into their faces.
	"rage_l": {"arm_l": Vector3(-66, 30, 64), "arm_r": Vector3(-40, 30, -10), "chest": Vector3(20, 40, -6), "head": Vector3(-12, -8, -12), "yaw": 14.0, "legs": Vector3(0, 0, 12), "wings": Vector3(0, 10, 20), "roll": -5.0, "eyes": 1.3, "squash": 0.94, "hand_r": Vector3(9, -55, 1)},
	"rage_r": {"arm_r": Vector3(-66, -30, -64), "arm_l": Vector3(-40, -30, 10), "chest": Vector3(20, -40, 6), "head": Vector3(-12, 8, 12), "yaw": -14.0, "legs": Vector3(0, 0, 12), "wings": Vector3(0, 10, 20), "roll": 5.0, "eyes": 1.3, "squash": 0.94, "hand_r": Vector3(10, -30, -103)},
	"scream": {"arms": Vector3(44, 0, 52), "hand_l": Vector3(-50, 0, 0), "chest": Vector3(30, 0, 0), "head": Vector3(-40, 0, 0), "legs": Vector3(0, 0, 16), "wings": Vector3(0, -14, 46), "wings2": Vector3(0, -10, 34), "pitch": 8.0, "fwd": 0.08, "squash": 0.94, "eyes": 1.35, "shake": 1.0, "sway": 3.0, "s:sway_fire": Vector3(1.65, 1.65, 1.65), "hand_r": Vector3(44, -29, -208)},
	# At rest: the neck cracked to one side and the other; the sword ground on the stones.
	"crack_l": {"head": Vector3(2, 0, 30), "chest": Vector3(8, 0, -5), "arms": Vector3(-8, 0, 22), "eyes": 0.4, "wings": Vector3(0, 16, -6)},
	"crack_r": {"head": Vector3(2, 0, -30), "chest": Vector3(8, 0, 5), "arms": Vector3(-8, 0, 22), "eyes": 0.4, "wings": Vector3(0, 16, -6)},
	"grind": {"arm_r": Vector3(-18, 0, -36), "arm_l": Vector3(-10, 0, 20), "chest": Vector3(16, -20, 0), "head": Vector3(6, 12, 0), "eyes": 0.5, "wings": Vector3(0, 30, -10), "hand_r": Vector3(98, 12, -29)},
	"grind_2": {"arm_r": Vector3(-26, 24, -14), "arm_l": Vector3(-10, 0, 20), "chest": Vector3(18, 14, 0), "head": Vector3(6, -8, 0), "eyes": 0.6, "wings": Vector3(0, 30, -10), "hand_r": Vector3(109, 1, -4)},
	# The fall: he will not have it. One claw still reaches out; then the knees, then his side.
	"reel": {"arms": Vector3(-30, 0, 78), "chest": Vector3(-22, 18, 0), "head": Vector3(-22, -10, 10), "pitch": -14.0, "fwd": -0.05, "wings": Vector3(0, 10, 36), "wings2": Vector3(0, 0, 20), "eyes": 1.35, "shake": 0.8, "s:sway_fire": Vector3(1.6, 1.6, 1.6), "hand_r": Vector3(99, 2, 48)},
	"reach": {"arm_l": Vector3(-104, -6, 0), "hand_l": Vector3(-24, 0, 0), "arm_r": Vector3(26, 0, -30), "chest": Vector3(24, -24, 0), "head": Vector3(-26, 16, 0), "leg_l": Vector3(-34, 0, 8), "leg_r": Vector3(28, 0, -8), "pitch": 9.0, "fwd": 0.12, "wings": Vector3(0, 30, -16), "eyes": 1.2, "shake": 0.5, "s:sway_fire": Vector3(0.8, 0.8, 0.8), "hand_r": Vector3(64, 5, 2)},
	"knees": {"arm_l": Vector3(-50, 0, 10), "arm_r": Vector3(10, 0, -26), "chest": Vector3(30, -10, 0), "head": Vector3(20, 8, 0), "legs": Vector3(-62, 0, 14), "up": -0.12, "pitch": 6.0, "fwd": 0.12, "wings": Vector3(0, 40, -44), "wings2": Vector3(0, 20, -30), "eyes": 0.5, "s:sway_fire": Vector3(0.4, 0.4, 0.4), "hand_r": Vector3(68, -1, 7)},
	"down": {"arm_l": Vector3(-70, 0, -20), "arm_r": Vector3(-40, 0, -30), "chest": Vector3(26, 0, -8), "head": Vector3(16, 0, -14), "legs": Vector3(-34, 0, 8), "roll": 76.0, "up": 0.12, "fwd": 0.08, "wings": Vector3(0, 50, -50), "wings2": Vector3(0, 30, -34), "eyes": 0.08, "sway": 0.2, "s:sway_fire": Vector3(0.05, 0.05, 0.05), "hand_r": Vector3(3, -1, -26)},
}

const ACTS := {
	"raid_buster": {"windup": [["hunch", 0.3], ["fists_up", 0.7, BACK]], "release": [
		["pound", 0.08, IN], ["pound", 0.12], ["raise_l", 0.14, OUT], ["pound_l", 0.08, IN], ["pound_l", 0.06], ["raise_r", 0.16, OUT], ["pound_r", 0.09, IN], ["pound_r", 0.4], ["rest", 0.4]]},
	"raid_rain": {"windup": [["hunch", 0.16], ["howl", 0.24, BACK], ["howl", 0.32], ["hook_sky", 0.28]], "release": [["tear_down", 0.1, IN], ["tear_down", 0.5], ["rest", 0.45]]},
	"raid_nova": {"windup": [["curl", 0.35], ["curl_tight", 0.65]], "release": [["explode", 0.1, OUT], ["explode", 0.6], ["hunch", 0.3], ["rest", 0.35]]},
	"attack": [
		{"windup": [["hay_in", 1.0]], "release": [["hay", 0.07, IN], ["hay", 0.07], ["hay_2", 0.12, IN], ["hay_2", 0.12], ["rest", 0.32]]},
		{"windup": [["claws_in", 1.0, BACK]], "release": [["claws", 0.07, IN], ["claws", 0.2], ["rest", 0.32]]},
	],
	"roar": {"play": [["hunch", 0.16], ["rage_l", 0.12, OUT], ["rage_r", 0.17, OUT], ["rage_l", 0.17, OUT], ["hunch", 0.1], ["scream", 0.12, BACK], ["scream", 0.65], ["rest", 0.35]]},
	"fidget": [
		{"play": [["crack_l", 0.3], ["crack_l", 0.15], ["crack_r", 0.16, BACK], ["crack_r", 0.35], ["rest", 0.35]]},
		{"play": [["grind", 0.4], ["grind_2", 0.5], ["grind", 0.4], ["rest", 0.4]]},
	],
	"die": {"play": [["reel", 0.14, OUT], ["reach", 0.26, OUT], ["reach", 0.2], ["knees", 0.22, IN], ["down", 0.3, IN], ["down", 0.12]]},
	"rear": {"windup": [["claws_in", 1.0, BACK]], "release": [["claws", 0.08, IN], ["claws", 0.3], ["rest", 0.4]]},
	"crouch": {"windup": [["curl", 0.4], ["curl_tight", 0.6]], "release": [["explode", 0.1, OUT], ["explode", 0.4], ["rest", 0.4]]},
	"raise": {"windup": [["howl", 0.4], ["hook_sky", 0.6]], "release": [["tear_down", 0.1, IN], ["tear_down", 0.35], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


## RaidBoss casts for him: no kit.
func kit(_template: Dictionary) -> Array[String]:
	return []


## Never upright: he heaves for breath where he stands, and lurches when he comes.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var heave := sin(v._breath * 2.6)
	var k := walk * (0.8 + 0.5 * run)
	out["chest"] = Vector3(0.14 + 0.05 * heave + 0.2 * k, sin(beat) * 0.2 * k, 0)
	out["head"] = Vector3(-0.12 - 0.16 * k, 0, sin(beat) * 0.06 * k)
	out["arm_l"] = Vector3(-0.1 - 0.35 * k, 0, 0.22 + 0.05 * heave + 0.2 * k)
	out["arm_r"] = Vector3(-0.1 + 0.1 * k, 0, -0.22 - 0.05 * heave - 0.2 * k)
	out["wing_l"] = Vector3(0, 0.25 + 0.2 * k, -0.1 + 0.06 * heave)
	out["wing_r"] = Vector3(0, -0.25 - 0.2 * k, 0.1 - 0.06 * heave)
	out["roll"] = sin(beat) * 0.09 * k
	out["pitch"] = 0.06 * k


# ---------------------------------------------------------------------------
# What his rage is made of
# ---------------------------------------------------------------------------

## Blood gone hard: three hooked fangs out of one clot, leaning to +Z.
static func _fang() -> ArrayMesh:
	return BossProps.mesh("raid_king_fang", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3(0.62, 0.2, 0.46), CLOT.darkened(0.3), CLOT.lerp(BLOOD, 0.35), 7, 3)
		for k: Array in [[0.0, 0.0, 2.5, 0.3], [-0.38, -0.12, 1.2, 0.19], [0.4, 0.05, 1.45, 0.19]]:
			var foot := Vector3(k[0], 0, k[1])
			var tall: float = k[2]
			var mid := foot + Vector3(float(k[0]) * 0.5, tall * 0.5, -0.12 * tall)
			b.limb([foot, foot.lerp(mid, 0.5) + Vector3(0, 0, -0.03), mid], float(k[3]), float(k[3]) * 0.72, CLOT.darkened(0.2), BLOOD, 6)
			b.limb([mid, mid + Vector3(float(k[0]) * 0.2, tall * 0.32, 0.1 * tall), mid + Vector3(0, tall * 0.5, 0.34 * tall)], float(k[3]) * 0.72, 0.0, HOT, BONE, 6))


## A fist's worth of clotted blood: a mace head, spikes every way.
static func _gauntlet() -> ArrayMesh:
	return BossProps.mesh("raid_king_gauntlet", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3.ONE * 0.8, CLOT, BLOOD, 8, 5)
		for i in 11:
			var y := 1.0 - 2.0 * (float(i) + 0.5) / 11.0
			var a := float(i) * 2.39996
			var out := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
			b.limb([out * 0.6, out * 1.0 + Vector3(0, 0.05, 0), out * 1.45], 0.26, 0.0, BLOOD, BONE, 5))


## The floor split by a fist: burning cracks running out of a black hole.
static func _crack() -> ArrayMesh:
	return BossProps.mesh("raid_king_crack", func(b: BossProps.Build) -> void:
		for layer: Array in [[0.17, 0.05, HOT, EMBER], [0.1, 0.065, CLOT, Color("1a0509")]]:
			for i in 7:
				var a := TAU * float(i) / 7.0 + 0.2 * sin(float(i) * 3.1)
				var p := Vector3(0, layer[1], 0)
				var w: float = float(layer[0]) * 1.5
				for s in 3:
					var bend := a + 0.45 * sin(float(i * 5 + s * 3))
					var q := p + Vector3(cos(bend), 0, sin(bend)) * (0.42 if i % 2 == 0 else 0.32)
					var side := Vector3(-sin(bend), 0, cos(bend))
					var w2 := float(layer[0]) * (1.0 - 0.5 * float(s))
					b._quad(p - side * w, p + side * w, q + side * w2, q - side * w2, layer[3], layer[2])
					p = q
					w = w2)


## A lance of blood, its point on y 0, the drop it was still trailing behind.
static func _lance() -> ArrayMesh:
	return BossProps.mesh("raid_king_lance", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(0, 0), Vector2(0.24, 0.8), Vector2(0.3, 1.15), Vector2(0.17, 1.7), Vector2(0.07, 2.7), Vector2(0, 4.0)], [EMBER, HOT, BLOOD, BLOOD, CLOT], 8)
		for i in 4:
			var a := TAU * float(i) / 4.0
			var out := Vector3(cos(a), 0, sin(a))
			b.limb([out * 0.2 + Vector3(0, 1.0, 0), out * 0.52 + Vector3(0, 1.35, 0), out * 0.56 + Vector3(0, 1.85, 0)], 0.1, 0.0, BLOOD, HOT, 4))


## Where it lands: a crown of blood thrown up, a pool under it.
static func _splash() -> ArrayMesh:
	return BossProps.mesh("raid_king_splash", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(1.0, 0.0), Vector2(0.96, 0.07), Vector2(0.6, 0.1), Vector2(0.0, 0.08)], [HOT, BLOOD.lerp(CLOT, 0.5), CLOT, CLOT.darkened(0.4)], 18)
		for i in 9:
			var a := TAU * float(i) / 9.0
			var out := Vector3(cos(a), 0, sin(a))
			var big := 1.0 if i % 2 == 0 else 0.66
			b.limb([out * 0.6, out * 0.78 + Vector3(0, 0.38 * big, 0), out * 1.0 + Vector3(0, 0.82 * big, 0)], 0.2, 0.0, BLOOD, HOT if i % 2 == 0 else EMBER, 5))


static func _drop() -> ArrayMesh:
	return BossProps.mesh("raid_king_drop", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(0, -0.5), Vector2(0.3, -0.3), Vector2(0.36, 0.0), Vector2(0.18, 0.5), Vector2(0, 1.3)], [CLOT, BLOOD, HOT, HOT, EMBER], 6))


## Fangs in a circle, leaning out of it (or, [param far] below zero, into it).
static func _ring(n: int, far: float, size: float, lean: float) -> Array:
	var places: Array = []
	for i in n:
		var a := TAU * (float(i) + 0.5) / float(n)
		places.append(Transform3D((Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, lean)).scaled(Vector3.ONE * size), Vector3(sin(a), 0, cos(a)) * far))
	return places


static func _flat(v: Vector3) -> Vector3:
	return v * Vector3(1, 0, 1)


static func _ahead(mob: Mob) -> Vector3:
	return Vector3(sin(mob.visual.rotation.y), 0, cos(mob.visual.rotation.y))


## Drops of blood moved by [param go] (i, u 0..1 -> Transform3D) for the whole wind-up.
static func _drops(cast: BossCast, n: int, go: Callable) -> void:
	if not VfxBudget.can_decorate():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _drop()
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = BossProps.glow()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cast.add_child(mi)
	var step := func(u: float) -> void:
		for i in n:
			mm.set_instance_transform(i, go.call(i, u))
	step.call(0.0)
	var t := mi.create_tween()
	t.tween_method(step, 0.0, 1.0, cast.windup)
	t.tween_callback(mi.hide)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	match cast.key:
		"raid_buster":
			for hand: String in ["hand_l", "hand_r"]:
				BossProps.follow(cast, _gauntlet(), func() -> Vector3: return v.bone_at(hand, Vector3(0, -0.09, 0.04) / TALL), {"size": v.height * 0.105, "rise": cast.windup * 0.8})
		"raid_rain":
			# Whom it will fall on (RaidBoss has its circles, a mirror was told them).
			if cast.shots.is_empty() and cast.mob is RaidBoss:
				for t: Dictionary in (cast.mob as RaidBoss).telegraphs:
					cast.shots.append({"pos": _flat(t.center), "r": float(t.radius), "at": cast.windup})
			elif cast.shots.is_empty() and is_instance_valid(cast.mob._victim):
				cast.shots.append({"pos": _flat(cast.mob._victim.global_position), "r": RaidBoss.RAIN_RADIUS, "at": cast.windup})
			# The rain goes up before it comes down.
			_drops(cast, 34, func(i: int, u: float) -> Transform3D:
				var a := TAU * fposmod(float(i) * 0.57, 1.0)
				var far := 1.8 + 4.6 * sqrt(float(i) / 34.0)
				var born := 0.6 * fposmod(float(i) * 0.7549, 1.0)
				var k := clampf((u - born) / 0.4, 0.0, 1.0)
				var size := 0.36 * minf(k * 6.0, 1.0) if k < 1.0 else 0.0
				return Transform3D(Basis.from_scale(Vector3(size, size * (1.0 + 2.2 * k), size) + Vector3.ONE * 0.001), Vector3(cos(a) * far, 11.0 * k * k, sin(a) * far)))
		"raid_nova":
			# Blood crawls home from the rim.
			_drops(cast, 40, func(i: int, u: float) -> Transform3D:
				var a := TAU * fposmod(float(i) * 0.57, 1.0) + u * 0.8
				var born := 0.5 * fposmod(float(i) * 0.7549, 1.0)
				var k := clampf((u - born) / 0.5, 0.0, 1.0)
				var size := 0.5 * minf(k * 5.0, 1.0) if k < 1.0 else 0.0
				var lie := Basis(Vector3.UP, -a - PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5)
				return Transform3D(lie.scaled(Vector3.ONE * size + Vector3.ONE * 0.001), Vector3(cos(a), 0, sin(a)) * lerpf(7.3, 1.0, k * k) + Vector3(0, 0.2 + 1.4 * k * k * k, 0)))


func release(cast: BossCast) -> bool:
	var mob := cast.mob
	var parent := mob.get_parent() as Node3D
	var at := _flat(mob.global_position)
	var ahead := _ahead(mob)
	var tall := mob.visual.height
	match cast.key:
		"raid_buster":
			var side := Vector3(ahead.z, 0, -ahead.x) * tall * 0.13
			var hit := at + ahead * tall * 0.36
			for k: Array in [[Vector3.ZERO, 0.0, 0.34], [side, 0.36, 0.26], [-side, 0.67, 0.3]]:
				BossProps.pop(parent, _crack(), hit + k[0], {"size": tall * float(k[2]), "yaw": float(k[1]) * 5.0, "flat": true, "delay": k[1], "rise": 0.08, "hold": 0.8, "sink": 0.3, "mat": BossProps.glow()})
			VfxKit.shockwave(parent, hit + Vector3(0, 0.1, 0), HOT, 3.4)
			_race(parent, hit, _flat(mob._victim.global_position) if is_instance_valid(mob._victim) else at + ahead * 7.0)
		"raid_rain":
			for shot: Dictionary in cast.shots.slice(0, 7):
				var r: float = shot.r
				BossProps.throw(parent, _lance(), shot.pos + Vector3(0, 11, 0) - ahead * 1.5, shot.pos - Vector3(0, 0.15, 0), 0.1, 0.0, {"size": r * 0.5, "keep": 0.3, "mat": BossProps.glow()})
				BossProps.pop(parent, _splash(), shot.pos, {"size": r * 0.8, "delay": 0.07, "rise": 0.12, "hold": 0.4, "sink": 0.4})
		_:
			# Ring after ring of fangs, from his feet to the rim.
			BossProps.crowd(parent, _fang(), at, _ring(7, 3.1, 0.9, 0.3) + _ring(12, 6.3, 1.35, 0.3), 0.2, {"yaw": mob.visual.rotation.y, "rise": 0.1, "hold": 0.5, "sink": 0.35, "must": true})
			BossProps.pop(parent, _splash(), at, {"size": 2.6, "rise": 0.1, "hold": 0.3, "sink": 0.4})
	return true


## Fangs racing over the ground to the one he hates, and shut round him.
static func _race(parent: Node3D, from: Vector3, to: Vector3) -> void:
	var way := to - from
	var yaw := atan2(way.x, way.z)
	var places: Array = []
	var n := clampi(int(way.length() / 1.0), 1, 10)
	for i in n:
		var u := float(i + 1) / float(n + 1)
		places.append(Transform3D(Basis(Vector3.UP, yaw + 0.3 * sin(float(i) * 2.0)).scaled(Vector3.ONE * (0.42 + 0.22 * u)), way * u + Vector3(way.z, 0, -way.x).normalized() * 0.35 * sin(float(i) * 2.6)))
	for shut: Transform3D in _ring(6, -1.7, 0.62, 0.0):
		places.append(shut.translated(way))
	BossProps.crowd(parent, _fang(), from, places, 0.14, {"rise": 0.09, "hold": 0.45, "sink": 0.3, "must": true})


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _splash(), _flat(at), {"size": 0.85, "rise": 0.08, "hold": 0.1, "sink": 0.28})


func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var at := _flat(mob.global_position)
	BossProps.crowd(parent, _fang(), at, _ring(8 + 3 * phase, mob.body_radius() + 1.8 + 0.5 * float(phase), 0.6 + 0.2 * float(phase), 0.35), 0.1, {"yaw": mob.visual.rotation.y, "hold": 0.7, "rise": 0.1})
	BossProps.pop(parent, _crack(), at, {"size": 3.4 + 1.2 * float(phase), "flat": true, "rise": 0.12, "hold": 1.0, "sink": 0.4, "mat": BossProps.glow()})
