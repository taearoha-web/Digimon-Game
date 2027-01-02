extends "res://combat/chatur_ult/_chatur_ult.gd"
## ร่างเทพสงครามสี่กร: the Lancer TURNS INTO a four-armed war god three times its height
## (_war_god_figure.gd) and fights in that body for FORM seconds.
##
## Release: golden plates whirl in and close round a growing body (STAMP s), a stamp shakes
## the ground. Then the giant walks where its caster walks and thrusts by itself, a spear a
## thrust in turn: fire (burns), ice (slows), lightning (jumps on to foes beside the fan),
## light (breaks armour). Each strikes everyone in a wide fan before it; one waits while
## nobody is in reach, and thrusts that found no time are lost. At the end all four spears
## are drawn back and go forward together (LAST), and the armour breaks up into gold.
##
## Damage: ChaturSkillData.BEATS holds the shares (they add up to 1 for a foe that stays in
## front): stamp, thrusts, last. While it stands its caster throws no normal attacks
## (WarGod.active in Hero / Companion / Rival _basic_attack), so each thrust also carries
## the normal attacks of its time, on its main target alone (plain_mult).
##
## The caster keeps everything else: it walks, picks targets, uses skills and potions. It
## gets off its mount and back on at the end. Its own body is only hidden, so nothing of
## this is ever saved: whatever ends the cast (its death, the safe zone, another map, a
## duel's end) gives the body, the camera and the name plate back (_give_back).
const WarGod := preload("res://combat/chatur_ult/_war_god.gd")
const Figure := preload("res://combat/chatur_ult/_war_god_figure.gd")
const Fx := preload("res://combat/chatur_ult/_war_god_fx.gd")

## Seconds after the release.
const STAMP := 0.8
const FIRST := 1.1
const EVERY := 0.66
const THRUSTS := 12
const GATHER := 9.1
const LAST := 10.3
## The spears go forward this long before the burst: the beams need their way.
const LOOSE := 0.62
const BREAK := 10.8
const GONE := 11.7
## How long the giant stands: from the stamp until its armour breaks.
const FORM := BREAK - STAMP
## Reach (m) from the giant's middle to a foe's edge; the fan's half angle; who stands
## closer than CLOSE is struck wherever it stands.
const STAMP_REACH := 6.0
const REACH := 8.5
const CLOSE := 2.4
const JUMP := 4.5
## The camera steps back and up for the hero's own giant (m), further for the last thrust.
const CAMERA_BACK := 2.6
const CAMERA_LAST := 5.5
const CAMERA_LIFT := 1.7
const PLATE_LIFT := 5.6
## FX (ChaturSkillData.FX): the stamp's, the last thrust's, then fire, ice, lightning, light.
const FX_SPEAR := 2

var figure: Node3D
## Thrusts thrown so far; which blow of BEATS comes next.
var thrown := 0
var stamped := false
## Whom the last blow struck (tests).
var last_struck: Array[Node3D] = []

var _yaw := 0.0
var _next := FIRST
var _hit_at := -1.0
var _aim: WeakRef
var _was := Vector3.ZERO
var _pace := 0.0
var _phase := 0
var _hidden: WeakRef
var _cam: WeakRef
var _cam_back := 0.0
var _cam_lift := 0.0
var _plate: WeakRef
var _plate_lift := 0.0
var _riding := false
var _given := false
var _look := 0.0
## Foes the giant covers (id -> the node), and how open each one's window is.
var _covered := {}
var _windows := {}
var _burst_at := Vector3.ZERO
var _lean := false


static func warm(slicer: SceneTree = null) -> void:
	await Figure.warm(slicer)
	await Fx.warm(slicer)


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	var before := WarGod.of(who)
	if before != null and before != self:
		before.call("_end")
	super(who, data, aim, target, hero_side, mult)
	WarGod.enter(who, self)
	_lean = K.lean() or not own
	if not shown and get_tree().get_nodes_in_group(GROUP).is_empty():
		# One giant beside the hero's own always shows, however poor the picture.
		shown = true
		add_to_group(GROUP)
	_was = who.global_position
	var way := Kit.facing(who)
	_yaw = atan2(way.x, way.z)
	if shown and figure == null:
		Kit.with_room(own, _stand)
	if own:
		var hero := who as Hero
		if hero._valid_target(hero.target):
			hero.engaged = true
	_step_down()


