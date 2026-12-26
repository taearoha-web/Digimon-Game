extends BossActs
## ออเรเลีย, queen of the lotus sanctum: a dancer of the old temple. She never strikes; she
## dances, and the floor flowers under the dance: a figure of the hands, a turn on the toe, a
## bow. Her wings are the petals of the flower she is: they close round her, they open.
##   lotus_judgment she closes to a bud in one slow turn, then opens: six lotuses open with her
##   lotus_rain     petals gather over a raised hand; she pours them out, turns, and petals as
##                  long as swords come down on five sides and shut over the first flower
##   lotus_seraph:ult "ระบำบัวบานร้อยกลีบ": one turn to the left, one to the right on a great
##                  lotus, and where her hand passes a garden opens, ring within ring

const PALE := Color("ffe4ec")
const ROSE := Color("f48ab4")
const DEEP := Color("c8386e")
const GOLD := Color("ffc24a")
const CREAM := Color("fff0b0")
const JADE := Color("3fb890")
const JADE_LOW := Color("14604f")

## Poses ending in "_l" have a mirrored twin ending in "_r"; "span" is how wide her wings
## open, "reach" how far her arms do (see poses()).
const POSES := {
	# The figures of the dance: one hand high, one at the hip, the head falling the other way.
	"figure_l": {"span": 1.05, "reach": 1.4, "arm_l": Vector3(-34, 10, 66), "hand_l": Vector3(-50, 0, 30), "arm_r": Vector3(24, 10, 16), "hand_r": Vector3(60, 0, 0), "chest": Vector3(-6, -16, -14), "head": Vector3(4, 12, 20), "roll": 13.0, "side": 0.07, "wing_l": Vector3(0, 0, 6), "wing2_l": Vector3(0, 0, 20), "sway_wing_l": Vector3(0, 0, 30), "wing_r": Vector3(0, 0, 16), "wing2_r": Vector3(0, 0, 20), "eyes": 0.8},
	"wai": {"span": 0.85, "reach": 1.2, "arms": Vector3(-14, -62, 10), "hands": Vector3(-50, 0, 0), "chest": Vector3(8, 0, 0), "head": Vector3(20, 0, 0), "wings": Vector3(0, 16, 6), "wings2": Vector3(0, 20, 20), "squash": 0.98, "eyes": 0.12},
	# The bud: every petal closed round her.
	"bud": {"span": 0.6, "reach": 1.1, "arms": Vector3(-20, -62, 14), "hands": Vector3(-50, 0, 0), "chest": Vector3(12, 0, 0), "head": Vector3(26, 0, 0), "wings": Vector3(10, -70, 4), "wings2": Vector3(-20, -84, 40), "sway_wing_l": Vector3(-20, -76, 50), "sway_wing_r": Vector3(-20, 76, -50), "s:sway_halo": Vector3(0.5, 0.5, 0.5), "up": -0.05, "squash": 0.9, "turns": 1.0, "flap": 0.0, "sway": 0.3, "eyes": 0.08},
	"bloom": {"span": 1.45, "reach": 1.45, "arms": Vector3(-26, 0, 66), "hands": Vector3(-40, 0, 40), "chest": Vector3(-16, 0, 0), "head": Vector3(-16, 0, 0), "wings": Vector3(0, 6, -10), "wings2": Vector3(0, 6, 4), "sway_wing_l": Vector3(0, 0, 10), "sway_wing_r": Vector3(0, 0, -10), "s:sway_halo": Vector3(1.25, 1.25, 1.25), "up": 0.15, "squash": 1.08, "eyes": 1.15},
	"curtsey": {"span": 1.0, "reach": 1.3, "arms": Vector3(20, 10, 16), "hands": Vector3(40, 0, 0), "chest": Vector3(20, 0, 0), "head": Vector3(12, 8, 8), "wings": Vector3(0, 24, 0), "wings2": Vector3(0, 24, -10), "up": -0.03, "squash": 0.96, "eyes": 0.4},
	# A hand held to the sky, the whole body one long line under it; then it pours.
	"reach_l": {"span": 0.95, "reach": 1.5, "arm_l": Vector3(-24, -10, 86), "hand_l": Vector3(-40, 0, 20), "arm_r": Vector3(-20, -30, 0), "hand_r": Vector3(-60, 0, 0), "chest": Vector3(-16, 16, 14), "head": Vector3(-26, 20, -6), "roll": -13.0, "side": -0.04, "up": 0.1, "squash": 1.1, "wings": Vector3(0, 14, 4), "wings2": Vector3(0, 10, 40), "sway_wing_l": Vector3(0, 0, 70), "sway_wing_r": Vector3(0, 0, -70), "eyes": 0.7},
	"pour_l": {"span": 1.1, "reach": 1.45, "arm_l": Vector3(-50, -30, -6), "hand_l": Vector3(50, 0, 0), "arm_r": Vector3(10, 20, -58), "hand_r": Vector3(-40, 0, 0), "chest": Vector3(20, -20, -6), "head": Vector3(10, -14, 8), "roll": 5.0, "pitch": 8.0, "fwd": 0.05, "wings": Vector3(0, 26, 6), "wings2": Vector3(0, 20, 0)},
	"offer": {"span": 1.05, "reach": 1.35, "arms": Vector3(-34, 0, 20), "hands": Vector3(-30, 0, 30), "chest": Vector3(8, 0, 0), "head": Vector3(8, 0, 10), "pitch": 5.0, "fwd": 0.04, "wings": Vector3(0, 10, -8), "wings2": Vector3(0, 4, 4), "eyes": 0.7},
	# On the toe: one arm up, one out, everything else flying behind.
	"twirl_l": {"span": 1.1, "reach": 1.4, "arm_l": Vector3(-30, 0, 74), "hand_l": Vector3(-40, 0, 20), "arm_r": Vector3(-30, 0, -14), "hand_r": Vector3(-40, 0, 0), "chest": Vector3(-6, 10, 6), "head": Vector3(-6, -10, -8), "wings": Vector3(0, 30, -4), "wings2": Vector3(0, 34, 0), "sway_wing_l": Vector3(0, 20, 16), "sway_wing_r": Vector3(0, -20, -16), "sway_hair": Vector3(24, 0, 0), "turns": 1.0, "up": 0.08, "squash": 1.06, "sway": 2.0, "spin": 3.0, "eyes": 0.7},
	"lift": {"span": 1.1, "reach": 1.4, "arms": Vector3(-30, -30, 74), "hands": Vector3(-60, 0, 0), "chest": Vector3(-14, 0, 0), "head": Vector3(-14, 0, 0), "wings": Vector3(0, 10, -6), "wings2": Vector3(0, 10, 16), "sway_wing_l": Vector3(0, 0, 20), "sway_wing_r": Vector3(0, 0, -20), "up": 0.2, "squash": 1.08, "spin": 3.0, "eyes": 0.5},
	"finale_l": {"span": 1.4, "reach": 1.55, "arm_l": Vector3(-30, 0, 78), "hand_l": Vector3(-50, 0, 30), "arm_r": Vector3(0, 10, -22), "hand_r": Vector3(50, 0, 0), "chest": Vector3(-14, -20, -16), "head": Vector3(-12, 16, 20), "roll": 14.0, "side": 0.07, "up": 0.06, "wing_l": Vector3(0, 0, 0), "wing2_l": Vector3(0, 0, 14), "sway_wing_l": Vector3(0, 0, 20), "wing_r": Vector3(0, 0, 20), "wing2_r": Vector3(0, 0, 10), "squash": 1.05, "spin": 3.0, "eyes": 0.9},
	# The plain blows: a flick of the fingers; a turn that lets the sashes and wings fly.
	"pinch_l": {"span": 0.95, "reach": 1.35, "arm_l": Vector3(-60, -70, 24), "hand_l": Vector3(-60, 0, -30), "arm_r": Vector3(16, 10, -10), "chest": Vector3(-8, -34, 0), "head": Vector3(4, 26, 8), "yaw": -12.0, "roll": 4.0, "fwd": -0.03, "eyes": 0.7},
	"flick_l": {"span": 1.05, "reach": 1.5, "arm_l": Vector3(-34, -46, 20), "hand_l": Vector3(30, 0, 40), "arm_r": Vector3(24, 10, -30), "chest": Vector3(12, 6, 6), "head": Vector3(-4, -6, 14), "yaw": 8.0, "roll": 6.0, "fwd": 0.09, "pitch": 6.0},
	"gather_l": {"span": 0.9, "reach": 1.2, "arms": Vector3(-20, -50, 0), "chest": Vector3(6, -30, 0), "head": Vector3(8, 34, 6), "yaw": -34.0, "wings": Vector3(0, 30, 0), "wings2": Vector3(0, 30, 0), "squash": 0.96, "eyes": 0.6},
	# At rest: the scent of the flower on her palm.
	"scent_l": {"span": 1.0, "reach": 1.2, "arm_l": Vector3(-44, -46, 26), "hand_l": Vector3(-10, 0, 0), "arm_r": Vector3(10, 0, -4), "chest": Vector3(6, 10, 0), "head": Vector3(16, 12, -10), "eyes": 0.1},
	"smile_l": {"span": 1.0, "reach": 1.2, "arm_l": Vector3(-34, -30, 24), "hand_l": Vector3(-10, 0, 0), "chest": Vector3(-4, 6, 0), "head": Vector3(-6, 0, 14), "roll": 3.0, "eyes": 0.35},
	# The end of the dance: a last reach, a last turn, and the flower shuts.
	"sigh": {"span": 1.15, "reach": 1.4, "arm_l": Vector3(-30, 0, 80), "arm_r": Vector3(-20, 0, -30), "chest": Vector3(-24, 10, 8), "head": Vector3(-28, 0, 14), "up": 0.08, "pitch": -8.0, "wings": Vector3(0, -10, -24), "eyes": 1.0},
	"wilt": {"span": 0.95, "reach": 1.25, "arms": Vector3(-10, -40, 0), "hands": Vector3(40, 0, 0), "chest": Vector3(14, 0, 0), "head": Vector3(18, 0, 12), "wings": Vector3(6, -30, -30), "wings2": Vector3(-6, -40, -10), "sway_wing_l": Vector3(0, -40, 10), "sway_wing_r": Vector3(0, 40, -10), "turns": 1.0, "up": -0.04, "squash": 0.96, "eyes": 0.3, "spin": 0.3},
	"closed": {"span": 0.62, "reach": 1.1, "arms": Vector3(-20, -66, 6), "hands": Vector3(-40, 0, 0), "chest": Vector3(26, 0, 0), "head": Vector3(34, 0, 10), "wings": Vector3(20, -74, -6), "wings2": Vector3(-10, -84, 24), "sway_wing_l": Vector3(-20, -76, 34), "sway_wing_r": Vector3(-20, 76, -34), "s:sway_halo": Vector3(0.4, 0.4, 0.4), "turns": 1.0, "up": -0.15, "squash": 0.84, "flap": 0.0, "sway": 0.1, "spin": 0.0, "eyes": 0.06},
}

