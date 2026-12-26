extends BossActs
## ราชากบพิษ, the glutton of the swamp: a belly with a crown on it. He never hurries. He
## sits, he swells, his throat grows as big as he is, and then, all at once, something
## comes out of that mouth: the tongue, or the swamp he has drunk.
##   tongue_lash    takes aim, spits out the whole length of his tongue along the circles,
##                  slaps a pool of venom at the end of it and swallows it back
##   poison_pools   blows three great bubbles that sail over the circles; he slaps the mud
##                  with both hands and they burst
##   toad_king:ult  "ลิ้นราชันกวาดทั้งบึง": the tongue swept all the way round him like the
##                  hand of a clock (close to him or far off is safe), then he leaps and
##                  comes down on his belly (now the swept ring is safe)

const LIME := Color("a8f23c")
const PALE := Color("eaff9a")
const MOSS := Color("3f8a2a")
const MUD := Color("3a2a5c")
const PINK := Color("f890ac")
const ROSE := Color("c02c5c")

## The sweep: nine places round him, one every STEP seconds, from TURN0 degrees on his right.
const N := 9
const STEP := 0.13
const TURN0 := -70.0
const REACH := 5.6
const FLOP := 1.7

const POSES := {
	# The swelling: the whole throat a balloon, the eyes sinking shut over it.
	"gulp": {"head": Vector3(-20, 0, 0), "s:jaw": Vector3(1.02, 1.5, 1.04), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(8, 0, 8), "squash": 0.93, "eyes": 0.4},
	"aim": {"head": Vector3(-4, 0, 0), "s:jaw": Vector3(1.1, 2.3, 1.14), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(26, 0, 20), "legs": Vector3(10, 0, 0), "pitch": -10.0, "fwd": -0.1, "squash": 0.84, "eyes": 1.35, "shake": 0.4},
	"lash": {"head": Vector3(-28, 0, 0), "jaw": Vector3(52, 0, 0), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(40, 0, 30), "legs": Vector3(28, 0, 0), "pitch": 18.0, "fwd": 0.17, "squash": 0.94, "eyes": 1.35, "shake": 0.7},
	"swallow": {"head": Vector3(-14, 0, 0), "s:jaw": Vector3(1.06, 1.8, 1.08), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(10, 0, 10), "pitch": -8.0, "fwd": -0.04, "squash": 1.06, "eyes": 0.08},
	# Blowing bubbles, then up on his hind legs, hands high.
	"blow_out": {"head": Vector3(-34, 0, 0), "jaw": Vector3(30, 0, 0), "s:jaw": Vector3(1.0, 1.3, 1.0), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(16, 0, 26), "squash": 1.05, "pitch": -6.0, "eyes": 0.3, "shake": 0.8},
	"loom": {"head": Vector3(6, 0, 0), "jaw": Vector3(18, 0, 0), "arm_l": Vector3(-128, 0, 34), "arm_r": Vector3(-120, 0, -44), "legs": Vector3(14, 0, 10), "up": 0.07, "pitch": -20.0, "squash": 1.12, "eyes": 1.3, "sway": 2.0},
	"slap": {"head": Vector3(-24, 0, 0), "jaw": Vector3(30, 0, 0), "arms": Vector3(-34, 0, 30), "legs": Vector3(-8, 0, 12), "pitch": 14.0, "fwd": 0.06, "squash": 0.72, "eyes": 1.2, "sway": 2.0},
	# The sweep: turned away, all the way round behind his own mouth, up, and flat down.
	"coil": {"yaw": -128.0, "head": Vector3(-6, 24, 0), "s:jaw": Vector3(1.16, 2.6, 1.2), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(20, 0, 24), "roll": -5.0, "squash": 0.8, "eyes": 1.3, "shake": 0.5},
	"sweep0": {"yaw": TURN0, "head": Vector3(-12, 0, 0), "jaw": Vector3(46, 0, 0), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(20, 0, 50), "legs": Vector3(6, 0, 12), "pitch": 10.0, "squash": 0.86, "eyes": 1.35, "sway": 3.0},
	"sweep1": {"yaw": TURN0 + 330.0, "head": Vector3(-12, 0, 0), "jaw": Vector3(46, 0, 0), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(20, 0, 50), "legs": Vector3(6, 0, 12), "pitch": 10.0, "squash": 0.86, "eyes": 1.35, "sway": 3.0},
	"leap": {"yaw": 345.0, "up": 0.8, "pitch": 8.0, "head": Vector3(-20, 0, 0), "s:jaw": Vector3(1.1, 1.9, 1.1), "arms": Vector3(-50, 0, 96), "legs": Vector3(56, 0, 30), "squash": 1.1, "grow": 1.08, "eyes": 1.35, "sway": 3.0},
	"flop": {"yaw": 360.0, "pitch": 22.0, "head": Vector3(-30, 0, 0), "s:jaw": Vector3(1.2, 1.5, 1.2), "arms": Vector3(-60, 0, 74), "legs": Vector3(40, 0, 40), "squash": 0.52, "grow": 1.12, "fwd": 0.06, "eyes": 0.1, "sway": 3.0},
	"flopped": {"pitch": 22.0, "head": Vector3(-30, 0, 0), "s:jaw": Vector3(1.2, 1.5, 1.2), "arms": Vector3(-60, 0, 74), "legs": Vector3(40, 0, 40), "squash": 0.58, "grow": 1.1, "fwd": 0.06, "eyes": 0.4},
	# The plain blows: a hand like a wet shovel, and the belly.
	"swat_in": {"arm_l": Vector3(-70, 0, 112), "arm_r": Vector3(14, 0, -10), "yaw": 48.0, "roll": 9.0, "up": 0.02, "head": Vector3(0, -40, 0), "squash": 0.94, "eyes": 1.2},
	"swat": {"arm_l": Vector3(-88, -40, 0), "arm_r": Vector3(24, 0, -30), "yaw": -46.0, "roll": -8.0, "pitch": 9.0, "head": Vector3(-8, 36, 0), "jaw": Vector3(22, 0, 0), "fwd": 0.16, "squash": 0.95},
	"bump_in": {"pitch": -16.0, "fwd": -0.09, "squash": 0.82, "head": Vector3(6, 0, 0), "arms": Vector3(26, 0, 40), "s:jaw": Vector3(1.04, 1.6, 1.06), "eyes": 0.6},
	"bump": {"pitch": -9.0, "fwd": 0.2, "up": 0.09, "squash": 1.14, "head": Vector3(-14, 0, 0), "arms": Vector3(50, 0, 56), "legs": Vector3(30, 0, 8), "jaw": Vector3(18, 0, 0), "eyes": 0.15},
	# The croak: out, in, out, and the whole swamp hears the last one.
	"swell": {"head": Vector3(-26, 0, 0), "s:jaw": Vector3(1.16, 2.7, 1.24), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "arms": Vector3(10, 0, 14), "squash": 1.05, "eyes": 0.12},
	"croak": {"head": Vector3(-10, 0, 0), "jaw": Vector3(26, 0, 0), "arms": Vector3(4, 0, 8), "squash": 0.88, "eyes": 1.2, "shake": 0.6},
	"bellow": {"head": Vector3(-34, 0, 0), "jaw": Vector3(58, 0, 0), "s:sway_tongue": Vector3(1.0, 1.0, 1.5), "sway_tongue": Vector3(-24, 0, 0), "arms": Vector3(20, 0, 60), "legs": Vector3(6, 0, 10), "pitch": -6.0, "squash": 1.1, "grow": 1.06, "eyes": 1.35, "shake": 1.0, "sway": 3.0},
	# At rest: a fly goes by; he sits and sings to himself.
	"spy": {"head": Vector3(-14, 26, 8), "eyes": 1.35, "yaw": 6.0, "squash": 0.94, "s:sway_tongue": Vector3(0.05, 0.05, 0.05)},
	"snatch": {"head": Vector3(-22, 26, 8), "jaw": Vector3(30, 0, 0), "s:sway_tongue": Vector3(0.7, 0.7, 4.6), "sway_tongue": Vector3(-34, 0, 0), "yaw": 6.0, "squash": 1.06, "fwd": 0.03, "eyes": 1.35},
	"yum": {"head": Vector3(-8, 4, -5), "s:jaw": Vector3(1.03, 1.5, 1.05), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "squash": 0.95, "eyes": 0.08},
	"hum": {"head": Vector3(-12, 0, 5), "s:jaw": Vector3(1.1, 2.3, 1.16), "s:sway_tongue": Vector3(0.05, 0.05, 0.05), "squash": 1.03, "roll": 2.0, "eyes": 0.3},
	# The fall: a gulp gone wrong, over backwards, legs in the air.
	"choke": {"head": Vector3(-36, 0, 0), "s:jaw": Vector3(1.2, 2.9, 1.3), "arms": Vector3(-30, 0, 90), "pitch": -14.0, "squash": 1.12, "eyes": 1.35, "shake": 1.0},
	"over": {"yaw": -70.0, "pitch": -70.0, "up": 0.36, "head": Vector3(-10, 0, 0), "jaw": Vector3(40, 0, 0), "arms": Vector3(-60, 0, 80), "legs": Vector3(-30, 0, 24), "eyes": 1.2},
	"belly_up": {"yaw": -104.0, "pitch": -96.0, "up": 0.3, "fwd": 0.2, "head": Vector3(-16, 12, 0), "jaw": Vector3(34, 0, 0), "s:sway_tongue": Vector3(1, 1, 1.6), "arm_l": Vector3(-46, 0, 60), "arm_r": Vector3(-20, 0, -80), "leg_l": Vector3(-26, 0, 30), "leg_r": Vector3(10, 0, -34), "squash": 0.86, "eyes": 0.08},
	"twitch": {"yaw": -104.0, "pitch": -96.0, "up": 0.3, "fwd": 0.2, "head": Vector3(-16, 12, 0), "jaw": Vector3(38, 0, 0), "s:sway_tongue": Vector3(1, 1, 1.6), "arm_l": Vector3(-30, 0, 50), "arm_r": Vector3(-34, 0, -70), "leg_l": Vector3(16, 0, 36), "leg_r": Vector3(-30, 0, -30), "squash": 0.86, "eyes": 0.08},
}

