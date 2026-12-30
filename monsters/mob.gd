class_name Mob
extends CharacterBody3D
## A monster on a hunting field. It wanders near its spawn point, fights back
## when hurt (aggressive ones attack on sight), chases the hero, telegraphs its
## hits with a red flash, and bosses add a ground slam. Death drops loot via
## the field (signal [signal died]).

signal died(mob: Mob)
## A boss crossed a health threshold: phase 1 (70%) and 2 (40%, enraged).
signal phase_changed(mob: Mob, phase: int)

const IceHold := preload("res://combat/ice_hold.gd")
const NOTICE_RADIUS := 9.0
const LEASH := 34.0
const WINDUP := 0.5
const PACK_RADIUS := 6.0
const SLAM_INTERVAL := 8.0
const BARRAGE_METEORS := 4
## Marks (the Bard's discords and laments, the Assassin's Death Mark, star skills):
## [fraction, secs] that crack the armour (shred: DEF down) or sap the strength
## (weaken: ATK down). One of each per monster, the stronger wins; bosses shake a
## weaken off in 40% of the time, players (rivals, guild fighters, the hero in the
## arena) feel half of a mark for 40% of the time.
const MARKS := ["shred", "weaken"]
const SHRED_CAP := 0.35
const WEAKEN_CAP := 0.30
const BOSS_WEAKEN_TIME := 0.4
const PLAYER_MARK := 0.5
const PLAYER_MARK_TIME := 0.4
## Word, colour and height over the head shown when a mark lands or grows.
const MARK_WORDS := {"shred": ["เกราะแตก!", Color("ff7ad9"), 0.55], "weaken": ["อ่อนแรง!", Color("9fb4ff"), 0.85]}
## Name tag tints while marked: cracked, sapped, both.
const MARK_TINTS := [Color("ffb0e6"), Color("b8c8ff"), Color("d8b0ff")]
## Mark words across every monster in one physics frame (a whole pack is hit at once).
const MARK_WORDS_PER_FRAME := 3
## The top part of the screen the HUD's top bar covers (a fraction of its height).
const TOP_BAND := 0.16
static var _word_frame := -1
static var _words := 0

var monster_id: StringName = &"pink_slime"
var template: Dictionary = {}
var level := 1
var stats: Dictionary = {}
var hp := 1
var max_hp := 1
var home := Vector3.ZERO
var hero: Node3D
var hostile := false
var _victim: Node3D
var _victim_timer := 0.0
## Threat (ความแค้น): the damage each attacker has dealt this monster, fading by half
## every THREAT_HALF_LIFE seconds. A field monster always goes for whoever hits it
## hardest (_pick_victim); the Defender's taunt still pulls it away for its seconds.
const THREAT_HALF_LIFE := 6.0
## How far beyond its leash a hitter can stand and still be chased for it.
const THREAT_REACH := 12.0
## instance id -> {"ref": WeakRef, "amount": float, "at": seconds}
var _threat: Dictionary = {}
var _taunt_chain: TauntChain
var is_boss := false
var visual: MonsterVisual

var _label: Label3D
var _bar: FieldHpBar
var _ring: MeshInstance3D
var _alert: Label3D
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 18.0))
var _goal := Vector3.ZERO
## Seconds left to reach _goal (or home, _returning): a good half more than the walk takes.
var _goal_left := 0.0
var _pause := 0.0
var _speed := 2.0
var _dead := false
var _winding := false
## The first moments of a monster: it grows out of nothing.
var _pop: Tween
var _attack_timer := 1.0
var _slam_timer := SLAM_INTERVAL * 0.6
var _stun := 0.0
var _slow := 0.0

var _root_until := 0
## The gather-and-spring of a plain swing (_begin_attack).
var _squash: Tween
var _shred_time := 0.0
var _unshredded_def := 0.0
var _shred := 0.0
var _weaken := 0.0
var _weaken_time := 0.0
var _unweakened_atk := 0.0
## When each mark last showed its word (msec), and the tag's own colour while tinted.
var _word_at := {}
var _label_color: Variant = null
var _burn_dps := 0.0
var _burn_time := 0.0
## Damage taken from the hero's side and from world players (FieldPlayer): EXP and loot go
## to the hero by its share, like kill credit between real players.
var party_damage := 0
var others_damage := 0
## A boss's damage from world players by name (who brought a field boss down, BossWorld).
var world_dealt := {}
## Who set the burn now ticking (its damage is credited like a hit).
var burn_source: Node
var _burn_tick := 0.0
var _anim_lock := 0
var _bar_until := 0.0
var _returning := false
var _yaw := 0.0
var phase := 0
var _atk_scale := 1.0
var _base_speed := 2.0
var _barrage_timer := 9.0
var _boss_moves := 0
## Seconds its roar still holds it where it stands.
var _roaring := 0.0
var _dormant := false


func setup(id: StringName, p_level: int, p_home: Vector3, p_hero: Node3D) -> void:
	monster_id = id
	level = p_level
	home = p_home
	hero = p_hero
	template = MonsterData.get_monster(id)
	stats = MonsterData.stats_for(id, p_level)
	hp = int(stats.hp)
	max_hp = hp
	is_boss = bool(template.get("boss", false))
	_speed = float(template.speed)
	_base_speed = _speed