const ACTS := {
	"lotus_judgment": {"windup": [["figure_l", 0.3], ["bud", 0.7]], "release": [["bud_end", 0.001], ["bloom", 0.16, BACK], ["bloom", 0.45], ["curtsey", 0.35], ["rest", 0.45]]},
	"lotus_rain": {"windup": [["figure_r", 0.35], ["reach_l", 0.65]], "release": [["pour_l", 0.12, IN], ["pour_l", 0.08], ["twirl_l", 0.36, OUT], ["twirl_l_end", 0.001], ["offer", 0.14, OUT], ["offer", 0.35], ["rest", 0.5]]},
	"lotus_seraph:ult": {"windup": [["wai", 0.35], ["lift", 0.65]], "release": [["twirl_l", 0.8, LINE], ["twirl_l_end", 0.001], ["figure_l", 0.18, OUT], ["figure_l", 0.07], ["twirl_r", 0.84, LINE], ["twirl_r_end", 0.001], ["finale_l", 0.2, BACK], ["finale_l", 0.45], ["rest", 0.5]]},
	"attack": [
		{"windup": [["pinch_l", 1.0]], "release": [["flick_l", 0.09, OUT], ["flick_l", 0.22], ["rest", 0.4]]},
		{"windup": [["gather_l", 1.0]], "release": [["twirl_l", 0.34, OUT], ["twirl_l_end", 0.001], ["curtsey", 0.12], ["rest", 0.35]]},
	],
	"roar": {"play": [["bud_end", 0.4], ["twirl_l", 0.6], ["twirl_l_end", 0.001], ["bloom", 0.16, BACK], ["bloom", 0.4], ["rest", 0.4]]},
	"fidget": [
		{"play": [["scent_l", 0.5], ["scent_l", 0.6], ["smile_l", 0.4], ["smile_l", 0.4], ["rest", 0.5]]},
		{"play": [["figure_l", 0.5], ["figure_l", 0.15], ["figure_r", 0.55], ["figure_r", 0.15], ["wai", 0.45], ["rest", 0.4]]},
	],
	"die": {"play": [["sigh", 0.2, OUT], ["wilt", 0.5], ["closed", 0.35], ["closed", 0.25]]},
	"rear": {"windup": [["pinch_l", 0.3], ["reach_l", 0.7]], "release": [["pour_l", 0.12, IN], ["pour_l", 0.35], ["rest", 0.45]]},
	"crouch": {"windup": [["bud", 1.0]], "release": [["bud_end", 0.001], ["bloom", 0.14, BACK], ["bloom", 0.35], ["rest", 0.45]]},
	"raise": {"windup": [["wai", 0.35], ["lift", 0.65]], "release": [["finale_l", 0.14, BACK], ["finale_l", 0.35], ["rest", 0.45]]},
}


