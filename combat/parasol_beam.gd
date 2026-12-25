class_name ParasolBeam
extends Node
## The Parasol's signature (skill shape "beam"): the open umbrella planted forward, firing a
## straight laser for "beam".secs. One node per caster (a child named NODE_NAME), the same
## for the hero, its party, the world's players, rivals and guild fighters:
##   - "mult" is the whole of it on one target, split evenly over secs / tick strikes; each
##     strike hits every foe on the strip ahead of the caster ("len" long, "w" to each side,
##     walls let through as every line skill does: Pierce);
##   - the caster walks at PACE and the beam owns its facing: it turns after the target at
##     most TURN a second (so it is swept, never snapped); a fallen target gives way to the
##     next foe near the line, else the beam stays (or follows a steering player's stick);
##   - it is over after its time, or at once on the same button, another skill, death, a
##     stun, a safe zone, a change of field or a jump across it. Basic attacks go on
##     beside it (petals from the tip, no swing) and never break it.
## Another player online (RemotePlayer) or a mirrored one (FieldPlayer puppet) gets the same
## node with deals = false: only the picture, following the yaw their states carry.

const SHAPE := "beam"
const NODE_NAME := "ParasolBeam"
const CLASS := &"parasol"
## Walking speed while it fires.
const UMBRELLA_POSE := "res://characters/umbrella_pose.gd"
const PACE := 0.45
## The fastest it turns (radians a second): the wide beam is the heavier one.
const TURN := 1.35
const TURN_BIG := 1.05
## A fallen target's successor stands within this angle of the line.
const NEAR_LINE := 1.15
## Presses of its own button this soon after the first light are the tail of the first tap.
const GRACE := 0.35
## The class's 4-piece star set (StarProgression.set_bonus_text).
const SET_BONUS := 1.15
## A caster moved farther than this in one step was carried off: the beam does not follow.
const JUMP := 4.0
## A lone foe is worth ten seconds when it outlasts this many plain attacks.
const STURDY := 8.0
const TICK_KEY := "beam_tick"
## Auto hunting and the AIs leave the beam alone this long after one is over, for each other
## attack on the bar and at most: it burns longer than its cooldown, so it would be ready
## again the moment it ends and the rest of the bar would never be cast.
const REST_EACH := 4.0
const REST_MAX := 20.0
## A beam fired by auto or an AI goes out by itself once nobody stood in it this long.
const IDLE := 1.5
const OVER_KEY := &"beam_over"

## Every beam that burns now, by its caster's instance id.
static var _live := {}
## Held sounds playing now (others' beyond this many stay silent).
static var _loops := 0
const LOOPS := 2

var caster: Node3D
var skill := {}
var deals := true
var clock := 0.0
var secs := 10.0
var tick := 0.5
var length := 13.0
var width := 1.1
var yaw := 0.0
## Strikes made so far.
var strikes := 0
var art: ParasolBeamArt
var _mult := 0.0
var _tick_skill := {}
var _spin := 0.0
var _aim: WeakRef
var _field: Node
var _at := Vector3.ZERO
var _over := false
var _voice: AudioStreamPlayer
var _sung := false
var _idle := 0.0


# --- Asking ----------------------------------------------------------------------

static func is_beam(p_skill: Dictionary) -> bool:
	return String(p_skill.get("shape", "")) == SHAPE and p_skill.get("beam") is Dictionary


## A strike of a beam (its hits stay light: no hit-stop, throw or contact art each time).
static func is_tick(p_skill: Variant) -> bool:
	return p_skill is Dictionary and (p_skill as Dictionary).has(TICK_KEY)


static func ticks(p_skill: Dictionary) -> int:
	var spec: Dictionary = p_skill.get("beam", {})
	return maxi(1, int(round(float(spec.get("secs", 10.0)) / maxf(float(spec.get("tick", 0.5)), 0.05))))


static func of(unit: Node) -> ParasolBeam:
	if _live.is_empty() or unit == null or not is_instance_valid(unit):
		return null
	var beam: Variant = _live.get(unit.get_instance_id())
	return beam as ParasolBeam if is_instance_valid(beam) else null


## Whether [param unit] is firing (or gathering) a beam.
static func running(unit: Node) -> bool:
	return of(unit) != null


## The share of its walking speed [param unit] keeps now.
static func pace(unit: Node) -> float:
	return PACE if of(unit) != null else 1.0


## The walk cycle for a hero body firing: a walk, not a run (wings fly as they do).
static func gait(unit: Node, visual: HeroVisual) -> String:
	return "Walking_A" if of(unit) != null and not visual.flying() and visual.has_clip("Walking_A") else "Running_A"


