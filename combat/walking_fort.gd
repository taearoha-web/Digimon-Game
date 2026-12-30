class_name WalkingFort
extends Node
## ป้อมปราการเดินได้: what the Mechanic's four-guardian skill (ChaturSkillData, the ult is
## combat/chatur_ult/chatur_vishvakarman.gd) makes of its caster. A four-legged citadel builds
## itself round him, he stands on its top and walks it about, and it guards him and his friends.
##
## The caster stays what he was: the same body on the ground with the same capsule walks by the
## same rules (stick, targets, auto-play, AI), so he fits through every passage he fitted
## through before and stands on free ground when the fortress goes. Only his visual is carried
## on the commander's floor (carry, _seat), his labels and, for the hero, the camera with it.
## His normal attack becomes the great gun's (great_gun: the same hit, from as far as GUN_RANGE).
##
## The guard: while the fortress stands (SECS seconds from the moment it is built) the caster
## takes GUARD less damage, a friend within FRIEND_REACH metres FRIEND_GUARD less. It is a
## multiplier of its own in ClassRoles.guard, where every body's damage passes; no BuffBook
## buff, so it takes none of the class's own buff slots (BuffBook.own_limit) and cannot be
## pushed out of one. Two fortresses do not add up: the stronger guard counts.
##
## Another player's (RemotePlayer, online) is drawn here as well (ghost): their own game deals
## its damage; the hero beside it in one party is guarded by it here.
##
## A child of its caster: the caster falling, leaving its field or a duel ending ends it at
## once and gives everything back. It has no state that is saved.

const Rig := preload("res://combat/chatur_ult/_fort_rig.gd")
const Fx := preload("res://combat/chatur_ult/_fort_fx.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")

const ID := "chatur_vishvakarman"
const NODE := &"WalkingFort"
## The plan a wind-up drew (god_art/chatur_vishvakarman.gd), kept on the caster.
const PLAN := &"walking_fort_plan"

const BUILT := Rig.BUILT
const SECS := 10.0
const GUARD := 0.4
const FRIEND_GUARD := 0.2
const FRIEND_REACH := 6.0
## The great gun reaches this far (m), a blow of the caster's normal attack.
const GUN_RANGE := 9.0
## The commander's own lock while it rears up, stamps and fires its broadside (s after the
## release; ChaturSkillData.BEATS has the blows).
const HALT := 9.5
const HALT_FOR := 1.9
## He stands on the ground again so long after it began to fall apart (s).
const LANDED := 0.5
## The follow camera from the top of it: lifted and drawn back (m).
const CAMERA_LIFT := 1.6
const CAMERA_BACK := 3.5

static var _all: Array[WalkingFort] = []

var clock := 0.0
var own := false
var shown := false
var folding := -1.0
var ended := false
var rig: Rig
var fx: Fx

var _caster: WeakRef
var _field: WeakRef
var _visual: WeakRef
var _was_riding := false
var _halted := false
var _down := false
var _aim_at: WeakRef
var _cam: WeakRef
var _cam_k := 0.0
var _cam_back := 0.0
var _smoke := 0.0
var _side := 1.0
var _label_y := NAN
var _bar_y := NAN


# ---------------------------------------------------------------------------
# Who asks
# ---------------------------------------------------------------------------

## The running fortress of `who`, or null.
static func of(who: Variant) -> WalkingFort:
	if _all.is_empty() or who == null or not is_instance_valid(who) or not (who is Node):
		return null
	for fort in _all:
		if is_instance_valid(fort) and not fort.ended and fort.caster() == who:
			return fort
	return null


## It is up and may walk and fire.
func firing() -> bool:
	return not ended and folding < 0.0 and clock >= BUILT and clock < HALT


## It guards: SECS seconds from the moment it is built.
func guarding() -> bool:
	return not ended and clock >= BUILT and clock < BUILT + SECS