func _ready() -> void:
	add_to_group("mobs")
	collision_layer = 1 << 2
	collision_mask = 1 << 0
	floor_snap_length = 0.5
	var radius := float(template.girth) * 0.7 if template.has("girth") else clampf(float(template.height) * 0.3, 0.35, 1.2)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = radius
	capsule.height = maxf(radius * 2.0, float(template.height) * 0.8)
	shape.shape = capsule
	shape.position = Vector3(0, capsule.height * 0.5, 0)
	add_child(shape)

	visual = _make_visual()
	if StarMonsters.has(monster_id): StarMonsterArt.attach(visual, template)
	elif DrownedAbyssData.has_monster(monster_id): DeepMonsterArt.attach(visual, template)
	elif SkyIsleData.has_monster(monster_id): DragonMonsterArt.attach(visual, template)
	elif HeavenMonsters.has_monster(monster_id): DeepMonsterArt.attach(visual, template)
	var top := visual.height
	if not GameSettings.world_shadows():
		MeshKit.blob_shadow(self, float(template.girth) if template.has("girth") else clampf(float(template.height) * 0.55, 0.5, 1.6))

	_label = Label3D.new()
	_label.text = "Lv.%d %s" % [level, template.name]
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.pixel_size = 0.0046 * BattleVfx.text_scale
	_label.font_size = 44
	_label.outline_size = 12
	_label.modulate = Color(1.0, 0.82, 0.35) if is_boss else Color(1, 0.95, 0.85)
	_label.visibility_range_end = 26.0 if is_boss else 9.0
	_label.position = Vector3(0, top + 0.55, 0)
	add_child(_label)
	_bar = FieldHpBar.new()
	_bar.position = Vector3(0, top + 0.28, 0)
	_bar.scale = Vector3.ONE * (1.6 if is_boss else 1.0)
	_bar.visible = false
	add_child(_bar)
	_alert = Label3D.new()
	_alert.text = "!"
	_alert.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_alert.pixel_size = 0.01
	_alert.font_size = 64
	_alert.outline_size = 16
	_alert.modulate = Color(1.0, 0.3, 0.25)
	_alert.position = Vector3(0, top + 1.1, 0)
	_alert.visible = false
	add_child(_alert)
	_pick_goal()
	if rooted():
		# Its name and health are the raid panel's (FoxRaidPanel): 15 m up nobody would see them.
		_label.visible = false
		_bar.scale = Vector3.ONE * 0.001
		return
	visual.scale = Vector3.ONE * 0.01
	_pop = create_tween()
	_pop.tween_property(visual, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The model of this monster (ranked-duel rivals override it with a hero model).
func _make_visual() -> MonsterVisual:
	# The isle's eastern dragons ("celestial") are drawn by CelestialDragon, the rest by their rigs.
	var v := CelestialDragonVisual.make(self, template)
	v.add_to_group("anim_lod")
	return v


## Stop distant idle monsters while keeping fights, returning enemies and bosses awake.
## How far from home a hostile monster chases (guild-war fighters never give up).
func _leash() -> float:
	return 200.0 if rooted() else LEASH


func set_dormant(on: bool) -> void:
	if on and (hostile or _returning or _dead or is_boss or _burn_time > 0.0 or dark_fire_left > 0.0):
		on = false
	if on == _dormant:
		return
	_dormant = on
	visible = not on
	set_physics_process(not on)
	visual.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	if on:
		velocity = Vector3.ZERO


func is_dormant() -> bool:
	return _dormant


func is_dead() -> bool:
	return _dead


func hit_point() -> Vector3:
	return global_position + Vector3(0, float(template.get("hit_y", visual.height * 0.55)), 0)


func top_point() -> Vector3:
	if template.has("girth"):
		return _giant_point()
	return global_position + Vector3(0, visual.height + 0.35, 0)


## A giant's head is far over the screen: its numbers and words float in front of its body,
## on the side the camera looks at.
func _giant_point() -> Vector3:
	var viewport := get_viewport() if is_inside_tree() else null
	var camera := viewport.get_camera_3d() if viewport != null else null
	var out := Vector3.BACK
	if camera != null:
		out = Vector3(camera.global_position.x - global_position.x, 0.0, camera.global_position.z - global_position.z)
		out = out.normalized() if out.length_squared() > 0.01 else Vector3.BACK
	var side := out.rotated(Vector3.UP, PI * 0.5) * randf_range(-2.4, 2.4)
	return global_position + out * float(template.girth) * 0.9 + side + Vector3(0, float(template.get("hit_y", 4.0)) + randf_range(-0.6, 0.8), 0)


## A boss that stands its ground (the nine-tailed fox): it turns but never walks, nothing
## stuns, freezes, slows or moves it, and FoxRaid makes its moves.
func rooted() -> bool:
	return template.has("fox")


## How much farther than an ordinary body its flank reaches from its middle: distances
## measured to a monster's middle (hero.mobs_in_range, a companion's skills) take it off.
## 0 for everything but a giant.
func girth_slack() -> float:
	return maxf(0.0, float(template.girth) - 1.2) if template.has("girth") else 0.0


func body_radius() -> float:
	# "girth": a giant's own (the nine-tailed fox).
	if template.has("girth"):
		return float(template.girth)
	return clampf(float(template.height) * 0.3, 0.35, 1.2)


func set_targeted(on: bool) -> void:
	if on and _ring == null:
		_ring = MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.62
		torus.outer_radius = 0.74
		torus.rings = 24
		_ring.mesh = torus
		_ring.material_override = MeshKit.toon(Color("ff5a6e"), {"unshaded": true, "emission": 1.5})
		_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_ring.position = Vector3(0, 0.07, 0)
		var s := float(template.girth) * 1.25 if template.has("girth") else clampf(visual.height * 0.9, 0.9, 3.4)
		_ring.scale = Vector3(s, 0.4, s)
		add_child(_ring)
	if _ring:
		_ring.visible = on
	if on:
		_bar.visible = true


## Damage from the hero. Returns true when it killed the monster.
func take_hit(amount: int, crit: bool, _color := Color.WHITE, attacker: Node = null) -> bool:
	if _dead:
		return false
	amount = int(ceil(float(amount) * taken_mult()))
	set_dormant(false)
	_credit(attacker, mini(amount, hp))
	add_threat(attacker, float(mini(amount, hp)))
	hp = maxi(0, hp - amount)
	_bar.set_ratio(float(hp) / float(max_hp))
	_bar.visible = true
	_bar_until = GameClock.msec() * 0.001 + 6.0
	_number(str(amount) + ("!" if crit else ""), 1.35 if crit else 1.0, attacker)
	visual.flash(Color(1, 1, 1))
	if hp <= 0:
		_die()
		return true
	if is_boss:
		_check_phase()
	if not is_boss:
		visual.action("hurt", 320)
		_anim_lock = GameClock.msec() + 320
	provoke()
	return false


## The number of a blow by `by` over it. Round a giant with a whole crowd at it only the
## hero's side's stand at full size (FoxRaid.loudness).
func _number(text: String, size: float, by: Node) -> void:
	if rooted():
		size *= FoxRaid.loudness(by)
	if size > 0.0:
		BattleVfx.damage_number(get_parent(), top_point(), text, false, size)


func _credit(attacker: Node, amount: int) -> void:
	if rooted():
		FoxRaid.count(self, attacker, amount)
	# A real player's hit on a monster this game hosts counts for that player (EntitySync).
	if EntitySync.remote_credit(self, attacker, amount):
		return
	if is_instance_valid(attacker) and attacker.is_in_group("world_players"):
		others_damage += amount
		if is_boss and attacker.get("member") is Dictionary:
			var who := String(attacker.member.get("name", ""))
			world_dealt[who] = int(world_dealt.get(who, 0)) + amount
	else:
		party_damage += amount


## The hero's side's share of the damage this monster took (1 when untouched). While
## this game hosts the zone's shared monsters, the party members' damage (their own games)
## counts for the hero's side, and a monster only other real players hurt pays nothing.
func party_share() -> float:
	var mine := party_damage + EntitySync.party_dealt(self)
	var total := mine + others_damage
	if total <= 0:
		return 0.0 if EntitySync.dealt_by_others(self) else 1.0
	return float(mine) / float(total)


func provoke(alert_pack := true) -> void:
	if _dead:
		return
	set_dormant(false)
	if not hostile:
		hostile = true
		_returning = false
		_flash_alert()
	if alert_pack:
		for other in get_tree().get_nodes_in_group("mobs"):
			var m := other as Mob
			if m and m != self and not m.hostile and not m.is_dead() and m.global_position.distance_to(global_position) <= PACK_RADIUS:
				m.provoke(false)


## The Defender's provoke: this monster turns on [param by] for [param seconds]
## (bosses for 40% of it), whatever it was chasing.
func taunt(by: Node3D, seconds: float) -> void:
	if _dead or by == null or not is_instance_valid(by):
		return
	if is_boss:
		seconds *= 0.4
	_victim = by
	_victim_timer = maxf(_victim_timer, seconds)
	provoke(false)
	BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.7, 0), "ยั่วยุ!", Color("ff9a6a"), 0.7)
	# The challenge made visible: the monster flares red and a light chain binds it to the shield.
	if is_instance_valid(visual):
		visual.flash(Color("ff5a3a"), 0.3)
	if is_instance_valid(_taunt_chain):
		_taunt_chain.left = maxf(_taunt_chain.left, seconds)
	else:
		_taunt_chain = TauntChain.link(self, by, seconds)