const ACTS := {
	"tongue_lash": {"windup": [["gulp", 0.4], ["aim", 0.6, BACK]], "release": [["lash", 0.05, IN], ["lash", 0.62], ["swallow", 0.16, OUT], ["swallow", 0.22], ["rest", 0.4]]},
	"poison_pools": {"windup": [["gulp", 0.16], ["swell", 0.3, BACK], ["blow_out", 0.12, OUT], ["blow_out", 0.16], ["loom", 0.26, OUT]], "release": [["slap", 0.07, IN], ["slap", 0.42], ["rest", 0.5]]},
	"toad_king:ult": {"windup": [["gulp", 0.3], ["coil", 0.7, BACK]], "release": [["sweep0", 0.03, OUT], ["sweep1", 1.07, LINE], ["leap", 0.34, OUT], ["flop", 0.26, IN], ["flopped", 0.001], ["flopped", 0.4], ["rest", 0.5]]},
	"attack": [
		{"windup": [["swat_in", 1.0]], "release": [["swat", 0.08, IN], ["swat", 0.16], ["rest", 0.4]]},
		{"windup": [["bump_in", 1.0]], "release": [["bump", 0.09, IN], ["bump", 0.12], ["rest", 0.4]]},
	],
	"roar": {"play": [["swell", 0.22, BACK], ["croak", 0.07, OUT], ["swell", 0.2, BACK], ["croak", 0.07, OUT], ["swell", 0.24, BACK], ["bellow", 0.1, OUT], ["bellow", 0.6], ["rest", 0.35]]},
	"fidget": [
		{"play": [["spy", 0.3], ["spy", 0.45], ["snatch", 0.06, OUT], ["yum", 0.12, IN], ["yum", 0.45], ["rest", 0.35]]},
		{"play": [["hum", 0.5], ["yum", 0.4], ["hum", 0.5], ["yum", 0.4], ["rest", 0.4]]},
	],
	"die": {"play": [["choke", 0.2, OUT], ["over", 0.26, IN], ["belly_up", 0.16, OUT], ["twitch", 0.12], ["belly_up", 0.12], ["twitch", 0.14], ["belly_up", 0.2]]},
	"rear": {"windup": [["gulp", 0.4], ["swell", 0.6, BACK]], "release": [["bellow", 0.1, OUT], ["bellow", 0.35], ["rest", 0.4]]},
	"crouch": {"windup": [["bump_in", 0.5], ["leap", 0.5, OUT]], "release": [["flop", 0.1, IN], ["flopped", 0.001], ["flopped", 0.35], ["rest", 0.4]]},
	"raise": {"windup": [["swell", 0.5], ["loom", 0.5, OUT]], "release": [["slap", 0.08, IN], ["slap", 0.35], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"toad_king:ult": {"th": "ลิ้นราชันกวาดทั้งบึง", "style": "poison", "slow": 1.5}}


func plan(_key: String, o: Vector3, f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in N:
		out.append(BossAttack._shot(o + f.rotated(Vector3.UP, deg_to_rad(TURN0 + 360.0 / N * float(i))) * REACH, 1.95, 1.4 + STEP * float(i), 1.3, 0))
	out.append(BossAttack._shot(o, 3.7, 1.4 + FLOP, 1.4, 1))
	return out


## Heavy on the landing, and the throat never quite still.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, _run: float, _beat: float) -> void:
	var idle := 1.0 - walk
	var puff := maxf(0.0, sin(v._breath * 2.4))
	out["s:jaw"] = Vector3(1.0 + 0.03 * puff, 1.0 + (0.45 * idle + 0.15) * puff, 1.0 + 0.05 * puff)
	out["roll"] = sin(v._breath * 0.8) * 0.03 * idle
	if walk > 0.0:
		var hop := fposmod(v._clock * 1.15, 1.0)
		var air := sin(PI * clampf((hop - 0.18) / 0.64, 0.0, 1.0)) * walk
		out["arm_l"] = Vector3(-0.7, 0, 0.1) * air
		out["arm_r"] = Vector3(-0.7, 0, -0.1) * air
		out["pitch"] = (0.16 * cos(PI * hop)) * walk
		out["head"] = Vector3(-0.2 * cos(PI * hop), 0, 0) * walk


## The tongue, 1 m long down +Z, thick at the root.
static func _tongue() -> ArrayMesh:
	return BossProps.mesh("toad_king_tongue", func(b: BossProps.Build) -> void:
		b.limb([Vector3.ZERO, Vector3(0, 0, 0.25), Vector3(0, 0, 0.5), Vector3(0, 0, 0.75), Vector3(0, 0, 1)], 0.62, 0.4, ROSE, PINK, 8))


## Its sticky end, wet with venom.
static func _pad() -> ArrayMesh:
	return BossProps.mesh("toad_king_pad", func(b: BossProps.Build) -> void:
		b.ball(Vector3(0, 0, -0.1), Vector3(1.0, 0.62, 1.15), ROSE, PINK, 9, 6)
		b.ball(Vector3(0, 0.32, 0.1), Vector3(0.72, 0.42, 0.8), MOSS, LIME, 8, 4)
		for i in 3:
			var x := (float(i) - 1.0) * 0.62
			b.limb([Vector3(x, -0.1, 0.3), Vector3(x * 1.1, -0.5, 0.4), Vector3(x * 1.1, -0.9 - 0.2 * float(i % 2), 0.4)], 0.2, 0.04, LIME, PALE, 5))


## A crown of slime thrown up round a hole: fat drops on short necks.
static func _splash() -> ArrayMesh:
	return BossProps.mesh("toad_king_splash", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(1.0, 0), Vector2(0.9, 0.12), Vector2(0.78, 0.3), Vector2(0.7, 0.32), Vector2(0.62, 0.12), Vector2(0.0, 0.05)], [MUD, MOSS, Color("86c838"), PALE, Color("6fae30"), MOSS], 14)
		for i in 7:
			var a := TAU * float(i) / 7.0
			var out := Vector3(cos(a), 0, sin(a))
			var tall := 0.62 + 0.24 * float((i * 3) % 4)
			b.limb([out * 0.76 + Vector3(0, 0.1, 0), out * 0.86 + Vector3(0, tall * 0.6, 0), out * 1.0 + Vector3(0, tall, 0)], 0.17, 0.045, MOSS.lightened(0.1), Color("9ade3c"), 6)
			b.ball(out * 1.04 + Vector3(0, tall + 0.08, 0), Vector3(0.11, 0.14, 0.11), LIME, PALE, 6, 4))


## A pool of venom, 1 m round, its edge uneven. It lies lower than a danger circle (0.05 m),
## so the next warning is seen on top of it.
static func _pool() -> ArrayMesh:
	return BossProps.mesh("toad_king_pool", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(1.0, 0.0), Vector2(0.98, 0.03), Vector2(0.9, 0.036), Vector2(0.82, 0.02), Vector2(0.45, 0.026), Vector2(0.0, 0.026)], [MUD, MOSS, Color("7cc23a"), Color("4c8c28"), Color("5fa030"), Color("7cc03a")], 26)
		for i in 5:
			var a := TAU * float(i) / 5.0 + 0.4
			b.ball(Vector3(cos(a) * 0.9, 0.0, sin(a) * 0.9), Vector3(0.22 + 0.06 * float(i % 2), 0.034, 0.22), MOSS, Color("7cc23a"), 8, 3))


