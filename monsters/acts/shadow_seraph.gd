extends BossActs
## ซาเลีย วิหคเงาสะท้อน, the seraph's reflection that was left behind: light as a feather and
## always half turned away. She hides in her wings before she strikes, moves in one breath,
## and is not where you saw her: what she leaves is a mirror image, a cut, a feather.
##   shadow_seraph:feathers "ขนนกเงาตัดไขว้": one wing, then the other: two rows of feather
##                          blades that cross where you stood
##   shadow_seraph:mirror   "ร้อยร่างเงาสะท้อน": slips from side to side; her images dive in
##                          from four corners, then she comes herself, lance first
##   shadow_seraph:ult      "โถงกระจกวิหคอาลัย": a lament with her wings shut, then five
##                          mirrors stand round you as she turns, and all break inward
## Beside them the story moves (StoryBoss: nova, lance, rain, veil).

const NIGHT := Color("2a2260")
const VIOLET := Color("6a54c8")
const LILAC := Color("b8a8f0")
const SILVER := Color("e8e4ff")
const GLASS := Color("a86aff")

const POSES := {
	# The two wing strokes: one wing drawn far back, swept across, then the other.
	"cock": {"wing_l": Vector3(0, 52, 26), "wing2_l": Vector3(0, 26, 12), "wing_r": Vector3(0, 26, -6), "arms": Vector3(-14, 0, 24), "chest": Vector3(4, 30, 0), "head": Vector3(-2, -24, 0), "yaw": 24.0, "roll": 8.0, "flap": 0.1},
	"stroke_l": {"wing_l": Vector3(0, -84, -12), "wing2_l": Vector3(0, -30, 0), "wing_r": Vector3(0, -40, -30), "arm_l": Vector3(-60, -30, 0), "arm_r": Vector3(24, 0, -30), "chest": Vector3(14, -34, 0), "head": Vector3(-6, 24, 0), "yaw": -30.0, "roll": -10.0, "fwd": 0.1, "flap": 0.0},
	"stroke_r": {"wing_r": Vector3(0, 84, 12), "wing2_r": Vector3(0, 30, 0), "wing_l": Vector3(0, 40, 30), "arm_r": Vector3(-50, 24, 0), "arm_l": Vector3(24, 0, 34), "chest": Vector3(14, 34, 0), "head": Vector3(-6, -24, 0), "yaw": 30.0, "roll": 10.0, "fwd": 0.14, "flap": 0.0},
	# Hidden in her wings, as in a bud.
	"bud": {"wings": Vector3(0, -88, -14), "wings2": Vector3(0, -62, 0), "arms": Vector3(-46, -26, 0), "chest": Vector3(16, 0, 0), "head": Vector3(24, 0, 0), "up": -0.03, "squash": 0.96, "eyes": 0.1, "flap": 0.05, "sway": 0.5},
	# The slips: the whole body thrown aside, wings swept back like a swallow's.
	"slip_l": {"side": 0.46, "wings": Vector3(0, 62, -8), "wings2": Vector3(0, 34, 0), "arms": Vector3(34, 0, 16), "chest": Vector3(16, 0, 0), "head": Vector3(-14, -20, 0), "roll": -24.0, "yaw": 16.0, "pitch": 12.0, "flap": 0.0, "sway": 2.0},
	"slip_r": {"side": -0.46, "wings": Vector3(0, 62, -8), "wings2": Vector3(0, 34, 0), "arms": Vector3(34, 0, 16), "chest": Vector3(16, 0, 0), "head": Vector3(-14, 20, 0), "roll": 24.0, "yaw": -16.0, "pitch": 12.0, "flap": 0.0, "sway": 2.0},
	"poise": {"arm_r": Vector3(46, 0, -26), "hand_r": Vector3(40, 0, 0), "arm_l": Vector3(-78, 0, 6), "wings": Vector3(0, 30, 40), "wings2": Vector3(0, 0, 26), "chest": Vector3(-8, -36, 0), "head": Vector3(-4, 32, 0), "up": 0.07, "fwd": -0.1, "pitch": -8.0, "flap": 0.1},
	"pierce": {"arm_r": Vector3(-84, 0, 0), "hand_r": Vector3(156, 0, 0), "arm_l": Vector3(40, 0, 24), "wings": Vector3(0, 68, -20), "wings2": Vector3(0, 30, 0), "chest": Vector3(22, 24, 0), "head": Vector3(-26, -18, 0), "pitch": 20.0, "fwd": 0.34, "up": -0.03, "flap": 0.0, "eyes": 1.25},
	# The lament: opened to the sky, one slow turn with the wings wide, then arms and wings
	# fall together.
	"lament": {"arms": Vector3(-46, 0, 62), "hand_r": Vector3(30, 0, 0), "wings": Vector3(0, 8, 44), "wings2": Vector3(0, 0, 26), "chest": Vector3(-22, 0, 0), "head": Vector3(-34, 0, 0), "up": 0.12, "squash": 1.05, "eyes": 0.12, "flap": 0.15, "spin": 6.0},
	"turning": {"turns": 1.0, "arms": Vector3(-60, 0, 74), "hand_r": Vector3(40, 0, 0), "wings": Vector3(0, -18, 14), "wings2": Vector3(0, -14, 8), "chest": Vector3(-10, 0, 0), "head": Vector3(-16, 0, 0), "up": 0.15, "roll": 6.0, "eyes": 0.5, "flap": 0.1, "sway": 2.0, "spin": 8.0},
	"turned": {"arms": Vector3(-60, 0, 74), "hand_r": Vector3(40, 0, 0), "wings": Vector3(0, -18, 14), "wings2": Vector3(0, -14, 8), "chest": Vector3(-10, 0, 0), "head": Vector3(-16, 0, 0), "up": 0.15, "roll": 6.0, "eyes": 0.5, "flap": 0.1, "sway": 2.0, "spin": 8.0},
	"break": {"arms": Vector3(-74, -34, 0), "hand_r": Vector3(30, 0, 0), "wings": Vector3(0, -74, -24), "wings2": Vector3(0, -40, -6), "chest": Vector3(28, 0, 0), "head": Vector3(4, 0, 0), "up": -0.02, "squash": 0.93, "fwd": 0.05, "flap": 0.0, "eyes": 1.25},
	# The plain thrust.
	"draw": {"arm_r": Vector3(40, 0, -18), "hand_r": Vector3(34, 0, 0), "arm_l": Vector3(-58, 0, 10), "wings": Vector3(0, 20, 26), "chest": Vector3(-4, -30, 0), "head": Vector3(0, 26, 0), "fwd": -0.05, "flap": 0.3},
	"thrust": {"arm_r": Vector3(-82, 6, 0), "hand_r": Vector3(152, 0, 0), "arm_l": Vector3(28, 0, 26), "wings": Vector3(0, 44, -16), "chest": Vector3(14, 30, 0), "head": Vector3(-14, -22, 0), "pitch": 10.0, "fwd": 0.17, "flap": 0.1},
	# The cry: every wing up like a fan behind her.
	"fan": {"arms": Vector3(-28, 0, 70), "wings": Vector3(0, 10, -12), "wings2": Vector3(0, 6, 22), "chest": Vector3(-24, 0, 0), "head": Vector3(-36, 0, 0), "up": 0.09, "grow": 1.06, "squash": 1.05, "shake": 0.5, "eyes": 1.3, "flap": 0.1, "spin": 9.0},
	# At rest: she smooths a feather; she grieves behind her hand.
	"preen": {"wing_l": Vector3(0, -58, -6), "wing2_l": Vector3(0, -46, 0), "arm_l": Vector3(-44, 0, 10), "arm_r": Vector3(-10, 0, -4), "chest": Vector3(4, 12, 0), "head": Vector3(16, 30, 8), "eyes": 0.35, "flap": 0.1},
	"preen_2": {"wing_l": Vector3(0, -58, -2), "wing2_l": Vector3(0, -58, 6), "arm_l": Vector3(-62, 0, 22), "arm_r": Vector3(-10, 0, -4), "chest": Vector3(4, 16, 0), "head": Vector3(8, 38, 4), "eyes": 0.35, "flap": 0.1},
	"grieve": {"arm_l": Vector3(-104, -40, 0), "arm_r": Vector3(4, 0, -4), "wings": Vector3(0, -24, -46), "wings2": Vector3(0, -20, -14), "chest": Vector3(12, -8, 0), "head": Vector3(26, -14, -8), "up": -0.02, "eyes": 0.08, "flap": 0.15, "sway": 0.6},
	# For rain and veil: the lance to the sky, and down.
	"call": {"arm_r": Vector3(-150, 0, -12), "hand_r": Vector3(140, 0, 0), "arm_l": Vector3(-20, 0, 50), "wings": Vector3(0, 6, 40), "wings2": Vector3(0, 0, 24), "chest": Vector3(-16, 10, 0), "head": Vector3(-26, 0, 0), "up": 0.1, "flap": 0.3, "spin": 5.0},
	"bid": {"arm_r": Vector3(-62, 0, 0), "hand_r": Vector3(126, 0, 0), "arm_l": Vector3(20, 0, 40), "wings": Vector3(0, -30, -44), "wings2": Vector3(0, -10, -14), "chest": Vector3(22, 0, 0), "head": Vector3(-14, 0, 0), "up": -0.01, "squash": 0.96, "flap": 0.0},
	# The end: she is struck out of the air, turns once and settles under her own wings.
	"struck": {"arms": Vector3(20, 0, 70), "wings": Vector3(0, -30, 50), "wings2": Vector3(0, -30, 30), "chest": Vector3(-32, 0, 0), "head": Vector3(-38, 0, 0), "up": 0.08, "pitch": -14.0, "eyes": 1.3, "flap": 0.0},
	"fall": {"arms": Vector3(-20, 0, 60), "wings": Vector3(0, 10, 66), "wings2": Vector3(0, 0, 40), "chest": Vector3(8, 0, 0), "head": Vector3(10, 0, 14), "turns": 0.5, "up": -0.06, "roll": 14.0, "eyes": 0.4, "flap": 0.0, "sway": 2.0},
	"fallen": {"arms": Vector3(-36, 0, 20), "wings": Vector3(0, -52, -30), "wings2": Vector3(0, -30, -4), "chest": Vector3(46, 0, 0), "head": Vector3(30, 0, 12), "turns": 1.0, "up": -0.19, "squash": 0.8, "pitch": 14.0, "eyes": 0.08, "flap": 0.0, "sway": 0.3, "spin": 0.1},
}