func apply_stun(seconds: float) -> void:
	if rooted():
		return
	if is_boss:
		seconds *= 0.4
	_stun = maxf(_stun, seconds)
	_winding = false
	BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.4, 0), "มึน!", Color("ffe27a"), 0.75)


func apply_slow(seconds: float) -> void:
	if rooted():
		return
	_slow = maxf(_slow, seconds)


## Frozen solid (Poseidon's ice): held like a stun, with a frost tint for as long as it lasts.
func apply_freeze(seconds: float) -> void:
	if rooted():
		return
	if is_boss:
		seconds *= 0.4
	_stun = maxf(_stun, seconds)
	_winding = false
	visual.flash(Color(0.55, 0.85, 1.0), maxf(_stun, 0.5))
	ElementFx.ice_hit(get_parent(), hit_point())
	BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.4, 0), "แข็ง!", Color("bff4ff"), 0.85)


## Stopped dead inside a block of its own (เหมันต์ปะทะอัคคี, combat/ice_hold.gd): a freeze
## whose times are the skill's: a boss or a player keeps the 40 % of a stun. [param cover]:
## seconds until its block shows.
func ice_hold(seconds: float, cover := 0.0) -> void:
	if rooted() or _dead:
		return
	seconds *= ice_share()
	_stun = maxf(_stun, seconds)
	_winding = false
	EntitySync.iced(self, seconds)
	_ice_block(seconds, cover)


## The share of a stun that holds it (apply_stun).
func ice_share() -> float:
	return 0.4 if is_boss else 1.0


func _ice_block(seconds: float, cover := 0.0) -> void:
	if _squash and _squash.is_valid():
		_squash.kill()
		visual.scale = Vector3.ONE
	if IceHold.on(self) == null:
		BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.4, 0), "แข็ง!", Color("bff4ff"), 0.85)
	IceHold.put(self, seconds, cover)


## Seconds a block of ice may still hold it: a cleansed stun lets it out (IceHold).
func ice_left() -> float:
	return _stun


func iced() -> bool:
	return IceHold.on(self) != null


func apply_burn(dps: float, seconds: float) -> void:
	# The stronger of two burns while one is alight; one gone out has no say in the next.
	_burn_dps = maxf(_burn_dps if _burn_time > 0.0 else 0.0, dps)
	_burn_time = maxf(_burn_time, seconds)


## How far a repel (Imperial Judgment) throws monsters: 3 m round the caster.
const REPEL_DISTANCE := 3.0


## Throws the monster clear of a burst: it slides (walls still stop it) until its
## edge stands `radius` from `center`. Bosses hold their ground, as with knock_back.
func shove_out(center: Vector3, radius: float) -> void:
	if SacredSanctuary.holds(self, center) or is_boss:
		return
	var dir := global_position - center
	dir.y = 0.0
	if dir.length_squared() < 0.001:
		dir = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
	var gap := radius + body_radius() - dir.length()
	if gap > 0.0:
		# The slide slows by 12 m/s each second (_physics_process): v0 = sqrt(2 a d).
		velocity += dir.normalized() * sqrt(2.0 * 12.0 * gap)


## How close a pull (Imperial Judgment) draws monsters in: 1.5 m from the caster.
const PULL_DISTANCE := 1.5


## Draws the monster in toward `center` (the opposite of shove_out): it slides (walls
## still stop it) until its edge stands `radius` from `center`. Replaces the monster's
## sideways speed (a knock-back of the same hit included). Bosses hold their ground.
func pull_in(center: Vector3, radius: float) -> void:
	if SacredSanctuary.holds(self, global_position * 2.0 - center) or is_boss:
		return
	var dir := center - global_position
	dir.y = 0.0
	var gap := dir.length() - radius - body_radius()
	if gap > 0.0:
		# The slide slows by 12 m/s each second (_physics_process): v0 = sqrt(2 a d).
		var v := dir.normalized() * sqrt(2.0 * 12.0 * gap)
		velocity.x = v.x
		velocity.z = v.z


func knock_back(from: Vector3, strength := 2.5) -> void:
	if SacredSanctuary.holds(self, from) or is_boss:
		return
	var dir := global_position - from
	dir.y = 0.0
	if dir.length_squared() > 0.001:
		velocity += dir.normalized() * strength