## The figure, still in pieces.
func _stand() -> void:
	figure = Figure.new()
	figure.name = "WarGodFigure"
	add_child(figure)
	figure.setup(not _lean or (own and VfxBudget.quality() > 0), VfxBudget.quality() > 0)
	figure.build = 0.0
	figure.kindle = [0.0, 0.0, 0.0, 0.0]
	figure.glow = 0.7
	figure.stamp(STAMP)
	_place(0.0)
	Fx.change(_field as Node3D, _was, _yaw, STAMP, _lean)


func _process(delta: float) -> void:
	if gone:
		return
	clock += delta
	if not Kit.caster_ok(caster, _field, _zone):
		if shown and is_instance_valid(_field) and (_field as Node).is_inside_tree() and is_instance_valid(figure) and Game.current_zone == _zone:
			Fx.shed(_field as Node3D, figure.position, _yaw, true)
		_end()
		return
	_move(delta)
	Kit.with_room(own, _play)
	if gone:
		return
	_place(delta)
	if own:
		_view(delta)
	if clock >= GONE:
		_end()


# ---------------------------------------------------------------------------
# Its rounds
# ---------------------------------------------------------------------------
func _play() -> void:
	if _phase == 0 and clock >= 0.28:
		_phase = 1
		_hide_caster(true)
	if not stamped and clock >= STAMP:
		stamped = true
		_stamp()
	if _hit_at >= 0.0 and clock >= _hit_at:
		_hit_at = -1.0
		_strike(thrown - 1)
	if stamped and thrown < THRUSTS and clock >= _next and clock <= GATHER - Figure.HIT - 0.1 and _hit_at < 0.0:
		_thrust()
	if _phase == 1 and clock >= GATHER:
		_phase = 2
		if is_instance_valid(figure):
			figure.gather(0.55)
			Fx.breath(_field as Node3D, _was, _yaw, LAST - GATHER - 0.2)
		_dusk()
		Kit.sound(own, _was, &"star_charge", -5.0)
	if _phase == 2 and clock >= LAST - LOOSE:
		_phase = 3
		_aim = _choose(ChaturSkillData.REACH)
		_turn(1.0, 60.0)
		_loose()
	if not finished and clock >= LAST:
		finished = true
		_last()
	if _phase == 3 and clock >= BREAK:
		_phase = 4
		_hide_caster(false)
		WarGod.leave(caster, self)
		if is_instance_valid(figure):
			Fx.shed(_field as Node3D, figure.position, _yaw, _lean)
		Kit.sound(own, _was, &"star_beat", -8.0)


func _stamp() -> void:
	var near := _nearest(live_foes_near(STAMP_REACH))
	last_struck = near
	if shown:
		Fx.stamp(_field as Node3D, _was, _yaw, near, _lean)
	_shake(Vector3(0.1, 0, 1), 0.16, 0.35, 0.1)
	_blows(0, near, c_main, null)
	Kit.sound(own, _was, &"shield_quake", -3.0)


## The next spear is drawn back, if anyone is there to take it.
func _thrust() -> void:
	if _held():
		return
	_aim = _choose(REACH)
	if _aim == null:
		return
	if is_instance_valid(figure):
		figure.thrust(thrown % 4)
	else:
		_poke()
	thrown += 1
	_hit_at = clock + Figure.HIT
	_next = clock + EVERY
	Kit.sound(own, _was, [&"fire", &"mech_steam", &"mech_zap", &"star_beat"][(thrown - 1) % 4], -9.0)


