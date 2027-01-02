class_name RavenForm
extends Node3D
## ร่างอีกาจักรพรรดิ: the second half of the Dark Lord's Chatur skill (chatur_lord_yama). The
## raven has streamed into its lord: for SECS seconds he hovers on wings of black fire, and
## every strike of his (normal attack or skill) is answered a beat later by the shadow of a
## giant raven that sweeps through all foes near him. When the time is up it tears itself out of
## him: the two rise apart, shoot through the foes against each other and cross in the middle,
## an X of black fire and violet lightning, and the raven comes home to his arm.
##
## The shares of the skill's multiplier (ChaturSkillData.BEATS holds the ride's 0.55):
##   SHADOWS   spread over the strikes he can throw in the time at his own speed (planned)
##   CROSSING  the crossing, and the share of every strike he never threw
##
## It is a buff too (BuffBook, "form"): DEALT more damage, SPEED faster, GUARD less taken. It
## keeps a place of its own beside the class's three own buffs. "dealt" is a factor by itself
## (ClassRoles.outgoing), not an "atk" buff: beside emperors_command and lords_dominion an atk
## of 0.30 would count for a quarter (BuffBook.stack). Speed and guard follow the usual stack.
##
## A child of its caster that polices itself: death, a zone change, a duel's end, a new cast or
## the buff leaving the list end it at once, without the crossing, and give everything back.
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Giant := preload("res://combat/chatur_ult/_giant_raven.gd")
const Fx := preload("res://combat/chatur_ult/_raven_fx.gd")
const Flight := preload("res://combat/chatur_ult/_raven_flight.gd")
const Wings := preload("res://combat/chatur_ult/_raven_wings.gd")

const NODE := &"RavenForm"
const META := &"raven_form"
const ID := "raven_form"
const TITLE := "ร่างอีกาจักรพรรดิ"
const SECS := 20.0
const DEALT := 0.30
const SPEED := 0.20
const GUARD := 0.15
const SHADOWS := 0.20
const CROSSING := 0.25
## A shadow reaches this far round him (m); strikes closer together than GAP share one.
const REACH := 8.0
const GAP := 0.45
const BEAT := 0.26
## The crossing: when the raven tears itself out, when they start, when they meet.
const PART := 18.65
const DART := 19.1
const MEET := 19.48
const LIFT := 0.6
const MAX_SHADOWS := 2
## AI forms drawn at a time (the others have the buff and the blows).
const MAX_AI_SHOWN := 3
const GROUP := "raven_form_shown"
const COLOR := Color("9a4bff")

## True while the raven, or this form, strikes: those blows are never answered.
static var quiet := false
## The last form's count (tests and probes).
static var last := {}

var caster: Node3D
var skill: Dictionary = {}
var total_mult := 0.0
var clock := 0.0
var strikes := 0
var planned := 1
var ended := false
var crossed := false
var dealt_to := {}
var by_hero := false
var own := false
var _rode := false
var _field: Node
var _zone: StringName
var _lord: HeroVisual
var _wings: Node3D
var _art := false
var _due: Array[float] = []
var _next := 0.0
var _ravens: Array[Node3D] = []
var _swoops: Array = []
var _turn := 0
var _was := Vector3.ZERO
var _pace := Vector3.ZERO
var _look: Dictionary = {}
# The crossing.
var _flight: RefCounted = Flight.new()
var _parted := false
var _solo := false
var _raven: Node3D
var _heart := Vector3.ZERO
var _right := Vector3.RIGHT
var _near := Vector3.BACK
var _from := Vector3.ZERO
var _cam: Variant
var _cam_back := 0.0


# ---------------------------------------------------------------------------
# Asked by the rest of the game
# ---------------------------------------------------------------------------
static func of(unit: Variant) -> RavenForm:
	if unit == null or not is_instance_valid(unit) or not (unit as Object).has_meta(META):
		return null
	var form: Variant = (unit as Object).get_meta(META)
	return form as RavenForm if is_instance_valid(form) and not (form as RavenForm).ended else null