## What `victim`'s damage is multiplied by behind the fortresses that stand now.
static func taken(victim: Variant) -> float:
	if _all.is_empty() or victim == null or not is_instance_valid(victim):
		return 1.0
	var m := 1.0
	for fort in _all:
		if is_instance_valid(fort) and fort.guarding():
			m = minf(m, fort._cover(victim))
	return m


func _cover(victim: Variant) -> float:
	var body := caster()
	if body == null:
		return 1.0
	if body == victim:
		return 1.0 - GUARD
	if not (victim is Node3D) or (victim as Node3D).get_parent() != body.get_parent() or not friends(body, victim):
		return 1.0
	return 1.0 - FRIEND_GUARD if Kit.flat((victim as Node3D).global_position - body.global_position).length() <= FRIEND_REACH else 1.0


## On one side: the hero and the companions of the party, and in a guild war the fighters of
## one guild (the hero's own with them).
static func friends(a: Variant, b: Variant) -> bool:
	var side_a := _side_of(a)
	return side_a != -1 and side_a == _side_of(b)


static func _side_of(who: Variant) -> int:
	if who is Hero:
		return GuildFighter.TEAM_ALLY
	if who is Companion:
		return GuildFighter.TEAM_ALLY if (who as Node).is_in_group("companions") else -1
	if who is GuildFighter:
		return (who as GuildFighter).team
	if who is RemotePlayer:
		return GuildFighter.TEAM_ALLY if (who as RemotePlayer).in_party else -1
	return -1


## How far `who` strikes with a normal attack: `reach`, from the fortress the great gun's.
static func reach(who: Variant, normal: float) -> float:
	var fort := of(who)
	return maxf(normal, GUN_RANGE) if fort != null and fort.firing() else normal


## The commander's gesture for a normal attack: the arm thrown out instead of the hammer.
static func gesture(who: Variant, clip: String) -> String:
	var fort := of(who)
	return "Spellcast_Shoot" if fort != null and fort.firing() else clip


## A normal attack given from the top: the great gun fires at `target` after `delay` and
## `land`(target) deals the blow where the shell falls. False without a fortress.
static func great_gun(who: Node3D, target: Node3D, delay: float, land: Callable) -> bool:
	var fort := of(who)
	if fort == null or not fort.firing():
		return false
	fort._fire_at(target, delay, land)
	return true


## A swing of another player's body seen from here: its great gun fires at the nearest foe.
static func show_gun(who: Node3D) -> void:
	var fort := of(who)
	if fort == null or not fort.firing() or not fort.shown or fort.rig == null:
		return
	var near: Node3D = null
	var best := GUN_RANGE + 1.0
	for foe in ghost_foes(who):
		var d := Kit.flat(foe.global_position - who.global_position).length() - Kit.body(foe)
		if d < best:
			best = d
			near = foe
	if near != null:
		fort._aim_at = weakref(near)
		fort._great_shot(near, clampf(best / 28.0, 0.1, 0.35))


## Whom another player's guns seem to shoot at here: the monsters, and in a duel or a maze
## (PvpProxy, MazeProxy: the stand-in at that player's own feet) this game's hero.
static func ghost_foes(who: Node3D) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for foe: Node3D in Kit.foes(who, true):
		if "remote" in foe:
			if foe.get("remote") == who and who is RemotePlayer and is_instance_valid((who as RemotePlayer).hero):
				out.append((who as RemotePlayer).hero)
			continue
		out.append(foe)
	return out


## Another player casts it: the wind-up now, the fortress after `delay`.
static func ghost(body: RemotePlayer, skill: Dictionary, delay: float) -> void:
	var field := body.get_parent()
	if field == null or of(body) != null:
		return
	StarSkillArt.telegraph(body, skill, body.global_position, delay)
	var who: WeakRef = weakref(body)
	body.get_tree().create_timer(delay).timeout.connect(func():
		var caster := who.get_ref() as RemotePlayer
		if caster == null or not caster.is_inside_tree() or caster.is_dead() or of(caster) != null:
			return
		var ult: Node = (load(ChaturSkillData.script_path(ID)) as GDScript).new()
		ult.name = "AscendUlt_" + ID
		caster.get_parent().add_child(ult)
		ult.call("begin_ghost", caster, skill)
	, CONNECT_ONE_SHOT)


