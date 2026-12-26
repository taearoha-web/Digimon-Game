extends BossActs
## The dragon of the tomb (สุสานมังกร): dead a thousand years and still on guard. Nothing is
## left of it but bone, torn wing and the green fire where its heart was. It moves as the
## dead do, slowly and as if something dragged it, and then all at once. Its claws are what
## the living remember, and behind them the graves open: what it does, the buried do with it.
## Its fight is dragon_boss.gd's, the ground art too; here is the body, and what the tomb adds.
##   tomb_cone    sinks, draws its claw back over its shoulder while a hand of bone as tall as
##                itself climbs out of the grave beside it; both come down and rake the ground
##   tomb_spread  shrouds itself in its wings, eyes shut; then opens them, two burning eyes
##                kindling in the air at its sides, and casts them on the marked

const BONE := Color("e6dab4")
const OLD := Color("8a7a56")
const GRAVE := Color("2c3a34")
const SOUL := Color("3cf08c")
const HOT := Color("c8ffd8")
const EMBER := Color("ff7a2a")

const POSES := {
	# It settles on the stones, the claw trailing.
	"sink": {"up": -0.125, "pitch": 9.0, "legs": Vector3(-20, 0, 6), "wings": Vector3(0, 12, -30), "wings2": Vector3(0, 0, -24), "flap": 0.15, "arms": Vector3(20, 0, 12), "neck": Vector3(16, 0, 0), "head": Vector3(22, 0, 0), "tails": Vector3(-6, 10, 0)},
	"trail": {"up": -0.12, "yaw": -26.0, "pitch": 14.0, "roll": 5.0, "legs": Vector3(-24, 0, 6), "arm_r": Vector3(54, 0, -26), "s:arm_r": Vector3(1.4, 1.4, 1.4), "arm_l": Vector3(-24, 0, 26), "wings": Vector3(0, 14, -22), "wings2": Vector3(0, 0, -20), "flap": 0.15, "neck": Vector3(14, 12, 0), "head": Vector3(16, 14, 0), "jaw": Vector3(14, 0, 0), "tails": Vector3(-4, 14, 0)},
	"claw_high": {"up": -0.06, "yaw": -42.0, "pitch": -15.0, "roll": -5.0, "arm_r": Vector3(-160, 0, -34), "s:arm_r": Vector3(2.1, 2.1, 2.1), "arm_l": Vector3(-30, 0, 44), "legs": Vector3(16, 0, 8), "wing_r": Vector3(0, 6, -56), "wing2_r": Vector3(0, 0, -30), "wing_l": Vector3(0, 0, -6), "flap": 0.15, "neck": Vector3(-10, 16, 0), "head": Vector3(6, 28, 0), "jaw": Vector3(40, 0, 0), "eyes": 1.3, "tails": Vector3(10, -16, 0), "shake": 0.35},
	"claw_down": {"up": -0.085, "yaw": 18.0, "pitch": 26.0, "roll": 8.0, "fwd": 0.12, "arm_r": Vector3(-58, 34, 4), "s:arm_r": Vector3(2.1, 2.1, 2.1), "arm_l": Vector3(44, 0, 40), "legs": Vector3(-10, 0, 8), "wing_r": Vector3(0, -34, 30), "wing_l": Vector3(0, 16, 34), "flap": 0.1, "neck": Vector3(-6, 0, 0), "head": Vector3(-22, -8, 0), "jaw": Vector3(52, 0, 0), "tails": Vector3(16, 14, 0)},
	"claw_past": {"up": -0.078, "yaw": 56.0, "pitch": 24.0, "roll": 12.0, "fwd": 0.12, "arm_r": Vector3(-34, 62, 26), "s:arm_r": Vector3(1.8, 1.8, 1.8), "arm_l": Vector3(40, 0, 36), "legs": Vector3(-8, 0, 8), "wing_r": Vector3(0, -46, 24), "wing_l": Vector3(0, 20, 20), "flap": 0.1, "neck": Vector3(-4, -14, 0), "head": Vector3(-16, -30, 0), "jaw": Vector3(36, 0, 0), "tails": Vector3(12, 22, 0)},
	# Shrouded like the dead; then the eyes open.
	"shroud": {"up": -0.1, "pitch": 8.0, "wings": Vector3(0, -58, -26), "wings2": Vector3(0, -46, -30), "flap": 0.05, "arms": Vector3(-66, -34, 0), "legs": Vector3(-30, 0, 0), "neck": Vector3(24, 0, 0), "head": Vector3(30, 0, 0), "tails": Vector3(-6, 16, 0), "squash": 0.95, "eyes": 0.08},
	"kindle": {"up": -0.02, "pitch": -4.0, "wings": Vector3(0, -34, 6), "wings2": Vector3(0, -24, -10), "flap": 0.1, "arms": Vector3(-40, -10, 24), "legs": Vector3(-10, 0, 0), "neck": Vector3(-6, 0, 0), "head": Vector3(4, 0, 0), "jaw": Vector3(16, 0, 0), "eyes": 1.35, "s:head": Vector3(1.08, 1.08, 1.08), "shake": 0.45},
	"glare": {"up": 0.02, "pitch": 12.0, "fwd": 0.09, "wings": Vector3(0, 6, 26), "wings2": Vector3(0, 0, 22), "flap": 0.15, "arms": Vector3(-34, 0, 76), "legs": Vector3(18, 0, 10), "neck": Vector3(18, 0, 0), "head": Vector3(-10, 0, 0), "s:head": Vector3(1.14, 1.14, 1.14), "jaw": Vector3(60, 0, 0), "eyes": 1.35, "tails": Vector3(14, 0, 0), "shake": 0.5},
	# The plain blows: a swipe of the left claw; soul fire spat from the ribs.
	"swipe_in": {"yaw": 34.0, "pitch": -8.0, "arm_l": Vector3(-130, 0, 44), "s:arm_l": Vector3(1.7, 1.7, 1.7), "arm_r": Vector3(20, 0, -20), "wing_l": Vector3(0, 0, 26), "flap": 0.4, "neck": Vector3(-6, -14, 0), "head": Vector3(4, -18, 0), "jaw": Vector3(24, 0, 0)},
	"swipe": {"yaw": -38.0, "pitch": 18.0, "up": -0.04, "fwd": 0.12, "arm_l": Vector3(-56, -48, -6), "s:arm_l": Vector3(1.7, 1.7, 1.7), "arm_r": Vector3(34, 0, -30), "wing_l": Vector3(0, -34, -20), "flap": 0.4, "neck": Vector3(-4, 12, 0), "head": Vector3(-12, 20, 0), "jaw": Vector3(38, 0, 0), "tails": Vector3(8, -18, 0)},
	"spit_in": {"pitch": -14.0, "fwd": -0.05, "neck": Vector3(-34, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(8, 0, 0), "s:body": Vector3(1.05, 1.0, 1.08), "arms": Vector3(24, 0, 30), "wings": Vector3(0, 10, 20), "flap": 0.4, "legs": Vector3(16, 0, 0)},
	"spit": {"pitch": 14.0, "fwd": 0.09, "neck": Vector3(34, 0, 0), "head": Vector3(-26, 0, 0), "jaw": Vector3(62, 0, 0), "arms": Vector3(-24, 0, 34), "wings": Vector3(0, -14, -24), "flap": 0.4, "legs": Vector3(-14, 0, 0), "tails": Vector3(16, 0, 0)},
	# Its cry: it unfolds bone by bone, then howls with everything it has open.
	"rise": {"up": 0.0, "pitch": -8.0, "wings": Vector3(0, -20, 14), "wings2": Vector3(0, -20, -14), "flap": 0.1, "arms": Vector3(-10, 0, 40), "neck": Vector3(-10, 0, 20), "head": Vector3(-4, 0, 26), "jaw": Vector3(20, 0, 0), "eyes": 0.6},
	"rattle": {"up": 0.02, "pitch": -10.0, "wings": Vector3(0, 0, 24), "flap": 0.2, "arms": Vector3(-20, 0, 60), "neck": Vector3(-14, 0, -20), "head": Vector3(-8, 0, -26), "jaw": Vector3(4, 0, 0), "shake": 1.0},
	"howl": {"up": 0.05, "pitch": -14.0, "wings": Vector3(0, 0, 40), "wings2": Vector3(0, 0, 26), "flap": 0.25, "arms": Vector3(-34, 0, 86), "s:arm_l": Vector3(1.4, 1.4, 1.4), "s:arm_r": Vector3(1.4, 1.4, 1.4), "legs": Vector3(20, 0, 14), "neck": Vector3(-24, 0, 0), "head": Vector3(-30, 0, 0), "jaw": Vector3(66, 0, 0), "tails": Vector3(18, 0, 0), "eyes": 1.35, "shake": 1.0},
	# At rest: it falls asleep in death and starts up; it works its jaw, turns its skull.
	"nod": {"up": -0.05, "pitch": 7.0, "neck": Vector3(34, 0, 0), "head": Vector3(34, 0, 10), "arms": Vector3(12, 0, 4), "wings": Vector3(0, 0, -26), "wings2": Vector3(0, 0, -18), "flap": 0.15, "jaw": Vector3(20, 0, 0), "eyes": 0.1, "tails": Vector3(-6, 0, 0)},
	"start": {"up": 0.03, "pitch": -8.0, "neck": Vector3(-20, 0, 0), "head": Vector3(-10, 14, 0), "arms": Vector3(-20, 0, 44), "wings": Vector3(0, 0, 26), "jaw": Vector3(4, 0, 0), "eyes": 1.35, "shake": 0.8},
	"crane": {"neck": Vector3(10, 20, 16), "head": Vector3(6, 34, 26), "jaw": Vector3(2, 0, 0), "flap": 0.4, "arms": Vector3(-6, 0, 10)},
	"clack": {"neck": Vector3(10, 20, 16), "head": Vector3(-4, 34, 26), "jaw": Vector3(40, 0, 0), "flap": 0.4, "arms": Vector3(-6, 0, 10)},
	# The end: the fire gutters, the bones let go of each other, the skull rolls free.
	"gutter": {"up": 0.04, "pitch": -16.0, "wings": Vector3(0, 0, 38), "flap": 0.1, "arms": Vector3(-20, 0, 80), "neck": Vector3(-26, 0, 0), "head": Vector3(-26, 0, 12), "jaw": Vector3(60, 0, 0), "eyes": 1.35, "shake": 1.0},
	"crumble": {"up": -0.13, "pitch": 12.0, "squash": 0.9, "wings": Vector3(0, -8, -34), "wings2": Vector3(0, 0, -40), "flap": 0.0, "arms": Vector3(20, 0, 6), "p:arm_l": Vector3(0.02, -0.06, 0), "p:arm_r": Vector3(-0.02, -0.06, 0), "legs": Vector3(-50, 0, 20), "neck": Vector3(40, 0, 0), "head": Vector3(26, 0, 14), "jaw": Vector3(26, 0, 0), "eyes": 0.4},
	"heap": {"up": -0.165, "pitch": 26.0, "squash": 0.8, "wings": Vector3(0, 14, -50), "wings2": Vector3(0, 0, 20), "p:wing_l": Vector3(0.05, -0.06, 0), "p:wing_r": Vector3(-0.05, -0.06, 0), "flap": 0.0, "arms": Vector3(-50, 0, 60), "p:arm_l": Vector3(0.06, -0.12, 0.04), "p:arm_r": Vector3(-0.08, -0.12, 0.06), "legs": Vector3(-86, 0, 40), "neck": Vector3(66, 0, 0), "p:head": Vector3(0.06, 0.07, 0.12), "head": Vector3(-60, 24, 34), "jaw": Vector3(34, 0, 0), "tails": Vector3(-4, 14, 0), "sway": 0.0, "eyes": 0.08},
}

const ACTS := {
	"tomb_cone": {"windup": [["sink", 0.22], ["trail", 0.34], ["claw_high", 0.44]], "release": [["claw_down", 0.09, IN], ["claw_past", 0.16, OUT], ["claw_past", 0.45], ["rest", 0.6]]},
	"tomb_spread": {"windup": [["shroud", 0.34], ["shroud", 0.24], ["kindle", 0.42]], "release": [["glare", 0.1, OUT], ["glare", 0.55], ["rest", 0.6]]},
	"attack": [
		{"windup": [["swipe_in", 1.0]], "release": [["swipe", 0.09, IN], ["swipe", 0.22], ["rest", 0.45]]},
		{"windup": [["spit_in", 1.0]], "release": [["spit", 0.08, IN], ["spit", 0.24], ["rest", 0.45]]},
	],
	"roar": {"play": [["shroud", 0.25], ["rise", 0.28], ["rattle", 0.14], ["rise", 0.12], ["howl", 0.2, OUT], ["howl", 0.6], ["rest", 0.4]]},
	"fidget": [
		{"play": [["nod", 1.1], ["nod", 0.7], ["start", 0.1, OUT], ["start", 0.3], ["rest", 0.6]]},
		{"play": [["crane", 0.6], ["clack", 0.12], ["crane", 0.07, IN], ["clack", 0.12], ["crane", 0.07, IN], ["clack", 0.2], ["crane", 0.07, IN], ["crane", 0.4], ["rest", 0.6]]},
	],
	"die": {"play": [["gutter", 0.2, OUT], ["gutter", 0.12], ["crumble", 0.3, IN], ["heap", 0.26, IN], ["heap", 0.4]]},
	"rear": {"windup": [["sink", 0.4], ["spit_in", 0.6]], "release": [["spit", 0.09, IN], ["spit", 0.35], ["rest", 0.5]]},
	"crouch": {"windup": [["trail", 0.45], ["claw_high", 0.55]], "release": [["claw_down", 0.09, IN], ["claw_past", 0.16, OUT], ["claw_past", 0.3], ["rest", 0.5]]},
	"raise": {"windup": [["shroud", 0.5], ["kindle", 0.5]], "release": [["howl", 0.12, OUT], ["howl", 0.4], ["rest", 0.5]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


## Its moves come from dragon_boss.gd.
func kit(_template: Dictionary) -> Array[String]:
	return []


## Hung from something, not flying: a slow heavy beat instead of the rig's flutter, the arms
## swinging loose, the tail behind it in the dust, the skull turning from side to side.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var t := v._breath
	var flutter := t * 9.0 + beat / TAU * 3.0 * walk
	var slow := t * (2.1 + 0.8 * walk)
	var wing := 0.3 * sin(slow) - 0.12 - 0.42 * sin(flutter)
	var tip := 0.3 * sin(slow - 1.0) - 0.34 * sin(flutter - 0.9)
	out["wing_l"] = Vector3(0, 0, wing)
	out["wing_r"] = Vector3(0, 0, -wing)
	out["wing2_l"] = Vector3(0, 0, tip)
	out["wing2_r"] = Vector3(0, 0, -tip)
	out["up"] = 0.02 * sin(slow + 1.2) - (0.05 + 0.02 * run) * walk
	var swing := 0.14 * sin(t * 1.3)
	out["arm_l"] = Vector3(0.3 * walk + swing, 0, 0.1)
	out["arm_r"] = Vector3(0.3 * walk - swing, 0, -0.1)
	out["neck"] = Vector3(0.16 * walk, 0.1 * sin(t * 0.8), 0)
	out["head"] = Vector3(0.1 - 0.16 * walk, 0.16 * sin(t * 0.8 - 0.7), 0.07 * sin(t * 1.1))
	out["tail"] = Vector3(-0.24 * walk, 0, 0)
	out["roll"] = 0.05 * sin(slow * 0.5) * walk


# --- What the tomb gives up ---------------------------------------------------------

## A hand of bone reaching out of a grave, palm to +Z, 1.75 high.
static func _hand() -> ArrayMesh:
	return BossProps.mesh("dungeon_dragon_hand", func(b: BossProps.Build) -> void:
		for side: float in [-1.0, 1.0]:
			b.limb([Vector3(side * 0.1, -0.15, 0), Vector3(side * 0.07, 0.35, -0.03), Vector3(side * 0.09, 0.78, 0)], 0.075, 0.065, GRAVE, BONE, 6)
		b.ball(Vector3(0, 0.92, 0), Vector3(0.24, 0.2, 0.11), OLD, BONE, 7, 4)
		b.ball(Vector3(0, 0.95, 0.09), Vector3(0.1, 0.1, 0.05), SOUL, HOT, 6, 3)
		for i in 5:
			var thumb := i == 4
			var x := (float(i) - 1.5) * 0.13 if not thumb else 0.24
			var y := 1.04 - 0.05 * absf(float(i) - 1.5) if not thumb else 0.88
			var out := (float(i) - 1.5) * 0.16 if not thumb else 0.3
			var up := 0.34 - 0.04 * absf(float(i) - 1.5) if not thumb else 0.16
			var knee := Vector3(x + out * 0.7, y + up, 0.03)
			var end := Vector3(x + out * 1.05, y + up * 1.75, 0.2)
			b.limb([Vector3(x, y, 0), knee, end], 0.062, 0.05, BONE, BONE.lightened(0.2), 5)
			b.ball(knee, Vector3.ONE * 0.075, OLD, BONE, 5, 3)
			b.limb([end, end + Vector3(out * 0.1, 0.05, 0.16), end + Vector3(out * 0.05, -0.1, 0.32)], 0.06, 0.0, GRAVE.lightened(0.12), GRAVE.darkened(0.3), 4)
		for i in 5:
			var way := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 5.0)
			b.shard(way * 0.24, 0.13, 0.22, GRAVE.darkened(0.2), OLD, way * 0.14, 4))


## A tongue of soul fire licking up from [param foot], bent by the draught.
static func _flame(b: BossProps.Build, foot: Vector3, tall: float, thick: float, sway: Vector3, root := SOUL.darkened(0.2)) -> void:
	var belly := foot + Vector3(0, tall * 0.2, 0) + sway * 0.15
	b.limb([foot, belly], thick * 0.6, thick, Color(root, 0.95), Color(SOUL, 0.95), 5)
	b.limb([belly, foot + Vector3(0, tall * 0.48, 0) - sway * 0.3, foot + Vector3(0, tall * 0.76, 0) + sway * 0.3, foot + Vector3(0, tall, 0) + sway * 1.4], thick, 0.0, Color(SOUL, 0.95), Color(HOT, 0.6), 5)


## Four gouges fanned out from 0 to z 1, soul fire standing in them.
static func _rake() -> ArrayMesh:
	return BossProps.mesh("dungeon_dragon_rake", func(b: BossProps.Build) -> void:
		for i in 4:
			var way := Vector3.BACK.rotated(Vector3.UP, (1.5 - float(i)) * 0.29)
			var across := way.cross(Vector3.UP)
			b.leaf(way * 0.14 + Vector3(0, 0.02, 0), way + Vector3(0, 0.02, 0), across * 0.085, Color(GRAVE.darkened(0.6), 0.9), Color(GRAVE.darkened(0.6), 0.9), 0.4)
			b.leaf(way * 0.18 + Vector3(0, 0.03, 0), way * 0.95 + Vector3(0, 0.03, 0), across * 0.036, SOUL, HOT, 0.4)
			for k in 5:
				_flame(b, way * (0.26 + 0.15 * float(k)), (0.6 + 0.3 * float((k * 2 + i) % 3)) * (1.0 - 0.08 * float(k)), 0.021, way * 0.02 + across * 0.013 * float((k + i) % 2 * 2 - 1)))


## An eye of fire looking down +Z, 2 wide.
static func _eye() -> ArrayMesh:
	return BossProps.mesh("dungeon_dragon_eye", func(b: BossProps.Build) -> void:
		# Lid and glow, each of three blades laid over one another: a round almond.
		for belly: float in [0.28, 0.5, 0.72]:
			var round_ := 1.0 if belly == 0.5 else 0.84
			b.leaf(Vector3(-1.05, 0.12, 0), Vector3(1.05, -0.1, 0), Vector3(0, 0.98 * round_, 0), GRAVE.darkened(0.3), GRAVE.darkened(0.3), belly)
			b.leaf(Vector3(-0.86, 0.09, 0.03), Vector3(0.86, -0.08, 0.03), Vector3(0, 0.72 * round_, 0), EMBER.darkened(0.15), EMBER, belly)
		b.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.1))
		b.disc(0.0, 0.3, Color("fff2b8"), Color("ffb83a"), 12, 0.0)
		b.at = Transform3D.IDENTITY
		b.leaf(Vector3(0, -0.33, 0.14), Vector3(0, 0.33, 0.14), Vector3(0.15, 0, 0), GRAVE.darkened(0.6), GRAVE.darkened(0.6), 0.5)
		for i in 7:
			var x := (float(i) - 3.0) / 3.0
			var lid := 0.46 * (1.0 - x * x) + 0.02
			_flame(b, Vector3(x * 0.92, lid - 0.06 - x * 0.1, -0.02), 0.72 - 0.25 * absf(x), 0.13, Vector3(0.14 * x + 0.06 * float(i % 2), 0, -0.04))
			if i % 2 == 1:
				b.limb([Vector3(x * 0.8, -lid - x * 0.1, -0.02), Vector3(x * 0.9, -lid - 0.34, -0.04)], 0.09, 0.0, SOUL, Color(HOT, 0.5), 4))


## Soul fire standing in a ring, radius 1.
static func _pyre() -> ArrayMesh:
	return BossProps.mesh("dungeon_dragon_pyre", func(b: BossProps.Build) -> void:
		for i in 15:
			var way := Vector3.BACK.rotated(Vector3.UP, 2.4 * float(i))
			var foot := way * (0.3 + 0.68 * float(i) / 14.0)
			_flame(b, foot, 1.0 - 0.45 * float(i) / 14.0 + 0.42 * float(i % 3), 0.1 + 0.02 * float(i % 3), way * 0.08 + way.cross(Vector3.UP) * 0.11 * float(i % 2 * 2 - 1)))


static func _flat(v: Vector3) -> Vector3:
	return (v * Vector3(1, 0, 1)).normalized()


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var way := _flat(v.global_basis.z)
	var right := way.cross(Vector3.UP)
	var yaw := atan2(way.x, way.z)
	if cast.key == "tomb_cone":
		# A hand as tall as itself climbs out beside it and bends back with its claw.
		var hand := BossProps.put(cast, _hand(), right * 3.6 + way * 0.6, {"yaw": yaw, "size": Vector3(2.4, 0.05, 2.4)})
		hand.name = "Hand"
		var t := hand.create_tween()
		t.tween_interval(cast.windup * 0.2)
		t.tween_property(hand, "scale", Vector3.ONE * 3.7, cast.windup * 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(hand, "rotation:x", -0.42, cast.windup * 0.3).set_trans(Tween.TRANS_SINE)
	elif cast.key == "tomb_spread":
		# Whom it has marked (the boss of this game knows; a mirror throws them ahead).
		var marked: Array = []
		for t: Dictionary in cast.mob.get("telegraphs") if cast.mob.get("telegraphs") is Array else []:
			marked.append(t.get("victim"))
		cast.set_meta("marked", marked)
		for side: float in [-1.0, 1.0]:
			var eye := BossProps.put(cast, _eye(), right * side * 3.6 + Vector3(0, v.height * 0.7, 0) + way * 1.0, {"yaw": yaw, "size": Vector3(1.7, 0.02, 1.7), "mat": BossProps.glow()})
			eye.name = "EyeR" if side > 0.0 else "EyeL"
			var t := eye.create_tween()
			t.tween_interval(cast.windup * 0.42)
			t.tween_property(eye, "scale", Vector3.ONE * 1.8, cast.windup * 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_property(eye, "scale", Vector3.ONE * 2.0, cast.windup * 0.38)


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var way := _flat(cast.mob.visual.global_basis.z)
	var at := cast.mob.global_position * Vector3(1, 0, 1)
	match cast.key:
		"tomb_cone":
			var hand := cast.get_node_or_null("Hand") as Node3D
			if hand != null:
				var t := hand.create_tween()
				t.tween_property(hand, "rotation:x", 1.25, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				t.parallel().tween_property(hand, "position", hand.position + way * 1.6 - way.cross(Vector3.UP) * 1.8, 0.1)
				t.tween_property(hand, "scale", Vector3(3.7, 0.1, 3.7), 0.3).set_delay(0.12)
			BossProps.pop(parent, _rake(), at + Vector3(0, 0.03, 0), {"size": Vector3(13.0, 2.6, 13.0), "yaw": atan2(way.x, way.z), "flat": true, "rise": 0.14, "hold": 0.4, "sink": 0.35, "mat": BossProps.glow(), "must": true})
			VfxKit.shockwave(parent, at + way * 3.0 + Vector3(0, 0.1, 0), SOUL, 3.6)
		"tomb_spread":
			var marked: Array = cast.get_meta("marked", [])
			for i in 2:
				var eye := cast.get_node_or_null(["EyeL", "EyeR"][i]) as Node3D
				if eye == null:
					continue
				var to := at + way.rotated(Vector3.UP, 0.4 - 0.8 * float(i)) * 7.0
				var who: Variant = (marked[i] as WeakRef).get_ref() if i < marked.size() and marked[i] is WeakRef else null
				if who is Node3D:
					to = (who as Node3D).global_position
				BossProps.throw(parent, _eye(), eye.global_position, to + Vector3(0, 0.9, 0), 0.12, 0.6, {"size": 1.5, "yaw": eye.rotation.y, "mat": BossProps.glow()})
				BossProps.pop(parent, _pyre(), to * Vector3(1, 0, 1), {"size": Vector3(2.6, 1.7, 2.6), "delay": 0.1, "rise": 0.12, "hold": 0.15, "sink": 0.4, "mat": BossProps.glow()})
				eye.queue_free()
			VfxKit.shockwave(parent, at + Vector3(0, 0.1, 0), SOUL, 4.0)
	return true


## A grave opens under whoever it strikes.
func blow(mob: Mob, at: Vector3) -> void:
	var out := (mob.global_position - at) * Vector3(1, 0, 1)
	BossProps.pop(mob.get_parent(), _pyre(), at * Vector3(1, 0, 1), {"size": Vector3(1.1, 0.8, 1.1), "rise": 0.1, "hold": 0.08, "sink": 0.3, "mat": BossProps.glow()})
	BossProps.pop(mob.get_parent(), _hand(), at * Vector3(1, 0, 1) - out.normalized() * 0.8, {"size": 0.8, "yaw": atan2(out.x, out.z), "tilt": 0.0, "rise": 0.12, "hold": 0.18, "sink": 0.3})


## The buried reach up round it, more of them each time.
func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var places: Array = []
	var n := 7 + 3 * phase
	for i in n:
		var a := TAU * (float(i) + 0.5) / float(n)
		var tall := (1.0 + 0.25 * float(phase)) * (0.8 + 0.4 * float(i % 2))
		places.append(Transform3D(Basis(Vector3.UP, a + 0.5 * sin(float(i) * 2.0)).scaled(Vector3.ONE * tall), Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 2.4 + 0.7 * float(i % 2) + 0.5 * float(phase))))
	BossProps.crowd(parent, _hand(), mob.global_position * Vector3(1, 0, 1), places, 0.6, {"hold": 0.8, "rise": 0.22, "sink": 0.4})
	BossProps.pop(parent, _pyre(), mob.global_position * Vector3(1, 0, 1), {"size": Vector3(3.0 + phase, 1.8, 3.0 + phase), "delay": 0.7, "hold": 0.3, "mat": BossProps.glow()})