func _strike(index: int) -> void:
	var el := index % 4
	var target := _aim.get_ref() as Node3D if _aim != null else null
	if not Kit.valid(caster, by_hero, target):
		_aim = _choose(REACH)
		target = _aim.get_ref() as Node3D if _aim != null else null
	if target != null:
		_turn(1.0, 60.0)
	var front := Vector3(sin(_yaw), 0, cos(_yaw))
	var in_fan: Array[Node3D] = []
	var beside: Array[Node3D] = []
	for foe: Node3D in Kit.foes(caster, by_hero):
		var gap := _gap(foe)
		if gap > REACH:
			continue
		var way := Kit.flat(foe.global_position - caster.global_position)
		if gap <= CLOSE or way.length() < 0.1 or front.angle_to(way.normalized()) <= Fx.ARC:
			in_fan.append(foe)
		elif el == 2:
			beside.append(foe)
	var hit := _nearest(in_fan, target)
	if el == 2:
		# Lightning jumps from whom it struck to who stands near them.
		for foe in _nearest(beside):
			if hit.size() >= ChaturSkillData.MAX_FOES:
				break
			for from in hit:
				if Kit.flat(foe.global_position - from.global_position).length() <= JUMP + Kit.body(foe):
					hit.append(foe)
					break
	last_struck = hit
	if shown:
		var neck := _was + front * 2.0 + Vector3.UP * 3.6
		var tip := _was + front * 6.0 + Vector3.UP * 2.6
		if is_instance_valid(figure):
			neck = figure.to_global(figure.necks[el])
			tip = figure.to_global(figure.points[el])
		Fx.thrust(_field as Node3D, el, _was, _yaw, neck, tip, REACH, hit, _lean)
	elif VfxBudget.can_decorate() and own:
		Fx.hits(_field as Node3D, hit, el, 0.0, true)
	_shake(front, 0.05, 0.16, 0.0)
	_blows(index + 1, hit, Fx.HUES[el], hit[0] if not hit.is_empty() else null)
	Kit.sound(own, _was, [&"fire", &"moon_chime", &"thunder", &"star_beat"][el], -7.0)


## The four spears go forward; what flies off them meets [member _burst_at].
func _loose() -> void:
	var front := Vector3(sin(_yaw), 0, cos(_yaw))
	_burst_at = _was + front * 9.5
	if is_instance_valid(figure):
		figure.release()
		Fx.beams(_field as Node3D, _was + front * 1.4 + Vector3.UP * 3.7, _burst_at + front * 1.2 + Vector3.UP * 0.8, 0.1, 1.25)
	else:
		_poke()
	Kit.sound(own, _was, SkillSound.star_beat(0), -2.0)


func _last() -> void:
	var target := _aim.get_ref() as Node3D if _aim != null else null
	var near := _nearest(live_foes_near(ChaturSkillData.REACH), target if Kit.valid(caster, by_hero, target) else null)
	last_struck = near
	if shown:
		Fx.burst(_field as Node3D, _was, _yaw, _burst_at, ChaturSkillData.REACH, near, _lean)
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(sin(_yaw), 0, cos(_yaw)), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.6, 0.12)
			cam.feel_punch(3.0)
	_blows(_beats.size() - 1, near, Fx.HUES[3], null)
	Kit.sound(own, _was, &"thunder", -3.0)
	Kit.sound(own, _was, &"shield_quake", -2.0)


# ---------------------------------------------------------------------------
# Blows
# ---------------------------------------------------------------------------
## Blow [param index] of BEATS on each of [param foes]; [param main] also takes the normal
## attacks a thrust stands for.
func _blows(index: int, foes: Array[Node3D], color: Color, main: Node3D) -> void:
	var beat: Array = _beats[index]
	var share := float(beat[1])
	var fx := _fx(int(beat[2]))
	for foe in foes:
		if not Kit.valid(caster, by_hero, foe):
			continue
		var key := foe.get_instance_id()
		dealt[key] = float(dealt.get(key, 0.0)) + share
		if not key in marked:
			marked.append(key)
		Kit.deal(caster, by_hero, foe, total_mult * share + (plain_mult() if foe == main else 0.0), color, Kit.strike(skill, fx))