## The dance has two sides: what ends in "_l" is mirrored into "_r"; a turn has an end that
## looks the same, its count back at nothing, so she never unwinds.
func poses() -> Dictionary:
	var out := {}
	for name_: String in POSES:
		var p: Dictionary = (POSES[name_] as Dictionary).duplicate()
		for side: String in ["l", "r"]:
			p["s:arm_" + side] = Vector3.ONE * float(p.reach)
			for wing: String in ["wing_", "wing2_", "sway_wing_"]:
				p["s:" + wing + side] = Vector3.ONE * float(p.span)
		p.erase("reach")
		p.erase("span")
		out[name_] = p
		if name_.ends_with("_l"):
			out[name_.left(-2) + "_r"] = _mirrored(p)
	for name_: String in out.keys():
		if (out[name_] as Dictionary).has("turns"):
			var end: Dictionary = (out[name_] as Dictionary).duplicate()
			end.erase("turns")
			out[name_ + "_end"] = end
	return out


static func _mirrored(given: Dictionary) -> Dictionary:
	var out := {}
	for key: String in given:
		var to := key
		if key.ends_with("_l"):
			to = key.left(-2) + "_r"
		elif key.ends_with("_r"):
			to = key.left(-2) + "_l"
		var value: Variant = given[key]
		if PAIRS.has(key) or key in ["squash", "up", "fwd", "pitch", "eyes", "sway", "flap", "spin", "shake"]:
			out[key] = value
		elif key.begins_with("s:"):
			out[to] = value
		elif value is Vector3:
			out[to] = Vector3(value.x, -value.y, -value.z)
		else:
			out[to] = -float(value)
	return out


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"lotus_seraph:ult": {"th": "ระบำบัวบานร้อยกลีบ", "style": "lotus", "slow": 1.0}}