## Seconds this skill's beam still burns for [param unit]: 0 when it does not.
static func left(unit: Node, p_skill: Dictionary) -> float:
	var beam := of(unit)
	if beam == null or ClassData.rank_id(beam.skill) != ClassData.rank_id(p_skill):
		return 0.0
	return clampf(beam.secs - maxf(beam.clock, 0.0), 0.0, beam.secs)


## "skill:<id>" while the beam burns, "" otherwise (the anim other games are told).
static func wire(unit: Node) -> String:
	var beam := of(unit)
	return "skill:" + String(beam.skill.get("id", "")) if beam != null else ""


## Whether the caster wears the class's full star set, by the rules of its kind.
static func star_set(unit: Variant) -> bool:
	if unit is Hero:
		return StarProgression.has_full_set(Game.profile, String(CLASS))
	if unit is Rival:
		return (unit as Rival)._full_set(String(CLASS))
	return false


## One strike's multiplier: the skill's whole, its star rank and path, over its strikes.
static func strike_mult(unit: Node, p_skill: Dictionary) -> float:
	var total := float(p_skill.get("mult", 0.0))
	if unit is Hero:
		total *= (unit as Hero).rank_mult(p_skill)
	elif unit is Rival:
		var rival := unit as Rival
		total *= HeroStats.SKILL_POWER * SkillRank.power(rival.skill_rank(p_skill)) * (SkillPath.mult(rival._profile, p_skill) if rival.faithful else 1.0)
	return total / float(ticks(p_skill)) * (SET_BONUS if star_set(unit) else 1.0)


## Whether [param at] (its body [param body] wide) is on the strip from [param from] along [param p_yaw].
static func on_strip(at: Vector3, body: float, from: Vector3, p_yaw: float, p_length: float, p_width: float) -> bool:
	var rel := at - from
	var ahead := rel.x * sin(p_yaw) + rel.z * cos(p_yaw)
	var side := absf(rel.x * cos(p_yaw) - rel.z * sin(p_yaw))
	return ahead > -0.3 and ahead <= p_length and side <= p_width + body


static func body_of(foe: Node) -> float:
	return float(foe.body_radius()) if foe.has_method("body_radius") else 0.5


## Everyone the caster may strike within [param reach] of it.
static func foes(unit: Node3D, reach: float) -> Array:
	var out := []
	if unit is Hero:
		return (unit as Hero).mobs_in_range(reach)
	if unit is Companion:
		return (unit as Companion)._mobs_near(unit.global_position, reach)
	if unit is Rival:
		var rival := unit as Rival
		for foe in rival._victims():
			if rival._alive(foe) and rival._flat_distance(foe.global_position) <= reach:
				out.append(foe)
	return out


# --- When to fire it (auto hunting and every AI alike) -----------------------------

## How many foes would stand on the strip if [param unit] fired at [param target] now.
static func in_line(unit: Node3D, p_skill: Dictionary, target: Node3D) -> int:
	if unit == null or target == null or not is_instance_valid(target) or not is_beam(p_skill):
		return 0
	var to := target.global_position - unit.global_position
	var spec: Dictionary = p_skill.beam
	var n := 0
	for foe in foes(unit, float(spec.len)):
		if on_strip((foe as Node3D).global_position, body_of(foe), unit.global_position, atan2(to.x, to.z), float(spec.len), float(spec.w)):
			n += 1
	return n


## A foe that will still stand after a few blows: a boss, a player, a gate, a tough monster.
static func sturdy(unit: Node3D, target: Node3D) -> bool:
	if not target is Mob:
		return target != null
	var mob := target as Mob
	if mob.is_boss or mob is Rival or mob is CastleGate or mob.has_meta("world_boss"):
		return true
	var atk := 0.0
	if unit is Hero:
		atk = float((unit as Hero).stats.get("atk", 0.0))
	elif unit is Companion:
		atk = float((unit as Companion).stats.get("atk", 0.0))
	elif unit is Rival:
		atk = float((unit as Rival).rstats.get("atk", 0.0))
	return float(mob.hp) > HeroStats.mitigate(atk, float(mob.stats.get("def", 0.0))) * STURDY