## The normal attacks one thrust stands for: those the caster would have thrown in the FORM
## at its speed now, shared by the THRUSTS, in the skill's own terms (Hero._deal and
## Companion._deal bring a skill down by SKILL_POWER, a Rival's blow is taken as it is).
func plain_mult() -> float:
	var attack: Dictionary
	var pause := 0.7
	var haste := 1.0
	if caster is Hero:
		attack = Game.class_attack()
		pause = float(attack.interval) * (1.0 - (caster as Hero)._haste())
		haste = AscendBuffsB.attack_rate((caster as Hero)._buffs)
	elif caster is Companion:
		attack = (caster as Companion).data.attack
		pause = float(attack.interval) * 1.05
		haste = AscendBuffsB.attack_rate((caster as Companion)._book.buffs)
	elif caster is Rival:
		var rival := caster as Rival
		attack = rival.class_data.attack
		pause = float(attack.interval) * ((1.0 - rival.haste()) if rival.faithful else lerpf(1.6, 1.0, rival.difficulty))
		haste = AscendBuffsB.attack_rate(rival._buff_art.buffs)
	var mult := float(attack.get("mult", 0.0)) * FORM * haste / maxf(pause, 0.2) / THRUSTS
	return mult if caster is Rival else mult / HeroStats.SKILL_POWER


# ---------------------------------------------------------------------------
# Whom, and which way
# ---------------------------------------------------------------------------
## Metres from the giant's middle to the foe's edge.
func _gap(foe: Node3D) -> float:
	return Kit.flat(foe.global_position - caster.global_position).length() - Kit.body(foe)


## [param first] and the nearest of the rest, as many as one blow may strike.
func _nearest(foes: Array[Node3D], first: Node3D = null) -> Array[Node3D]:
	var out := foes.duplicate()
	out.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		if a == first or b == first:
			return a == first and b != first
		return _gap(a) < _gap(b))
	if out.size() > ChaturSkillData.MAX_FOES:
		out.resize(ChaturSkillData.MAX_FOES)
	return out


## Its caster's own target when that is in reach, else the nearest foe there.
func _choose(reach: float) -> WeakRef:
	var target: Variant = ChaturGhost.target(caster as RemotePlayer, reach) if cosmetic else caster.get("_victim" if caster is Rival else "target")
	if caster is Rival and not is_instance_valid(target):
		target = (caster as Rival).hero
	if is_instance_valid(target) and Kit.valid(caster, by_hero, target) and _gap(target) <= reach and target in Kit.foes(caster, by_hero):
		return weakref(target)
	var best: Node3D = null
	for foe: Node3D in Kit.foes(caster, by_hero):
		if _gap(foe) <= reach and (best == null or _gap(foe) < _gap(best)):
			best = foe
	return weakref(best) if best != null else null


## Stunned: it does not strike.
func _held() -> bool:
	return caster is Rival and float((caster as Rival)._stun) > 0.0


func _turn(delta: float, rate: float) -> void:
	var way := Kit.facing(caster)
	var target := _aim.get_ref() as Node3D if _aim != null else null
	if target != null and Kit.valid(caster, by_hero, target) and (_hit_at >= 0.0 or _phase >= 2 or _pace < 0.5 or clock < _next):
		var to := Kit.flat(target.global_position - caster.global_position)
		if to.length() > 0.2:
			way = to.normalized()
	_yaw = lerp_angle(_yaw, atan2(way.x, way.z), 1.0 - exp(-rate * delta))


func _move(delta: float) -> void:
	var now := Kit.flat(caster.global_position) + Vector3.UP * caster.global_position.y
	if delta > 0.0:
		_pace = lerpf(_pace, minf(Kit.flat(now - _was).length() / delta, 12.0), 1.0 - exp(-10.0 * delta))
	_was = now
	mid = Kit.flat(now)
	if _phase < 3:
		_turn(delta, 14.0 if _hit_at >= 0.0 else 9.0)