## A physics frame on the fortress: the body on the ground walked, the commander stands.
## False without one (the caller animates its walk as ever).
static func carry(who: Variant) -> bool:
	var fort := of(who)
	if fort == null or not fort.shown or fort._down:
		return false
	var visual := fort.visual()
	if visual != null:
		visual.play("Idle")
	return true


# ---------------------------------------------------------------------------
# Its life
# ---------------------------------------------------------------------------

## `body` becomes the commander of a fortress. Without `p_shown` (an AI's beyond the few that
## are drawn) it guards and fires all the same, and nothing is drawn.
static func begin(body: Node3D, p_shown: bool) -> WalkingFort:
	var old := of(body)
	if old != null:
		old.stop()
	var fort := WalkingFort.new()
	fort.name = String(NODE)
	fort._caster = weakref(body)
	fort._field = weakref(body.get_parent())
	fort.own = body is Hero
	fort.shown = p_shown
	body.add_child(fort)
	_all.append(fort)
	fort._start(body)
	return fort


func caster() -> Node3D:
	return _caster.get_ref() as Node3D if _caster != null else null


func visual() -> HeroVisual:
	var v: Variant = _visual.get_ref() if _visual != null else null
	return v as HeroVisual if v != null and is_instance_valid(v) else null


static func yaw_of(body: Node3D) -> float:
	if body is RemotePlayer:
		return (body as RemotePlayer)._facing
	var f := Kit.facing(body)
	return atan2(f.x, f.z)


func _start(body: Node3D) -> void:
	var v: Variant = (body as RemotePlayer).visual if body is RemotePlayer else MuayThai.visual_of(body)
	_visual = weakref(v) if v is HeroVisual else null
	# Nobody rides on top of a fortress: off the mount, and back on it afterwards.
	if body.has_method("dismount") and body.has_method("is_riding") and bool(body.call("is_riding")):
		_was_riding = true
		body.call("dismount")
	elif body is RemotePlayer:
		(body as RemotePlayer)._get_off()
	var plan: Variant = (body.get_meta(PLAN) as WeakRef).get_ref() if body.has_meta(PLAN) else null
	if body.has_meta(PLAN):
		body.remove_meta(PLAN)
	if not shown or visual() == null:
		shown = false
		if plan != null and is_instance_valid(plan):
			(plan as Node).queue_free()
		return
	if plan != null and is_instance_valid(plan) and (plan as Node).get_parent() == body.get_parent():
		rig = plan as Rig
	else:
		rig = Rig.new()
		body.get_parent().add_child(rig)
		rig.setup(own, false)
		rig.stand(body.global_position, yaw_of(body))
	rig.adopt()
	if own:
		rig.ground = _ground
	rig.on_step = _stepped
	fx = Fx.new()
	fx.name = "WalkingFortFx"
	body.get_parent().add_child(fx)
	if own and is_instance_valid((body as Hero).camera_rig):
		_cam = weakref((body as Hero).camera_rig)


func _lost(body: Node3D) -> bool:
	if body == null or not is_instance_valid(body) or not body.is_inside_tree() or body.is_queued_for_deletion():
		return true
	if body.get_parent() != (_field.get_ref() if _field else null):
		return true
	return body.has_method("is_dead") and bool(body.call("is_dead"))


func _process(delta: float) -> void:
	if ended:
		return
	var body := caster()
	if _lost(body):
		stop()
		return
	clock += delta
	if clock >= HALT and not _halted and folding < 0.0:
		_halted = true
		_hold(body, HALT_FOR)
		if is_instance_valid(rig):
			rig.bracing = true
	if folding >= 0.0:
		folding += delta
	if shown and is_instance_valid(rig):
		_show(body, delta)
	if folding >= LANDED and not _down:
		_step_down(body)
	if folding >= Rig.FOLD:
		stop()