func _physics_process(delta: float) -> void:
	if _dead:
		return
	# A broken move (NaN) puts the monster back home instead of poisoning the camera,
	# the minimap and every distance check that looks at it.
	if not global_position.is_finite() or not velocity.is_finite():
		velocity = Vector3.ZERO
		global_position = home if home.is_finite() else Vector3.ZERO
	var now := GameClock.msec() * 0.001
	if _bar_until > 0.0 and now > _bar_until and (_ring == null or not _ring.visible):
		_bar.visible = false
		_bar_until = 0.0
	_tick_status(delta)
	if _dead:
		return
	_victim_timer -= delta
	if _victim_timer <= 0.0 or not _alive(_victim):
		_victim = _pick_victim()
		_victim_timer = 0.8
	if rooted():
		_stand(delta)
		return
	if walk_to.is_finite():
		_walk_on(delta)
		return
	var hero_ok: bool = _victim != null
	var desired := Vector3.ZERO
	var chase_target: Node3D = null
	var speed_factor := 0.5 if _slow > 0.0 else 1.0
	if _stun > 0.0:
		_stun -= delta
	elif hero_ok:
		var distance := _flat_distance(_victim.global_position)
		if not hostile and bool(template.aggro) and distance < NOTICE_RADIUS and not _returning:
			hostile = true
			_flash_alert()
		if hostile:
			if _flat_distance(home) > _leash() or distance > _leash() + 12.0:
				hostile = false
				_returning = true
				_winding = false
				_goal_left = 4.0 + _flat_distance(home) / maxf(_speed, 0.5)
			else:
				chase_target = _victim
	if _stun <= 0.0:
		if chase_target:
			desired = _chase(chase_target, delta, speed_factor)
			## ★500 buff: zenith_hawkeye — an AI archer's run speed (AscendBuffs.run_mult; 1 for monsters).
			if self is Rival:
				desired *= AscendBuffs.run_mult(self)
				desired *= AscendBuffsB.run_rate(self) ## ★500 buff: aria_of_eternity's run speed
		elif _returning:
			var to_home := home - global_position
			to_home.y = 0.0
			_goal_left -= delta
			# Something stands in the way (it walked 1.6 times as far by now): straight home.
			if _goal_left <= 0.0:
				global_position = home
			if to_home.length() < 1.2 or _goal_left <= 0.0:
				_returning = false
				_threat.clear()
				hp = max_hp
				_bar.set_ratio(1.0)
				phase = 0
				_boss_moves = 0
				_atk_scale = 1.0
				_speed = _base_speed
			else:
				desired = to_home.normalized() * _speed * 1.6
		elif not _winding:
			desired = _wander(delta) * speed_factor
	if self is Rival:
		desired *= ParasolBeam.pace(self)
	if _roaring > 0.0:
		_roaring -= delta
		desired = Vector3.ZERO
	if _root_until != 0 and GameClock.msec() < _root_until:
		desired = Vector3.ZERO
		velocity.x = 0.0
		velocity.z = 0.0
	var horizontal := Vector3(velocity.x, 0, velocity.z).move_toward(desired, 12.0 * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	velocity.y = -0.5 if is_on_floor() else velocity.y - _gravity * delta
	_move()
	_stay_inside()
	_animate(horizontal, delta, chase_target)


## Where the fight sends it whoever is near (FoxRaid: a fox spirit walks to the fox); INF:
## the monster's own mind.
var walk_to := Vector3.INF
## The way a boss faces while a move winds up (a rooted one: FoxRaid; one that acts its
## move out: BossAttack), INF: towards its victim.
var face_dir := Vector3.INF
const TURN_RATE := 2.6
## The same with nothing winding up: it follows its victim with its eyes, in no hurry.
const TURN_IDLE := 1.3


## A rooted boss: always awake, never going home; it turns towards its victim, or the way
## its move points.
func _stand(delta: float) -> void:
	hostile = true
	var to := face_dir if face_dir.is_finite() else (_victim.global_position - global_position if _victim != null else Vector3.ZERO)
	if Vector2(to.x, to.z).length_squared() > 0.01:
		var want := FoxRaid.look(self, atan2(to.x, to.z))
		_yaw = lerp_angle(_yaw, want, 1.0 - exp(-(TURN_RATE if _winding else TURN_IDLE) * delta))
		visual.rotation.y = _yaw
	velocity = Vector3(0.0, -0.5 if is_on_floor() else velocity.y - _gravity * delta, 0.0)
	_move()
	if GameClock.msec() >= _anim_lock:
		visual.play("idle")


## Straight to walk_to, deaf to everyone.
func _walk_on(delta: float) -> void:
	hostile = true
	var to := walk_to - global_position
	to.y = 0.0
	var pace := 0.0 if _stun > 0.0 else _speed * (0.5 if _slow > 0.0 else 1.0)
	if _stun > 0.0:
		_stun -= delta
	var held := _root_until != 0 and GameClock.msec() < _root_until
	var desired := to.normalized() * pace if to.length() > 0.3 and not held else Vector3.ZERO
	var horizontal := Vector3(velocity.x, 0, velocity.z).move_toward(desired, 12.0 * delta)
	velocity = Vector3(horizontal.x, -0.5 if is_on_floor() else velocity.y - _gravity * delta, horizontal.z)
	_move()
	_stay_inside()
	_animate(horizontal, delta, null)


## One step of movement (a guild fighter standing still on the floor skips it).
func _move() -> void:
	move_and_slide()


## The edge of the map holds a monster as it holds the hero (Hero.keep_inside): knocked out
## or thrown past it, it would stand where nobody can follow.
func _stay_inside() -> void:
	if is_instance_valid(hero) and hero is Hero:
		(hero as Hero).keep_inside(self, Hero.EDGE_SLACK)


func _chase(target: Node3D, delta: float, speed_factor: float) -> Vector3:
	var to := target.global_position - global_position
	to.y = 0.0
	var distance := to.length()
	var ranged := String(template.attack) == "ranged"
	var reach := (7.0 if ranged else 1.5 + body_radius() * 1.2)
	_attack_timer -= delta
	_slam_timer -= delta
	if phase >= 1 and not StarMonsters.has(monster_id) and not DivineRegionData.has_monster(monster_id) and not BossAttack.has_moves(template):
		_barrage_timer -= delta
		if _barrage_timer <= 0.0:
			_barrage_timer = 9.0 if phase == 1 else 6.0
			_meteor_barrage(target)
	if to.length_squared() > 0.01:
		# A boss that acts its move out keeps to the way it laid its circles.
		var way := face_dir if face_dir.is_finite() else to
		_yaw = lerp_angle(_yaw, atan2(way.x, way.z), 1.0 - exp(-9.0 * delta))
		visual.rotation.y = _yaw
	# Dashing / leaping monsters start their move from farther away.
	var trigger := maxf(reach, MobAttack.trigger_range(template)) if MobAttack.knows(template) else reach
	if is_boss and _slam_timer <= 0.0 and distance < 9.0 and not _winding:
		_begin_slam()
	elif distance <= trigger and _attack_timer <= 0.0 and not _winding:
		_begin_attack(distance <= reach)
	if _winding or distance <= reach * 0.85:
		return Vector3.ZERO
	return to.normalized() * _speed * 1.7 * speed_factor


func _wander(delta: float) -> Vector3:
	if _pause > 0.0:
		_pause -= delta
		return Vector3.ZERO
	var to_goal := _goal - global_position
	to_goal.y = 0.0
	# There, or not there in good time (a rock or the edge of the map in the way): it stops
	# for a while and goes somewhere else.
	_goal_left -= delta
	if to_goal.length() < 0.7 or _goal_left <= 0.0:
		_pause = randf_range(1.5, 4.0)
		_pick_goal()
		return Vector3.ZERO
	return to_goal.normalized() * _speed


func _animate(horizontal: Vector3, delta: float, chase: Node3D) -> void:
	if GameClock.msec() < _anim_lock:
		return
	if horizontal.length() > 0.25:
		if chase == null:
			_yaw = lerp_angle(_yaw, atan2(horizontal.x, horizontal.z), 1.0 - exp(-7.0 * delta))
			visual.rotation.y = _yaw
		visual.play("run" if horizontal.length() > _speed * 1.4 else "walk")
	else:
		visual.play("idle")


func _begin_attack(in_reach := true) -> void:
	if DivineRegionData.has_monster(monster_id):
		DivineAttack.start(self)
		return
	if StarMonsters.has(monster_id):
		StarAttack.start(self)
		return
	if MobAttack.knows(template) and MobAttack.launch(self):
		return
	if not in_reach:
		_attack_timer = 0.5
		return
	_winding = true
	visual.flash(Color(1.0, 0.25, 0.2), WINDUP)
	# A boss draws back its own way (BossActs); the others gather and spring.
	if not (visual is ToonMonsterVisual and (visual as ToonMonsterVisual).swing_windup(WINDUP)):
		_squash = create_tween()
		_squash.tween_property(visual, "scale", Vector3(1.12, 0.88, 1.12), WINDUP * 0.8)
		_squash.tween_property(visual, "scale", Vector3.ONE, 0.12)
	get_tree().create_timer(WINDUP).timeout.connect(_strike, CONNECT_ONE_SHOT)


func _strike() -> void:
	_winding = false
	_attack_timer = randf_range(1.8, 2.8) if not is_boss else randf_range(1.4, 2.0)
	if _dead or _stun > 0.0 or not _alive(_victim):
		return
	var victim := _victim
	visual.action("attack", 450)
	_anim_lock = GameClock.msec() + 450
	var acts := BossActs.of_mob(self)
	if acts != null:
		acts.blow(self, victim.global_position)
	var raw := float(stats.atk) * _atk_scale * randf_range(0.9, 1.1)
	if String(template.attack) == "ranged":
		var color: Color = template.get("color", Color("ff9a5a"))
		var from := hit_point()
		var to: Vector3 = victim.global_position + Vector3(0, 1.0, 0)
		var flight := clampf(from.distance_to(to) / 13.0, 0.15, 0.6)
		VfxKit.projectile(get_parent(), color, from, to, flight, 0.42 if not template.has("projectile") else 0.75, String(template.get("projectile", "orb")))
		var victim_ref: WeakRef = weakref(victim)
		get_tree().create_timer(flight).timeout.connect(func():
			var hit_victim: Node3D = victim_ref.get_ref() as Node3D
			if hit_victim != null:
				_deliver(hit_victim, raw)
		, CONNECT_ONE_SHOT)
	elif template.has("cleave"):
		_cleave(victim, raw, float(template.cleave))
	else:
		_deliver(victim, raw, 1.5 + body_radius() * 1.2 + 1.0)


func _cleave(victim: Node3D, raw: float, radius: float) -> void:
	var reach := maxf(radius, 1.5 + body_radius() * 1.2 + 1.0)
	if _flat_distance(victim.global_position) > reach:
		return
	VfxKit.shockwave(get_parent(), global_position, template.get("color", Color("ff5a3a")), reach)
	for target in _targets():
		if _flat_distance(target.global_position) <= reach:
			Mob.strike(target, raw if target == victim else float(stats.atk) * _atk_scale * randf_range(0.9, 1.1), self)


func _deliver(victim: Node3D, raw: float, max_distance := 99.0) -> void:
	if _dead or not _alive(victim):
		return
	if _flat_distance(victim.global_position) > max_distance:
		return
	Mob.strike(victim, raw, self)


## A monster's (or fighter's) blow of [param raw] lands on [param victim]. A real
## player of the online party (RemotePlayer, group "remote_players") has no HP here:
## its own game applies the hit (EntitySync sends `ent_event hit`).
static func strike(victim: Node, raw: float, source: Node) -> void:
	if victim == null or not is_instance_valid(victim):
		return
	if victim.is_in_group("remote_players"):
		EntitySync.remote_struck(victim, raw, source)
	else:
		victim.take_damage(raw, source)


## Hero or companion still standing (a real party member while this game hosts the fight).
func _alive(node: Variant) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	if (node as Node).is_in_group("remote_players"):
		return EntitySync.remote_alive(node)
	return node.has_method("is_dead") and not node.is_dead()


func _targets() -> Array[Node3D]:
	var out: Array[Node3D] = []
	if _alive(hero):
		out.append(hero)
	for node in get_tree().get_nodes_in_group("companions"):
		if _alive(node as Node3D):
			out.append(node as Node3D)
	for node in get_tree().get_nodes_in_group("world_players"):
		if _alive(node as Node3D):
			out.append(node as Node3D)
	for node in get_tree().get_nodes_in_group("summons"):
		if _alive(node as Node3D):
			out.append(node as Node3D)
	if EntitySync.hosting():
		_add_remote_targets(out)
	return out


## The real players this game serves in this zone (EntitySync), while it hosts them.
func _add_remote_targets(out: Array[Node3D]) -> void:
	for node in get_tree().get_nodes_in_group("remote_players"):
		if _alive(node):
			out.append(node as Node3D)


## Records [param amount] of damage from [param attacker] (the hero, a companion, a
## world player; a summon's hits count for its summoner).
func add_threat(attacker: Node, amount: float) -> void:
	if amount <= 0.0 or attacker == null or not is_instance_valid(attacker) or not (attacker is Node3D):
		return
	var now := GameClock.msec() * 0.001
	var key := attacker.get_instance_id()
	var entry: Dictionary = _threat.get(key, {"ref": weakref(attacker), "amount": 0.0, "at": now})
	entry.amount = _faded(entry, now) + amount
	entry.at = now
	_threat[key] = entry


## The threat [param node] holds on this monster now (0 when it never hit it).
func threat_of(node: Node) -> float:
	if node == null or not _threat.has(node.get_instance_id()):
		return 0.0
	return _faded(_threat[node.get_instance_id()], GameClock.msec() * 0.001)


func _faded(entry: Dictionary, now: float) -> float:
	return float(entry.amount) * pow(0.5, maxf(now - float(entry.at), 0.0) / THREAT_HALF_LIFE)


## Who to go for: whoever has dealt it the most damage lately (and is still alive and
## within reach), else the closest. Rivals and guild fighters keep their own rules.
func _pick_victim() -> Node3D:
	var now := GameClock.msec() * 0.001
	var best: Node3D = null
	var best_threat := 0.0
	for key in _threat.keys():
		var entry: Dictionary = _threat[key]
		var node := (entry.ref as WeakRef).get_ref() as Node3D
		var amount := _faded(entry, now)
		if node == null or not _alive(node) or amount < 1.0:
			_threat.erase(key)
			continue
		if _flat_distance(node.global_position) > _leash() + THREAT_REACH:
			continue
		if rooted():
			amount *= FoxRaid.favour(self, node)
		if amount > best_threat:
			best_threat = amount
			best = node
	return best if best != null else _nearest_victim()


## The closest hero / companion (the hero counts as a little closer).
func _nearest_victim() -> Node3D:
	var best: Node3D = null
	var best_d := 1e9
	for t in _targets():
		var d := _flat_distance(t.global_position) * (0.8 if t == hero else 1.0)
		if d < best_d:
			best_d = d
			best = t
	return best


func _begin_slam() -> void:
	# A boss with its own acts goes through its kit (BossActs.kit, BossAttack.pick).
	var acts := BossActs.of_mob(self)
	if BossAttack.has_moves(template) or (acts != null and not acts.kit(template).is_empty()):
		BossAttack.start(self)
		return
	_winding = true
	_slam_timer = SLAM_INTERVAL
	var radius := 5.5
	var center := global_position
	var color: Color = template.get("color", Color("ff6a4a"))
	VfxKit.danger_circle(get_parent(), center, radius, 1.2)
	EntitySync.cast(self, [[center, radius, 1.2]], "attack", "", "slam", 1.2)
	_anim_lock = GameClock.msec() + 1600
	if BossCast.begin(self, null, "slam", 1.2) == null:
		visual.flash(Color(1.0, 0.3, 0.2), 1.2)
		visual.action("attack", 700)
		_anim_lock = GameClock.msec() + 900
	get_tree().create_timer(1.2).timeout.connect(func():
		_winding = false
		BossCast.release_on(self)
		if _dead or iced():
			return
		VfxKit.shockwave(get_parent(), center + Vector3(0, 0.1, 0), color, radius)
		BattleVfx.burst(get_parent(), center + Vector3(0, 0.4, 0), color, 36, 1.4)
		for t in _targets():
			if _flat_distance_from(t.global_position, center) <= radius:
				Mob.strike(t, float(stats.atk) * _atk_scale * 1.9, self)
		, CONNECT_ONE_SHOT)


## Bosses change tactics as they lose health: help arrives at 70%, rage at 40%.
func _check_phase() -> void:
	var ratio := float(hp) / float(max_hp)
	if rooted():
		# The fox's own steps (FoxMoves.PHASES); FoxRaid answers them.
		var step := FoxMoves.phase_at(ratio)
		if step > phase:
			phase = step
			phase_changed.emit(self, phase)
		return
	var wanted := 2 if ratio < 0.4 else (1 if ratio < 0.7 else 0)
	if wanted <= phase:
		return
	phase = wanted
	_roar()
	var learned := BossAttack.learns(self, phase)
	_barrage_timer = 2.5
	var color: Color = template.get("color", Color("ff6a4a"))
	VfxKit.shockwave(get_parent(), global_position + Vector3(0, 0.1, 0), color, 7.0)
	BattleVfx.burst(get_parent(), global_position + Vector3(0, 0.6, 0), color, 40, 1.6)
	if phase == 2:
		_atk_scale = 1.3
		_speed *= 1.25
		visual.flash(Color(1.0, 0.2, 0.15), 1.0)
		BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.9, 0), "คลั่ง!", Color("ff4a4a"), 1.5)
		if learned != "":
			_boss_moves = 0
			_slam_timer = minf(_slam_timer, 2.0)
			Game.say("%s คลั่งแล้ว! ท่าไม้ตาย \"%s\"" % [String(template.name), BossAttack.title(learned)], &"warning")
		elif BossAttack.has_moves(template) and BossAttack.MOVES.has(String(template.get("behavior2", ""))):
			_boss_moves = 0
			_slam_timer = minf(_slam_timer, 2.0)
			Game.say("%s คลั่งแล้ว! ท่าใหม่ \"%s\"" % [String(template.name), BossAttack.title(String(template.behavior2))], &"warning")
		else:
			Game.say("%s คลั่งแล้ว! ระวังอุกกาบาต" % String(template.name), &"warning")
	else:
		BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.9, 0), "เรียกพวก!", Color("ffd84a"), 1.4)
		if learned != "":
			_boss_moves = 0
			_slam_timer = minf(_slam_timer, 2.5)
			Game.say("%s ร้องเรียกลูกสมุน! ท่าใหม่ \"%s\"" % [String(template.name), BossAttack.title(learned)], &"warning")
		elif BossAttack.has_moves(template) and BossAttack.MOVES.has(String(template.get("behavior3", ""))):
			_slam_timer = minf(_slam_timer, 2.5)
			Game.say("%s ร้องเรียกลูกสมุน! ท่าใหม่ \"%s\"" % [String(template.name), BossAttack.title(String(template.behavior3))], &"warning")
		else:
			Game.say("%s ร้องเรียกลูกสมุน!" % String(template.name), &"warning")
	phase_changed.emit(self, phase)


