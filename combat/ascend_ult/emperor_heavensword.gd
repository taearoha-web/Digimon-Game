extends "res://combat/ascend_ult/_warrior_lancer_kit.gd"
## ดาบเหินฟ้า (emperor_heavensword): the Warrior's ★500 Ascension ultimate (AscendUlt).
##
## At the release the warrior cuts upward through a gale: every foe within RADIUS m is
## thrown into the air (its body rises FOE_HEIGHT m) and hangs there, unable to act
## (held as a stun) until the slam, AIR seconds later. The warrior leaps up after them and
## flashes from one to the next for AIR_SLASHES slashes (each cuts every foe in the air),
## turns over and drives down at the centre: the slam hammers them all back into the
## ground under a shockwave (the skill's stun and armour break land with it).
## A foe too heavy to throw (a real boss, a castle gate; a guild fighter under its spawn
## guard is not thrown either) stays on the ground: it takes the
## same blows and a short stun (Mob.apply_stun, shortened on a boss) at the launch.
##
## Damage: the whole multiplier, spread over a foe's blows: the launch LAUNCH_SHARE, each
## aerial slash AIR_SHARE, the slam SLAM_SHARE (1.0 in all for a foe caught at the launch);
## a foe that walks in later takes the slam only. The hero's blows go through Hero._deal,
## an AI's through Rival._hit; an AI's ultimate throws AI fighters and monsters into the
## air, never a real player (players are never held: they take the blows only).
##
## What one sees (cosmetic only; the dragon in _sky_dragon.gd, the ground in _quake_kit.gd):
## the cut lets a golden spirit dragon out of the ground, spires of burning rock with it;
## it circles the fight, wide, while the blade's ring turns round the warrior; it shoots up
## out of sight and comes down head first with the slam, into a blast of golden dust, and a
## crown of dark crystal stands round the crater for a moment. One big thing at a time: the
## ground cools to dark rock while the dragon circles, and nothing else is drawn over it.
##
## Lifetime: a child of the caster's field; the caster falling, leaving, entering a safe
## zone or ending its duel stops it at once (no blow after that) and every body it lifted
## is set back on the ground. Only the bodies' visuals rise (as SkillFeel's throw does):
## positions, collisions and targeting stay on the ground.

const SkyDragon := preload("res://combat/ascend_ult/_sky_dragon.gd")
const Quake := preload("res://combat/ascend_ult/_quake_kit.gd")
const ID := "emperor_heavensword"
const RADIUS := 10.0
## The clock, seconds after the release.
const LEAP := Vector2(0.08, 0.42)
const SLASHES := [0.52, 0.7, 0.88, 1.06]
const DIVE := Vector2(1.26, 1.5)
const SLAM := 1.5
const END := 2.05
## The shares of the whole multiplier: 0.2 + 4 x 0.1 + 0.4 = 1.0.
const LAUNCH_SHARE := 0.2
const AIR_SHARE := 0.1
const SLAM_SHARE := 0.4
const AIR_SLASHES := 4
## How long a thrown foe hangs (its stun): from the launch to the slam.
const AIR := SLAM
## A heavy foe's stun at the launch (Mob.apply_stun keeps 40% of it on a boss: 0.6 s).
const HEAVY_STUN := 1.5
const FOE_HEIGHT := 3.6
const HERO_HEIGHT := 4.3
const RISE := 0.34

## The set pieces' lives (seconds): the spires and cracks cool to dark rock and stand until
## the slam; then the spires sink in SPIRES_SINK and their ground heals in SPIRES_LEAVE,
## under the crater that opens over it. The crater outlives the cast (it goes at once with a
## caster that falls before END). The ground never costs more than six draws at a time.
const SPIRES := 2.4
const SPIRES_SINK := 0.16
const SPIRES_LEAVE := 0.5
const BLAST := 1.1
const CRATER := 2.3
## The foes whose cuts are drawn on each aerial slash (each is still struck).
const CUTS := 3

