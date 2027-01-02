extends "res://combat/chatur_ult/_chatur_ult.gd"
## พายุกลีบโลหิต, the Assassin's Chatur skill. At the release the assassin's body comes apart
## into black and red petals: a storm that closes the foes in, cuts through them four times,
## climbs into one great flower and falls behind them, where the assassin stands again, its
## back turned and the blade drawn out wide, and one long cut crosses them all (the shares:
## ChaturSkillData.BEATS; the art: _blood_petals.gd).
##
## While it is petals no attack hurts it, and it can do nothing itself. The figure is hidden by
## its root node alone and comes back however the skill ends (_figure_back: the end, the
## caster's fall, this node freed); the guard and the lock are leases renewed each frame, so
## they lapse by themselves. Where it stands again it could have walked to: its own body is
## moved along the way against the world's walls and gates, never past the field's edge, the
## moat or a shrine (WarPush.safe_distance).

const Petals := preload("res://combat/chatur_ult/_blood_petals.gd")

## Seconds after the release: the caster is moved, the lock ends, the blade is sheathed.
const LAND := 3.36
const FREE := 4.1
const SHEATHE := 4.45
## The light goes down before the last cut, in so many seconds.
const DIM := 0.4
const LEASE_MS := 250
## How far past the last foe it stands again, and the farthest from where it left.
const BEHIND := 1.8
const FARTHEST := 15.0
const TURNS := [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6]
## The clip it stands in, and how far along it is held: the blade drawn out wide.
const CLIP := "1H_Melee_Attack_Slice_Horizontal"
const DRAWN := 0.62

var _storm: Node3D
## The lights round it (GodRangedKit roots).
var _lights: Array[GodRangedKit] = []
var _hid := false
var _landed := false
var _posed := false
var _sheathed := false
var _yaw := 0.0
var _spot := Vector3.ZERO


static func warm(slicer: SceneTree = null) -> void:
	await Petals.warm(slicer)


## Whether the caster is petals now.
func dissolved() -> bool:
	return _hid


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	super(who, data, aim, target, hero_side, mult)
	if not shown:
		# Too many shown at once, or the low quality: the petals alone, one draw.
		_storm = Petals.open(_field as Node3D, who, _middle(_foes), _spread(_foes), Petals.BARE)
	_yaw = atan2(Kit.facing(who).x, Kit.facing(who).z)
	_figure_away()


func stage_open() -> void:
	_shade_screen()
	_storm = Petals.open(_field as Node3D, caster, _middle(_foes), _spread(_foes), Petals.RICH if own and not K.lean() else Petals.LEAN)
	if is_instance_valid(_storm):
		# Dusk under the storm: the ground alone goes dark, and only there.
		var g := root(_storm.middle(), LAND + 1.0, "Dusk")
		if g:
			_lights.append(g)
			g.add(K.mesh("quad"), K.VEIL, {"c_core": Color("26060e"), "c_mid": Color("1c040b"), "c_edge": Color("0c0205"), "mode": 0, "p1": 1.2, "gain": 0.75}, Vector3.UP * 0.035,
				Vector3.ONE * _storm.spread * 1.75, K.FLAT, 0.0, LAND + 0.9, {"grow": 0.9, "from": 0.2, "fin": 0.4, "fout": 0.6, "priority": -3})
		# An ember at the flower's heart, brightest as its edges turn.
		var f := root(_storm.heart(), Petals.FALL + 0.3, "Ember") if own else null
		if f:
			_lights.append(f)
			f.add(K.mesh("quad"), K.GLOW, {"c_core": c_main.lightened(0.35), "c_mid": c_main, "c_edge": c_shade.lerp(c_main, 0.4), "mode": 0, "billboard": true, "p1": 1.3, "gain": 0.6}, Vector3.ZERO, Vector3.ONE * 2.6, Vector3.ZERO, Petals.BLOOM + 0.2, Petals.FALL - 0.1 - Petals.BLOOM,
				{"scale_curve": [0.0, 0.2, 0.5, 0.8, 0.6, 1.2, 0.77, 0.2], "fin": 0.15, "fout": 0.15})
	Kit.sound(own, caster.global_position, &"shadow_vanish", -4.0)
	Kit.sound(own, caster.global_position, &"wind", -3.0)


func stage_beat(index: int, live: Array[Node3D]) -> void:
	if not is_instance_valid(_storm):
		return
	if index < _beats.size() - 1:
		_storm.slash(live, index)
		Kit.sound(own, mid, &"blade_swish", -5.0)
		return
	_storm.finale(live, _across())
	_lift_screen()
	Kit.sound(own, mid, &"blade_throw", -1.0)
	var cam := SkillFeel._camera(caster) if own else null
	if cam:
		cam.feel_shake(_across(), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.45, 0.06)


