extends "res://combat/chatur_ult/_chatur_ult.gd"
## หมัดพันพยัคฆ์, the Muay Thai fighter's skill of the full Chatur set: thirty punches on one
## foe. No seal, no pillars, no giant.
##
##   dash     the boxer runs into punching range (its own hero: to the target's flank, so
##            the camera sees the fight from the side);
##   flurry   29 punches in five bursts, each burst faster than the last: a tiger's paw of
##            flame from the left, the right, above, below, and the cut of its claws. The body
##            punches with them (TigerKit.Fists). The damage lands with the last punch of a burst;
##   others   on the same beats claws tear along the ground from the target to every other
##            foe, for the same share;
##   still    the last fist drawn back, a tiger's head of flame gathering over it, roaring;
##   last     the head lunges through the target; a shock ring, the ground torn by four claws,
##            embers; a foe that can be thrown flies off (MuayThai.kick).
##
## Everything it draws hangs under this node and goes with it.

const Tiger := preload("res://combat/chatur_ult/_tiger_kit.gd")

## Punches in each burst; the last blow is the thirtieth.
const BURSTS := [6, 6, 6, 6, 5]
## The first punch is thrown out of the dash, this long after the release.
const FIRST := 0.18
const DASH_FROM := 0.03
const DASH_TIME := 0.22
## How far from the target's edge the boxer stands.
const ARM := 1.1
const STILL_AT := 2.46
const LUNGE_AT := 3.0
## The body is let go of this long after the last blow.
const REST := 0.42
## How far the last blow throws its target (metres).
const THROW := 6.0
const LINGER := 1.15
## A paw is in the air this long.
const FLIGHT := 0.12
## The ground claws leave the target this long before the blow they carry.
const RUN := 0.2
const PAWS := 8
const CUTS := 22
const RUNS := 24
## Where the punches come from, seen from the boxer: right, up, and the roll of the paw.
const WAYS := [[1.0, 0.12, 0.7], [-1.0, 0.2, -0.7], [0.62, -0.5, 2.5], [-0.45, 0.95, -0.2], [0.35, 0.3, 0.2], [-0.72, -0.45, -2.5], [0.8, 0.75, 0.4]]

## Seconds after the release of each punch of the flurry.
var hits: Array[float] = []
var star: Node3D
## Where the star is struck (kept when it dies), and its size.
var at := Vector3.ZERO
var girth := 0.5
## Everything is drawn for the distance it is seen from: 1 at the field camera's 22 m.
var big := 1.0

var _goal := Vector3.INF
var _from := Vector3.ZERO
var _ran := 0.0
var _may_close := false
var _body: Tiger.Fists
var _fallback := 0
## The body whose arms and wings this cast holds.
var _skin: WeakRef
var _arms: Tiger.Arms
var _paws: MultiMeshInstance3D
var _cuts: MultiMeshInstance3D
var _runs: MultiMeshInstance3D
var _head: MeshInstance3D
var _halo: MeshInstance3D
var _bang: Array[MeshInstance3D] = []
var _next := 0
var _cut := 0
var _run := 0
var _sent := 0
var _roared := false


static func warm(slicer: SceneTree = null) -> void:
	await Tiger.warm(slicer)


