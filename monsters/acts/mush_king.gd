extends BossActs
## ราชาเห็ดยักษ์, the king of the meadow: short legs, a round belly, a cap three times as
## heavy as the rest of him, and a crown he is very proud of. He is made of rubber and he
## knows it: everything he does is a bounce. He shakes his cap and the spores fly, stands on
## his head to stamp the ground with it, and rides from one mushroom to the next.
##   spore_bloom   shakes his cap, five puffballs sail off; he raps his sceptre: they burst
##   cap_stomp     somersaults onto his own cap, bounces once more on it: a ring of toadstools
##   mush_king:ult "ราชาเห็ดเด้งสะเทือนทุ่ง": floats up under his cap, then three great
##                 bounces across the meadow, each one farther

const RED := Color("e8433f")
const WINE := Color("8c1c3c")
const CREAM := Color("ffeccb")
const STALK := Color("b4805e")
const SPORE := Color("fff0a0")
const AMBER := Color("d9912f")

## Seconds between two bounces of the last resort.
const BEAT := 0.75

const POSES := {
	# The bounce, wound up: a round king gone flat.
	"squat": {"squash": 0.72, "legs": Vector3(-24, 0, 16), "arms": Vector3(24, 0, 26), "chest": Vector3(10, 0, 0), "head": Vector3(-6, 0, 0), "eyes": 0.7},
	# The cap shaken out like a wet dog.
	"hug": {"arms": Vector3(-46, 40, -10), "chest": Vector3(16, 0, 0), "head": Vector3(18, 0, 0), "squash": 0.86, "eyes": 0.15},
	"shake_l": {"arms": Vector3(-20, 0, 46), "chest": Vector3(4, 0, 9), "head": Vector3(2, 24, 17), "yaw": 10.0, "side": 0.03, "squash": 0.96, "eyes": 0.12, "sway": 3.0, "spin": 4.0},
	"shake_r": {"arms": Vector3(-20, 0, 46), "chest": Vector3(4, 0, -9), "head": Vector3(2, -24, -17), "yaw": -10.0, "side": -0.03, "squash": 0.96, "eyes": 0.12, "sway": 3.0, "spin": 4.0},
	"rap_up": {"arm_r": Vector3(-96, 0, -34), "hand_r": Vector3(70, 0, 0), "arm_l": Vector3(20, 0, 66), "chest": Vector3(-14, -12, 0), "head": Vector3(-14, 8, 0), "up": 0.07, "squash": 1.12, "legs": Vector3(8, 0, 0), "eyes": 1.25},
	"rap": {"arm_r": Vector3(-38, 0, -8), "hand_r": Vector3(24, 0, 0), "arm_l": Vector3(30, 0, 84), "chest": Vector3(14, 10, 0), "head": Vector3(-14, -4, 0), "squash": 0.78, "legs": Vector3(0, 0, 14), "fwd": 0.03, "eyes": 1.2},
	# Head over heels: the crown rides on his boots meanwhile.
	"tuck": {"up": 0.75, "pitch": 70.0, "squash": 0.98, "arms": Vector3(-30, 0, 40), "legs": Vector3(-70, 0, 8), "eyes": 1.25},
	"dive": {"up": 1.62, "pitch": 180.0, "squash": 1.06, "arms": Vector3(0, 0, 88), "legs": Vector3(-14, 0, 24), "p:sway_crown": Vector3(0, -0.9, 0.04), "sway_crown": Vector3(180, 0, 0), "eyes": 1.3},
	"cap_down": {"up": 0.6, "pitch": 180.0, "squash": 0.7, "arms": Vector3(0, 0, 60), "leg_l": Vector3(-34, 0, 34), "leg_r": Vector3(30, 0, -34), "p:sway_crown": Vector3(0, -1.0, 0.04), "sway_crown": Vector3(180, 0, 0), "eyes": 0.1},
	"cap_up": {"up": 1.5, "pitch": 180.0, "squash": 1.12, "arms": Vector3(0, 0, 96), "leg_l": Vector3(30, 0, 20), "leg_r": Vector3(-34, 0, -20), "p:sway_crown": Vector3(0, -1.12, 0.04), "sway_crown": Vector3(180, 90, 0), "eyes": 1.3},
	# Under his cap as under a parachute; then the seat of the royal robe comes down.
	"float": {"up": 1.05, "squash": 1.1, "arms": Vector3(-14, 0, 92), "legs": Vector3(-58, 0, 12), "chest": Vector3(-6, 0, 0), "head": Vector3(8, 0, 0), "s:head": Vector3(1.14, 0.96, 1.14), "s:sway_cape": Vector3(1.2, 0.86, 1.4), "sway_cape": Vector3(34, 0, 0), "eyes": 1.3, "sway": 3.0},
	"seat": {"squash": 0.58, "arms": Vector3(-10, 0, 78), "legs": Vector3(-76, 0, 22), "up": -0.02, "head": Vector3(-8, 0, 0), "chest": Vector3(6, 0, 0), "eyes": 0.12},
	"spring": {"up": 1.1, "squash": 1.2, "arms": Vector3(-20, 0, 98), "legs": Vector3(20, 0, 10), "chest": Vector3(-10, 0, 0), "head": Vector3(-6, 0, 0), "sway_cape": Vector3(26, 0, 0), "eyes": 1.3, "sway": 3.0},
	# The plain blows: a whole turn behind the sceptre; the cap in the stomach.
	"bonk_in": {"yaw": -58.0, "arm_r": Vector3(-20, 0, -84), "hand_r": Vector3(0, 0, -30), "arm_l": Vector3(-50, 0, 30), "chest": Vector3(-6, -20, 0), "head": Vector3(0, 50, 0), "roll": 7.0, "squash": 0.9, "leg_l": Vector3(-26, 0, 0), "eyes": 1.2},
	"bonk": {"yaw": 52.0, "arm_r": Vector3(-84, 30, -12), "hand_r": Vector3(84, 0, 0), "arm_l": Vector3(40, 0, 74), "chest": Vector3(12, 24, 0), "head": Vector3(-8, -40, 0), "roll": -8.0, "fwd": 0.2, "up": 0.05, "squash": 1.1, "leg_l": Vector3(-40, 0, 8), "leg_r": Vector3(30, 0, 0), "eyes": 1.3, "sway": 3.0},
	"butt_in": {"chest": Vector3(-22, 0, 0), "head": Vector3(-20, 0, 0), "arms": Vector3(46, 0, 30), "pitch": -12.0, "fwd": -0.08, "squash": 0.92, "legs": Vector3(-10, 0, 6)},
	"butt": {"chest": Vector3(34, 0, 0), "head": Vector3(38, 0, 0), "arms": Vector3(62, 0, 36), "pitch": 18.0, "fwd": 0.24, "up": 0.05, "squash": 1.08, "leg_l": Vector3(30, 0, 0), "leg_r": Vector3(-16, 0, 0), "eyes": 0.1},
	# Awake: he stamps his feet, then stands as tall as a short king can.
	"stamp_l": {"roll": 9.0, "leg_l": Vector3(-34, 0, 10), "arms": Vector3(-30, 0, 40), "hands": Vector3(-20, 0, 0), "head": Vector3(6, 8, -8), "up": 0.03, "squash": 0.96},
	"stamp_r": {"roll": -9.0, "leg_r": Vector3(-34, 0, -10), "arms": Vector3(-30, 0, 40), "hands": Vector3(-20, 0, 0), "head": Vector3(6, -8, 8), "up": 0.03, "squash": 0.96},
	"proud": {"arm_r": Vector3(-92, 0, -46), "hand_r": Vector3(66, 0, 0), "arm_l": Vector3(26, 0, 40), "chest": Vector3(-20, 0, 0), "s:chest": Vector3(1.12, 1.04, 1.14), "head": Vector3(-14, 0, 0), "up": 0.04, "squash": 1.12, "eyes": 1.3, "shake": 0.5, "sway": 2.5},
	# At rest: he sets his crown straight; he strokes his beard and nods to himself.
	"crown_off": {"arm_l": Vector3(-60, 0, 96), "head": Vector3(8, 0, 10), "sway_crown": Vector3(0, 0, -24), "p:sway_crown": Vector3(0.05, -0.02, 0), "eyes": 0.8, "chest": Vector3(0, 0, -4)},
	"crown_on": {"arm_l": Vector3(-70, 0, 106), "head": Vector3(-6, 0, 0), "p:sway_crown": Vector3(0, 0.05, 0), "eyes": 0.3, "chest": Vector3(-6, 0, 0), "squash": 1.04},
	"beard": {"arm_l": Vector3(-74, -52, 0), "hand_l": Vector3(-30, 0, 0), "head": Vector3(8, 10, 6), "sway_beard": Vector3(-14, 0, 0), "eyes": 0.35, "chest": Vector3(-4, 0, 0)},
	"beard2": {"arm_l": Vector3(-52, -50, 0), "hand_l": Vector3(-10, 0, 0), "head": Vector3(-2, 10, 6), "sway_beard": Vector3(10, 0, 0), "eyes": 0.5, "chest": Vector3(-4, 0, 0)},
	# The fall: seeing stars, once round, and then there is only a mushroom in the grass.
	"dizzy": {"yaw": 150.0, "roll": 12.0, "arms": Vector3(0, 0, 80), "head": Vector3(-14, 0, 14), "chest": Vector3(-10, 0, 0), "eyes": 0.5, "sway": 3.0},
	"dizzy2": {"yaw": 330.0, "roll": -14.0, "arms": Vector3(0, 0, 60), "head": Vector3(14, 0, -16), "chest": Vector3(8, 0, 0), "squash": 0.9, "eyes": 0.3, "sway": 3.0},
	"sunk": {"yaw": 360.0, "p:chest": Vector3(0, -0.12, 0), "p:head": Vector3(0, -0.2, 0), "head": Vector3(-8, 0, 7), "arms": Vector3(10, 0, 10), "squash": 0.8, "eyes": 0.08, "p:sway_crown": Vector3(0.0, 0.16, 0.0)},
	"cap_only": {"yaw": 360.0, "p:chest": Vector3(0, -0.25, 0), "p:head": Vector3(0, -0.23, 0), "head": Vector3(6, 0, -5), "arms": Vector3(20, 0, -6), "squash": 0.9, "eyes": 0.08, "p:sway_crown": Vector3(0.3, -0.26, 0.3), "sway_crown": Vector3(50, 0, -58)},
}