## Five lotuses near her open one by one round to her left, then six farther out the other
## way; between two flowers there is always room, and between the rings.
func plan(_key: String, o: Vector3, f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in 5:
		out.append(BossAttack._shot(o + f.rotated(Vector3.UP, TAU * float(i) / 5.0) * 4.1, 1.7, 1.4 + 0.16 * float(i), 1.3, 0))
	for i in 6:
		out.append(BossAttack._shot(o + f.rotated(Vector3.UP, -TAU * float(i) / 6.0) * 7.9, 1.9, 2.45 + 0.14 * float(i), 1.35, 1))
	return out


## She does not walk, she dances forward: the hips from side to side, the hands answering.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var s := sin(beat * 0.5)
	var idle := 1.0 - walk
	var slow := sin(_v._breath * 0.9)
	var a := s * walk + slow * 0.45 * idle
	out["side"] = a * 0.04
	out["roll"] = a * 0.1
	out["chest"] = Vector3(0.05 * walk, -a * 0.2, -a * 0.12)
	out["head"] = Vector3(0, a * 0.12, a * 0.2)
	out["arm_l"] = Vector3(-0.3 * walk, 0, 0.35 + a * 0.5)
	out["arm_r"] = Vector3(-0.3 * walk, 0, -0.35 + a * 0.5)
	out["hand_l"] = Vector3(-0.5 * a, 0, 0)
	out["hand_r"] = Vector3(0.5 * a, 0, 0)
	out["wing_l"] = Vector3(0, 0.3 * walk + 0.25 * run, 0)
	out["wing_r"] = Vector3(0, -0.3 * walk - 0.25 * run, 0)
	out["up"] = absf(s) * 0.03 * walk


## One pointed petal standing at [param foot], turned to [param yaw], fallen open by
## [param open]; flat, a little thick in the middle.
static func _petal(b: BossProps.Build, foot: Vector3, yaw: float, open: float, tall: float, wide: float, c0: Color, c1: Color, c2: Color) -> void:
	b.at = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, open) * Basis.from_scale(Vector3(1, 1, 0.3)), foot)
	b.lathe([Vector2(0.03, 0.0), Vector2(0.5 * wide, 0.42 * tall), Vector2(0.4 * wide, 0.7 * tall), Vector2(0.0, tall)], [c0, c1, c1, c2], 4)