## When each punch of the flurry lands: evenly through its burst, the last on the blow.
static func punches(beats: Array) -> Array[float]:
	var out: Array[float] = []
	var from := FIRST
	for b in BURSTS.size():
		var to := float(beats[b][0])
		for i in int(BURSTS[b]):
			out.append(lerpf(from, to, float(i + 1) / float(BURSTS[b])))
		from = to
	return out


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	global_transform = Transform3D.IDENTITY
	hits = punches(ChaturSkillData.beats(&"muaythai"))
	super(who, data, aim, target, hero_side, mult)
	# Which way the camera looks, not where it stands: it follows the boxer through the dash.
	var camera := get_viewport().get_camera_3d()
	if camera and Kit.flat(camera.global_basis.z).length() > 0.1:
		cam_dir = Kit.flat(camera.global_basis.z).normalized()
	if _foes.is_empty():
		at = who.global_position + Kit.facing(who) * 1.7 + Vector3.UP * 1.1
	_mark(_foes[0] if not _foes.is_empty() else null)
	_plan_dash()
	if _goal != Vector3.INF:
		# Its feet tear the ground on the way.
		_furrow(_from, _goal, DASH_FROM, DASH_TIME, 0.6 * big, true)
	_look()
	_hold()
	var visual := MuayThai.visual_of(caster)
	_body = Tiger.Fists.of(visual)
	if visual:
		_skin = weakref(visual)
		visual.set_meta(Tiger.FIGHTS, get_instance_id())
		Tiger.fold_wings(visual)


func _mark(foe: Node3D) -> void:
	star = foe
	if star == null:
		return
	at = Kit.hit_point(star)
	girth = Kit.body(star)


# ---------------------------------------------------------------------------
# The boxer
# ---------------------------------------------------------------------------

## Into punching range, by the rules a dash keeps: not from the saddle, not for a fighter
## rooted or holding the altar; walls stop it, a war's limits shorten it.
func _plan_dash() -> void:
	if star == null or not (caster is CharacterBody3D) or not _free():
		return
	_may_close = own or caster is Rival
	_from = caster.global_position
	var out := Kit.flat(_from - star.global_position)
	var stop := ARM + girth
	if not own and out.length() <= stop:
		return
	var dir := out.normalized() if out.length() > 0.1 else -Kit.facing(caster)
	if own:
		# On the target's flank as the camera sees it, on the side it comes from.
		var turn := wrapf(atan2(dir.x, dir.z) - atan2(cam_dir.x, cam_dir.z), -PI, PI)
		var flank := clampf(absf(turn), deg_to_rad(62.0), deg_to_rad(112.0)) * (-1.0 if turn < 0.0 else 1.0)
		dir = cam_dir.rotated(Vector3.UP, flank)
	var goal := Kit.flat(star.global_position) + dir * stop
	goal.y = _from.y
	var way := Kit.flat(goal - _from)
	var ctx := WarPush.context(caster, star)
	if ctx != WarPush.NONE and way.length() > 0.1:
		goal = _from + way.normalized() * WarPush.safe_distance(ctx, _from, way.normalized(), way.length())
	if Kit.flat(goal - _from).length() > 0.25:
		_goal = goal


func _free() -> bool:
	if (caster is Hero or caster is Companion) and caster.call("is_riding"):
		return false
	if GuildWarMatch.in_war() and SiegeArena.on_altar(caster.global_position):
		return false
	if caster is Rival:
		var rival := caster as Rival
		return not rival._frozen and rival._root_until <= GameClock.msec()
	return true


func _physics_process(delta: float) -> void:
	if gone or finished or not Kit.caster_ok(caster, _field, _zone):
		return
	if _goal != Vector3.INF:
		if clock < DASH_FROM:
			return
		_ran += delta
		var t := clampf(_ran / DASH_TIME, 0.0, 1.0)
		var want := _from.lerp(_goal, 1.0 - pow(1.0 - t, 2.4))
		# Pushed off its way, it stops where it is.
		if WarPush.immune(caster) or not _step(Kit.flat(want - caster.global_position)) or t >= 1.0:
			_goal = Vector3.INF
	elif _may_close and clock < STILL_AT and Kit.valid(caster, by_hero, star) and _free() and not WarPush.immune(caster):
		# A target that drifts off is kept in reach.
		var gap := Kit.flat(star.global_position - caster.global_position)
		var far := gap.length() - ARM - girth
		if far > 0.6:
			_step(gap.normalized() * minf(far - 0.4, 6.0 * delta))