## What the form multiplies the caster's blows by (1 without one).
static func dealt(unit: Variant) -> float:
	return 1.0 if of(unit) == null else 1.0 + DEALT


## An AI fighter's run speed (the hero's goes through its stats).
static func pace(unit: Variant) -> float:
	return 1.0 if of(unit) == null else 1.0 + SPEED


## How high the caster hovers now.
static func hover(unit: Variant) -> float:
	var form := of(unit)
	return form._hover() if form != null else 0.0


## The form's own buff alone (a fighter whose other buffs are no list to be read).
static func entries(unit: Variant) -> Array:
	if of(unit) == null:
		return []
	return AscendBuffs.buffs_of(unit).filter(func(b): return BuffBook.is_form(b))


## A blow of [param unit]'s landed.
static func struck(unit: Variant) -> void:
	if quiet:
		return
	var form := of(unit)
	if form != null:
		form._answer()


static func end_on(unit: Variant) -> void:
	var form := of(unit)
	if form != null:
		form.stop()


static func buff() -> Dictionary:
	return {"form": true, "self_only": true, "dealt": DEALT, "speed": SPEED, "guard": GUARD, "secs": SECS}


static func begin(who: Node3D, p_skill: Dictionary, total: float, rode := false) -> RavenForm:
	if not is_instance_valid(who) or not who.is_inside_tree():
		return null
	end_on(who)
	var form := RavenForm.new()
	form.name = String(NODE)
	form.caster = who
	form.skill = p_skill
	form.total_mult = total
	form._rode = rode
	who.add_child(form)
	return form


static func warm(slicer: SceneTree = null) -> void:
	await Wings.warm(slicer)


# ---------------------------------------------------------------------------
# Beginning and end
# ---------------------------------------------------------------------------
func _ready() -> void:
	top_level = true
	process_priority = 70
	caster.set_meta(META, self)
	by_hero = not (caster is Rival)
	own = Kit.own(caster)
	_field = caster.get_parent()
	if caster is Hero:
		_field = (caster as Hero).field
	_zone = Game.current_zone
	_lord = MuayThai.visual_of(caster)
	planned = clampi(roundi((PART - 0.4) / maxf(_interval(), GAP)), 1, 100)
	last = {"planned": planned, "strikes": 0, "crossing": 0.0, "ended": "", "struck": 0}
	_was = caster.global_position
	_give_buff()
	_art = is_instance_valid(_lord) and (own or ((VfxBudget.quality() > 0 or ChaturGhost.seen(caster)) and get_tree().get_nodes_in_group(GROUP).size() < MAX_AI_SHOWN))
	var bird := DarkRaven.of(caster)
	_look = DarkRaven.palette(bird.look if bird != null else DarkRaven.Look.CROWN)
	if bird != null:
		# (A form that is not drawn leaves the raven on the arm.)
		bird.take(DarkRaven.Away.MERGED if _art else DarkRaven.Away.HERE)
	Flight.bare(_lord, _art)
	if _art and not own:
		add_to_group(GROUP)
	if _art:
		_lord.aloft = true
		_wings = Wings.make(_lord, _look)
		add_child(_wings)
		Kit.with_room(own, func():
			Fx.feathers(_field as Node3D, caster.global_position + Vector3.UP * 1.2, 26, 0.7, 6.0, 0.3, 1.8, 1.7)
			Fx.flames(_field as Node3D, caster.global_position, 9, 1.6, 0.7, 1.6))
		Kit.sound(own, caster.global_position, &"shadow_vanish", -4.0)


func _give_buff() -> void:
	if caster is Hero:
		var hero := caster as Hero
		hero._buffs = BuffBook.insert(hero._buffs, buff(), COLOR, TITLE, false, ID)
		hero.refresh_stats()
	elif caster is Companion:
		(caster as Companion)._book.add(buff(), COLOR, TITLE, false, ID)
	elif caster is Rival:
		(caster as Rival)._buff_art.add(buff(), COLOR, TITLE, false, ID)


