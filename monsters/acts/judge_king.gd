extends BossActs
## พญามัจจุราช, who judges the dead: he does not brawl, he holds court. The roll of deeds in
## his left hand, the mace in his right is his gavel, the wheel of flame turns behind him. He
## reads, weighs, points; then the sentence is carried out, slowly and with all his weight.
##   soul_chains      hands sunk low, chains rise into them: he flings three lanes of hooks
##                    out, hauls them in hand over hand, and one last yank shuts the cage
##   copper_cauldron  heaves hell's copper pot out of the ground, tips it over the condemned,
##                    then claps it down mouth first and the copper leaps up all round him
##   final_verdict    weighs a soul in either hand; three knocks of the gavel: thorn trees
##                    shut the court, the wardens' halberds fall, his seal comes down

const GOLD := Color("f6c850")
const BRASS := Color("8e5618")
const WINE := Color("9c2448")
const IRON := Color("343a4c")
const STEEL := Color("b4c2d0")
const SOUL := Color("7ff0dc")
const COPPER := Color("b4481c")
const HOT := Color("ffb43a")

const POSES := {
	# The chains: hands low as if to lift water, then both fists back like a driver's reins.
	"beckon": {"arms": Vector3(-22, 0, 44), "hand_r": Vector3(40, 0, 0), "chest": Vector3(18, 0, 0), "head": Vector3(-8, 0, 0), "squash": 0.95, "pitch": 4.0, "spin": 3.0},
	"reins": {"arms": Vector3(34, 0, 30), "hand_r": Vector3(-20, 0, 0), "chest": Vector3(-20, 0, 0), "head": Vector3(2, 0, 0), "pitch": -7.0, "fwd": -0.04, "squash": 1.04, "shake": 0.4, "spin": 5.0},
	"fling": {"arms": Vector3(-84, 0, 16), "hand_r": Vector3(70, 0, 0), "chest": Vector3(24, 0, 0), "head": Vector3(-16, 0, 0), "pitch": 9.0, "fwd": 0.08, "squash": 0.95, "eyes": 1.2},
	"haul_l": {"arm_l": Vector3(26, 0, 26), "arm_r": Vector3(-88, 0, -4), "hand_r": Vector3(70, 0, 0), "chest": Vector3(6, 30, 0), "head": Vector3(-4, -22, 0), "yaw": 6.0, "pitch": -2.0},
	"haul_r": {"arm_r": Vector3(24, 0, -26), "arm_l": Vector3(-86, 0, 4), "hand_l": Vector3(60, 0, 0), "chest": Vector3(6, -30, 0), "head": Vector3(-4, 22, 0), "yaw": -6.0, "pitch": -4.0},
	"yank": {"arms": Vector3(44, 0, 34), "chest": Vector3(-26, 0, 0), "head": Vector3(8, 0, 0), "pitch": -11.0, "fwd": -0.07, "squash": 1.05, "eyes": 1.25, "spin": 6.0},
	# The cauldron: stoops under it, heaves it over the crown, tips it, claps it down.
	"stoop": {"arms": Vector3(-52, 0, 28), "hand_r": Vector3(40, 0, 0), "chest": Vector3(34, 0, 0), "head": Vector3(-26, 0, 0), "squash": 0.87, "pitch": 9.0, "shake": 0.6},
	"aloft": {"arms": Vector3(-150, 0, 22), "hand_r": Vector3(110, 0, 0), "chest": Vector3(-14, 0, 0), "head": Vector3(-4, 0, 0), "up": 0.02, "squash": 1.07, "pitch": -5.0},
	"tip": {"arms": Vector3(-122, 0, 18), "hand_r": Vector3(100, 0, 0), "chest": Vector3(22, 0, 0), "head": Vector3(-14, 0, 0), "pitch": 9.0, "fwd": 0.06, "eyes": 1.15},
	"clap": {"arms": Vector3(-54, 0, 18), "hand_r": Vector3(60, 0, 0), "chest": Vector3(36, 0, 0), "head": Vector3(-28, 0, 0), "pitch": 12.0, "squash": 0.84, "fwd": 0.07},
	# The verdict: a soul in either hand, then the gavel over the head, the roll held out.
	"weigh_l": {"arm_l": Vector3(-40, 0, 58), "hand_l": Vector3(30, 0, -30), "arm_r": Vector3(-14, 0, -30), "chest": Vector3(-6, 10, 9), "head": Vector3(4, 22, -8), "roll": 3.0, "eyes": 0.8},
	"weigh_r": {"arm_r": Vector3(-44, 0, -62), "hand_r": Vector3(20, 0, 30), "arm_l": Vector3(-6, 0, 24), "chest": Vector3(-6, -10, -9), "head": Vector3(4, -22, 8), "roll": -3.0, "eyes": 0.8},
	"gavel_up": {"arm_r": Vector3(-158, 0, -16), "hand_r": Vector3(118, 0, 0), "arm_l": Vector3(-74, 0, 6), "hand_l": Vector3(60, 0, 0), "chest": Vector3(-18, -14, 0), "head": Vector3(6, 12, 0), "up": 0.02, "pitch": -5.0, "squash": 1.05, "eyes": 1.15},
	"gavel": {"arm_r": Vector3(-64, 0, 4), "hand_r": Vector3(118, 0, 0), "arm_l": Vector3(-40, 0, 30), "hand_l": Vector3(30, 0, 0), "chest": Vector3(28, 18, 0), "head": Vector3(-22, -14, 0), "pitch": 8.0, "fwd": 0.04, "squash": 0.92},
	"doom_up": {"arms": Vector3(-160, 0, 24), "hand_r": Vector3(122, 0, 0), "chest": Vector3(-28, 0, 0), "head": Vector3(-8, 0, 0), "s:sway_wheel": Vector3(1.22, 1.22, 1.0), "sway_wheel": Vector3(0, 0, 90), "up": 0.05, "grow": 1.05, "pitch": -8.0, "squash": 1.08, "eyes": 1.3, "spin": 8.0},
	"doom": {"arms": Vector3(-58, 0, 6), "hand_r": Vector3(124, 0, 0), "chest": Vector3(38, 0, 0), "head": Vector3(-30, 0, 0), "s:sway_wheel": Vector3(1.22, 1.22, 1.0), "sway_wheel": Vector3(0, 0, 135), "pitch": 14.0, "fwd": 0.09, "grow": 1.03, "squash": 0.82},
	# The plain blows: the gavel swept across, and the roll of deeds thrust in one's face.
	"sweep_in": {"arm_r": Vector3(-30, 0, -84), "hand_r": Vector3(-20, 0, 0), "arm_l": Vector3(-30, 0, 10), "chest": Vector3(-6, -46, 0), "head": Vector3(0, 32, 0), "yaw": -14.0},
	"sweep": {"arm_r": Vector3(-84, 48, -10), "hand_r": Vector3(96, 0, 0), "arm_l": Vector3(26, 0, 30), "chest": Vector3(18, 46, 0), "head": Vector3(-6, -32, 0), "yaw": 16.0, "fwd": 0.08},
	"rebuke_in": {"arm_l": Vector3(-20, 0, 66), "hand_l": Vector3(-10, 0, 0), "chest": Vector3(-12, 38, 0), "head": Vector3(2, -26, 0), "yaw": 10.0, "pitch": -4.0},
	"rebuke": {"arm_l": Vector3(-92, -10, -4), "hand_l": Vector3(70, 0, 0), "arm_r": Vector3(24, 0, -26), "chest": Vector3(16, -34, 0), "head": Vector3(-10, 24, 0), "yaw": -10.0, "pitch": 7.0, "fwd": 0.12, "eyes": 1.25},
	# The court is open: he draws himself up and the wheel flares behind him.
	"rise": {"arms": Vector3(-16, 0, 12), "chest": Vector3(16, 0, 0), "head": Vector3(20, 0, 0), "squash": 0.93, "eyes": 0.12, "spin": 0.2},
	"court": {"arms": Vector3(-58, 0, 72), "hand_r": Vector3(40, 0, 0), "hand_l": Vector3(40, 0, 0), "chest": Vector3(-22, 0, 0), "head": Vector3(-14, 0, 0), "s:sway_wheel": Vector3(1.3, 1.3, 1.0), "sway_wheel": Vector3(0, 0, 180), "up": 0.04, "grow": 1.06, "squash": 1.07, "eyes": 1.35, "shake": 0.5, "spin": 9.0},
	# At rest: he reads a name off the roll, looks at you, shakes his head; he weighs you.
	"read": {"arm_l": Vector3(-46, -26, 0), "hand_l": Vector3(14, 0, 0), "chest": Vector3(4, 8, 0), "head": Vector3(16, 16, 0), "eyes": 0.62},
	"tut_l": {"arm_l": Vector3(-30, -16, 0), "chest": Vector3(-2, 2, 0), "head": Vector3(-2, 14, 0), "eyes": 0.85},
	"tut_r": {"arm_l": Vector3(-30, -16, 0), "chest": Vector3(-2, 2, 0), "head": Vector3(-2, -14, 0), "eyes": 0.85},
	# The end: struck upright, then he sits down in his robe, bowed, and the wheel comes to rest.
	"struck": {"arms": Vector3(-10, 0, 76), "chest": Vector3(-28, 0, 0), "head": Vector3(-32, 0, 0), "pitch": -12.0, "eyes": 1.35, "sway_wheel": Vector3(0, 0, 45)},
	"sink": {"arms": Vector3(-6, 0, 30), "chest": Vector3(20, 0, 0), "head": Vector3(12, 0, 0), "squash": 0.82, "pitch": 5.0, "eyes": 0.5, "sway_wheel": Vector3(0, 0, 80), "p:sway_wheel": Vector3(0, -0.04, 0)},
	"seated": {"arms": Vector3(4, 0, 16), "hand_r": Vector3(74, 0, 0), "chest": Vector3(34, 0, 6), "head": Vector3(38, 0, 10), "squash": 0.68, "pitch": 6.0, "roll": -6.0, "eyes": 0.08, "sway_wheel": Vector3(-16, 0, 112), "p:sway_wheel": Vector3(0.03, -0.14, -0.03), "sway": 0.2, "spin": 0.0},
}