## A boss with its own acts stands and roars as it wakes and as it rages; nothing it does
## starts meanwhile (a move already winding up goes on, and there is no roar).
func _roar() -> void:
	if _dead or _winding or not visual is ToonMonsterVisual:
		return
	var secs := (visual as ToonMonsterVisual).roar()
	if secs <= 0.0:
		return
	BossActs.of_mob(self).roar(self, phase)
	_roaring = secs
	_anim_lock = maxi(_anim_lock, GameClock.msec() + int(secs * 1000.0))
	_attack_timer = maxf(_attack_timer, secs)
	_slam_timer = maxf(_slam_timer, secs)


## Warning circles drop around the victim; whoever stays inside is hit.
func _meteor_barrage(target: Node3D) -> void:
	if _dead or target == null or not is_instance_valid(target):
		return
	var color: Color = template.get("color", Color("ff6a4a"))
	var radius := 2.6
	var shared: Array = []
	for i in BARRAGE_METEORS:
		var spot: Vector3 = target.global_position
		if i > 0:
			var angle := randf() * TAU
			spot += Vector3(cos(angle), 0, sin(angle)) * randf_range(2.0, 7.0)
		spot.y = 0.0
		VfxKit.danger_circle(get_parent(), spot, radius, 1.5)
		if EntitySync.hosting():
			shared.append([spot, radius, 1.5])
		if i == BARRAGE_METEORS - 1 and not shared.is_empty():
			EntitySync.cast(self, shared)
		get_tree().create_timer(1.5).timeout.connect(func():
			if _dead:
				return
			VfxKit.shockwave(get_parent(), spot + Vector3(0, 0.1, 0), color, radius)
			BattleVfx.burst(get_parent(), spot + Vector3(0, 0.4, 0), color, 20, 1.0)
			for t in _targets():
				if _flat_distance_from(t.global_position, spot) <= radius:
					Mob.strike(t, float(stats.atk) * _atk_scale * 1.2, self)
			, CONNECT_ONE_SHOT)