## The buff keeps this node's clock (a paused or filmed game too); false once it is gone.
func _keep_buff() -> bool:
	if caster is RemotePlayer:
		# Their own game keeps it; here the form is only seen.
		return true
	var now := Time.get_ticks_msec()
	for entry in AscendBuffs.buffs_of(caster):
		if BuffBook.is_form(entry):
			if int(entry.until) <= 0:
				return false
			# (Never so near that one slow frame takes it before the end.)
			entry["until"] = now + maxi(int((SECS - clock) * 1000.0), 600)
			return true
	return false


func _take_buff() -> void:
	if not is_instance_valid(caster):
		return
	var rest := func(b): return not BuffBook.is_form(b)
	if caster is Hero:
		var hero := caster as Hero
		if hero._buffs.any(func(b): return BuffBook.is_form(b)):
			hero._buffs = hero._buffs.filter(rest)
			if hero.is_inside_tree() and not hero.is_queued_for_deletion() and Game.has_profile:
				hero.refresh_stats()
	elif caster is Companion:
		(caster as Companion)._book.buffs = (caster as Companion)._book.buffs.filter(rest)
	elif caster is Rival:
		(caster as Rival)._buff_art.buffs = (caster as Rival)._buff_art.buffs.filter(rest)


## Seconds between the caster's normal attacks now.
func _interval() -> float:
	if caster is Hero:
		var hero := caster as Hero
		return float(Game.class_attack().interval) * (1.0 - hero._haste()) / AscendBuffsB.attack_rate(hero._buffs)
	if caster is Companion:
		var ally := caster as Companion
		return float((ally.data.attack as Dictionary).interval) * 1.05 / AscendBuffsB.attack_rate(ally._book.buffs)
	if caster is Rival:
		var rival := caster as Rival
		var base := float((rival.class_data.get("attack", {}) as Dictionary).get("interval", 0.62))
		return base * ((1.0 - rival.haste()) if rival.faithful else lerpf(1.6, 1.0, rival.difficulty)) / AscendBuffsB.attack_rate(rival._buff_art.buffs)
	return 0.62


## Ends it now, whatever it is in the middle of: the raven back on the arm, the body on the
## ground, its own wings, its plate, the camera and the mount as they were.
func stop(why := "broken") -> void:
	if ended:
		return
	ended = true
	last["ended"] = why
	last["strikes"] = strikes
	set_process(false)
	_take_buff()
	_cam_back = Flight.zoom(_cam, 0.0, _cam_back)
	_flight.give()
	_flight.free_hold(caster)
	Flight.bare(_lord, false)
	if is_instance_valid(_lord):
		_lord.aloft = false
		if not (caster is Hero) and not _lord.seated:
			_lord.position.y = 0.0
	if is_instance_valid(caster):
		caster.remove_meta(META)
		var bird := DarkRaven.of(caster)
		if bird != null:
			bird.take(DarkRaven.Away.HERE)
		# What is left of the wings and of the birds falls as feathers.
		if why not in ["done", "left"] and _art and is_inside_tree() and is_instance_valid(_field) and not _field.is_queued_for_deletion() and (_field as Node).is_inside_tree():
			Fx.feathers(_field as Node3D, caster.global_position + Vector3.UP * 1.3, 22, 1.2, 3.0, 0.25, 1.7, 2.0)
			Fx.flames(_field as Node3D, caster.global_position + Vector3.UP * 0.2, 7, 1.2, 0.7, 1.3)
		if _rode and caster.is_inside_tree() and not caster.is_queued_for_deletion() and caster.has_method("ride") and not bool(caster.call("is_riding")):
			caster.call("ride", true)
	queue_free()


func _exit_tree() -> void:
	stop("left")