## The way the last cut runs: from side to side of the picture, along the assassin's own way
## when that lies nearly so.
func _across() -> Vector3:
	var side := Vector3.UP.cross(cam_dir).normalized()
	var way := Vector3(sin(_yaw), 0, cos(_yaw))
	return (side if absf(way.dot(side)) < 0.8 else way * signf(way.dot(side)))


func linger() -> float:
	return SHEATHE + 0.1 - ChaturSkillData.ends_at(cls)


func _process(delta: float) -> void:
	super(delta)
	if gone:
		return
	if is_instance_valid(_storm) and clock < LAND:
		_storm.follow(_middle(live_foes()), delta)
	if clock < Petals.WHOLE:
		_untouchable()
	if clock < FREE:
		_hold()
	if clock >= LAND and not _landed:
		_land()
	elif _landed and _hid and cosmetic:
		_come_in(delta)
	if clock >= Petals.WHOLE and _hid:
		_figure_back()
	if _posed and not _sheathed:
		_turn()
		if clock >= SHEATHE:
			_sheathe()


func _end() -> void:
	_let_go()
	super()


func _exit_tree() -> void:
	_let_go()
	super()


## Everything this node holds, back as it was; what the storm still had to do is dropped.
func _let_go() -> void:
	_figure_back()
	_sheathe()
	if finished:
		return
	if is_instance_valid(_storm):
		_storm.stop()
	for g in _lights:
		if is_instance_valid(g) and g._closing < 0.0:
			g._closing = g.age
	var layer: Variant = _tint.get_ref() if _tint else null
	if is_instance_valid(layer):
		(layer as Node).queue_free()


# ---------------------------------------------------------------------------
# The figure
# ---------------------------------------------------------------------------

func _figure_away() -> void:
	if is_instance_valid(caster) and caster.visible:
		_hid = true
		caster.visible = false


func _figure_back() -> void:
	if not _hid:
		return
	_hid = false
	if caster == null or not is_instance_valid(caster):
		return
	# A field player that left the map meanwhile stays away.
	if not (caster is FieldPlayer and (caster as FieldPlayer)._away):
		caster.visible = true


## No attack hurts the petals (Hero / Companion.take_damage, Rival.untouchable).
func _untouchable() -> void:
	if caster is Hero:
		var hero := caster as Hero
		hero._invulnerable_until = maxi(hero._invulnerable_until, Time.get_ticks_msec() + LEASE_MS)
	elif caster is Companion:
		var ally := caster as Companion
		ally._invulnerable_until = maxi(ally._invulnerable_until, Time.get_ticks_msec() + LEASE_MS)
	elif caster is Rival:
		(caster as Rival).untouchable_until = GameClock.msec() + LEASE_MS


## It neither walks nor fights until the last cut is done.
func _hold() -> void:
	if caster is Hero:
		var hero := caster as Hero
		hero._cast_until = maxi(hero._cast_until, Time.get_ticks_msec() + LEASE_MS)
	elif caster is Companion:
		var ally := caster as Companion
		ally._cast_until = maxi(ally._cast_until, Time.get_ticks_msec() + LEASE_MS)
	elif caster is Rival:
		var rival := caster as Rival
		rival._cast_until = maxi(rival._cast_until, GameClock.msec() + LEASE_MS)


# ---------------------------------------------------------------------------
# Where it stands again
# ---------------------------------------------------------------------------

func _land() -> void:
	_landed = true
	if cosmetic:
		_spot = caster.global_position
		_come_in(1.0)
		_pose()
		return
	var live := live_foes()
	var from := caster.global_position
	if not live.is_empty():
		var way := Kit.flat(_middle(live) - from)
		way = way.normalized() if way.length() > 0.8 else -cam_dir
		var spot := _exit(from, way, live)
		caster.global_position = spot
		if caster is CharacterBody3D:
			(caster as CharacterBody3D).velocity = Vector3.ZERO
		if caster is Hero:
			# Auto play keeps its circle: this was no walk to a new place.
			(caster as Hero)._auto_last_pos = spot
		if Kit.flat(spot - from).length() > 0.8:
			way = Kit.flat(spot - from).normalized()
		_yaw = atan2(way.x, way.z)
	if is_instance_valid(_storm):
		_storm.land(caster.global_position, _yaw)
	_dim()
	_pose()


## Another real player stands where their own game put them: that word comes a little after
## the moment itself, and the petals go on to it.
func _come_in(delta: float) -> void:
	_spot = _spot.lerp(caster.global_position, 1.0 - exp(-20.0 * delta))
	_yaw = (caster as RemotePlayer)._facing
	if is_instance_valid(_storm):
		_storm.land(_spot, _yaw)