func _tick_status(delta: float) -> void:
	if _shred_time > 0.0:
		_shred_time -= delta
		if _shred_time <= 0.0:
			_shred_time = 0.0
			_shred = 0.0
			stats.def = _unshredded_def
			_tint_marks()
	if _weaken_time > 0.0:
		_weaken_time -= delta
		if _weaken_time <= 0.0:
			_weaken_time = 0.0
			_weaken = 0.0
			stats.atk = _unweakened_atk
			_tint_marks()
	if _slow > 0.0:
		_slow -= delta
	if _burn_time > 0.0:
		_burn_time -= delta
		_burn_tick += delta
		if _burn_tick >= 0.5:
			_burn_tick -= 0.5
			# Every source lands harder on a vulnerable body (taken_mult), a burn too.
			var amount := CoilWard.burn(self, maxi(1, int(_burn_dps * 0.5 * taken_mult())))
			# The one who lit it may have left the zone since (a world player logging off):
			# then the burn counts for nobody.
			if is_instance_valid(burn_source):
				_credit(burn_source, mini(amount, hp))
			hp = maxi(0, hp - amount)
			_bar.set_ratio(float(hp) / float(max_hp))
			_bar.visible = true
			_number(str(amount), 0.7, burn_source if is_instance_valid(burn_source) else null)
			if hp <= 0:
				_die()
	## ★500 buff: crown_of_dual_realms — the dark fire's own burn.
	if dark_fire_left > 0.0 and not _dead:
		_tick_dark_fire(delta)