func _place(delta: float) -> void:
	if not is_instance_valid(figure):
		return
	figure.position = _was if _phase < 4 else figure.position
	figure.rotation.y = _yaw
	figure.speed = _pace if _pace > 0.6 and _phase < 2 else 0.0
	var back := clampf(_pace * 0.09, 0.0, 0.8)
	figure.wind = Vector3(0, 0.15 * back, -0.25 - back)
	if clock < STAMP + 0.1:
		figure.build = clampf(clock / (STAMP - 0.06), 0.0, 1.0)
	elif clock >= BREAK:
		figure.build = 1.0 + clampf((clock - BREAK) / (GONE - BREAK), 0.0, 1.0)
	# Each spear lights as its hand closes on it; all blaze while they are drawn back.
	var blaze := smoothstep(GATHER, LAST - 0.3, clock) * (1.0 - smoothstep(LAST, BREAK, clock)) * 0.8
	for i in 4:
		var on := smoothstep(0.34 + 0.09 * i, 0.46 + 0.09 * i, clock)
		var struck_now := 0.0
		if thrown > 0 and (thrown - 1) % 4 == i:
			struck_now = 0.7 * (1.0 - smoothstep(0.0, 0.45, clock - (_next - EVERY + Figure.DRAW))) * smoothstep(0.0, Figure.DRAW, clock - (_next - EVERY))
		figure.kindle[i] = on + maxf(struck_now, blaze) + 0.9 * exp(-pow((clock - 0.5 - 0.09 * i) / 0.1, 2.0))
	figure.glow = maxf(0.75 * (1.0 - smoothstep(0.45, STAMP + 0.35, clock)), maxf(blaze * 0.32, smoothstep(BREAK - 0.25, BREAK + 0.1, clock)))
	figure.tick(delta)


# ---------------------------------------------------------------------------
# The caster's body, its mount, the camera
# ---------------------------------------------------------------------------
func _hide_caster(on: bool) -> void:
	if on:
		if not is_instance_valid(figure) or not is_instance_valid(caster):
			return
		var visual := MuayThai.visual_of(caster)
		if visual != null and is_instance_valid(visual) and visual.visible:
			visual.visible = false
			_hidden = weakref(visual)
		return
	var body := _hidden.get_ref() as Node3D if _hidden != null else null
	_hidden = null
	if body != null and is_instance_valid(body):
		body.visible = true


## A giant does not ride (Hero / Companion / GuildFighter refuse to mount in the form): off
## its mount now, back on at the end.
func _step_down() -> void:
	if caster.has_method("is_riding") and caster.has_method("dismount") and bool(caster.call("is_riding")):
		_riding = true
		caster.call("dismount")


## An AI whose giant is not drawn stabs with its own spear.
func _poke() -> void:
	var visual := MuayThai.visual_of(caster)
	if visual == null or not is_instance_valid(visual) or not visual.is_inside_tree():
		return
	var attack: Dictionary = ClassData.get_class_data(&"lancer").get("attack", {})
	var clips: Array = attack.get("anims", [])
	if not clips.is_empty():
		visual.action(String(clips[thrown % clips.size()]), 1.2)


## The camera eases back and up while the giant stands; the name plate clears its crest;
## windows open in the giant over the foes it covers.
func _view(delta: float) -> void:
	var hero := caster as Hero
	var k := smoothstep(0.0, STAMP, clock) * (1.0 - smoothstep(BREAK, BREAK + 0.7, clock))
	if _cam == null and is_instance_valid(hero.camera_rig):
		_cam = weakref(hero.camera_rig)
	if _plate == null and is_instance_valid(hero._name_plate):
		_plate = weakref(hero._name_plate)
	_frame(k, lerpf(CAMERA_BACK, CAMERA_LAST, smoothstep(GATHER, GATHER + 0.8, clock)))
	if not is_instance_valid(figure):
		return
	_look -= delta
	if _look <= 0.0:
		_look = 0.15
		_covered = _covers() if stamped and _phase in [1, 2] else {}
	_open_windows(delta)


func _frame(k: float, far := CAMERA_BACK) -> void:
	var cam := _cam.get_ref() as ThirdPersonCamera if _cam != null else null
	if cam != null and is_instance_valid(cam):
		cam.height_offset += CAMERA_LIFT * k - _cam_lift
		_cam_lift = CAMERA_LIFT * k
		# The zoom has its limits: only what it really moved is given back.
		var before := float(cam._target_distance)
		cam.zoom(-(far * k - _cam_back))
		_cam_back += float(cam._target_distance) - before
	var plate := _plate.get_ref() as Label3D if _plate != null else null
	if plate != null and is_instance_valid(plate):
		plate.position.y += PLATE_LIFT * k - _plate_lift
		_plate_lift = PLATE_LIFT * k