## The commander's lock for its last blows: the feet stand, the skills wait.
func _hold(body: Node3D, seconds: float) -> void:
	if body is Hero:
		(body as Hero)._cast_until = maxi((body as Hero)._cast_until, Time.get_ticks_msec() + int(seconds * 1000.0))
	elif body is Companion:
		(body as Companion)._cast_until = maxi((body as Companion)._cast_until, Time.get_ticks_msec() + int(seconds * 1000.0))
	elif body is Rival:
		(body as Rival)._cast_until = maxi((body as Rival)._cast_until, GameClock.msec() + int(seconds * 1000.0))


func _show(body: Node3D, delta: float) -> void:
	rig.fire = smoothstep(BUILT - 0.55, BUILT, clock) * (1.0 if folding < 0.0 else maxf(0.0, 1.0 - folding * 3.0))
	var aim: Variant = _aim_at.get_ref() if _aim_at != null else null
	if aim != null and is_instance_valid(aim) and folding < 0.0:
		rig.lay(4, Kit.hit_point(aim as Node3D))
	rig.step(delta, body.global_position, yaw_of(body))
	if not _down:
		_seat(body)
	_camera(smoothstep(0.1, 1.3, clock) if folding < 0.0 else 1.0 - smoothstep(0.0, 0.7, folding))
	_smoke -= delta
	if _smoke <= 0.0 and rig.fire > 0.6 and folding < 0.0 and is_instance_valid(fx):
		# The stacks take turns; a walking fortress pants.
		_smoke = lerpf(0.42, 0.24, clampf(rig.speed / 5.0, 0.0, 1.0)) * (1.0 if own else 1.6)
		_side = -_side
		fx.puff(Fx.STEAM, rig.stack(_side) + Vector3.UP * 0.2, 0.42, 1.1)


## The commander on his floor: his visual and everything written over his head.
func _seat(body: Node3D) -> void:
	var v := visual()
	if v == null:
		return
	v.global_position = rig.seat()
	_raise(body, v.global_position.y - body.global_position.y)


func _raise(body: Node3D, lift: float) -> void:
	if body is Hero:
		var hero := body as Hero
		if is_instance_valid(hero._name_plate):
			hero._name_plate.position.y = hero._plate_y() + lift
		LeaderMark.raise(hero, lift)
	elif body is RemotePlayer:
		(body as RemotePlayer)._raise(lift)
	elif body.has_method("_raise_labels"):
		body.call("_raise_labels", lift)
	elif body.has_method("_raise_tags"):
		body.call("_raise_tags", lift)
	elif body is Rival:
		var rival := body as Rival
		if is_nan(_label_y) and is_instance_valid(rival._label):
			_label_y = rival._label.position.y
		if is_nan(_bar_y) and is_instance_valid(rival._bar):
			_bar_y = rival._bar.position.y
		if is_instance_valid(rival._label):
			rival._label.position.y = _label_y + lift
		if is_instance_valid(rival._bar):
			rival._bar.position.y = _bar_y + lift