## A bubble of venom, the light on it from every side.
static func _bubble() -> ArrayMesh:
	return BossProps.mesh("toad_king_bubble", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3.ONE, Color(MOSS, 0.95), Color(LIME, 0.5), 16, 9)
		for x: float in [-1.0, 1.0]:
			b.ball(Vector3(-0.44, 0.66, 0.44 * x), Vector3(0.2, 0.15, 0.2), Color(PALE, 0.9), Color(1, 1, 1, 0.95), 8, 4)
			b.ball(Vector3(-0.1, 0.86, 0.3 * x), Vector3(0.09, 0.07, 0.09), Color(PALE, 0.9), Color(1, 1, 1, 0.95), 6, 3))


func _mouth(v: ToonMonsterVisual) -> Vector3:
	return v.bone_at("head", Vector3(0, 0.06, 0.27))


## The tongue from his mouth to [param tip] (Callable: seconds -> Vector3, where it touches)
## for [param secs], drawn out of him at the start and back in at the end.
func _shoot(cast: BossCast, tip: Callable, secs: float, facing := INF) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var mob := cast.mob
	var parent := mob.get_parent() as Node3D
	var fat := v.height * 0.12
	var body := BossProps.put(parent, _tongue(), Vector3.ZERO, {"world": true})
	var pad := BossProps.put(parent, _pad(), Vector3.ZERO, {"world": true})
	var back := 0.18
	var go := func(t: float) -> void:
		if not is_instance_valid(v) or not v.is_inside_tree() or v.act_key != "strike":
			body.hide()
			pad.hide()
			return
		# He keeps the way he started with (his feet would turn after the hero).
		if is_finite(facing):
			v.rotation.y = lerp_angle(facing, mob._yaw, clampf((t - secs) / back, 0.0, 1.0))
		var from := _mouth(v)
		var to: Vector3 = tip.call(minf(t, secs))
		if t > secs:
			to = to.lerp(from, BossActs.eased((t - secs) / back, BossActs.IN))
		var way := to - from
		if way.length() < 0.05:
			body.hide()
			return
		var turn := Basis.looking_at(-way.normalized(), Vector3.UP)
		body.global_transform = Transform3D(turn * Basis.from_scale(Vector3(fat, fat * 0.55, way.length())), from)
		pad.global_transform = Transform3D(turn * Basis.from_scale(Vector3.ONE * fat * 1.05), to)
	go.call(0.0)
	var t := body.create_tween()
	t.tween_method(go, 0.0, secs + back, secs + back)
	t.tween_callback(pad.queue_free)
	t.tween_callback(body.queue_free)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var parent := cast.mob.get_parent() as Node3D
	var h := v.height
	var mouth := func() -> Vector3: return _mouth(v)
	if cast.key == "poison_pools":
		for shot: Dictionary in cast.shots:
			var t := cast.create_tween()
			t.tween_interval(cast.windup * 0.36 + 0.09 * float(cast.shots.find(shot)))
			t.tween_callback(func() -> void:
				BossProps.throw(parent, _bubble(), mouth.call(), shot.pos + Vector3(0, 0.7, 0), maxf(float(shot.at) - cast.age, 0.1), 1.9, {"size": float(shot.r) * 0.34, "mat": BossProps.glow()}))
	else:
		# Venom wells up between his lips.
		BossProps.follow(cast, _bubble(), func() -> Vector3: return mouth.call() - Vector3(0, 0.02, 0) * h, {"size": h * (0.07 if cast.key == "tongue_lash" else 0.1), "rise": cast.windup * 0.75, "mat": BossProps.glow()})
	var spots: Array = []
	for i in 7:
		var a := TAU * float(i) / 7.0 + 0.3
		spots.append(Transform3D(Basis.from_scale(Vector3.ONE * (0.2 + 0.1 * float(i % 3))), Vector3(cos(a), 0, sin(a)) * (h * 0.52 + 0.3 * float(i % 2))))
	BossProps.crowd(cast, _bubble(), Vector3.ZERO, spots, cast.windup * 0.6, {"hold": 0.2, "rise": 0.3, "mat": BossProps.glow()})