## An open lotus, one metre wide each way: jade under, rose outside, pale within, a gold heart.
static func _lotus() -> ArrayMesh:
	return BossProps.mesh("lotus_seraph_lotus", func(b: BossProps.Build) -> void:
		for i in 5:
			_petal(b, Vector3(0, 0.03, 0), TAU * float(i) / 5.0, 1.42, 1.0, 0.42, JADE_LOW, JADE, JADE)
		for i in 7:
			_petal(b, Vector3(0, 0.05, 0), TAU * (float(i) + 0.5) / 7.0, 1.05, 0.98, 0.42, PALE, ROSE, DEEP)
		for i in 6:
			_petal(b, Vector3(0, 0.08, 0), TAU * float(i) / 6.0, 0.68, 0.86, 0.38, PALE, PALE, ROSE)
		for i in 4:
			_petal(b, Vector3(0, 0.1, 0), TAU * (float(i) + 0.5) / 4.0, 0.3, 0.66, 0.34, PALE, PALE, ROSE)
		b.at = Transform3D.IDENTITY
		b.ball(Vector3(0, 0.3, 0), Vector3(0.15, 0.13, 0.15), GOLD, CREAM, 6, 3))


## Five petals as long as swords, fanned, their points up: one side of a flower that shuts.
static func _blade() -> ArrayMesh:
	return BossProps.mesh("lotus_seraph_blade", func(b: BossProps.Build) -> void:
		for i in 5:
			var u := float(i) - 2.0
			var tall: float = [2.0, 1.55, 1.0][absi(i - 2)]
			b.at = Transform3D(Basis(Vector3.BACK, -0.3 * u) * Basis(Vector3.RIGHT, 0.1 * absf(u)) * Basis.from_scale(Vector3(1, 1, 0.22)), Vector3(0.12 * u, 0, 0.05 * absf(u)))
			b.lathe([Vector2(0.02, 0.0), Vector2(0.17, 0.3 * tall), Vector2(0.23, 0.6 * tall), Vector2(0.12, 0.86 * tall), Vector2(0.0, tall)], [DEEP, ROSE, PALE, ROSE, GOLD], 6))


## Petals whirling flat on the ground round a thin ring.
static func _swirl() -> ArrayMesh:
	return BossProps.mesh("lotus_seraph_swirl", func(b: BossProps.Build) -> void:
		b.disc(0.93, 1.0, ROSE, PALE, 32, 0.05)
		for i in 10:
			var a := TAU * float(i) / 10.0
			var from := Vector3(cos(a), 0, sin(a)) * 0.62 + Vector3(0, 0.07, 0)
			var to := Vector3(cos(a + 0.5), 0, sin(a + 0.5)) * 0.92 + Vector3(0, 0.12, 0)
			b.leaf(from, to, Vector3(cos(a + 0.2), 0, sin(a + 0.2)) * 0.2, DEEP, PALE, 0.5))