# ---------------------------------------------------------------------------
# One frame
# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	if ended:
		return
	if not _alive():
		stop("lost")
		return
	clock += delta
	if not _keep_buff():
		stop("buff gone")
		return
	while not _due.is_empty() and clock >= _due[0]:
		_due.pop_front()
		_sweep()
	if clock >= PART and not _parted:
		_parted = true
		_part()
	if _parted:
		_flight.hold(caster)
	if clock >= MEET and not crossed:
		crossed = true
		_cross()
	Kit.with_room(own, _draw.bind(minf(delta, 0.1)))
	if clock >= SECS:
		stop("done")


func _alive() -> bool:
	if not is_instance_valid(caster) or not caster.is_inside_tree() or caster.is_queued_for_deletion():
		return false
	if not is_instance_valid(_field) or _field.is_queued_for_deletion() or Game.current_zone != _zone:
		return false
	if caster.has_method("is_dead") and bool(caster.call("is_dead")):
		return false
	if caster is Hero:
		return (caster as Hero).field == _field
	if caster is Rival and (caster as Rival).duel_over:
		return false
	return caster.get_parent() == _field


func _riding() -> bool:
	return caster.has_method("is_riding") and bool(caster.call("is_riding"))


func _hover() -> float:
	if not _art or _parted or _riding():
		return 0.0
	return (LIFT + 0.1 * sin(clock * 2.6)) * smoothstep(0.0, 0.6, clock)


func _draw(delta: float) -> void:
	if not _art or not is_instance_valid(_lord):
		return
	var at := caster.global_position
	if delta > 0.0:
		_pace = _pace.lerp((at - _was) / delta, 1.0 - exp(-delta * 8.0))
	_was = at
	if not (caster is Hero) and not _parted and not _riding():
		_lord.position.y = _hover()
	if is_instance_valid(_wings):
		var shown := smoothstep(0.0, 0.5, clock) * (1.0 - smoothstep(PART, PART + 0.25, clock))
		_wings.tick(delta, shown, at.y, _pace)
	for i in range(_swoops.size() - 1, -1, -1):
		if not _fly_shadow(_swoops[i], delta):
			_swoops.remove_at(i)
	if _parted:
		_fly_apart(delta)


# ---------------------------------------------------------------------------
# The shadow that answers every strike
# ---------------------------------------------------------------------------
func _answer() -> void:
	if ended or clock < 0.1 or clock < _next or clock > PART - BEAT - 0.05 or strikes >= planned:
		return
	_next = clock + GAP
	strikes += 1
	last["strikes"] = strikes
	_due.append(clock + BEAT)
	if _art:
		if is_instance_valid(_wings):
			_wings.snap()
		Kit.with_room(own, _send_shadow)


## Foes within [param reach] of the caster, the nearest first, at most MAX_FOES.
func _near_foes(reach: float) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var pairs: Array = []
	for foe: Node3D in Kit.foes(caster, by_hero):
		var d := Kit.flat(foe.global_position - caster.global_position).length()
		if d <= reach + Kit.body(foe):
			pairs.append([d, foe])
	pairs.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for pair in pairs.slice(0, ChaturSkillData.MAX_FOES):
		out.append(pair[1])
	return out


func _blow(foe: Node3D, share: float, fx: Dictionary) -> void:
	var key := foe.get_instance_id()
	dealt_to[key] = float(dealt_to.get(key, 0.0)) + share
	last["struck"] = maxi(int(last.get("struck", 0)), dealt_to.size())
	quiet = true
	Kit.deal(caster, by_hero, foe, total_mult * share, COLOR, Kit.strike(skill, fx))
	quiet = false


func _sweep() -> void:
	if own and (caster as Hero).safe_zone:
		return
	var foes := _near_foes(REACH)
	if _art and not foes.is_empty():
		var points := []
		for foe in foes:
			if points.size() < (5 if K.lean() else 12):
				points.append(Kit.hit_point(foe))
		Kit.with_room(own, func(): Fx.hits(_field as Node3D, points, 1.5))
	for foe in foes:
		if Kit.valid(caster, by_hero, foe):
			_blow(foe, SHADOWS / float(planned), {})
	Kit.sound(own, caster.global_position, &"blade_swish", -13.0)