## Whether the rest of the bar had its time since the last beam (REST_EACH, REST_MAX).
static func rested(unit: Node) -> bool:
	if not unit.has_meta(OVER_KEY):
		return true
	var others := 99
	if unit is Hero:
		others = 0
		for other in Game.class_data().skills:
			if not (other as Dictionary).is_empty() and float(other.get("mult", 0.0)) > 0.0 and not is_beam(other) and Game.skill_unlocked(other):
				others += 1
	return Time.get_ticks_msec() - int(unit.get_meta(OVER_KEY)) >= int(minf(REST_EACH * others, REST_MAX) * 1000.0)


## Ten seconds of beam are for foes in a line or one that lasts; never while one burns, nor
## before the rest of the bar had its time.
static func worth_casting(unit: Node3D, p_skill: Dictionary, target: Node3D) -> bool:
	if running(unit) or target == null or not is_instance_valid(target) or not rested(unit):
		return false
	return sturdy(unit, target) or in_line(unit, p_skill, target) >= 2


## An AI's score for it on its own scale: [param each] what a foe on the line is worth. The
## quick nukes that are ready go first, the beam fills the time their cooldowns leave.
static func score(unit: Node3D, p_skill: Dictionary, target: Node3D, distance: float, each: float) -> float:
	if distance > float(p_skill.get("range", 12.0)) or not worth_casting(unit, p_skill, target):
		return 0.0
	return 2.0 + each * float(clampi(in_line(unit, p_skill, target), 1, 4))


# --- Firing and stopping -----------------------------------------------------------

## [param wait]: the wind-up before the first light. [param p_deals] false: the picture only.
static func open(unit: Node3D, p_skill: Dictionary, target: Node3D = null, wait := 0.0, p_deals := true) -> ParasolBeam:
	if not is_instance_valid(unit) or not unit.is_inside_tree() or not is_beam(p_skill):
		return null
	stop(unit)
	var beam := ParasolBeam.new()
	beam.name = NODE_NAME
	beam.caster = unit
	beam.skill = p_skill
	beam.deals = p_deals
	beam.clock = -maxf(0.0, wait)
	var spec: Dictionary = p_skill.beam
	beam.secs = float(spec.get("secs", 10.0))
	beam.tick = beam.secs / float(ticks(p_skill))
	beam.length = float(spec.get("len", 13.0))
	beam.width = float(spec.get("w", 1.1))
	if p_deals:
		beam._mult = strike_mult(unit, p_skill)
		beam._tick_skill = p_skill.duplicate()
		beam._tick_skill[TICK_KEY] = true
		var fx: Dictionary = (p_skill.get("fx", {}) as Dictionary).duplicate()
		fx[TICK_KEY] = true
		beam._tick_skill["fx"] = fx
	beam._field = unit.get_parent()
	beam._at = unit.global_position
	beam.yaw = beam._facing_of()
	if target != null and is_instance_valid(target):
		beam._aim = weakref(target)
		var to := target.global_position - unit.global_position
		if p_deals and Vector2(to.x, to.z).length() > 0.05:
			beam.yaw = atan2(to.x, to.z)
	_live[unit.get_instance_id()] = beam
	unit.add_child(beam)
	return beam


## Ends the beam now (the same button, another skill). True when one was burning.
static func stop(unit: Node) -> bool:
	var beam := of(unit)
	if beam == null:
		return false
	beam.finish()
	return true


## The button of [param p_skill] pressed again. True when the press was the beam's to take:
## it ends (but not on the tail of the very tap that lit it).
static func press(unit: Node, p_skill: Dictionary) -> bool:
	var beam := of(unit)
	if beam == null or ClassData.rank_id(beam.skill) != ClassData.rank_id(p_skill):
		return false
	if beam.clock >= GRACE:
		beam.finish()
	return true


## The next foe near the running beam's line (Hero._on_target_lost), null with none.
static func next_for(unit: Node) -> Node3D:
	var beam := of(unit)
	return beam._next_foe() if beam != null else null


func _ready() -> void:
	# Its own facing is written after the caster's step (a child runs after its parent).
	art = ParasolBeamArt.make(_field as Node3D if _field is Node3D else caster.get_parent() as Node3D, skill, caster is Hero)
	_umbrella_open(true)
	_place()
	if clock < 0.0:
		_sound(&"beam_gather", -5.0)


func _exit_tree() -> void:
	_let_go()


func finish() -> void:
	_let_go()
	if not is_queued_for_deletion():
		queue_free()