func _die() -> void:
	if _dead:
		return
	_dead = true
	hostile = false
	set_targeted(false)
	if is_instance_valid(_taunt_chain):
		_taunt_chain.queue_free()
	_label.visible = false
	_bar.visible = false
	_alert.visible = false
	collision_layer = 0
	remove_from_group("mobs")
	visual.hold("die")
	VfxKit.flash(get_parent(), hit_point(), Color("ffe9a0"), 2.6 if is_boss else 1.6)
	VfxKit.sparks(get_parent(), hit_point(), Color("ffe27a"), 30 if is_boss else 14, 5.0, 0.7)
	died.emit(self)
	_vanish()


## After dying the body shrinks away and the node is freed.
func _vanish() -> void:
	var tween := create_tween()
	if rooted():
		# It breaks up into foxfire (FoxFx.fall): the body stays for it.
		tween.tween_interval(FoxRaid.FALL_SECS)
		tween.tween_callback(queue_free)
		return
	tween.tween_interval(1.0)
	tween.tween_property(visual, "scale", Vector3.ONE * 0.01, 0.4)
	tween.tween_callback(queue_free)


func _flash_alert() -> void:
	if is_boss:
		_roar()
	_alert.visible = true
	_alert.scale = Vector3.ONE * 0.2
	var tween := create_tween()
	tween.tween_property(_alert, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.0)
	tween.tween_callback(func(): _alert.visible = false)


func _pick_goal() -> void:
	var angle := randf() * TAU
	_goal = home + Vector3(cos(angle), 0, sin(angle)) * randf_range(1.0, 6.0)
	var way := _flat_distance(_goal) if is_inside_tree() else 12.0
	_goal_left = 1.5 + 1.6 * way / maxf(_speed, 0.5)


func _flat_distance(point: Vector3) -> float:
	return _flat_distance_from(point, global_position)


func _flat_distance_from(a: Vector3, b: Vector3) -> float:
	var d := a - b
	d.y = 0.0
	return d.length()


# --- Marks: shred (DEF down) and weaken (ATK down) ---------------------------------

## Armour cracked: DEF drops by [param fraction] (at most 35%) for [param seconds].
## An equal or stronger mark takes over and keeps the longer time; a weaker one is
## ignored while the stronger runs. Expiry gives the DEF back.
func apply_shred(fraction: float, seconds: float) -> void:
	var f := clampf(fraction, 0.0, SHRED_CAP)
	if _dead or f <= 0.0 or seconds <= 0.0:
		return
	if _shred_time <= 0.0:
		_unshredded_def = float(stats.def)
		_shred = 0.0
	if f + 0.0001 < _shred:
		return
	var stronger := f > _shred + 0.0001
	_shred = f
	_shred_time = maxf(_shred_time, seconds)
	stats.def = _unshredded_def * (1.0 - _shred)
	_mark_feedback("shred", stronger)


## Strength sapped: ATK (every strike, slam, meteor and boss move reads it) drops by
## [param fraction] (at most 30%) for [param seconds] (bosses 40% of it). The same
## stronger-wins rule as the armour crack.
func apply_weaken(fraction: float, seconds: float) -> void:
	var f := clampf(fraction, 0.0, WEAKEN_CAP)
	if _dead or f <= 0.0 or seconds <= 0.0:
		return
	if is_boss:
		seconds *= BOSS_WEAKEN_TIME
	if _weaken_time <= 0.0:
		_unweakened_atk = float(stats.atk)
		_weaken = 0.0
	if f + 0.0001 < _weaken:
		return
	var stronger := f > _weaken + 0.0001
	_weaken = f
	_weaken_time = maxf(_weaken_time, seconds)
	stats.atk = _unweakened_atk * (1.0 - _weaken)
	_mark_feedback("weaken", stronger)


## Vulnerable (the Bard's ★500 ระบำสะกดใจ while it dances): every hit it takes lands
## [param fraction] harder for [param seconds] (GameClock); the stronger wins, the longer
## time stays. Mob.take_hit and GuildFighter._receive read taken_mult().
var _vuln := 0.0
var _vuln_until := 0.0


func apply_vulnerable(fraction: float, seconds: float) -> void:
	if _dead or fraction <= 0.0 or seconds <= 0.0:
		return
	var now := GameClock.msec() * 0.001
	if now >= _vuln_until:
		_vuln = 0.0
	_vuln = maxf(_vuln, fraction)
	_vuln_until = maxf(_vuln_until, now + seconds)


## Damage taken multiplier now: 1 + the running vulnerability.
func taken_mult() -> float:
	var mult := 1.0 + _vuln if _vuln > 0.0 and GameClock.msec() * 0.001 < _vuln_until else 1.0
	## ★500 buff: crown_of_dual_realms — dark fire adds its share on top (dark_fire_vuln).
	return mult + dark_fire_vuln()


## Seconds left of a mark ("shred" / "weaken"), 0 without it. The AI reads it so it
## does not mark again what is still marked.
func debuff_left(key: String) -> float:
	if key == "shred":
		return maxf(_shred_time, 0.0)
	if key == "weaken":
		return maxf(_weaken_time, 0.0)
	return 0.0