const MAX_AI_SHOWN := 2
const AI_SHOWN := &"heavensword_ai_shown"

## Each foe caught at the launch: {ref, lifted, phase, jolt}.
var caught: Array = []
var center := Vector3.ZERO
var yaw := 0.0
var _slash := 0
var _slammed := false
var _lifted_self := false
var _air_off := Vector3.ZERO
var _air_face := 0.0
var _dragon: Node3D
var _ring: Node3D
var _spires: Node3D
var _sinking := false
var _after: Array[Node] = []

var gone: bool:
	get:
		return done


## The hero's cast stays locked until the warrior has landed.
static func lead(_skill: Dictionary) -> float:
	return END - 0.1


func begin_hero(hero: Hero, p_skill: Dictionary, _aim: Vector3, _target: Mob) -> void:
	_setup_hero(hero, p_skill)
	_begin()


func begin_ally(ally: Companion, p_skill: Dictionary, _aim: Vector3, _target: Mob) -> void:
	_setup_ally(ally, p_skill)
	shown = shown and get_tree().get_nodes_in_group(AI_SHOWN).size() < MAX_AI_SHOWN
	_begin()


func begin_rival(rival: Rival, p_skill: Dictionary, _aim: Vector3, _target: Node3D) -> void:
	_setup_rival(rival, p_skill)
	_begin()


func _begin() -> void:
	if not _caller_ok():
		queue_free()
		return
	if shown and not own:
		add_to_group(AI_SHOWN)
	center = Vector3(caster.global_position.x, caster.global_position.y, caster.global_position.z)
	global_position = center
	yaw = _caster_yaw()
	_air_face = yaw
	var visual := _body_visual()
	var riding := (caster is Hero and (caster as Hero).is_riding()) or (caster is Companion and (caster as Companion).is_riding())
	if visual != null and not riding:
		_lifted_self = true
		caster.set_meta("star_airborne", true)
	_launch()


func _process(delta: float) -> void:
	if done:
		return
	if not _caller_ok():
		for node in _after:
			if is_instance_valid(node):
				node.queue_free()
		_stop()
		return
	clock += delta
	_fly_foes()
	_fly_self(delta)
	if is_instance_valid(_dragon):
		_dragon.fly(clock)
	if is_instance_valid(_ring) and _body_visual() != null:
		_ring.position = _body_visual().position + Vector3.UP * 1.1
	while _slash < SLASHES.size() and clock >= float(SLASHES[_slash]):
		_aerial(_slash)
		_slash += 1
	if not _slammed and clock >= SLAM:
		_slam()
	if _sinking and clock >= SLAM + SPIRES_SINK:
		_sinking = false
		_show_piece(_spires, "rock", false)
		_show_piece(_after[1], "smoke", true)
	if clock >= END:
		_stop()


func _stop() -> void:
	done = true
	_settle_all()
	queue_free()


func _exit_tree() -> void:
	done = true
	_settle_all()


# ---------------------------------------------------------------------------
# The three moves
# ---------------------------------------------------------------------------