const ACTS := {
	"shadow_seraph:feathers": {"windup": [["bud", 0.5], ["cock", 0.5]], "release": [["stroke_l", 0.13, IN], ["stroke_l", 0.42], ["stroke_r", 0.2, IN], ["stroke_r", 0.36], ["rest", 0.5]]},
	"shadow_seraph:mirror": {"windup": [["bud", 1.0]], "release": [["slip_l", 0.1, OUT], ["slip_l", 0.1], ["slip_r", 0.1, OUT], ["slip_r", 0.1], ["slip_l", 0.1, OUT], ["slip_l", 0.1], ["poise", 0.24, OUT], ["poise", 0.26], ["pierce", 0.1, IN], ["pierce", 0.4], ["rest", 0.5]]},
	"shadow_seraph:ult": {"windup": [["bud", 0.55], ["lament", 0.45, BACK]], "release": [["turning", 1.1, SOFT], ["turned", 0.001], ["break", 0.19, IN], ["break", 0.5], ["rest", 0.5]]},
	"story_nova": {"windup": [["bud", 0.75], ["bud", 0.25]], "release": [["fan", 0.13, OUT], ["fan", 0.42], ["rest", 0.45]]},
	"story_lance": {"windup": [["draw", 0.5], ["poise", 0.5]], "release": [["pierce", 0.09, IN], ["pierce", 0.38], ["rest", 0.45]]},
	"story_rain": {"windup": [["grieve", 0.35], ["call", 0.65, BACK]], "release": [["bid", 0.12, IN], ["bid", 0.35], ["rest", 0.45]]},
	"story_veil": {"windup": [["bud", 0.5], ["lament", 0.5]], "release": [["turning", 0.7, OUT], ["turned", 0.001], ["rest", 0.45]]},
	"attack": [
		{"windup": [["draw", 1.0]], "release": [["thrust", 0.08, IN], ["thrust", 0.16], ["rest", 0.35]]},
		{"windup": [["cock", 1.0]], "release": [["stroke_l", 0.1, IN], ["stroke_l", 0.16], ["rest", 0.38]]},
	],
	"roar": {"play": [["bud", 0.4], ["bud", 0.12], ["fan", 0.2, BACK], ["fan", 0.7], ["rest", 0.4]]},
	"fidget": [
		{"play": [["preen", 0.45], ["preen_2", 0.35], ["preen", 0.35], ["preen_2", 0.35], ["rest", 0.45]]},
		{"play": [["grieve", 0.7], ["grieve", 1.1], ["rest", 0.6]]},
	],
	"die": {"play": [["struck", 0.16, OUT], ["fall", 0.3, IN], ["fallen", 0.34, OUT], ["fallen", 0.4]]},
	"rear": {"windup": [["draw", 0.4], ["poise", 0.6]], "release": [["pierce", 0.1, IN], ["pierce", 0.3], ["rest", 0.4]]},
	"crouch": {"windup": [["bud", 1.0]], "release": [["fan", 0.12, OUT], ["fan", 0.4], ["rest", 0.4]]},
	"raise": {"windup": [["call", 1.0, BACK]], "release": [["bid", 0.12, IN], ["bid", 0.35], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	var color := Color("a47aff")
	return {
		"shadow_seraph:feathers": {"th": "ขนนกเงาตัดไขว้", "style": "void", "slow": 0.0, "color": color},
		"shadow_seraph:mirror": {"th": "ร้อยร่างเงาสะท้อน", "style": "void", "slow": 0.0, "color": color},
		"shadow_seraph:ult": {"th": "โถงกระจกวิหคอาลัย", "style": "void", "slow": 1.5, "color": color},
	}


func kit(_template: Dictionary) -> Array[String]:
	return ["shadow_seraph:feathers", "shadow_seraph:mirror", "shadow_seraph:ult"]


func plan(key: String, _o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match key:
		"shadow_seraph:feathers":
			for i in 3:
				out.append(BossAttack._shot(h + f.rotated(Vector3.UP, PI * 0.25) * 3.3 * float(1 - i), 1.7, 1.2 + 0.1 * float(i), 1.15, 0))
			for i in 2:
				out.append(BossAttack._shot(h + f.rotated(Vector3.UP, -PI * 0.25) * 3.3 * float(1 - 2 * i), 1.7, 1.95 + 0.12 * float(i), 1.15, 1))
		"shadow_seraph:mirror":
			for i in 4:
				out.append(BossAttack._shot(h + f.rotated(Vector3.UP, [0.8, -2.36, -0.8, 2.36][i]) * 3.4, 1.7, 1.2 + 0.2 * float(i), 1.1, 0))
			out.append(BossAttack._shot(h, 2.1, 2.4, 1.25, 1))
		_:
			for i in 5:
				out.append(BossAttack._shot(h - f.rotated(Vector3.UP, TAU * float(i) / 5.0) * 4.2, 1.8, 1.4 + 0.14 * float(i), 1.15, 0))
			out.append(BossAttack._shot(h, 2.4, 2.7, 1.3, 1))
	return out


## Adrift: she sinks and lifts, sways, and leans into her flight with her wings back.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	out["side"] = sin(v._breath * 0.7) * 0.03
	out["roll"] = cos(v._breath * 0.7) * 0.05 + sin(beat) * 0.08 * walk
	out["arm_l"] = Vector3(-0.18 + sin(v._breath * 0.9) * 0.08, 0, 0.12)
	if walk > 0.0:
		out["wing_l"] = Vector3(0, 0.45, 0) * walk
		out["wing_r"] = Vector3(0, -0.45, 0) * walk
		out["head"] = Vector3(-0.16 - 0.1 * run, 0, 0) * walk
		out["up"] = 0.03 * run


## What she fights with, each one mesh.
static func _prop(thing: String) -> ArrayMesh:
	return BossProps.mesh("shadow_seraph_" + thing, func(b: BossProps.Build) -> void: _shape(thing, b))


## One feather: a shaft, the blade, its barbs cut in on both sides ([param half] is how far out).
static func _feather(b: BossProps.Build, foot: Vector3, tip: Vector3, half: Vector3, dark: Color, light: Color) -> void:
	var way := tip - foot
	b.leaf(foot, tip, half * 1.1, dark, light, 0.6)
	for i in 4:
		var root := foot + way * (0.24 + 0.15 * float(i))
		for side: float in [-1.0, 1.0]:
			b.leaf(root, root + way * 0.26 + half * side * (0.75 + 0.3 * sin(PI * float(i) / 3.0)), way * 0.2, dark.lerp(light, 0.2 * float(i)), light, 0.5)


static func _shape(thing: String, b: BossProps.Build) -> void:
	match thing:
		"quill":  # a feather blade, leading +Z
			for wide: Vector3 in [Vector3(0.36, 0, 0), Vector3(0, 0.36, 0)]:
				_feather(b, Vector3(0, 0, -1.1), Vector3(0, 0, 1.0), wide, NIGHT, SILVER)
		"ring":  # shed feathers, flying round after one another
			for i in 8:
				var a := TAU * float(i) / 8.0
				var out := Vector3(cos(a), 0.12 * float(i % 2 * 2 - 1), sin(a))
				_feather(b, out + Vector3(-sin(a), 0, cos(a)) * -0.3, out + Vector3(-sin(a), 0.1, cos(a)) * 0.34, (out + Vector3(0, 0.7, 0)) * 0.1, VIOLET, SILVER)
		"plume":  # three feathers stuck in the ground
			for i in 3:
				var a := TAU * float(i) / 3.0 + 0.4
				var out := Vector3(cos(a), 0, sin(a))
				var foot := out * 0.24 - Vector3(0, 0.12, 0)
				var tip := out * (0.62 + 0.1 * float(i)) + Vector3(0, 1.75 - 0.3 * float(i), 0)
				_feather(b, foot, tip, Vector3(-out.z, 0, out.x) * 0.36, VIOLET, SILVER)
				_feather(b, foot, tip, out * 0.2, NIGHT, LILAC)
		"cut":  # what a feather leaves on the ground
			for i in 3:
				var x := (float(i) - 1.0) * 0.42
				b.leaf(Vector3(x, 0.1, -0.95 + absf(x) * 0.5), Vector3(x, 0.1, 0.95 - absf(x) * 0.5), Vector3(0.2, 0, 0), VIOLET, SILVER, 0.5)
		"shade":  # her image: a swallow of dusk, leading +Z
			b.at = Transform3D(Basis.from_scale(Vector3(0.8, 0.8, 1)), Vector3.ZERO)
			b.ball(Vector3.ZERO, Vector3(0.24, 0.22, 0.8), NIGHT, VIOLET, 7, 5)
			b.at = Transform3D.IDENTITY
			for side: float in [-1.0, 1.0]:
				for i in 4:
					b.leaf(Vector3(side * 0.12, 0.05, 0.3 - 0.16 * float(i)), Vector3(side * (1.7 - 0.3 * float(i)), 0.34 - 0.06 * float(i), -0.5 - 0.22 * float(i)), Vector3(0, 0.06, 0.62), Color(NIGHT, 0.95), Color(LILAC, 0.85), 0.5)
				b.leaf(Vector3(side * 0.06, 0, -0.6), Vector3(side * 0.4, 0.05, -1.7), Vector3(0.16, 0, 0), NIGHT, Color(LILAC, 0.7))
				b.ball(Vector3(side * 0.12, 0.08, 0.6), Vector3(0.05, 0.05, 0.09), SILVER, SILVER, 5, 3)
		"mirror":  # a tall oval glass in a silver frame, winged, facing +Z; from behind only its frame
			b.at = Transform3D(Basis.from_scale(Vector3(0.72, 1.12, 1)) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.36, 0))
			b.lathe([Vector2(0.86, -0.06), Vector2(0.98, -0.1), Vector2(1.05, 0.0), Vector2(0.98, 0.12), Vector2(0.86, 0.08), Vector2(0.86, -0.06)], [Color("5c588e"), Color("5c588e"), LILAC, SILVER, Color("5c588e")], 18)
			b.lathe([Vector2(0.86, 0.07), Vector2(0.5, 0.07), Vector2(0.0, 0.07)], [Color("4a2f9c"), GLASS, Color("e9d6ff")], 18)
			b.at = Transform3D.IDENTITY
			b.leaf(Vector3(-0.34, 1.0, 0.09), Vector3(0.3, 2.0, 0.09), Vector3(0.16, -0.1, 0), SILVER, Color("ffffff"))
			for side: float in [-1.0, 1.0]:
				for i in 3:
					_feather(b, Vector3(side * (0.45 + 0.1 * float(i)), 2.1 - 0.2 * float(i), 0), Vector3(side * (0.95 + 0.12 * float(i)), 2.95 - 0.45 * float(i), -0.1), Vector3(side * 0.13, -0.08, 0), VIOLET, SILVER)
				b.leaf(Vector3(side * 0.2, 0.3, 0), Vector3(side * 0.5, -0.08, 0.1), Vector3(0.2, 0, 0), Color("5c588e"), SILVER)
		"shards":  # broken glass standing out of the ground
			for i in 9:
				var a := TAU * float(i) / 9.0
				var out := Vector3(cos(a), 0, sin(a))
				b.at = Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.BACK, -0.35 - 0.2 * float(i % 3)) * Basis.from_scale(Vector3(0.22, 1, 1)), out * (0.42 + 0.22 * float(i % 2)))
				b.shard(Vector3.ZERO, 0.22, 1.25 - 0.28 * float(i % 3), Color("5a3cb0"), SILVER if i % 2 == 0 else Color("d9b8ff"), Vector3(0, 0, 0.16), 4, 0.5)
			b.at = Transform3D.IDENTITY


## Lands on circle [param shot] at its time, counted from the start of the cast: thrown from
## [param from] (Callable -> Vector3), [param secs] on the way.
static func _send(cast: BossCast, shot: Dictionary, thing: String, from: Callable, secs: float, opts: Dictionary) -> void:
	var host := cast.get_parent()
	var pos: Vector3 = shot.pos
	var t := host.create_tween()
	t.tween_interval(maxf(float(shot.at) - secs, 0.01))
	t.tween_callback(func() -> void: BossProps.throw(host, _prop(thing), from.call(), pos + Vector3(0, 0.3, 0), secs, 0.6, opts))


## A story move's shapes (StoryBoss warns of them on the ground) as the cast's circles; a
## lance's keeps its way in "dir".
static func _story(cast: BossCast) -> void:
	if not cast.key.begins_with("story_") or not cast.shots.is_empty():
		return
	var boss := StoryBoss.of(cast.mob)
	for s: Dictionary in (boss.telegraph.get("shapes", []) if boss != null else []):
		cast.shots.append({"pos": s.center, "r": float(s.get("radius", 0.0)), "at": cast.windup, "dir": s.get("dir", Vector3.ZERO)})
	if cast.shots.is_empty():
		cast.shots.append({"pos": cast.mob.global_position * Vector3(1, 0, 1), "r": StoryBoss.NOVA_RADIUS, "at": cast.windup, "dir": cast.mob.visual.global_basis.z.normalized()})


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	_story(cast)
	var glass := BossProps.glow()
	match cast.key:
		"shadow_seraph:feathers":
			for i in cast.shots.size():
				var wing := "wing2_l" if i < 3 else "wing2_r"
				_send(cast, cast.shots[i], "quill", func() -> Vector3: return v.bone_at(wing), 0.26, {"size": 1.3, "point": true})
		"shadow_seraph:mirror":
			# Her images come in low from outside, one from each corner.
			var middle: Vector3 = cast.shots.back().pos if not cast.shots.is_empty() else Vector3.ZERO
			for i in maxi(cast.shots.size() - 1, 0):
				var pos: Vector3 = cast.shots[i].pos
				var way := (pos - middle).normalized()
				_send(cast, cast.shots[i], "shade", func() -> Vector3: return pos + way * 6.5 + Vector3(0, 3.4, 0), 0.3, {"size": 1.5, "point": true, "mat": glass})
		"shadow_seraph:ult":
			# The great glass opens over her: it is the one that breaks.
			BossProps.follow(cast, _prop("mirror"), func() -> Vector3: return v.global_transform * Vector3(0, v.height * 0.42, -v.height * 0.34), {"size": v.height * 0.36, "yaw": v.global_rotation.y, "rise": cast.windup * 0.8})
			for shot: Dictionary in cast.shots:
				if float(shot.r) < 2.2:
					var in_: Vector3 = cast.shots.back().pos - shot.pos
					shot["face"] = atan2(in_.x, in_.z)
					_send(cast, shot, "quill", func() -> Vector3: return shot.pos + Vector3(0, 9, 0), 0.22, {"size": 1.6, "point": true})
			return
	# Feathers she has shed circle her while she hides.
	BossProps.follow(cast, _prop("ring"), func() -> Vector3: return v.global_transform * Vector3(0, v.height * 0.36, 0), {"size": v.height * 0.4, "rise": cast.windup * 0.8, "spin": 0.75})


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	var at := cast.mob.global_position
	var facing := v.global_rotation.y
	match cast.key:
		"shadow_seraph:feathers":
			VfxKit.slash_arc(parent, v.bone_at("chest"), facing, LILAC, v.height * 0.55, 0.3)
		"shadow_seraph:mirror":
			# Where she stood an image stays behind.
			for side: float in [-1.0, 1.0]:
				BossProps.pop(parent, _prop("mirror"), at + v.global_basis.x.normalized() * side * v.height * 0.5, {"size": 1.6, "yaw": facing, "hold": 0.7, "rise": 0.14, "sink": 0.25})
		"story_nova", "story_veil":
			var ring: Array = []
			var far := float(cast.shots[0].r) * 0.86
			for i in 11:
				var a := TAU * float(i) / 11.0
				ring.append(Transform3D(Basis(Vector3.UP, -a).scaled(Vector3.ONE * 1.15), Vector3(cos(a), 0, sin(a)) * far))
			BossProps.crowd(parent, _prop("plume"), at, ring, 0.12, {"hold": 0.45, "rise": 0.12})
		"story_lance":
			var way: Vector3 = cast.shots[0].dir
			BossProps.throw(parent, _prop("shade"), at + way * 1.5 + Vector3(0, 1.6, 0), at + way * StoryBoss.LANCE_LENGTH + Vector3(0, 1.2, 0), 0.3, 0.0, {"size": 2.0, "point": true, "mat": BossProps.glow()})
		"story_rain":
			for shot: Dictionary in cast.shots:
				BossProps.pop(parent, _prop("plume"), shot.pos, {"size": 1.7, "hold": 0.5, "rise": 0.08})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	var glass := BossProps.glow()
	match key:
		"shadow_seraph:feathers":
			BossProps.pop(parent, _prop("plume"), pos, {"size": r * 0.95, "yaw": yaw + float(i) * 1.3, "hold": 0.7, "rise": 0.07, "sink": 0.3})
			BossProps.pop(parent, _prop("cut"), pos, {"size": r, "yaw": yaw + PI * (0.25 if i < 3 else -0.25), "flat": true, "hold": 0.35, "mat": glass})
		"shadow_seraph:mirror":
			BossProps.pop(parent, _prop("shards"), pos, {"size": r * 0.95, "yaw": yaw, "hold": 0.4, "rise": 0.08, "sink": 0.25})
			BossProps.pop(parent, _prop("cut"), pos, {"size": r, "yaw": yaw + float(i), "flat": true, "hold": 0.25, "mat": glass})
			if r > 2.0:
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), GLASS, r)
		"shadow_seraph:ult":
			if r < 2.2:
				# The glass stands until they all break; it looks at whoever is in the middle.
				var turn := float(shot.get("face", yaw + PI))
				BossProps.pop(parent, _prop("mirror"), pos, {"size": r * 0.86, "yaw": turn, "hold": maxf(2.6 - float(shot.at), 0.3), "rise": 0.12, "sink": 0.1})
				BossProps.pop(parent, _prop("cut"), pos, {"size": r, "yaw": turn, "flat": true, "hold": 0.4, "mat": glass})
			else:
				var ring: Array = []
				for k in 5:
					ring.append(Transform3D(Basis(Vector3.UP, TAU * float(k) / 5.0 + yaw).scaled(Vector3.ONE * r * 0.62), Vector3(sin(TAU * float(k) / 5.0 + yaw + PI), 0, cos(TAU * float(k) / 5.0 + yaw + PI)) * r * 0.9))
				BossProps.crowd(parent, _prop("shards"), pos, ring, 0.1, {"hold": 0.6, "rise": 0.08})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), LILAC, r * 1.3)
				VfxKit.pillar(parent, pos, GLASS, 8.0, r * 0.7, 0.45, SILVER)
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _prop("cut"), at * Vector3(1, 0, 1), {"size": 1.1, "yaw": mob.visual.rotation.y, "flat": true, "hold": 0.15, "sink": 0.25, "mat": BossProps.glow()})


## Feathers fall into a ring round her.
func roar(mob: Mob, phase: int) -> void:
	var places: Array = []
	var n := 7 + 3 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, -a).scaled(Vector3.ONE * (1.0 + 0.25 * float(i % 2) + 0.15 * float(phase))), Vector3(cos(a), 0, sin(a)) * (mob.body_radius() + 2.2 + 0.5 * float(i % 2))))
	BossProps.crowd(mob.get_parent(), _prop("plume"), mob.global_position, places, 0.45, {"hold": 0.8, "rise": 0.12})