## A giant raven, black with burning edges, out of the lord's back and through his foes.
func _send_shadow() -> void:
	var bird: Node3D
	for held in _ravens:
		if is_instance_valid(held) and not held.visible:
			bird = held
	if bird == null:
		if _ravens.size() >= (1 if K.lean() else MAX_SHADOWS):
			return
		bird = Giant.make(_look, 0.62, true)
		bird.name = "ShadowRaven"
		add_child(bird)
		_ravens.append(bird)
	_turn += 1
	var foes := _near_foes(REACH)
	var start := caster.global_position + Vector3.UP * 2.0
	var face := Kit.facing(caster)
	var goal := start + face * 5.0
	if not foes.is_empty():
		var sum := Vector3.ZERO
		for foe in foes:
			sum += foe.global_position
		goal = sum / float(foes.size())
	goal.y = caster.global_position.y + 1.5
	var way := Kit.flat(goal - start)
	way = way.normalized() if way.length() > 0.8 else face
	var side := Vector3.UP.cross(way) * (1.0 if _turn % 2 == 0 else -1.0)
	bird.visible = true
	bird.gone = 1.0
	bird.fire = 0.0
	bird.beat = 1.4
	bird.spread = 0.7
	bird.amp = 0.5
	_swoops.append({"bird": bird, "age": 0.0, "a": start - way * 2.6 + side * 2.8 + Vector3.UP * 1.6, "b": goal, "c": goal + way * 5.0 - side * 1.6 + Vector3.UP * 3.0})


func _fly_shadow(swoop: Dictionary, delta: float) -> bool:
	var bird: Node3D = swoop.bird
	if not is_instance_valid(bird):
		return false
	swoop.age += delta
	var t := float(swoop.age) / (BEAT * 2.0)
	if t >= 1.0:
		bird.visible = false
		return false
	var a: Vector3 = swoop.a
	var c: Vector3 = swoop.c
	# (Through the foes at half time: b lies on the curve there.)
	var b: Vector3 = (swoop.b as Vector3) * 2.0 - (a + c) * 0.5
	var at := a.lerp(b, t).lerp(b.lerp(c, t), t)
	var go := (b - a).lerp(c - b, t)
	var z := go.normalized()
	var bend := (c - b * 2.0 + a)
	var up := (Vector3.UP * 10.0 + bend).normalized()
	var y := (up - z * up.dot(z)).normalized()
	bird.global_transform = Transform3D(Basis(y.cross(z), y, z).scaled(Vector3.ONE * 0.62), at)
	bird.want = {"amp": 0.45, "spread": 1.0, "rake": 1.0 - smoothstep(0.55, 0.8, t), "jaw": 1.0, "fan": 0.8, "tail": 0.0, "head": Vector2.ZERO, "dihedral": 0.3, "rate": 13.0}
	bird.gone = maxf(1.0 - smoothstep(0.0, 0.22, t), smoothstep(0.66, 1.0, t))
	bird.fire = 1.0 - bird.gone
	bird.pose(delta, -z * 12.0)
	return true