## Back on his own feet, where his body stood all the while.
func _step_down(body: Node3D) -> void:
	_down = true
	if not shown:
		return
	var v := visual()
	if v != null:
		if v.position.length() < 1.2 or body.has_method("is_dead") and body.call("is_dead"):
			v.position = Vector3(0, v.position.y, 0) if body is Hero else Vector3.ZERO
		else:
			# Cut short up there: he drops.
			var fall := v.create_tween()
			fall.tween_property(v, "position", Vector3.ZERO, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_raise(body, 0.0)


## The camera: lifted and drawn back by `k`; the player may still zoom, in a range moved with it.
func _camera(k: float) -> void:
	var cam := _cam.get_ref() as ThirdPersonCamera if _cam != null else null
	if cam == null or not is_instance_valid(cam):
		return
	var step := k - _cam_k
	if absf(step) < 0.0001:
		return
	_cam_k = k
	cam.height_offset += CAMERA_LIFT * step
	cam.max_distance += CAMERA_BACK * step
	cam.min_distance += CAMERA_BACK * step
	cam.zoom(-CAMERA_BACK * step)


## The ground under a foot of the hero's own fortress (slopes, steps).
func _ground(p: Vector3) -> float:
	var body := caster()
	if body == null:
		return p.y
	var y := body.global_position.y
	var space := body.get_world_3d().direct_space_state if body.is_inside_tree() else null
	if space == null:
		return y
	var ray := PhysicsRayQueryParameters3D.create(Vector3(p.x, y + 0.9, p.z), Vector3(p.x, y - 1.2, p.z), 1)
	var hit := space.intersect_ray(ray)
	return float((hit.position as Vector3).y) if not hit.is_empty() and (hit.normal as Vector3).y > 0.6 else y


func _stepped(at: Vector3, weight: float) -> void:
	if is_instance_valid(fx):
		fx.puff(Fx.DUST, at + Vector3.UP * 0.2, 0.75 * weight, 0.55)
	if own:
		AudioManager.play_sfx(&"drum_boom", -21.0, 0.08, 0.72)


func _fire_at(target: Node3D, delay: float, land: Callable) -> void:
	_aim_at = weakref(target)
	var who := _caster
	var mark: WeakRef = weakref(target)
	var me: WeakRef = weakref(self)
	var flight := clampf(Kit.flat(target.global_position - caster().global_position).length() / 28.0, 0.1, 0.35)
	get_tree().create_timer(delay).timeout.connect(func():
		var fort := me.get_ref() as WalkingFort
		var foe := mark.get_ref() as Node3D
		if fort != null and not fort.ended and foe != null and is_instance_valid(foe) and fort.shown:
			fort._great_shot(foe, flight)
	, CONNECT_ONE_SHOT)
	get_tree().create_timer(delay + flight).timeout.connect(func():
		var body: Variant = who.get_ref()
		var foe: Variant = mark.get_ref()
		if body == null or foe == null or not is_instance_valid(foe) or (body.has_method("is_dead") and body.is_dead()):
			return
		land.call(foe)
	, CONNECT_ONE_SHOT)


func _great_shot(foe: Node3D, flight: float) -> void:
	rig.shoot(4)
	fx.puff(Fx.FLASH, rig.muzzle(4), 1.25, 0.13)
	fx.puff(Fx.STEAM, rig.muzzle(4), 0.7, 0.6, 0.05)
	var to := Kit.hit_point(foe)
	fx.shell(rig.muzzle.bind(4), to, flight, 0.0, 0.2, func():
		if is_instance_valid(fx):
			fx.puff(Fx.FIRE, to, 0.85, 0.42))
	Kit.sound(own, foe.global_position, SkillSound._or(&"mech_cannon", &"hit_special"), -10.0)


## The time is up: it falls apart and sets him down.
func finish() -> void:
	if ended or folding >= 0.0:
		return
	folding = 0.0
	if is_instance_valid(rig):
		rig.fold = 0.0


## Ends it now, whatever it was doing, and gives everything back.
func stop() -> void:
	if ended:
		return
	ended = true
	_all.erase(self)
	set_process(false)
	_camera(0.0)
	if is_instance_valid(rig):
		if rig.fold >= Rig.FOLD - 0.05:
			rig.queue_free()
		else:
			rig.let_go()
	rig = null
	if is_instance_valid(fx):
		fx.close()
	fx = null
	var body := caster()
	if body != null and is_instance_valid(body) and body.is_inside_tree() and not body.is_queued_for_deletion():
		if not _down:
			_step_down(body)
		if _was_riding and body.has_method("ride") and body.has_method("is_riding") and not bool(body.call("is_riding")):
			body.call("ride", true)
	_was_riding = false
	queue_free()


func _exit_tree() -> void:
	stop()