## One step of the run; false when a wall stopped it.
func _step(step: Vector3) -> bool:
	if step.length() < 0.001:
		return true
	var body := caster as CharacterBody3D
	var hit := body.move_and_collide(step)
	var clear := true
	if hit != null:
		var n := hit.get_normal()
		# The ground or a slope underfoot: carry on along it; a wall ends the run.
		if n.y > 0.6:
			body.move_and_collide(hit.get_remainder().slide(n))
		else:
			clear = false
	if body is Hero:
		(body as Hero)._clamp_to_field()
	return clear


## Eyes on the target.
func _look() -> void:
	var dir := Kit.flat(at - caster.global_position)
	if dir.length() < 0.15:
		return
	if caster is Rival:
		var rival := caster as Rival
		rival._yaw = atan2(dir.x, dir.z)
		var visual := MuayThai.visual_of(rival)
		if visual:
			visual.rotation.y = rival._yaw
	else:
		Kit.face(caster, dir)


## It fights on until the last blow: no walking off, no other skill, no swing.
func _hold() -> void:
	if caster is Rival:
		var rival := caster as Rival
		rival._cast_until = maxi(rival._cast_until, GameClock.msec() + 250)
		rival._attack_timer = maxf(rival._attack_timer, 0.3)
	elif caster is Hero or caster is Companion:
		caster.set("_cast_until", maxi(int(caster.get("_cast_until")), Time.get_ticks_msec() + 250))
		caster.set("_attack_timer", maxf(float(caster.get("_attack_timer")), 0.3))


func _process(delta: float) -> void:
	if gone:
		return
	if Kit.caster_ok(caster, _field, _zone):
		_follow()
		if shown:
			Kit.with_room(own, _draw_ahead.bind(clock + delta))
	super(delta)
	if gone:
		return
	if clock < float(_beats.back()[0]) + 0.1:
		_hold()
	_move_body()
	if shown:
		_animate()


## The star falls: the nearest foe still standing takes its place; none left, and the boxer
## goes straight to the last punch.
func _follow() -> void:
	if finished:
		return
	if star != null and Kit.valid(caster, by_hero, star):
		_mark(star)
	elif star != null or not _foes.is_empty():
		var best: Node3D = null
		var near := INF
		for foe in live_foes():
			var d := Kit.flat(foe.global_position - caster.global_position).length()
			if d < near:
				near = d
				best = foe
		if best != null:
			_mark(best)
		elif clock < STILL_AT and clock > FIRST + 0.1:
			star = null
			_foes.clear()
			waves_done = _beats.size() - 1
			_next = hits.size()
			_sent = waves_done
			clock = STILL_AT - 0.02
	_look()


# ---------------------------------------------------------------------------
# The blows
# ---------------------------------------------------------------------------

func linger() -> float:
	return LINGER


func _wave(index: int) -> void:
	super(index)
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Kit.flat(at - caster.global_position), 0.03 + 0.008 * index, 0.16, 0.02)


func _finale() -> void:
	super()
	Kit.sound(own, at, &"shield_quake", -2.0)
	# Thrown by the game's own rules: bosses and gates stand, a war's limits hold.
	if star != null and not cosmetic and Kit.valid(caster, by_hero, star):
		var dir := Kit.flat(star.global_position - caster.global_position)
		if star is Mob and not SkillFeel.resists(star as Mob) and dir.length() > 0.05:
			SkillFeel.launch(caster, star as Mob, dir.normalized(), 1.0, false)
		MuayThai.kick(star, caster.global_position, THROW, caster)
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Kit.flat(at - caster.global_position), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.45, 0.08)
			cam.feel_punch(5.0)
		HitFeel.hitstop(get_tree(), 0.09)


# ---------------------------------------------------------------------------
# The body
# ---------------------------------------------------------------------------