# ---------------------------------------------------------------------------
# The crossing
# ---------------------------------------------------------------------------
func _part() -> void:
	_from = caster.global_position
	var camera := get_viewport().get_camera_3d()
	_near = Kit.flat((camera.global_position if camera else _from + Vector3(0, 16, 16)) - _from)
	_near = _near.normalized() if _near.length() > 0.1 else Vector3.BACK
	_right = Vector3.UP.cross(_near).normalized()
	var foes := _near_foes(ChaturSkillData.REACH)
	var sum := Vector3.ZERO
	for foe in foes:
		sum += Kit.flat(foe.global_position - _from)
	var out := sum / float(maxi(foes.size(), 1)) if not foes.is_empty() else Kit.facing(caster) * 3.0
	if out.dot(_near) > 3.0:
		out -= _near * (out.dot(_near) - 3.0)
	_heart = _from + out.limit_length(7.0)
	if not _art or not is_instance_valid(_lord):
		return
	# In the middle of a flight of another skill's he does not leave it: light goes for him.
	_solo = caster.has_meta("star_airborne")
	if not _solo:
		if _riding():
			_rode = true
			caster.call("dismount")
		_flight.take(caster, _lord)
		if caster is Hero and is_instance_valid((caster as Hero).camera_rig):
			_cam = (caster as Hero).camera_rig
	_raven = Giant.make(_look, 0.5)
	add_child(_raven)
	_raven.gone = 0.8
	_raven.ground_y = _from.y
	Kit.with_room(own, func():
		Fx.feathers(_field as Node3D, _from + Vector3.UP * 1.6, 30, 0.8, 7.5, 0.35, 1.7, 1.7)
		Fx.flames(_field as Node3D, _from, 8, 1.4, 0.6, 1.5)
		for s in [-1.0, 1.0]:
			var points := []
			var times := []
			for i in 17:
				var t := lerpf(DART - 0.08, MEET + 0.3, float(i) / 16.0)
				points.append(_path(t, s) + Vector3.DOWN * 0.3)
				times.append(t - PART)
			Fx.tail(_field as Node3D, points, times, 3.0 if s < 0.0 else 2.6, Fx.BLACK_TAIL if s < 0.0 else Fx.LIGHT_TAIL, MEET - PART + 1.0, 0.85))
	Kit.sound(own, _from, &"cry_roar", -6.0)


## [param s] -1 the raven, 1 the lord: out of one body to two sides, then through each other.
func _path(t: float, s: float) -> Vector3:
	var high := _heart + _right * 7.0 * s - _near * 3.6 + Vector3.UP * 4.3
	var low := _heart - _right * 7.0 * s + _near * 4.4 + Vector3.UP * (2.6 if s < 0.0 else 1.4)
	var body := _from + Vector3.UP * (0.6 if s > 0.0 else 1.6)
	if t < DART:
		var f := clampf((t - PART) / (DART - PART), 0.0, 1.0)
		f = 1.0 - pow(1.0 - f, 2.2)
		return body.lerp(high, f) + Vector3.UP * sin(f * PI) * 1.4
	var g := clampf((t - DART) / ((MEET - DART) * 2.0), 0.0, 1.0)
	# At the middle of the way both are over the heart, a wing's breadth off the ground.
	var mid := (_heart + Vector3.UP * (1.7 if s < 0.0 else 1.0)) * 2.0 - (high + low) * 0.5
	return high.lerp(mid, g).lerp(mid.lerp(low, g), g)