const ACTS := {
	"soul_chains": {"windup": [["beckon", 0.5], ["reins", 0.5]], "release": [["fling", 0.1, IN], ["fling", 0.34], ["haul_l", 0.28], ["haul_r", 0.3], ["yank", 0.26, IN], ["yank", 0.4], ["rest", 0.5]]},
	"copper_cauldron": {"windup": [["stoop", 0.42], ["aloft", 0.34, BACK], ["tip", 0.24]], "release": [["tip", 0.26], ["aloft", 0.44], ["clap", 0.18, IN], ["clap", 0.45], ["rest", 0.5]]},
	"final_verdict": {"windup": [["weigh_l", 0.27], ["weigh_r", 0.27], ["gavel_up", 0.46, BACK]], "release": [["gavel", 0.08, IN], ["gavel", 0.16], ["gavel_up", 0.37], ["gavel", 0.09, IN], ["gavel", 0.14], ["doom_up", 0.5, BACK], ["doom", 0.16, IN], ["doom", 0.5], ["rest", 0.5]]},
	"attack": [
		{"windup": [["sweep_in", 1.0]], "release": [["sweep", 0.1, IN], ["sweep", 0.2], ["rest", 0.4]]},
		{"windup": [["rebuke_in", 1.0]], "release": [["rebuke", 0.09, OUT], ["rebuke", 0.24], ["rest", 0.4]]},
	],
	"roar": {"play": [["rise", 0.4], ["court", 0.24, BACK], ["court", 0.76], ["rest", 0.4]]},
	"fidget": [
		{"play": [["read", 0.5], ["read", 0.9], ["tut_l", 0.3], ["tut_r", 0.26], ["tut_l", 0.26], ["rest", 0.5]]},
		{"play": [["weigh_l", 0.6], ["weigh_r", 0.7], ["weigh_l", 0.7], ["rest", 0.5]]},
	],
	"die": {"play": [["struck", 0.16, OUT], ["sink", 0.36, IN], ["seated", 0.34, IN], ["seated", 0.4]]},
	"rear": {"windup": [["reins", 1.0]], "release": [["fling", 0.1, IN], ["fling", 0.35], ["rest", 0.45]]},
	"crouch": {"windup": [["stoop", 0.4], ["doom_up", 0.6, BACK]], "release": [["doom", 0.12, IN], ["doom", 0.4], ["rest", 0.45]]},
	"raise": {"windup": [["weigh_r", 0.4], ["gavel_up", 0.6, BACK]], "release": [["gavel", 0.09, IN], ["gavel", 0.35], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


## He never hurries: the mace is his staff, the robe sways, the wheel turns on its own.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, _run: float, beat: float) -> void:
	out["sway_wheel"] = Vector3(0, 0, fmod(v._breath * 0.22, PI * 0.25))
	if walk > 0.0:
		out["chest"] = Vector3(0.04, sin(beat) * 0.08, 0) * walk
		out["arm_r"] = Vector3(-0.42 - 0.3 * maxf(sin(beat), 0.0), 0, 0) * walk
		out["hand_r"] = Vector3(0.36 + 0.2 * maxf(sin(beat), 0.0), 0, 0) * walk
		out["roll"] = sin(beat) * 0.04 * walk


static func _link(b: BossProps.Build, c: Vector3, along: Vector3, side: Vector3, k: float) -> void:
	var loop: Array = []
	for i in 8:
		var a := TAU * float(i) / 7.0
		loop.append(c + along * cos(a) * k + side * sin(a) * k * 0.58)
	b.limb(loop, k * 0.2, k * 0.2, IRON.lerp(STEEL, 0.25), STEEL, 4)


static func _hook(b: BossProps.Build, at: Vector3, way: Vector3) -> void:
	var x := way.cross(Vector3.RIGHT).normalized()
	for i in 3:
		var out := x.rotated(way, TAU * float(i) / 3.0)
		b.limb([at, at + way * 0.2 + out * 0.2, at + way * 0.12 + out * 0.42, at - way * 0.1 + out * 0.46], 0.075, 0.0, BRASS, GOLD, 5)


## What it fights with, each one mesh.
static func _prop(thing: String) -> ArrayMesh:
	return BossProps.mesh("judge_king_" + thing, func(b: BossProps.Build) -> void: _shape(thing, b))


static func _shape(thing: String, b: BossProps.Build) -> void:
	match thing:
		"chain":  # a chain that breaks out of the ground, arches over and bites into the middle
			var last := Vector3(0, -0.12, -1.0)
			for i in 7:
				var a := PI * 0.94 * float(i + 1) / 7.0
				var p := Vector3(0, sin(a) * 1.05, -0.5 - cos(a) * 0.5)
				var way := (p - last).normalized()
				_link(b, (p + last) * 0.5, way, Vector3.RIGHT if i % 2 == 0 else way.cross(Vector3.RIGHT), 0.24)
				last = p
			_hook(b, Vector3(0, 0.3, 0), Vector3.DOWN)
		"leash":  # a length of chain and its hook, leading +Z
			for i in 6:
				_link(b, Vector3(0, 0, 0.18 + 0.34 * float(i)), Vector3.BACK, Vector3.RIGHT if i % 2 == 0 else Vector3.UP, 0.24)
			_hook(b, Vector3(0, 0, 2.1), Vector3.BACK)
		"tether":  # one side of the cage: from the rim up to the lock over the middle
			var from := Vector3(0, -0.08, 0.96)
			var way := (Vector3(0, 1.3, 0.05) - from).normalized()
			for i in 5:
				_link(b, from + way * (0.16 + 0.31 * float(i)), way, Vector3.RIGHT if i % 2 == 0 else way.cross(Vector3.RIGHT), 0.22)
			b.lathe([Vector2(0.0, 1.2), Vector2(0.2, 1.3), Vector2(0.2, 1.46), Vector2(0.0, 1.6)], [BRASS, GOLD, GOLD, SOUL], 6)
		"soul":
			b.lathe([Vector2(0.0, 0.0), Vector2(0.26, 0.18), Vector2(0.32, 0.4), Vector2(0.2, 0.72), Vector2(0.08, 1.05), Vector2(0.0, 1.4)], [Color("1f8f96"), Color("34bfba"), SOUL, SOUL, Color("eafff8")], 8)
			for side: float in [-1.0, 1.0]:
				b.ball(Vector3(side * 0.11, 0.42, 0.29), Vector3(0.05, 0.08, 0.04), Color("0d4650"), Color("0d4650"), 5, 3)
		"pot":
			b.lathe([Vector2(0.0, -0.62), Vector2(0.5, -0.56), Vector2(0.86, -0.28), Vector2(0.98, 0.08), Vector2(0.9, 0.3), Vector2(1.08, 0.36), Vector2(1.08, 0.48), Vector2(0.9, 0.46)], [Color("5e2414"), Color("7e3018"), COPPER, Color("d9743a"), COPPER, Color("ffc88a"), GOLD, BRASS], 14)
			b.lathe([Vector2(0.92, 0.4), Vector2(0.5, 0.44), Vector2(0.0, 0.5)], [Color("ff7a1c"), HOT, Color("fff2a8")], 14)
			for side: float in [-1.0, 1.0]:
				b.limb([Vector3(side * 0.96, 0.1, -0.22), Vector3(side * 1.3, 0.16, -0.12), Vector3(side * 1.3, 0.16, 0.12), Vector3(side * 0.96, 0.1, 0.22)], 0.07, 0.07, BRASS, GOLD, 5)
		"gob":
			b.ball(Vector3.ZERO, Vector3(0.42, 0.42, 0.5), Color("ff7a1c"), Color("fff2a8"), 8, 5)
			b.limb([Vector3(0, 0, -0.3), Vector3(0.05, 0.05, -1.1), Vector3(0, 0, -2.2)], 0.34, 0.0, HOT, Color("e8501a"), 6)
		"pool":  # boiling copper on the ground: a crusted rim, a bright heart, slow swirls and bubbles
			b.disc(0.8, 1.0, Color("e8501a"), Color("6a2210"), 28, 0.07)
			b.disc(0.0, 0.8, Color("ffc552"), Color("f06a1e"), 28, 0.08)
			for i in 5:
				var a := TAU * float(i) / 5.0
				b.disc(0.3, 0.42, Color("ffe68a"), Color("ffe68a"), 6, 0.1, a, 0.7)
				b.disc(0.6, 0.68, Color("ffd060"), Color("ffd060"), 6, 0.1, a + 0.6, 0.6)
				b.ball(Vector3(cos(a + 0.3) * 0.52, 0.08, sin(a + 0.3) * 0.52), Vector3.ONE * (0.09 + 0.03 * float(i % 3)), Color("ff8a2a"), Color("fff2a8"), 6, 4)
		"splash":  # the copper leaping up: a crown of tongues
			for i in 9:
				var a := TAU * float(i) / 9.0
				var out := Vector3(cos(a), 0, sin(a))
				var tall := 1.0 if i % 2 == 0 else 0.66
				b.limb([out * 0.42 - Vector3(0, 0.1, 0), out * 0.56 + Vector3(0, 0.5 * tall, 0), out * 0.8 + Vector3(0, 0.95 * tall, 0), out * 1.02 + Vector3(0, 1.0 * tall, 0)], 0.2, 0.0, COPPER, Color("ffe07a"), 5)
			b.lathe([Vector2(0.62, 0.0), Vector2(0.4, 0.3), Vector2(0.2, 1.0), Vector2(0.0, 1.5)], [Color("d8561c"), Color("ff8a2a"), HOT, Color("fff2a8")], 8)
		"thorn":  # ต้นงิ้ว, the thorn tree of hell
			var bark := Color("4a3648")
			var ember := Color("ff6a3a")
			b.limb([Vector3(0, -0.1, 0), Vector3(0.05, 0.6, 0.03), Vector3(-0.04, 1.3, 0), Vector3(0.06, 2.0, 0.02), Vector3(0, 2.5, 0)], 0.34, 0.03, bark, Color("a07482"), 7)
			for i in 11:
				var a := 2.4 * float(i)
				var y := 0.3 + 0.18 * float(i)
				var out := Vector3(cos(a), 0, sin(a))
				var far := 0.72 if i in [4, 6, 8] else 0.36
				b.limb([Vector3(0, y, 0), Vector3(0, y + 0.1, 0) + out * far * 0.6, Vector3(0, y + (0.55 if far > 0.5 else 0.22), 0) + out * far], 0.13, 0.0, Color("7a5464"), ember, 5)
		"halberd":  # a warden's halberd, standing on its point
			b.at = Transform3D(Basis(Vector3.RIGHT, PI) * Basis.from_scale(Vector3(1, 1, 0.45)), Vector3(0, 1.0, 0))
			b.shard(Vector3.ZERO, 0.3, 1.2, Color("7f8ba0"), Color("f4f8ff"), Vector3.ZERO, 4, 0.4)
			b.at = Transform3D.IDENTITY
			b.lathe([Vector2(0.0, 0.94), Vector2(0.3, 1.02), Vector2(0.2, 1.14), Vector2(0.0, 1.16)], [BRASS, GOLD, GOLD, BRASS], 8)
			b.lathe([Vector2(0.0, 1.5), Vector2(0.24, 1.24), Vector2(0.12, 1.5), Vector2(0.0, 1.6)], [WINE, Color("ff5a5a"), WINE], 8)
			b.limb([Vector3(0, 1.1, 0), Vector3(0, 3.0, 0)], 0.07, 0.07, Color("5c1438"), Color("a03050"), 6)
			b.ball(Vector3(0, 3.05, 0), Vector3.ONE * 0.14, BRASS, GOLD, 6, 4)
		"seal":  # the king's seal: a stepped block, a flame for its handle
			b.lathe([Vector2(0.0, 0.0), Vector2(1.08, 0.0), Vector2(1.08, 0.24), Vector2(0.96, 0.26), Vector2(0.96, 0.6), Vector2(1.04, 0.64), Vector2(0.98, 0.8), Vector2(0.62, 0.84), Vector2(0.56, 1.04), Vector2(0.24, 1.1)], [Color("ff5a4a"), Color("ff5a4a"), Color("d8433a"), BRASS, WINE, GOLD, GOLD, BRASS, GOLD, BRASS], 4)
			b.lathe([Vector2(0.24, 1.06), Vector2(0.18, 1.3), Vector2(0.44, 1.56), Vector2(0.36, 1.86), Vector2(0.14, 2.2), Vector2(0.0, 2.7)], [BRASS, BRASS, GOLD, GOLD, HOT, Color("fff2a8")], 8)
		"mark":  # what it leaves: the wheel of deeds burnt into the ground
			var red := Color("e02a34")
			b.disc(0.9, 1.0, red, Color("8c1020"), 32, 0.09)
			b.disc(0.5, 0.56, GOLD, red, 24, 0.09)
			for i in 8:
				var a := TAU * float(i) / 8.0
				var out := Vector3(cos(a), 0, sin(a))
				b.leaf(out * 0.56 + Vector3(0, 0.1, 0), out * 0.92 + Vector3(0, 0.1, 0), Vector3(-sin(a), 0, cos(a)) * 0.24, GOLD, red, 0.4)
				b.leaf(out * 0.06 + Vector3(0, 0.1, 0), out * 0.5 + Vector3(0, 0.1, 0), Vector3(-sin(a), 0, cos(a)) * 0.13, red, GOLD, 0.6)


## Comes down out of the sky to land on circle [param shot] at its time (counted from the
## start of the cast); its host takes it away if the move is broken off.
static func _drop(cast: BossCast, shot: Dictionary, mesh_: ArrayMesh, size: float, high: float, secs: float) -> void:
	var host := cast.get_parent()
	var pos: Vector3 = shot.pos
	var t := host.create_tween()
	t.tween_interval(maxf(float(shot.at) - secs, 0.01))
	t.tween_callback(func() -> void: BossProps.throw(host, mesh_, pos + Vector3(0, high, 0), pos, secs, 0.0, {"size": size}))


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var over := func() -> Vector3: return v.bone_at("head") + Vector3(0, v.height * 0.36, 0)
	match cast.key:
		"soul_chains":
			# The chains climb out of the ground into his hands.
			for hand: String in ["hand_l", "hand_r"]:
				BossProps.follow(cast, _prop("leash"), func() -> Vector3: return v.bone_at(hand), {"size": v.height * 0.13, "tilt": PI * 0.5, "rise": cast.windup * 0.7})
		"copper_cauldron":
			_carry_pot(cast, v)
			for shot: Dictionary in cast.shots:
				if float(shot.at) <= cast.windup + 0.05:
					var t := cast.create_tween()
					var pos: Vector3 = shot.pos
					t.tween_interval(maxf(cast.windup - 0.36, 0.01))
					t.tween_callback(func() -> void: BossProps.throw(cast, _prop("gob"), (v.bone_at("hand_l") + v.bone_at("hand_r")) * 0.5 + Vector3(0, 0.6, 0), pos, 0.36, 1.4, {"size": 1.1, "point": true, "mat": BossProps.glow()}))
		"final_verdict":
			# A soul in either hand; the halberds and the seal know their hour.
			for hand: String in ["hand_l", "hand_r"]:
				var soul := BossProps.follow(cast, _prop("soul"), func() -> Vector3: return v.bone_at(hand) + Vector3(0, v.height * 0.1, 0), {"size": v.height * 0.07, "rise": cast.windup * 0.35, "mat": BossProps.glow()})
				soul.create_tween().tween_property(soul, "scale", Vector3.ONE * 0.01, 0.2).set_delay(cast.windup * 0.45)
			for shot: Dictionary in cast.shots:
				if float(shot.r) > 3.0:
					_drop(cast, shot, _prop("seal"), float(shot.r) * 0.7, 19.0, 0.4)
				elif float(shot.r) < 2.45:
					_drop(cast, shot, _prop("halberd"), float(shot.r) * 0.62, 13.0, 0.24)
		_:
			BossProps.follow(cast, _prop("seal"), over, {"size": v.height * 0.07, "rise": cast.windup * 0.7, "spin": 0.5})


## The copper pot: up out of the ground into his hands, over his head, tipped, then clapped
## down before him, mouth to the ground.
func _carry_pot(cast: BossCast, v: ToonMonsterVisual) -> void:
	var floor_ := cast.mob.global_position + v.global_basis.z.normalized() * v.height * 0.34
	var down := {"k": 1.0}
	var where := func() -> Vector3: return ((v.bone_at("hand_l") + v.bone_at("hand_r")) * 0.5 + Vector3(0, v.height * 0.27, 0)).lerp(floor_ + Vector3(0, v.height * 0.07, 0), down.k)
	var pot := BossProps.follow(cast.get_parent(), _prop("pot"), where, {"size": v.height * 0.16, "rise": cast.windup * 0.3})
	var sink := func(k: float) -> void: down.k = k
	var t := pot.create_tween()
	t.tween_interval(cast.windup * 0.28)
	t.tween_method(sink, 1.0, 0.0, cast.windup * 0.16)
	t.tween_interval(maxf(cast.windup * 0.56 - 0.44, 0.01))
	t.tween_property(pot, "rotation:x", 1.9, 0.2)
	t.tween_interval(0.92)
	t.tween_property(pot, "rotation:x", PI, 0.2)
	t.parallel().tween_method(sink, 0.0, 1.0, 0.2).set_ease(Tween.EASE_IN)
	t.tween_interval(0.6)
	t.tween_property(pot, "scale", pot.scale * 0.02, 0.25)
	t.tween_callback(pot.queue_free)


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	var at := cast.mob.global_position
	match cast.key:
		"soul_chains":
			# Three hooks run down the lanes ahead of the blows.
			var from := (v.bone_at("hand_l") + v.bone_at("hand_r")) * 0.5
			for i in range(cast.shots.size() - 4, cast.shots.size() - 1):
				if i >= 0:
					BossProps.throw(parent, _prop("leash"), from, cast.shots[i].pos + Vector3(0, 0.5, 0), 0.62, 0.0, {"size": v.height * 0.13, "point": true})
		"final_verdict", "copper_cauldron":
			VfxKit.shockwave(parent, at + Vector3(0, 0.08, 0), cast.color, 4.5)
		_:
			BossProps.pop(parent, _prop("mark"), at, {"size": 4.4, "flat": true, "hold": 0.5, "mat": BossProps.glow()})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"soul_chains":
			if r < 2.0:
				BossProps.pop(parent, _prop("chain"), pos, {"size": r * 1.05, "yaw": yaw + 0.3 * float(i % 3 - 1), "hold": 0.55, "rise": 0.1, "sink": 0.25})
				return true
			# The last yank shuts the cage.
			var sides: Array = []
			for k in 6:
				sides.append(Transform3D(Basis(Vector3.UP, yaw + TAU * (float(k) + 0.5) / 6.0).scaled(Vector3.ONE * r), Vector3.ZERO))
			BossProps.crowd(parent, _prop("tether"), pos, sides, 0.06, {"hold": 0.4, "rise": 0.08, "sink": 0.25})
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), SOUL, r)
		"copper_cauldron":
			if r > 2.4:
				BossProps.pop(parent, _prop("pool"), pos, {"size": r, "flat": true, "hold": maxf(float(shot.get("linger", 4.0)) - 0.4, 0.4), "spin": 0.35, "sink": 0.4, "mat": BossProps.glow(), "must": true})
				BossProps.pop(parent, _prop("splash"), pos, {"size": r * 0.5, "hold": 0.08, "sink": 0.3, "rise": 0.12})
			else:
				BossProps.pop(parent, _prop("splash"), pos, {"size": r * 0.92, "yaw": yaw, "hold": 0.22, "sink": 0.35, "rise": 0.12})
		"final_verdict":
			if r > 3.0:
				BossProps.pop(parent, _prop("seal"), pos, {"size": r * 0.7, "rise": 0.02, "hold": 0.24, "sink": 0.18})
				BossProps.pop(parent, _prop("mark"), pos, {"size": r * 1.12, "flat": true, "hold": 1.2, "mat": BossProps.glow()})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), Color("ff5a4a"), r * 1.4)
			elif r > 2.45:
				BossProps.pop(parent, _prop("thorn"), pos, {"size": r * 0.56, "yaw": yaw + float(i), "hold": 1.2, "rise": 0.14})
			else:
				BossProps.pop(parent, _prop("halberd"), pos, {"size": r * 0.62, "yaw": yaw, "lean": 0.1, "hold": 0.8, "rise": 0.02, "sink": 0.25})
				BossProps.pop(parent, _prop("mark"), pos, {"size": r, "flat": true, "hold": 0.3, "mat": BossProps.glow()})
		_:
			return false
	return true


## Every blow of his leaves the seal's print for a moment.
func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _prop("mark"), at * Vector3(1, 0, 1), {"size": 1.5, "flat": true, "hold": 0.18, "sink": 0.25, "mat": BossProps.glow()})


## The dead rise to hear him.
func roar(mob: Mob, phase: int) -> void:
	var places: Array = []
	var n := 7 + 4 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, PI * 0.5 - a).scaled(Vector3.ONE * (1.1 + 0.3 * float(i % 2) + 0.15 * float(phase))), Vector3(cos(a), 0.12, sin(a)) * (mob.body_radius() + 2.4 + 0.7 * float(i % 2))))
	BossProps.crowd(mob.get_parent(), _prop("soul"), mob.global_position, places, 0.5, {"hold": 0.8, "rise": 0.3, "mat": BossProps.glow()})