func _move_body() -> void:
	var last := float(_beats.back()[0])
	if clock >= last + REST:
		_let_go()
		return
	if _body == null:
		_swing_clip()
		return
	if not _body.holds():
		_body.let_go()
		return
	if clock < hits[0] - 0.1:
		# Low into the run, the right arm already back.
		var t := smoothstep(0.0, hits[0] - 0.1, clock)
		_body.pose("guard", "drawn", t, -0.35 * t, 0.3 * t, 0.1 * t, 0.0)
	elif clock < hits.back() + 0.05:
		# Right, left, right: out before the blow lands, held a moment, away to the other arm.
		var i := 0
		while i < hits.size() - 1 and clock > hits[i]:
			i += 1
		var before: float = hits[i - 1] if i > 0 else hits[0] - 0.1
		var w := smoothstep(0.15, 0.85, clampf((clock - before) / maxf(hits[i] - before, 0.01), 0.0, 1.0))
		var side := 1.0 if i % 2 == 0 else -1.0
		var turn := lerpf(-side, side, w)
		if i == 0:
			_body.pose("drawn", "punch", w, 0.4 * turn, 0.22, 0.08, 0.05)
		else:
			_body.pose("cross" if side > 0.0 else "punch", "punch" if side > 0.0 else "cross", w, 0.34 * turn, 0.2, 0.07 + 0.03 * absf(turn), 0.1)
	elif clock < LUNGE_AT:
		# The stillness: the last fist goes far back, the body sinks and winds up.
		var t := 1.0 - pow(1.0 - clampf((clock - hits.back() - 0.05) / 0.3, 0.0, 1.0), 3.0)
		var tremble := 0.012 * sin(clock * 90.0) * t
		_body.pose("cross", "drawn", t, lerpf(0.3, -0.75, t) + tremble, lerpf(0.2, 0.06, t), 0.2 * t, -0.28 * t)
	else:
		var t := 1.0 - pow(1.0 - clampf((clock - LUNGE_AT) / 0.13, 0.0, 1.0), 2.0)
		var back := smoothstep(last + 0.24, last + REST, clock)
		_body.pose("drawn" if clock < last + 0.24 else "guard", "punch", t if clock < last + 0.24 else 1.0 - back, lerpf(-0.75, 0.55, t) * (1.0 - back), lerpf(0.06, 0.3, t) * (1.0 - back),
				lerpf(0.2, 0.14, t) * (1.0 - back), lerpf(-0.28, 0.55, t) * (1.0 - back))


## A body without the boxer's own frames throws its clip at each burst.
func _swing_clip() -> void:
	var due := waves_done if clock < LUNGE_AT else _beats.size()
	if clock < FIRST or _fallback > due:
		return
	_fallback = due + 1
	var visual := MuayThai.visual_of(caster)
	if visual:
		visual.action(Tiger.Fists.PUNCH, 2.6)


# ---------------------------------------------------------------------------
# What is seen
# ---------------------------------------------------------------------------

func stage_open() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		big = clampf(camera.global_position.distance_to(caster.global_position) / 22.0, 0.5, 1.2)
	var fine := not K.lean() and (own or VfxBudget.quality() > 1)
	_paws = Tiger.many_of(self, Tiger.paw_mesh(fine), Tiger.spirit(fine), PAWS, mid, "Paws", 2)
	if _paws:
		var mat := _paws.material_override as ShaderMaterial
		mat.set_shader_parameter("swarm", 1)
		mat.set_shader_parameter("flight", FLIGHT)
	_cuts = Tiger.many_of(self, Tiger.card_mesh(), Tiger.mark(Tiger.SLASH, 0.24), CUTS, mid, "Cuts", 3)
	if _foes.size() > 1 or own:
		_runs = Tiger.many_of(self, Tiger.card_mesh(), Tiger.mark(Tiger.FURROW), RUNS, mid, "Furrows", -1)
	_arms = Tiger.arms(self, MuayThai.visual_of(caster), fine)
	if _arms:
		_arms.form = 1.0
	_head = Tiger.piece(self, Tiger.head_mesh(fine), Tiger.spirit(fine), "Head", 1)
	if _head:
		_head.visible = false
	if own and not K.lean():
		_halo = Tiger.piece(self, Tiger.card_mesh(), Tiger.mark(Tiger.HALO), "Halo", 0)
		if _halo:
			_halo.visible = false