func _fly_apart(delta: float) -> void:
	var t := clock
	_cam_back = Flight.zoom(_cam, 4.0 * smoothstep(PART, DART, t) * (1.0 - smoothstep(MEET + 0.1, SECS - 0.05, t)), _cam_back)
	var turned := MEET + (MEET - DART)
	if is_instance_valid(_raven):
		var at := _path(t, -1.0)
		var next := _path(t + 0.04, -1.0)
		var size := lerpf(0.5, 1.05, smoothstep(PART, DART, t))
		if t > turned - 0.06:
			# Home to the arm, small again.
			var f := smoothstep(turned - 0.06, SECS, t)
			var hand := _lord.perch_point() if is_instance_valid(_lord) else _from + Vector3.UP * 1.3
			var over := _path(turned, -1.0)
			var arc := func(k: float) -> Vector3: return over.lerp(hand, k) + Vector3.UP * sin(k * PI) * 2.4
			at = arc.call(f)
			next = arc.call(minf(f + 0.05, 1.0))
			size = lerpf(1.05, 0.13, f)
		var go := next - at
		var z := go.normalized() if go.length() > 0.001 else _right
		z.y = clampf(z.y, -0.8, 0.8)
		z = z.normalized()
		var y := (Vector3.UP - z * z.y).normalized()
		var fast := smoothstep(DART - 0.05, DART + 0.1, t) * (1.0 - smoothstep(turned - 0.1, turned + 0.1, t))
		_raven.global_transform = Transform3D(Basis(y.cross(z), y, z).scaled(Vector3.ONE * size), at)
		_raven.want = {"amp": lerpf(0.8, 0.1, fast), "spread": lerpf(1.0, 0.82, fast), "rake": fast, "jaw": 1.0 if t < turned else 0.0, "fan": 0.7, "tail": 0.0, "head": Vector2.ZERO, "dihedral": 0.25, "rate": lerpf(13.0, 4.0, fast)}
		_raven.gone = 0.8 * (1.0 - smoothstep(PART, PART + 0.25, t))
		_raven.pose(delta, -z * 12.0)
	if _flight.on and is_instance_valid(_lord):
		var spot: Transform3D = _flight.spot()
		var man := _path(t, 1.0)
		if t > PART and not _said("raise"):
			_lord.action("Spellcast_Raise", 1.8)
		if t > DART + 0.05 and not _said("smash"):
			_lord.action("1H_Melee_Attack_Chop", 1.3)
		var way := Kit.flat(_path(t + 0.04, 1.0) - man)
		if t > turned - 0.04:
			var f := smoothstep(turned - 0.04, SECS - 0.02, t)
			var over := _path(turned, 1.0)
			man = over.lerp(spot.origin, f) + Vector3.UP * sin(f * PI) * 1.2
			way = spot.basis.z if f > 0.5 else Kit.flat(spot.origin - over)
		way = way.normalized() if way.length() > 0.05 else spot.basis.z.normalized()
		var lean := 0.75 * smoothstep(DART, DART + 0.1, t) * (1.0 - smoothstep(MEET + 0.1, turned, t))
		var stand := Basis(Vector3.UP.cross(way), Vector3.UP, way) * Basis(Vector3.RIGHT, lean)
		_flight.put(_lord.global_basis.orthonormalized().slerp(stand, 1.0 - exp(-delta * 18.0)), man)


var _told := {}


func _said(key: String) -> bool:
	if _told.has(key):
		return true
	_told[key] = true
	return false


func _cross() -> void:
	var share := CROSSING + SHADOWS * float(maxi(planned - strikes, 0)) / float(planned)
	last["crossing"] = share
	var foes := _near_foes(ChaturSkillData.REACH)
	if own and (caster as Hero).safe_zone:
		foes.clear()
	if _art:
		var points := []
		for foe in foes:
			if points.size() < (6 if K.lean() else 12):
				points.append(Kit.hit_point(foe))
		Kit.with_room(own, func():
			Fx.hits(_field as Node3D, points, 2.4)
			Fx.feathers(_field as Node3D, _heart + Vector3.UP * 1.2, 34, 1.4, 8.0, 0.4, 2.4, 1.7)
			Fx.flames(_field as Node3D, _heart, 12, 3.6, 0.8, 1.8)
			var fork := Fx.forks(_field as Node3D, 0.34)
			if fork:
				fork.strike(_heart + Vector3.UP * 1.3, points, 0.4))
		var cam := SkillFeel._camera(caster) if own else null
		if cam:
			cam.feel_shake(_right, ThirdPersonCamera.FEEL_MAX_OFFSET * 0.9, 0.5, 0.1)
	for foe in foes:
		if Kit.valid(caster, by_hero, foe):
			_blow(foe, share, (ChaturSkillData.FX[&"darklord"][0] as Dictionary).duplicate(true))
	Kit.sound(own, _heart, &"thunder", -3.0)
	Kit.sound(own, _heart, SkillSound.star_beat(1), -4.0)