## Loose petals in a ring, standing: what circles over her hand, what she lets fly.
static func _garland() -> ArrayMesh:
	return BossProps.mesh("lotus_seraph_garland", func(b: BossProps.Build) -> void:
		for i in 7:
			var a := TAU * float(i) / 7.0
			_petal(b, Vector3(cos(a), 0.12 * float(i % 3), sin(a)) * 0.75, -a, 0.9, 0.62, 0.3, DEEP, ROSE, PALE))


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var feet := func() -> Vector3: return cast.mob.global_position
	match cast.key:
		"lotus_judgment":
			# Petals drift round the closing bud.
			BossProps.follow(cast, _garland(), func() -> Vector3: return cast.mob.global_position + Vector3(0, 1.0, 0), {"size": 2.3, "rise": cast.windup * 0.6, "spin": 1.0})
		"lotus_rain":
			BossProps.follow(cast, _garland(), func() -> Vector3: return v.bone_at("hand_l") + Vector3(0, 0.6, 0), {"size": 1.15, "rise": cast.windup * 0.8, "spin": 1.0})
		"lotus_seraph:ult":
			# The lotus she will dance on.
			BossProps.follow(cast, _lotus(), feet, {"size": 2.3, "rise": cast.windup * 0.8})
			BossProps.follow(cast, _garland(), func() -> Vector3: return cast.mob.top_point() + Vector3(0, 0.3, 0), {"size": 1.3, "rise": cast.windup, "spin": 1.0})


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var at := cast.mob.global_position
	match cast.key:
		"lotus_judgment":
			BossProps.pop(parent, _swirl(), at, {"size": 4.0, "flat": true, "hold": 0.15, "sink": 0.3, "spin": 0.4, "mat": BossProps.glow()})
		"lotus_seraph:ult":
			# It stays open under her until the dance is over.
			BossProps.pop(parent, _lotus(), at, {"size": 2.3, "flat": true, "rise": 0.05, "hold": 2.1})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"lotus_judgment":
			BossProps.pop(parent, _lotus(), pos, {"size": r, "flat": true, "rise": 0.2, "hold": 0.8, "yaw": yaw})
			BossProps.pop(parent, _swirl(), pos, {"size": r, "flat": true, "hold": 0.3, "spin": 0.3, "mat": BossProps.glow()})
		"lotus_rain":
			if i == 0:
				mob.set_meta("lotus_heart", pos)
				BossProps.pop(parent, _lotus(), pos, {"size": r, "flat": true, "rise": 0.18, "hold": 1.1, "yaw": yaw})
			else:
				# The five lean in over the first flower: a greater one, shutting.
				var heart: Vector3 = mob.get_meta("lotus_heart", mob.global_position)
				var into := (heart - pos).normalized()
				BossProps.throw(parent, _blade(), pos - into * 2.0 + Vector3(0, 7, 0), pos - Vector3(0, 0.15, 0), 0.1, 0.0, {"size": r * 0.85, "yaw": atan2(into.x, into.z), "tilt": 0.3, "keep": 0.75})
			BossProps.pop(parent, _swirl(), pos, {"size": r, "flat": true, "hold": 0.3, "spin": 0.4, "mat": BossProps.glow()})
		"lotus_seraph:ult":
			BossProps.pop(parent, _lotus(), pos, {"size": r, "flat": true, "rise": 0.2, "hold": 2.2 - 0.12 * float(i), "yaw": yaw})
			BossProps.pop(parent, _swirl(), pos, {"size": r, "flat": true, "hold": 0.25, "spin": 0.4, "mat": BossProps.glow()})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _garland(), at * Vector3(1, 0, 1) + Vector3(0, 0.3, 0), {"size": 1.0, "flat": true, "hold": 0.1, "sink": 0.3, "spin": 0.5})


## A ring of lotuses opens round her, one after another.
func roar(mob: Mob, phase: int) -> void:
	var places: Array = []
	var n := 6 + 2 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * (0.95 + 0.2 * float(phase))), Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 2.0)))
	BossProps.crowd(mob.get_parent(), _lotus(), mob.global_position, places, 0.8, {"hold": 0.7, "rise": 0.25})