func _let_go() -> void:
	if _over:
		return
	_over = true
	if is_instance_valid(caster):
		_live.erase(caster.get_instance_id())
		if deals:
			caster.set_meta(OVER_KEY, Time.get_ticks_msec())
		BeamPose.hold(_visual(), false)
		_umbrella_open(false)
		if caster is Hero and deals and caster.is_inside_tree():
			SkillFeel.held_over(caster)
	else:
		for key in _live.keys():
			if _live[key] == self:
				_live.erase(key)
	if is_instance_valid(art):
		art.end()
	if _voice != null:
		AudioManager.stop_loop(_voice)
		_voice = null
		_loops = maxi(0, _loops - 1)
		if is_instance_valid(caster) and caster.is_inside_tree():
			_sound(&"beam_end", -8.0)


func _visual() -> HeroVisual:
	return SacredSanctuary.visual_of(caster)


## Whether the caster still holds it.
func _stands(step: Vector3) -> bool:
	if not is_instance_valid(caster) or not caster.is_inside_tree() or caster.is_queued_for_deletion():
		return false
	if caster.has_method("is_dead") and bool(caster.call("is_dead")):
		return false
	if caster.get_parent() != _field or Vector2(step.x, step.z).length() > JUMP:
		return false
	if not deals:
		return true
	if caster is Hero:
		return not (caster as Hero).safe_zone and (caster as Hero).field == _field
	if caster is Companion:
		var own := (caster as Companion).hero
		return own != null and is_instance_valid(own) and not own.safe_zone
	if caster is Rival:
		var rival := caster as Rival
		return not rival.duel_over and not rival._frozen and rival._stun <= 0.0
	return true


func _physics_process(delta: float) -> void:
	if _over:
		return
	var here := caster.global_position if is_instance_valid(caster) else _at
	if not _stands(here - _at):
		finish()
		return
	_at = here
	clock += delta
	if clock < 0.0:
		# Gathering, it still comes round freely: the first light leaves on the target.
		yaw = lerp_angle(yaw, _want(), 1.0 - exp(-12.0 * delta)) if deals else _facing_of()
		if deals:
			_face_caster()
		return
	if not _sung:
		_sung = true
		_sing()
	if deals:
		_steer(delta)
		while not _over and strikes < ticks(skill) and clock >= float(strikes) * tick:
			strikes += 1
			_strike()
	else:
		yaw = _facing_of()
	if not _over and clock >= secs:
		finish()


func _process(_delta: float) -> void:
	if not _over:
		_place()


## Lays the light on the umbrella: pose, canopy, tip.
func _place() -> void:
	if not is_instance_valid(art) or not is_instance_valid(caster):
		return
	var visual := _visual()
	var pose := BeamPose.hold(visual, true)
	var shown := caster.is_visible_in_tree() and (visual == null or visual.is_visible_in_tree())
	var camera := get_viewport().get_camera_3d()
	art.visible = shown and (camera == null or camera.global_position.distance_to(caster.global_position) < ParasolBeamArt.SEE)
	var feet := caster.global_position
	var ahead := Vector3(sin(yaw), 0, cos(yaw))
	var tip := feet + Vector3(0, 1.15, 0) + ahead * 0.95
	if pose != null and pose.tip_ready:
		tip = visual.global_transform * pose.tip
	art.place(tip, yaw, feet, length)
	var lead := maxf(float(skill.get("hit_delay", 0.4)), 0.1)
	art.gather(1.0 + clock / lead if clock < 0.0 else 1.0)
	art.shoot(clock / ParasolBeamArt.SHOOT if clock > 0.0 else 0.0)


# --- Aiming ------------------------------------------------------------------------

func _facing_of() -> float:
	if caster is Hero:
		return (caster as Hero).facing()
	if caster is Rival:
		return (caster as Rival)._yaw
	var f: Variant = caster.get("_facing")
	return float(f) if f is float else caster.global_rotation.y


func _face_caster() -> void:
	if caster is Hero:
		(caster as Hero).set_facing(yaw)
	elif caster is Companion:
		(caster as Companion)._facing = yaw
		(caster as Companion).visual.rotation.y = yaw
	elif caster is Rival:
		(caster as Rival)._yaw = yaw
		(caster as Rival).visual.rotation.y = yaw


func _good(foe: Variant) -> bool:
	if foe == null or not is_instance_valid(foe) or not foe is Node3D or not (foe as Node3D).is_inside_tree():
		return false
	return not (foe.has_method("is_dead") and bool(foe.call("is_dead")))


func _steer(delta: float) -> void:
	var want := _want()
	var top := TURN_BIG if ParasolBeamArt.is_big(skill) else TURN
	var off := wrapf(want - yaw, -PI, PI)
	_spin = move_toward(_spin, clampf(off * 6.0, -top, top), top * 8.0 * delta)
	var turn := _spin * delta
	yaw = wrapf(yaw + (off if absf(turn) > absf(off) and turn * off > 0.0 else turn), -PI, PI)
	_face_caster()