const ACTS := {
	"spore_bloom": {"windup": [["hug", 0.24], ["shake_l", 0.13], ["shake_r", 0.13], ["shake_l", 0.13], ["shake_r", 0.13], ["rap_up", 0.24, BACK]], "release": [["rap", 0.07, IN], ["rap", 0.4], ["rest", 0.4, BACK]]},
	"cap_stomp": {"windup": [["squat", 0.4], ["tuck", 0.3, OUT], ["dive", 0.3, OUT]], "release": [["cap_down", 0.08, IN], ["cap_down", 0.1], ["cap_up", 0.36, OUT], ["cap_down", 0.26, IN], ["cap_down", 0.14], ["tuck", 0.22, OUT], ["squat", 0.18, IN], ["rest", 0.35, BACK]]},
	"mush_king:ult": {"windup": [["squat", 0.2], ["squat", 0.18], ["spring", 0.24, OUT], ["float", 0.38]], "release": [
		["seat", 0.07, IN], ["seat", 0.1], ["spring", 0.32, OUT], ["seat", 0.26, IN],
		["seat", 0.1], ["spring", 0.37, OUT], ["seat", 0.28, IN],
		["seat", 0.32], ["spring", 0.24, OUT], ["squat", 0.2, IN], ["rest", 0.35, BACK]]},
	"attack": [
		{"windup": [["bonk_in", 1.0, BACK]], "release": [["bonk", 0.08, IN], ["bonk", 0.16], ["rest", 0.35, BACK]]},
		{"windup": [["butt_in", 1.0]], "release": [["butt", 0.09, IN], ["butt", 0.13], ["rest", 0.4, BACK]]},
	],
	"roar": {"play": [["stamp_l", 0.15, OUT], ["stamp_r", 0.15, OUT], ["stamp_l", 0.13, OUT], ["stamp_r", 0.13, OUT], ["squat", 0.17], ["proud", 0.2, BACK], ["proud", 0.5], ["rest", 0.3]]},
	"fidget": [
		{"play": [["crown_off", 0.35], ["crown_off", 0.4], ["crown_on", 0.16, BACK], ["crown_on", 0.3], ["rest", 0.35]]},
		{"play": [["beard", 0.35], ["beard2", 0.35], ["beard", 0.3], ["beard2", 0.35], ["rest", 0.35]]},
	],
	"die": {"play": [["dizzy", 0.22, LINE], ["dizzy2", 0.26, LINE], ["sunk", 0.2, IN], ["cap_only", 0.24, OUT], ["cap_only", 0.3]]},
	"rear": {"windup": [["butt_in", 1.0]], "release": [["butt", 0.1, IN], ["butt", 0.25], ["rest", 0.4, BACK]]},
	"crouch": {"windup": [["squat", 0.45], ["spring", 0.55, OUT]], "release": [["seat", 0.09, IN], ["seat", 0.35], ["rest", 0.4, BACK]]},
	"raise": {"windup": [["hug", 0.35], ["rap_up", 0.65, BACK]], "release": [["rap", 0.08, IN], ["rap", 0.35], ["rest", 0.4, BACK]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"mush_king:ult": {"th": "ราชาเห็ดเด้งสะเทือนทุ่ง", "style": "spore", "slow": 0.0}}


## Three bounces in a line, where he stands, where the hero stood, past it: step aside.
func plan(_key: String, o: Vector3, f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	return [
		BossAttack._shot(o, 3.0, 1.5, 1.2, 0),
		BossAttack._shot(o + f * 4.2, 2.8, 1.5 + BEAT, 1.2, 1),
		BossAttack._shot(o + f * 8.4, 3.6, 1.5 + BEAT * 2.0, 1.45, 2),
	]


## A waddle with a spring in it: the belly leads, the cap comes after.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var idle := 1.0 - walk
	var breath := sin(v._breath * 2.2)
	out["squash"] = 1.0 + breath * 0.022 * idle + cos(beat * 2.0) * 0.07 * walk
	out["head"] = Vector3(0.0, 0.0, sin(v._breath * 1.1) * 0.05 * idle - sin(beat - 0.6) * 0.13 * walk)
	if walk <= 0.0:
		return
	var k := walk * (0.8 + 0.5 * run)
	out["roll"] = sin(beat) * 0.13 * k
	out["up"] = absf(cos(beat)) * 0.045 * k
	out["arm_l"] = Vector3(0.0, 0.0, 0.5) * k
	out["arm_r"] = Vector3(0.0, 0.0, -0.3) * k


static func _stool(b: BossProps.Build, foot: Vector3, tall: float, wide: float, lean: Vector3, spots: int) -> void:
	b.at = Transform3D(Basis(Vector3(lean.z, 0, -lean.x).normalized() if lean.length() > 0.01 else Vector3.RIGHT, lean.length()), foot)
	b.lathe([Vector2(wide * 0.36, 0), Vector2(wide * 0.24, tall * 0.35), Vector2(wide * 0.26, tall * 0.66), Vector2(wide * 0.96, tall * 0.6), Vector2(wide, tall * 0.68), Vector2(wide * 0.8, tall * 0.88), Vector2(wide * 0.42, tall), Vector2(0.0, tall * 1.04)],
		[STALK, CREAM, CREAM, Color("e0a890"), WINE, RED, RED.lightened(0.08), RED.lightened(0.14)], 12)
	# The white spots lie on the slope of the cap, one on the crown of it.
	var stand := b.at
	for i in spots:
		var a := TAU * float(i) / float(maxi(spots - 1, 1)) + 0.5
		var top := i == spots - 1
		var at := Vector3(0, tall * 1.022, 0) if top else Vector3(cos(a) * wide * 0.68, tall * 0.915, sin(a) * wide * 0.68)
		b.at = stand * Transform3D(Basis() if top else Basis(Vector3(sin(a), 0, -cos(a)), 0.56), at)
		var s := wide * (0.2 if i % 2 == 0 else 0.15)
		b.lathe([Vector2(s, 0), Vector2(s * 0.72, s * 0.28), Vector2(0, s * 0.36)], [CREAM.darkened(0.06), CREAM, CREAM], 8)
	b.at = Transform3D.IDENTITY


## One toadstool, 1 m across its cap.
static func _toadstool() -> ArrayMesh:
	return BossProps.mesh("mush_king_toadstool", func(b: BossProps.Build) -> void:
		_stool(b, Vector3.ZERO, 1.0, 0.52, Vector3.ZERO, 6))


## A ring of spore dust along the ground and the spores that fly up off it.
static func _puff() -> ArrayMesh:
	return BossProps.mesh("mush_king_puff", func(b: BossProps.Build) -> void:
		b.disc(0.5, 0.92, Color(SPORE, 0.0), Color(SPORE, 0.85), 28)
		b.disc(0.92, 1.0, Color(SPORE, 0.85), Color(AMBER, 0.5), 28)
		for i in 14:
			var a := TAU * float(i) / 14.0
			var out := 0.62 + 0.13 * float((i * 5) % 4)
			b.ball(Vector3(cos(a) * out, 0.12 + 0.17 * float((i * 7) % 5), sin(a) * out), Vector3.ONE * (0.016 + 0.007 * float(i % 3)), AMBER.lightened(0.3), SPORE, 5, 3))


## A puffball full of spores, on its way.
static func _pod() -> ArrayMesh:
	return BossProps.mesh("mush_king_pod", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3(1.0, 0.86, 1.0), WINE, RED, 12, 7)
		for i in 5:
			var a := TAU * float(i) / 5.0
			b.ball(Vector3(cos(a) * 0.76, 0.34, sin(a) * 0.76), Vector3(0.24, 0.22, 0.24), CREAM.darkened(0.08), CREAM, 7, 4)
		b.limb([Vector3(0, -0.7, 0), Vector3(0, -1.25, 0.1)], 0.42, 0.26, CREAM, STALK, 6))


## Spores hanging in a ring round the cap.
static func _halo() -> ArrayMesh:
	return BossProps.mesh("mush_king_halo", func(b: BossProps.Build) -> void:
		for i in 14:
			var a := TAU * float(i) / 14.0
			var s := 0.03 + 0.02 * float(i % 3)
			b.ball(Vector3(cos(a) * (1.0 + 0.12 * float(i % 2)), 0.2 * sin(float(i) * 2.4), sin(a) * (1.0 + 0.12 * float(i % 2))), Vector3.ONE * s, AMBER.lightened(0.2), SPORE, 5, 3))


static func _circle(n: int, radius: float, size: float, lean := 0.0, turn := 0.0) -> Array:
	var out: Array = []
	for i in n:
		var a := TAU * float(i) / float(n) + turn
		var way := Vector3(cos(a), 0, sin(a))
		var s := size * (1.0 if i % 2 == 0 else 0.72)
		out.append(Transform3D(Basis(Vector3(way.z, 0, -way.x), lean) * Basis(Vector3.UP, a).scaled(Vector3.ONE * s), way * radius))
	return out


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var parent := cast.mob.get_parent() as Node3D
	var h := v.height
	var cap := func() -> Vector3: return v.bone_at("head", Vector3(0, 0.24, 0))
	BossProps.follow(cast, _halo(), cap, {"size": h * 0.46, "rise": cast.windup * 0.7, "spin": 1.0, "mat": BossProps.glow()})
	if cast.key == "spore_bloom":
		# Shaken out of the cap, high over the meadow, down on the circles with the rap.
		var off := cast.windup * 0.42
		for shot: Dictionary in cast.shots:
			var t := cast.create_tween()
			t.tween_interval(off + randf() * 0.12)
			t.tween_callback(func() -> void:
				var left := maxf(float(shot.at) - cast.age, 0.1)
				BossProps.throw(parent, _pod(), cap.call(), shot.pos + Vector3(0, 0.3, 0), left, 2.6, {"size": h * 0.12, "spin": 1.5}))
	elif cast.key == "cap_stomp":
		BossProps.crowd(cast, _toadstool(), Vector3.ZERO, _circle(8, 1.7, 0.42, 0.3), cast.windup * 0.4, {"hold": cast.windup, "rise": 0.2})
	elif cast.key == "mush_king:ult":
		# The first mushroom throws him up.
		BossProps.pop(parent, _toadstool(), cast.mob.global_position, {"size": Vector3(2.6, 1.3, 2.6), "delay": cast.windup * 0.72 * 0.36, "rise": 0.14, "hold": 0.45, "sink": 0.25})


func release(cast: BossCast) -> bool:
	# What had gathered goes with the blow; a short warm flash instead of a white body.
	for c in cast.get_children():
		if c is GeometryInstance3D and not c is Label3D:
			c.queue_free()
	cast.mob.visual.flash.call_deferred(Color("5a3412"), 0.22)
	if cast.key == "mush_king:ult" and cast.shots.size() >= 3:
		# The bounces go from circle to circle whichever way he looks: this node of his is
		# not turned, only the body in it.
		var v := cast.mob.visual as ToonMonsterVisual
		var from: Vector3 = cast.shots[0].pos
		var stops: Array = [Vector3.ZERO, cast.shots[1].pos - from, cast.shots[2].pos - from]
		var go := func(t: float) -> void:
			if v.act_key != "strike":
				v.position = v.position.move_toward(Vector3.ZERO, 0.4)
				return
			var u := t / BEAT
			var p: Vector3 = stops[2]
			if u < 2.0:
				p = (stops[int(u)] as Vector3).lerp(stops[int(u) + 1], smoothstep(0.2, 1.0, fposmod(u, 1.0)))
			elif t > BEAT * 2.0 + 0.32:
				p = p.lerp(Vector3.ZERO, smoothstep(0.0, 1.0, (t - BEAT * 2.0 - 0.32) / 0.44))
			v.position = Vector3(p.x, v.position.y, p.z)
		var whole := BEAT * 2.0 + 0.8
		var hop := v.create_tween()
		hop.tween_method(go, 0.0, whole, whole)
		hop.tween_callback(func() -> void: v.position = Vector3(0, v.position.y, 0))
	return true


static func _dust(parent: Node3D, pos: Vector3, r: float, turn: float) -> void:
	BossProps.pop(parent, _puff(), pos, {"size": r, "yaw": turn, "flat": true, "rise": 0.22, "hold": 0.08, "sink": 0.4, "mat": BossProps.glow()})


## A warm blush, not a white-out: the face stays to be seen.
func tick(cast: BossCast, charge: float, _held: bool) -> void:
	cast.mob.visual.cast_glow(AMBER, 0.35 * charge)


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var turn := float(i) * 1.3
	match key:
		"spore_bloom":
			# The puffball is dust, and toadstools stand all round the place.
			_dust(parent, pos, r, turn)
			BossProps.crowd(parent, _toadstool(), pos, _circle(6, r * 0.72, r * 0.56, 0.3, turn), 0.08, {"hold": 0.5, "rise": 0.2})
		"cap_stomp":
			_dust(parent, pos, r, turn)
			if i == 0:
				VfxKit.slam(parent, pos + Vector3(0, 0.05, 0), SPORE, r)
			else:
				BossProps.pop(parent, _toadstool(), pos, {"size": Vector3(r * 1.2, r * 0.85, r * 1.2), "yaw": turn, "hold": 0.45, "rise": 0.2})
		"mush_king:ult":
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), SPORE, r)
			BossProps.crowd(parent, _toadstool(), pos, _circle(12 if i == 2 else 9, r * 0.82, r * 0.34, 0.42, turn), 0.0, {"hold": 0.45, "rise": 0.2})
			_dust(parent, pos, r, turn)
			if i < 2:
				# The next one throws him on.
				BossProps.pop(parent, _toadstool(), pos, {"size": Vector3(2.6, 1.5, 2.6), "delay": 0.08, "rise": 0.16, "hold": 0.3, "sink": 0.25})
			else:
				VfxKit.slam(parent, pos + Vector3(0, 0.05, 0), AMBER, r)
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	var p := at * Vector3(1, 0, 1)
	_dust(mob.get_parent() as Node3D, p, 0.9, 0.0)
	VfxKit.star_burst(mob.get_parent() as Node3D, p + Vector3(0, 1.0, 0), SPORE, 1.2)


func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var at := mob.global_position
	for ring in mini(phase, 1) + 1:
		BossProps.crowd(parent, _toadstool(), at, _circle(8 + 2 * ring, mob.body_radius() + 1.3 + 1.5 * float(ring), 0.7 + 0.25 * float(ring * phase), 0.22, float(ring) * 0.4), 0.55, {"hold": 0.75, "rise": 0.2})
	BossProps.pop(parent, _puff(), at, {"size": 2.0 + 0.6 * float(phase), "flat": true, "delay": 0.72, "rise": 0.3, "hold": 0.15, "sink": 0.4, "mat": BossProps.glow()})