## How high the name of another real player stands over their giant now (RemotePlayer).
func plate_lift() -> float:
	return PLATE_LIFT if shown and clock > 0.2 and clock < BREAK else 0.0


## The foes the giant hides from the player's camera, near enough to matter.
func _covers() -> Dictionary:
	var out := {}
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return out
	var eye := camera.global_position
	for foe in _nearest(live_foes_near(ChaturSkillData.REACH), _aim.get_ref() as Node3D if _aim != null else null):
		var to := Kit.hit_point(foe)
		var run := Kit.flat(to - eye)
		var t := Kit.flat(_was - eye).dot(run) / maxf(run.length_squared(), 0.01)
		if t <= 0.0 or t >= 0.99:
			continue
		var at := eye.lerp(to, t)
		if Kit.flat(at - _was).length() < 1.7 + Kit.body(foe) and at.y - _was.y < 7.0:
			out[foe.get_instance_id()] = foe
			if out.size() >= 3:
				break
	return out


func live_foes_near(reach: float) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for foe: Node3D in Kit.foes(caster, by_hero):
		if _gap(foe) <= reach:
			out.append(foe)
	return out


## A window eases open over each covered foe and shut again behind it.
func _open_windows(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	for id: int in _covered:
		if not _windows.has(id) and _windows.size() < 4:
			_windows[id] = 0.0
	figure.windows.clear()
	for id: int in _windows.keys():
		var foe := instance_from_id(id) as Node3D
		var open := move_toward(float(_windows[id]), 1.0 if _covered.has(id) and is_instance_valid(foe) else 0.0, delta * 3.5)
		if open <= 0.0 or camera == null or not is_instance_valid(foe) or not foe.is_inside_tree():
			_windows.erase(id)
			continue
		_windows[id] = open
		var at := Kit.hit_point(foe)
		if camera.is_position_behind(at):
			continue
		var view := camera.get_viewport().get_visible_rect().size
		var spot := camera.unproject_position(at) / view
		var wide := (0.85 + Kit.body(foe)) / (2.0 * tan(deg_to_rad(camera.fov) * 0.5) * maxf(-(camera.global_transform.affine_inverse() * at).z, 1.0))
		figure.windows.append(Vector4(spot.x, spot.y, wide, open))


func _shake(way: Vector3, much: float, seconds: float, down: float) -> void:
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(way, much, seconds, down)


## The held breath: the field dims a little until the spears go.
func _dusk() -> void:
	if not own or not is_instance_valid(_field):
		return
	var layer := CanvasLayer.new()
	layer.name = "ChaturTint"
	layer.layer = 5
	var tint := ColorRect.new()
	tint.name = "Tint"
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mul := CanvasItemMaterial.new()
	mul.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tint.material = mul
	tint.color = Color.WHITE
	layer.add_child(tint)
	_field.add_child(layer)
	_tint = weakref(layer)
	var tw := layer.create_tween()
	tw.tween_property(tint, "color", Color(0.66, 0.66, 0.84), 0.5).set_trans(Tween.TRANS_QUAD)
	tw.tween_interval(maxf(LAST - GATHER - 0.7, 0.05))
	tw.tween_property(tint, "color", Color.WHITE, 0.4)
	tw.tween_callback(layer.queue_free)


## Everything borrowed goes back, once.
func _give_back() -> void:
	if _given:
		return
	_given = true
	WarGod.leave(caster, self)
	_hide_caster(false)
	_frame(0.0)
	var layer := _tint.get_ref() as Node if _tint != null else null
	if is_instance_valid(layer):
		layer.queue_free()
	if _riding and is_instance_valid(caster) and caster.is_inside_tree() and not caster.is_queued_for_deletion():
		if caster is Hero:
			(caster as Hero).ride(true)
		elif caster.has_method("ride") and not (caster.has_method("is_dead") and caster.call("is_dead")):
			caster.call("ride", true)


func _end() -> void:
	_give_back()
	super()


func _exit_tree() -> void:
	_give_back()
	super()