## The rising slash: everything round the warrior goes up.
func _launch() -> void:
	var foes := _foes(center, RADIUS)
	_with_room(func():
		if shown:
			_dragon = SkyDragon.call_up(self, SkyDragon.view_yaw(self), own)
			_spires = Quake.eruption(self, RADIUS, SPIRES, randi() % 100)
			_ring = Quake.slash_ring(self, 3.3, 1.2, 0.4)
		else:
			VfxKit.impact_ring(_field, center + Vector3.UP * 0.08, color, RADIUS, 0.55, light, shade)
		VfxKit.flash(_field, center + Vector3.UP * 1.4 + _forward(yaw) * 0.6, light, 3.0, 0.25)
		for foe: Node3D in foes.slice(0, 6):
			VfxKit.sparks(_field, foe.global_position + Vector3.UP * 0.3, light, 8, 4.5, 0.45)
	)
	_sound(SkillSound.star_beat(0), -3.0)
	_sound(&"skill_wind", -6.0)
	_beat(center, RADIUS, 0, 2 + AIR_SLASHES)
	for foe: Node3D in foes:
		# A guild fighter fresh from its base (spawn guard) shrugs it off as it shrugs off stuns.
		var guarded := foe.has_method("under_guard") and bool(foe.call("under_guard"))
		var lifted := not heavy(foe) and not guarded and foe is Mob and is_instance_valid((foe as Mob).visual)
		caught.append({"ref": weakref(foe), "lifted": lifted, "phase": randf() * TAU, "jolt": 0.0, "spin": randf_range(-1.0, 1.0)})
		if lifted:
			var mob := foe as Mob
			mob._stun = maxf(mob._stun, AIR + 0.05)
			mob._winding = false
			_unfeel(mob)
		elif foe is Mob and foe.has_method("apply_stun"):
			(foe as Mob).apply_stun(HEAVY_STUN)
		_strike(foe, LAUNCH_SHARE, false)
		_unfeel(foe)
	_beat_done()
	_act(["Jump_Full_Short", "Jump_Full_Long", "Jump_Start"], 1.4)


## One aerial slash: the warrior flashes to the next foe, every foe in the air is cut.
func _aerial(k: int) -> void:
	var live := _live()
	var spot := center + Vector3.UP * HERO_HEIGHT
	if not live.is_empty():
		var aim: Node3D = live[k % live.size()]
		var to := _flat(aim.global_position - center)
		var reach := maxf(0.0, to.length() - _body(aim) - 1.1)
		_air_off = to.normalized() * reach if to.length() > 0.01 else Vector3.ZERO
		spot = center + _air_off + Vector3.UP * HERO_HEIGHT
		if to.length() > 0.01:
			_air_face = atan2(to.x, to.z)
	_with_room(func():
		VfxKit.flash(_field, spot + Vector3.UP * 0.8, light, 1.6, 0.16)
		# The ring round the warrior is the blade; a cut only sparks where it lands.
		for i in mini(live.size(), CUTS):
			VfxKit.impact(_field, _air_point(live[(k + i) % live.size()]), color, 0.9)
	)
	if k == AIR_SLASHES - 1:
		_dive_mark()
	_sound(SkillSound.star_beat(k + 1), -7.0)
	_beat(spot, 3.0, k + 1, 2 + AIR_SLASHES)
	for foe: Node3D in live:
		if _strike(foe, AIR_SHARE, false):
			_jolt(foe)
		_unfeel(foe)
	_beat_done()
	_act(["1H_Melee_Attack_Slice_Diagonal", "1H_Melee_Attack_Slice_Horizontal", "2H_Melee_Attack_Spin", "1H_Melee_Attack_Chop"].slice(k % 4) + ["1H_Melee_Attack_Chop"], 1.8)


## The slam: down at the centre, every foe driven into the ground.
func _slam() -> void:
	_slammed = true
	var foes := _live()
	for foe: Node3D in _foes(center, RADIUS):
		if not foes.has(foe):
			foes.append(foe)
	_settle_all()
	_with_room(func():
		if shown:
			_after = [Quake.blast(_crater(), RADIUS, BLAST, randi() % 100), Quake.crater(_crater(), RADIUS, CRATER, randi() % 100)]
			_sink_spires()
		else:
			VfxKit.slam(_field, center, color, RADIUS)
		for foe: Node3D in foes.slice(0, 6):
			VfxKit.impact(_field, _hit_point(foe), color, 1.2)
	)
	_sound(SkillSound.landing(skill), -3.0)
	_sound(SkillSound.star_beat(0), -4.0)
	_beat(center, RADIUS, 1 + AIR_SLASHES, 2 + AIR_SLASHES)
	for foe: Node3D in foes:
		_strike(foe, SLAM_SHARE, true)
	_beat_done()
	_act(["Martial_GroundSlam", "1H_Melee_Attack_Chop"], 1.6)