## Whether [param fx] (a skill's effects) leaves a mark.
static func carries_mark(fx: Dictionary) -> bool:
	return fx.get("shred") is Array or fx.get("weaken") is Array


## True when [param target] lacks one of the marks [param fx] leaves, or keeps it
## for [param margin] seconds at most. What cannot be marked (a summon) never lacks one.
static func lacks_mark(target: Variant, fx: Dictionary, margin: float) -> bool:
	if target == null or not is_instance_valid(target) or not (target as Object).has_method("debuff_left"):
		return false
	for key in MARKS:
		if fx.get(key) is Array and float(target.debuff_left(key)) <= margin:
			return true
	return false


## At most MARK_WORDS_PER_FRAME mark words in one physics frame, over every monster.
static func mark_word_ok() -> bool:
	var frame := Engine.get_physics_frames()
	if frame != _word_frame:
		_word_frame = frame
		_words = 0
	if _words >= MARK_WORDS_PER_FRAME:
		return false
	_words += 1
	return true


## A mark landed: the tag is tinted, and a new or stronger mark shows its word and a
## flash (each mark at most once in 1.2 s; refreshing the same mark shows nothing).
func _mark_feedback(key: String, stronger: bool) -> void:
	_tint_marks()
	if not stronger or not is_inside_tree() or not (get_parent() is Node3D):
		return
	var now := Time.get_ticks_msec()
	if now - int(_word_at.get(key, -100000)) < 1200 or not mark_word_ok():
		return
	_word_at[key] = now
	var word: Array = MARK_WORDS[key]
	BattleVfx.floating_text(get_parent(), mark_word_point(float(word[2])), String(word[0]), word[1], 0.7)
	if is_instance_valid(visual):
		visual.flash(word[1], 0.25)


## Where a mark word floats: [param lift] over the head, or (a big monster whose head is
## up in the top HUD band: score, gold, the target bar) at two thirds of its height, so
## the word never lands on the top bar.
func mark_word_point(lift: float) -> Vector3:
	var at := top_point() + Vector3(0, lift, 0)
	var viewport := get_viewport()
	var camera := viewport.get_camera_3d() if viewport != null else null
	if camera != null and not camera.is_position_behind(at):
		if camera.unproject_position(at).y < viewport.get_visible_rect().size.y * TOP_BAND:
			return global_position.lerp(top_point(), 0.66)
	return at


## The name tag while marked: pink cracked, blue sapped, violet both; its own colour
## (boss gold, guild colours) comes back when the marks end.
func _tint_marks() -> void:
	if _label == null:
		return
	var cracked := debuff_left("shred") > 0.0
	var sapped := debuff_left("weaken") > 0.0
	if not cracked and not sapped:
		if _label_color != null:
			_label.modulate = _label_color
			_label_color = null
		return
	if _label_color == null:
		_label_color = _label.modulate
	_label.modulate = MARK_TINTS[2 if cracked and sapped else (0 if cracked else 1)]


# --- ★500 buff: crown_of_dual_realms (เพลิงมืดเผาผลาญ): dark fire -------------------------
## A dark burn every hit of the Dark Lord's ★500 buff leaves (AscendBuffsB.after_hit): its
## own damage over time beside a burn, and while it burns the body takes its share more
## damage from EVERY source (taken_mult). A dark-purple flame shows it (AscendBuffsB.DarkFlame).
var dark_fire_left := 0.0
var dark_fire_source: Node
var _dark_fire_dps := 0.0
var _dark_fire_vuln := 0.0
var _dark_fire_tick := 0.0


## Lit (or fed) for [param seconds]: the stronger burn and the longer time win.
func apply_dark_fire(dps: float, seconds: float, vuln: float, source: Node = null) -> void:
	if _dead or seconds <= 0.0:
		return
	var burning := dark_fire_left > 0.0
	_dark_fire_dps = maxf(_dark_fire_dps if burning else 0.0, dps)
	_dark_fire_vuln = maxf(_dark_fire_vuln if burning else 0.0, vuln)
	dark_fire_left = maxf(dark_fire_left, seconds)
	dark_fire_source = source
	set_dormant(false)
	if is_instance_valid(visual) and is_inside_tree():
		AscendBuffsB.DarkFlame.ensure(self, visual.height)
		if not burning and get_parent() is Node3D and mark_word_ok():
			BattleVfx.floating_text(get_parent(), mark_word_point(0.3), "เพลิงมืด!", AscendBuffsB.FIRE_CORE, 0.7)


## The extra share of damage taken while dark fire burns (0 when it does not).
func dark_fire_vuln() -> float:
	return _dark_fire_vuln if dark_fire_left > 0.0 else 0.0


func clear_dark_fire() -> void:
	dark_fire_left = 0.0
	_dark_fire_dps = 0.0
	_dark_fire_vuln = 0.0
	_dark_fire_tick = 0.0
	AscendBuffsB.DarkFlame.remove(self)


func _tick_dark_fire(delta: float) -> void:
	dark_fire_left -= delta
	_dark_fire_tick += delta
	if _dark_fire_tick >= 0.5:
		_dark_fire_tick -= 0.5
		var amount := CoilWard.burn(self, maxi(1, int(_dark_fire_dps * 0.5 * taken_mult())))
		if is_instance_valid(dark_fire_source):
			_credit(dark_fire_source, mini(amount, hp))
		hp = maxi(0, hp - amount)
		_bar.set_ratio(float(hp) / float(max_hp))
		_bar.visible = true
		_number(str(amount), 0.7, dark_fire_source if is_instance_valid(dark_fire_source) else null)
		if hp <= 0:
			_die()
			return
	if dark_fire_left <= 0.0:
		clear_dark_fire()


## ★500 buff: halo_of_eternity (แสงฟื้นต่อเนื่อง) on an AI fighter of the Priest's party:
## stun, slow, burn, dark fire, armour crack, weakness and vulnerability go. True when one did.
func cleanse_status() -> bool:
	var now := GameClock.msec() * 0.001
	var any := _stun > 0.0 or _slow > 0.0 or _burn_time > 0.0 or _shred_time > 0.0 or _weaken_time > 0.0 or dark_fire_left > 0.0 or (_vuln > 0.0 and now < _vuln_until)
	_stun = 0.0
	_slow = 0.0
	_burn_time = 0.0
	if _shred_time > 0.0:
		_shred_time = 0.0
		_shred = 0.0
		stats.def = _unshredded_def
	if _weaken_time > 0.0:
		_weaken_time = 0.0
		_weaken = 0.0
		stats.atk = _unweakened_atk
	_vuln = 0.0
	_vuln_until = 0.0
	clear_dark_fire()
	_tint_marks()
	return any