## Sends off what must land by [param until]: paws a flight ahead of their punch, ground
## claws ahead of their blow.
func _draw_ahead(until: float) -> void:
	while _next < hits.size() and until >= hits[_next] - FLIGHT:
		_throw(_next)
		_next += 1
	while _sent < _beats.size() and until >= float(_beats[_sent][0]) - RUN:
		_send(_sent)
		_sent += 1


func _throw(index: int) -> void:
	var f := Kit.flat(at - caster.global_position)
	f = f.normalized() if f.length() > 0.1 else Kit.facing(caster)
	var right := f.cross(Vector3.UP)
	var way: Array = WAYS[index % WAYS.size()]
	var from := (right * float(way[0]) + Vector3.UP * float(way[1]) - f * 0.62).normalized()
	var closes := index in _closers()
	var s := (1.25 * big + 0.25 * clampf(girth - 0.5, 0.0, 2.5)) * (1.2 if closes else 1.0)
	var spread := Vector3(K.rand(index + 0.3) - 0.5, K.rand(index + 7.7) - 0.5, 0.0)
	var spot := at + from * girth * 0.6 + (right * spread.x * 0.9 + Vector3.UP * spread.y * 0.8) * (0.5 + girth)
	if _paws:
		var z := -from
		var x := Vector3.UP.cross(z).normalized()
		var turned := Basis(x, z.cross(x), z) * Basis(Vector3.BACK, float(way[2]))
		var i := index % PAWS
		_paws.multimesh.set_instance_transform(i, Transform3D(turned * Basis.from_scale(Vector3.ONE * s), spot))
		_paws.multimesh.set_instance_custom_data(i, Color(hits[index] - FLIGHT, K.rand(index + 2.1), 0.7 * (1.0 if index % 2 == 0 else -1.0), 4.2 * big / s))
	_slash(spot, hits[index], (1.55 if closes else 1.0) * big + 0.35 * girth, float(way[0]) * 0.9 + (K.rand(index + 4.4) - 0.5) * 0.7 + (PI * 0.5 if absf(float(way[1])) < 0.25 else 0.0))
	if index % 2 == 0 or closes:
		Kit.sound(own, at, &"hit_physical", -9.0 if closes else -14.0)


## The punches that end a burst.
func _closers() -> Array[int]:
	var out: Array[int] = []
	var n := 0
	for b: int in BURSTS:
		n += b
		out.append(n - 1)
	return out


func _slash(spot: Vector3, when: float, size: float, turn: float) -> void:
	if _cuts == null:
		return
	var i := _cut % CUTS
	_cut += 1
	_cuts.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), spot))
	_cuts.multimesh.set_instance_custom_data(i, Color(when, turn, 1.0, 0.0))


## Claws tearing along the ground from the star to every other foe, there on the blow.
func _send(index: int) -> void:
	var when := float(_beats[index][0])
	var most := 6 if K.lean() else ChaturSkillData.MAX_FOES
	for foe in live_foes():
		if foe == star or most <= 0:
			continue
		most -= 1
		var to := foe.global_position
		var from := Vector3(at.x, star.global_position.y if star != null and is_instance_valid(star) else to.y, at.z)
		var way := to - from
		var long := way.length()
		_slash(Kit.hit_point(foe), when, 0.95 * big + 0.4 * Kit.body(foe), K.rand(index + long) * 3.0)
		_furrow(from, to, when - RUN, RUN, 0.85 * big)