## Where the warrior will come down: one flat ring of light on the ground, closing on the
## centre as he falls.
func _dive_mark() -> void:
	if not VfxBudget.can_decorate():
		return
	var time := DIVE.y - SLASHES[AIR_SLASHES - 1]
	var mat := VfxKit._glow(light, 0.0, false)
	var ring := VfxKit._instance(_field, MeshKit.torus(), mat, center + Vector3.UP * 0.12)
	VfxBudget.track_decoration(ring)
	ring.scale = Vector3(RADIUS * 0.45, RADIUS * 0.05, RADIUS * 0.45)
	var tween := ring.create_tween().set_parallel(true)
	tween.tween_property(mat, "albedo_color:a", 0.9, 0.08)
	tween.tween_property(ring, "scale", Vector3(RADIUS * 0.12, RADIUS * 0.05, RADIUS * 0.12), time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(ring.queue_free)


## The spires go down as the slam lands: their last dust at once, the stone in a moment,
## the scorched ground last; the crater's smoke rises when the stone has gone.
func _sink_spires() -> void:
	if not is_instance_valid(_spires):
		return
	_spires.leave_now(SPIRES_LEAVE)
	_show_piece(_spires, "dust", false)
	var rock := _spires.get_node_or_null(^"rock") as MeshInstance3D
	if rock:
		var mat := rock.material_override as ShaderMaterial
		mat.set_shader_parameter("life", _spires.age + SPIRES_SINK)
		mat.set_shader_parameter("leave", SPIRES_SINK)
	_show_piece(_after[1], "smoke", false)
	_sinking = true


## One mesh of a burst, shown or not (a piece the budget left out is not there).
func _show_piece(burst: Variant, piece: String, on: bool) -> void:
	if not is_instance_valid(burst):
		return
	var node := (burst as Node).get_node_or_null(piece) as Node3D
	if node:
		node.visible = on


## Where the blast and the crater stand: on the field, at the centre, so they may outlive
## the cast. It frees itself after them.
func _crater() -> Node3D:
	var spot := Node3D.new()
	spot.name = "HeavenswordCrater"
	_field.add_child(spot)
	spot.global_position = center
	spot.child_exiting_tree.connect(func(_child: Node): spot.queue_free(), CONNECT_ONE_SHOT)
	return spot


## The sculptures, ahead of the first cast (AscendUlt.warm_class).
static func warm() -> void:
	SkyDragon.warm()
	Quake.warm()


# ---------------------------------------------------------------------------
# Bodies in the air
# ---------------------------------------------------------------------------

## The caught foes still standing (in the air or, heavy, on the ground).
func _live() -> Array:
	var out: Array = []
	for entry: Dictionary in caught:
		var foe := (entry.ref as WeakRef).get_ref() as Node3D
		if _valid(foe):
			out.append(foe)
	return out


func _entry(foe: Node3D) -> Dictionary:
	for entry: Dictionary in caught:
		if (entry.ref as WeakRef).get_ref() == foe:
			return entry
	return {}


func _jolt(foe: Node3D) -> void:
	var entry := _entry(foe)
	if not entry.is_empty():
		entry.jolt = 0.55


## Where a foe's body is now (lifted with its visual).
func _air_point(foe: Node3D) -> Vector3:
	var at := _hit_point(foe)
	var entry := _entry(foe)
	if not entry.is_empty() and bool(entry.lifted) and foe is Mob:
		at.y += (foe as Mob).visual.position.y
	return at


## The thrown bodies' flight: up, hanging (bobbing, knocked higher by each cut), down at the slam.
func _fly_foes() -> void:
	var delta := get_process_delta_time()
	for entry: Dictionary in caught:
		if not bool(entry.lifted):
			continue
		var mob := (entry.ref as WeakRef).get_ref() as Mob
		if mob == null or not is_instance_valid(mob) or not is_instance_valid(mob.visual):
			continue
		if mob.is_dead():
			_ground(mob)
			entry.lifted = false
			continue
		_unfeel(mob)
		entry.jolt = maxf(0.0, float(entry.jolt) - delta * 2.4)
		var up := smoothstep(0.0, RISE, clock) * (1.0 - pow(clampf((clock - DIVE.x) / (SLAM - DIVE.x), 0.0, 1.0), 2.0))
		var bob := sin(clock * 5.0 + float(entry.phase)) * 0.12 * up
		mob.visual.position.y = FOE_HEIGHT * up + bob + float(entry.jolt) * up
		mob.visual.rotation.x = -0.9 * up * (0.6 + 0.4 * sin(clock * 3.0 + float(entry.phase)))
		mob.visual.rotation.z = float(entry.spin) * 0.35 * up


## The warrior's own leap: up after them, across to each foe, over and down to the centre.
func _fly_self(delta: float) -> void:
	if not _lifted_self:
		return
	var visual := _body_visual()
	if visual == null:
		return
	var up := 0.0
	if clock < LEAP.y:
		up = smoothstep(LEAP.x, LEAP.y, clock)
	elif clock < DIVE.x:
		up = 1.0 + sin((clock - LEAP.y) * 6.0) * 0.03
	elif clock < SLAM:
		var p := (clock - DIVE.x) / (SLAM - DIVE.x)
		up = (1.0 + 0.22 * sin(p * PI)) * (1.0 - p * p * p)
	var off := _air_off if clock < DIVE.x else Vector3.ZERO
	var cur := Vector3(visual.position.x, 0.0, visual.position.z)
	cur = cur.lerp(off, 1.0 - exp(-(26.0 if clock < DIVE.x else 18.0) * delta))
	visual.position = Vector3(cur.x, HERO_HEIGHT * up, cur.z)
	if caster is Hero or caster is Companion:
		visual.rotation.y = lerp_angle(visual.rotation.y, _air_face if clock < DIVE.x else yaw, 1.0 - exp(-20.0 * delta))
	var flip := clampf((clock - DIVE.x) / (SLAM - DIVE.x - 0.04), 0.0, 1.0) if clock < SLAM else 0.0
	visual.rotation.x = -TAU * smoothstep(0.0, 1.0, flip) if clock < SLAM else 0.0
	if clock >= SLAM:
		_land_self()


func _land_self() -> void:
	if not _lifted_self:
		return
	_lifted_self = false
	var visual := _body_visual()
	if is_instance_valid(caster):
		caster.remove_meta("star_airborne")
	if visual != null:
		visual.position = Vector3.ZERO
		visual.rotation.x = 0.0
		if caster is Hero or caster is Companion:
			visual.rotation.y = _caster_yaw()


## SkillFeel's own throw of a struck body would fight this flight: it is let go.
func _unfeel(foe: Node3D) -> void:
	if not (foe is Mob) or not is_instance_valid((foe as Mob).visual):
		return
	var entry := _entry(foe)
	if entry.is_empty() or not bool(entry.lifted):
		return
	var visual := (foe as Mob).visual
	for key in [&"feel_arc", &"feel_tilt"]:
		if visual.has_meta(key):
			var tw: Variant = visual.get_meta(key)
			if tw is Tween and (tw as Tween).is_valid():
				(tw as Tween).kill()
			visual.remove_meta(key)


func _ground(mob: Mob) -> void:
	if is_instance_valid(mob) and is_instance_valid(mob.visual):
		mob.visual.position.y = 0.0
		mob.visual.rotation.x = 0.0
		mob.visual.rotation.z = 0.0


## Every body back on the ground (the slam, or the cast cut short).
func _settle_all() -> void:
	for entry: Dictionary in caught:
		if bool(entry.lifted):
			var mob := (entry.ref as WeakRef).get_ref() as Mob
			_ground(mob)
			entry.lifted = false
	_land_self()