## Venom shows through his skin; the face stays to be seen.
func tick(cast: BossCast, charge: float, _held: bool) -> void:
	cast.mob.visual.cast_glow(MOSS, 0.45 * charge)


func release(cast: BossCast) -> bool:
	# What had gathered goes with the blow; a short green flash instead of a white body.
	for c in cast.get_children():
		if c is GeometryInstance3D and not c is Label3D:
			c.queue_free()
	cast.mob.visual.flash.call_deferred(Color("2c4a12"), 0.22)
	var at := cast.mob.global_position
	if cast.key == "tongue_lash" and not cast.shots.is_empty():
		var shots := cast.shots
		var first := float(shots[0].at)
		_shoot(cast, func(t: float) -> Vector3:
			var now := first + t
			for i in range(1, shots.size()):
				if now < float(shots[i].at):
					var a: Dictionary = shots[i - 1]
					return (a.pos as Vector3).lerp(shots[i].pos, (now - float(a.at)) / maxf(float(shots[i].at) - float(a.at), 0.01)) + Vector3(0, 0.35, 0)
			return shots.back().pos + Vector3(0, 0.35, 0), float(shots.back().at) - first + 0.12)
	elif cast.key == "toad_king:ult" and cast.shots.size() > N:
		var out: Vector3 = (cast.shots[0].pos - at) * Vector3(1, 0, 1)
		var ahead := out.rotated(Vector3.UP, deg_to_rad(-TURN0))
		_shoot(cast, func(t: float) -> Vector3:
			return at + out.rotated(Vector3.UP, TAU / float(N) * t / STEP) + Vector3(0, 0.55, 0), STEP * float(N - 1) + 0.03, atan2(ahead.x, ahead.z))
	elif cast.key == "poison_pools":
		VfxKit.slam(cast.mob.get_parent() as Node3D, at + Vector3(0, 0.05, 0), LIME, 3.0)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var turn := float(i) * 1.7
	match key:
		"tongue_lash", "poison_pools":
			BossProps.pop(parent, _splash(), pos, {"size": Vector3(r * 0.92, r * 0.25 + 0.4, r * 0.92), "yaw": turn, "rise": 0.12, "hold": 0.06, "sink": 0.28})
			# The puddle stays as long as it bites (a mirror is not told: it is the last lash).
			var linger := float(shot.get("linger", 0.0))
			if key == "poison_pools" or r > 2.0:
				linger = maxf(linger, 4.0)
			if linger > 0.0:
				BossProps.pop(parent, _pool(), pos, {"size": Vector3(r, 1.0, r), "yaw": turn, "flat": true, "rise": 0.25, "hold": linger - 0.65, "sink": 0.4, "must": true})
				var spots: Array = []
				for b in 6:
					var a := TAU * float(b) / 6.0 + turn
					spots.append(Transform3D(Basis.from_scale(Vector3.ONE * r * (0.07 + 0.05 * float(b % 3))), Vector3(cos(a), 0.02, sin(a)) * r * (0.3 + 0.22 * float(b % 3))))
				BossProps.crowd(parent, _bubble(), pos, spots, linger - 1.4, {"rise": 0.5, "hold": 0.2, "sink": 0.2, "mat": BossProps.glow()})
		"toad_king:ult":
			if i < N:
				BossProps.pop(parent, _splash(), pos, {"size": Vector3(r * 0.92, r * 0.5, r * 0.92), "yaw": turn, "rise": 0.12, "hold": 0.1, "sink": 0.32})
			else:
				VfxKit.slam(parent, pos + Vector3(0, 0.05, 0), LIME, r)
				BossProps.pop(parent, _splash(), pos, {"size": Vector3(r * 0.92, r * 0.36, r * 0.92), "yaw": turn, "rise": 0.16, "hold": 0.16, "sink": 0.4})
				BossProps.pop(parent, _pool(), pos, {"size": Vector3(r * 0.98, 1.0, r * 0.98), "flat": true, "rise": 0.2, "hold": 0.7, "sink": 0.5})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _splash(), at * Vector3(1, 0, 1), {"size": Vector3(0.8, 0.7, 0.8), "rise": 0.1, "hold": 0.06, "sink": 0.25})


func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var places: Array = []
	var n := 7 + phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (0.42 + 0.14 * float(phase) + 0.12 * float(i % 2))), Vector3(cos(a), 0, sin(a)) * (mob.body_radius() + 2.0 + 0.35 * float(phase) + 0.5 * float(i % 2))))
	BossProps.crowd(parent, _bubble(), mob.global_position, places, 0.6, {"rise": 0.35, "hold": 0.1, "sink": 0.1, "mat": BossProps.glow()})
	BossProps.crowd(parent, _splash(), mob.global_position, places, 0.1, {"rise": 0.95, "hold": 0.35, "sink": 0.35})