## The heading it is after now.
func _want() -> float:
	var target: Variant = null
	if caster is Rival:
		target = (caster as Rival)._victim
	else:
		target = caster.get("target")
	var steer := Vector3.ZERO
	if caster is Hero:
		steer = (caster as Hero)._read_move()
	if _good(target) and (steer.length() <= 0.1 or _reach_to(target) <= length + 2.0):
		_aim = weakref(target)
		return _yaw_to(target)
	if steer.length() > 0.1:
		_aim = null
		return atan2(steer.x, steer.z)
	var foe: Variant = _aim.get_ref() if _aim != null else null
	if not _good(foe) or _reach_to(foe) > length + 2.0:
		foe = _next_foe()
		_aim = weakref(foe) if foe != null else null
	return _yaw_to(foe) if foe != null else yaw


func _yaw_to(foe: Node3D) -> float:
	var to := foe.global_position - caster.global_position
	return atan2(to.x, to.z) if Vector2(to.x, to.z).length() > 0.35 else yaw


func _reach_to(foe: Node3D) -> float:
	var to := foe.global_position - caster.global_position
	return Vector2(to.x, to.z).length()


func _next_foe() -> Node3D:
	var best: Node3D = null
	var best_off := NEAR_LINE
	for foe in foes(caster, length):
		if not _good(foe):
			continue
		var off := absf(wrapf(_yaw_to(foe) - yaw, -PI, PI)) + _reach_to(foe) * 0.01
		if off < best_off:
			best_off = off
			best = foe
	return best


# --- Striking ----------------------------------------------------------------------

## Fired by auto hunting or an AI, not held by a player's own hand.
func _by_itself() -> bool:
	return not caster is Hero or (caster as Hero).auto


func _strike() -> void:
	var from := caster.global_position
	var hit := []
	for foe in foes(caster, length):
		if on_strip((foe as Node3D).global_position, body_of(foe), from, yaw, length, width):
			hit.append(foe)
	_idle = _idle + tick if hit.is_empty() else 0.0
	if _idle >= IDLE and _by_itself():
		finish()
		return
	var color: Color = skill.get("color", Color.WHITE)
	var vfx := StringName(skill.get("vfx", &"light"))
	for foe in hit:
		# A blow may end it (a reflection fells the caster) or fell the foe before its turn.
		if _over or not is_instance_valid(caster) or not _good(foe):
			continue
		if is_instance_valid(art):
			art.hit(foe.hit_point() if foe.has_method("hit_point") else (foe as Node3D).global_position + Vector3(0, 1.1, 0))
		if caster is Hero:
			(caster as Hero)._deal(foe as Mob, _mult, color, vfx, false, _tick_skill)
		elif caster is Companion:
			(caster as Companion)._deal(foe as Mob, _mult, color, vfx, false, _tick_skill, false)
		elif caster is Rival:
			(caster as Rival)._hit(foe as Node3D, _mult, color, _tick_skill.fx)


# --- Sound, umbrella -----------------------------------------------------------------

func _sound(id: StringName, db: float) -> void:
	if caster is Hero:
		AudioManager.play_sfx(id, db)
	else:
		AudioManager.play_sfx_at(caster.global_position, id, db - 4.0)


## The held note: the hero's own always, others' only near and few.
func _sing() -> void:
	var db := -9.0
	if not caster is Hero:
		var camera := get_viewport().get_camera_3d()
		var d := camera.global_position.distance_to(caster.global_position) if camera != null else 0.0
		if _loops >= LOOPS or d > AudioManager.HEAR_RADIUS:
			return
		db -= 5.0 + AudioManager.HEAR_FADE_DB * d / AudioManager.HEAR_RADIUS
	_voice = AudioManager.start_loop(&"beam_hold", db, 0.9 if ParasolBeamArt.is_big(skill) else 1.0)
	if _voice != null:
		_loops += 1


## The held umbrella stays open and turning with the beam (UmbrellaPose.hold_open).
func _umbrella_open(up: bool) -> void:
	if not ResourceLoader.exists(UMBRELLA_POSE):
		return
	var visual := _visual() if is_instance_valid(caster) else null
	if visual != null and visual.get("umbrella") != null:
		(load(UMBRELLA_POSE) as GDScript).call("hold_open", visual, up, 0.9)