func _furrow(from: Vector3, to: Vector3, when: float, seconds: float, wide: float, stays := false) -> void:
	var way := to - from
	var long := way.length()
	if _runs == null or long < 0.6:
		return
	var y := -way / long
	var x := y.cross(Vector3.UP).normalized()
	var i := _run % RUNS
	_run += 1
	_runs.multimesh.set_instance_transform(i, Transform3D(Basis(x * wide, y * long * 0.5, x.cross(y)), (from + to) * 0.5 + Vector3.UP * 0.09))
	_runs.multimesh.set_instance_custom_data(i, Color(when, K.rand(when * 3.0 + long) * 0.9 + (1.0 if stays else 0.0), seconds, long))


func stage_beat(index: int, _live: Array[Node3D]) -> void:
	if index < _beats.size() - 1:
		return
	_lift_screen()
	var f := Kit.flat(at - caster.global_position)
	f = f.normalized() if f.length() > 0.1 else Kit.facing(caster)
	var right := f.cross(Vector3.UP)
	var floor_y := caster.global_position.y
	if star != null and is_instance_valid(star):
		floor_y = star.global_position.y
	var under := Vector3(at.x, floor_y, at.z)
	_burst(Tiger.card_mesh(), Tiger.CRACK, 1.1, Transform3D(Basis(right, f, Vector3.UP) * Basis.from_scale(Vector3(5.6, 5.6, 1.0)), under + f * 0.7 + Vector3.UP * 0.08), -1)
	_slash(at + f * 0.4, clock, 3.3 * big, atan2(-f.dot(cam_dir), f.dot(cam_dir.rotated(Vector3.UP, PI * 0.5))) - PI * 0.5 + 0.35)
	if not K.lean():
		_burst(Tiger.card_mesh(), Tiger.RING, 0.55, Transform3D(Basis(right, f, Vector3.UP) * Basis.from_scale(Vector3(6.6, 6.6, 1.0)), under + Vector3.UP * 0.1), 0)
	_burst(Tiger.ember_mesh(), Tiger.EMBER, 1.1, Transform3D(Basis.from_scale(Vector3.ONE * 1.5), under), 3)


func _burst(geometry: Mesh, kind: int, life: float, where: Transform3D, priority: int) -> void:
	var node := Tiger.piece(self, geometry, Tiger.mark(kind, life), "Bang%d" % kind, priority)
	if node:
		node.transform = where
		_bang.append(node)


func _animate() -> void:
	var last := float(_beats.back()[0])
	if _paws:
		(_paws.material_override as ShaderMaterial).set_shader_parameter("now", Vector4(clock, 0.0, 1.0, 0.0))
		_paws.visible = clock < hits.back() + 0.2
	if _cuts:
		(_cuts.material_override as ShaderMaterial).set_shader_parameter("now", clock)
	if _runs:
		(_runs.material_override as ShaderMaterial).set_shader_parameter("now", clock)
	for node in _bang:
		if is_instance_valid(node):
			(node.material_override as ShaderMaterial).set_shader_parameter("now", clock - last)
	if _arms:
		_arms.burnt = smoothstep(last + 0.1, last + REST, clock)
	_animate_head(last)