## The breath before the cut: the picture darkens a little more, until _lift_screen.
func _dim() -> void:
	var layer := _tint.get_ref() as CanvasLayer if _tint else null
	var tint := layer.get_node_or_null("Tint") as ColorRect if is_instance_valid(layer) else null
	if tint:
		layer.create_tween().tween_property(tint, "color", Color(0.62, 0.5, 0.54), DIM)


## Behind the foes, seen from where it left: the first way that is open all along, or the
## one that is open farthest; where it was, when none is.
func _exit(from: Vector3, way: Vector3, live: Array[Node3D]) -> Vector3:
	var best := from
	for turn: float in TURNS:
		var dir := way.rotated(Vector3.UP, turn)
		var far := 0.0
		for foe in live:
			far = maxf(far, Kit.flat(foe.global_position - from).dot(dir) + Kit.body(foe))
		far = clampf(far + BEHIND, 2.0, FARTHEST)
		var spot := _walk(from, dir, far)
		if Kit.flat(spot - from).length() > Kit.flat(best - from).length() + 0.5:
			best = spot
		if Kit.flat(spot - from).length() >= far - 0.6:
			return spot
	return best


## As far along [param dir] as the caster's own body could go: the world's walls and gates
## stop it, the wars' forbidden ground (moat, shrines) and the field's edge too.
func _walk(from: Vector3, dir: Vector3, metres: float) -> Vector3:
	var body := caster as PhysicsBody3D
	if body == null:
		return from
	var war := WarPush.context(caster, caster)
	if war != WarPush.NONE:
		metres = WarPush.safe_distance(war, from, dir, metres)
	var hit := KinematicCollision3D.new()
	var spot := from + dir * metres
	if body.test_move(Transform3D(body.global_basis, from + Vector3.UP * 0.25), dir * metres, hit):
		spot = from + dir * maxf(hit.get_travel().length() - 0.3, 0.0)
	var hero: Variant = caster if caster is Hero else caster.get("hero")
	if hero is Hero and is_instance_valid(hero):
		caster.global_position = spot
		(hero as Hero).keep_inside(caster, 0.0 if caster is Hero else Hero.EDGE_SLACK)
		spot = caster.global_position
		caster.global_position = from
	return spot


## Its back to the foes, the blade drawn out wide, still.
func _pose() -> void:
	_posed = true
	_turn()
	var visual := Petals.visual_of(caster)
	if not is_instance_valid(visual) or visual.anim == null or not visual.anim.has_animation(CLIP) or _riding():
		return
	visual.action(CLIP, 1.0, 0.0)
	visual.anim.seek(visual.anim.get_animation(CLIP).length * DRAWN, true)
	visual.anim.speed_scale = 0.0
	visual.busy_until = Time.get_ticks_msec() + int((SHEATHE - LAND) * 1000.0) + 300


func _riding() -> bool:
	var mount: Variant = caster.get("mount")
	return mount is Node3D and is_instance_valid(mount)


func _turn() -> void:
	if caster is Hero:
		(caster as Hero).set_facing(_yaw)
		if is_instance_valid((caster as Hero).visual):
			(caster as Hero).visual.rotation.y = _yaw
	elif caster is Companion:
		Kit.face(caster, Vector3(sin(_yaw), 0, cos(_yaw)))
	elif caster is Rival:
		(caster as Rival)._yaw = _yaw
		if is_instance_valid((caster as Rival).visual):
			(caster as Rival).visual.rotation.y = _yaw


## The blade back in its sheath: the figure moves again.
func _sheathe() -> void:
	if not _posed or _sheathed:
		return
	_sheathed = true
	if caster == null or not is_instance_valid(caster):
		return
	var visual := Petals.visual_of(caster)
	if is_instance_valid(visual) and visual.current == CLIP and visual.anim and is_zero_approx(visual.anim.speed_scale):
		visual.release()
	if finished and clock >= SHEATHE and shown:
		Kit.sound(own, caster.global_position, &"switch", -4.0)


# ---------------------------------------------------------------------------
# The foes
# ---------------------------------------------------------------------------

func _middle(foes: Array[Node3D]) -> Vector3:
	var at := caster.global_position
	if foes.is_empty():
		return at if clock <= 0.0 or not is_instance_valid(_storm) else _storm.middle()
	var sum := Vector3.ZERO
	for foe in foes:
		sum += Kit.flat(foe.global_position) / float(foes.size())
	return Vector3(sum.x, at.y, sum.z)


func _spread(foes: Array[Node3D]) -> float:
	var middle := _middle(foes)
	var out := 0.0
	for foe in foes:
		out = maxf(out, Kit.flat(foe.global_position - middle).length())
	return out