func _animate_head(last: float) -> void:
	if _head == null:
		return
	var on := clock >= STILL_AT and clock < last + 0.42
	_head.visible = on
	if _halo:
		_halo.visible = on and clock < last
	if not on:
		return
	var f := Kit.flat(at - caster.global_position)
	f = f.normalized() if f.length() > 0.1 else Kit.facing(caster)
	if not _roared:
		_roared = true
		_shade_screen()
		Kit.sound(own, at, &"cry_roar", -1.0)
	var s := 1.35 * big + 0.15 * clampf(girth - 0.6, 0.0, 2.5)
	var feet := caster.global_position
	var floor_y := star.global_position.y if star != null and is_instance_valid(star) else feet.y
	# Over the drawn fist, on the far side of the boxer from the camera, its face half to it.
	var away := (Vector3.UP.cross(f)).normalized()
	if away.dot(cam_dir) > 0.0:
		away = -away
	var form := smoothstep(STILL_AT, STILL_AT + 0.34, clock)
	var settle := smoothstep(STILL_AT, LUNGE_AT, clock)
	var rest_at := feet + Vector3.UP * (1.6 + (1.05 + 0.1 * settle) * s) + away * 0.7 * s - f * (0.3 + 0.45 * settle) * s
	var aside := clampf(wrapf(atan2(cam_dir.x, cam_dir.z) - atan2(f.x, f.z), -PI, PI), -1.0, 1.0)
	var gape := smoothstep(STILL_AT + 0.12, STILL_AT + 0.36, clock)
	var shiver := 0.02 * sin(clock * 70.0) * gape
	var burnt := 0.0
	var tail := 0.7
	var spot := rest_at
	var yaw := atan2(f.x, f.z) + aside
	# Its face lifted to a camera that looks down on it.
	var lift := 0.0
	var camera := get_viewport().get_camera_3d()
	if camera:
		lift = clampf(asin(clampf(camera.global_basis.z.y, -1.0, 1.0)), 0.0, 0.9)
	var pitch := -0.1 - 0.7 * lift * gape
	if clock >= LUNGE_AT:
		var t := (clock - LUNGE_AT) / (last - LUNGE_AT)
		var through := Vector3(at.x, maxf(at.y, floor_y + 0.95 * s), at.z) + f * (0.2 + girth)
		if t < 1.0:
			var go := t * t * (0.35 + 0.65 * t)
			spot = rest_at.lerp(through, go)
			yaw = atan2(f.x, f.z) + aside * lerpf(1.0, 0.55, smoothstep(0.0, 0.7, t))
			pitch = lerpf(-0.1 - 0.7 * lift, -0.5 * lift, t)
			tail = lerpf(0.7, 1.7, t)
		else:
			var on_t := clampf((clock - last) / 0.38, 0.0, 1.0)
			spot = through + f * 4.6 * (1.0 - pow(1.0 - on_t, 2.0))
			yaw = atan2(f.x, f.z) + aside * 0.55
			pitch = -0.5 * lift
			tail = 1.7
			burnt = smoothstep(0.1, 1.0, on_t)
			gape = 1.0 - 0.8 * smoothstep(0.0, 0.3, on_t)
		shiver = 0.0
	_head.transform = Transform3D(Basis(Vector3.UP, yaw + shiver) * Basis(Vector3.RIGHT, pitch) * Basis.from_scale(Vector3.ONE * s * lerpf(0.55, 1.0, form)), spot)
	var mat := _head.material_override as ShaderMaterial
	mat.set_shader_parameter("now", Vector4(clock, gape, form, burnt))
	mat.set_shader_parameter("tail", tail)
	if _halo:
		_halo.transform = Transform3D(Basis.from_scale(Vector3.ONE * 2.5 * s), spot - f * 0.3)
		var halo := _halo.material_override as ShaderMaterial
		halo.set_shader_parameter("now", clock)
		halo.set_shader_parameter("fade", form * 0.8)


## The light goes down for the stillness only (_lift_screen at the last blow).
func _shade_screen() -> void:
	if own and not K.lean():
		super()


func _end() -> void:
	_let_go()
	super()


func _exit_tree() -> void:
	_let_go()
	super()


## The body is its owner's again, its wings as they were.
func _let_go() -> void:
	if _body:
		_body.let_go()
		_body = null
	var visual := _skin.get_ref() as HeroVisual if _skin else null
	_skin = null
	if is_instance_valid(visual) and int(visual.get_meta(Tiger.FIGHTS, 0)) == get_instance_id():
		visual.remove_meta(Tiger.FIGHTS)
		Tiger.open_wings(visual)
