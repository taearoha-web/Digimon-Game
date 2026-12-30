class_name SummonMob
extends Mob
## A summon on the enemy side: what an AI summoner (a ranked-duel rival or a
## fighter of the rival guild) calls. It is a [Mob], so the hero's targeting,
## skills and own summons hit it, and it follows the monster AI (chase, basic
## attacks, warnings) with the summon's look, aura and lifetime. Legends cast
## their two moves (LegendMoves) with a danger circle first, like every enemy
## area attack, and the Fairy Spirit only heals her summoner. It never drops
## loot or EXP and does not count as a fallen fighter.

var caster: Rival
var skill_id := ""
var spec: Dictionary = {}
var damage_mult := 1.0
var life := Summon.LIFETIME
var rank := 1
var size_mult := 1.0
var war_scale := 1.0

var _kind: Dictionary = {}
var _kind_id := "wolf"
var _slot := 0
var _slots := 1
var _move_cds: Dictionary = {}
var _heal_timer := 3.0
var _expired := false
var _age := 0.0
var _twirl: Tween
var _ascend_wait := 0.0
var _splashing := false
## The nine-tailed fox's mind (Summon.KINDS "nine_tail"), null for every other creature.
var fox: FoxSummon


func setup_summon(p_caster: Rival, p_skill_id: String, p_spec: Dictionary, p_damage_mult: float, slot: int, slots: int, p_rank := 1) -> void:
	caster = p_caster
	hero = p_caster.hero
	skill_id = p_skill_id
	spec = p_spec
	damage_mult = p_damage_mult
	rank = clampi(p_rank, 1, 10)
	size_mult = Summon.size_for_rank(rank)
	life = float(spec.get("secs", Summon.LIFETIME))
	## ★500 buff: covenant_of_beasts — called while it runs: 1.5x the lifetime.
	life *= AscendBuffsB.new_summon_life(p_caster, spec, self)
	_slot = slot
	_slots = maxi(slots, 1)
	_kind_id = String(spec.get("kind", "wolf"))
	_kind = Summon.KINDS.get(_kind_id, Summon.KINDS["wolf"])
	war_scale = p_caster.war_scale
	monster_id = &"summon"
	level = p_caster.level
	home = p_caster.global_position + (_fairy_spot() if is_fairy() else _formation())
	var rs: Dictionary = p_caster.rstats
	var legend := bool(_kind.get("legend", false))
	var share := Summon.LEGEND_HP_SHARE if legend else Summon.HP_SHARE
	share = float(_kind.get("hp_share", share))
	hp = maxi(300, int(round(float(rs.max_hp) * share * (1.0 + 0.6 * float(rank - 1)))))
	max_hp = hp
	var model := String(_kind.get("model", ""))
	template = {
		"name": String(_kind.get("name", skill_id)), "model": model if model != "" else "blob/Dog",
		"height": float(_kind.get("height", 1.5)), "hover": float(_kind.get("hover", 0.0)), "tint": _kind.get("tint", Color.WHITE),
		"speed": float(_kind.speed) * 0.55, "aggro": true, "attack": "ranged" if bool(_kind.get("ranged", false)) else "melee",
		"boss": false, "color": _kind.color,
	}
	stats = {"hp": hp, "atk": float(rs.atk) * damage_mult * float(_kind.get("hit_share", Summon.HIT_SHARE)), "def": float(rs.def) * (0.8 if legend else 0.6), "exp": 0, "gold": 0}
	_speed = float(template.speed)
	_base_speed = _speed
	hostile = true
	for move in LegendMoves.moves(_kind_id):
		_move_cds[move.id] = randf_range(2.0, 3.5)


func is_fairy() -> bool:
	return bool(_kind.get("fairy", false))


func _make_visual() -> MonsterVisual:
	if is_fairy():
		var fairy := FairyVisual.new()
		add_child(fairy)
		fairy.setup_fairy(float(_kind.hover))
		fairy.add_to_group("anim_lod")
		return fairy
	## ★500 buff: covenant_of_beasts — an enemy summoner's Titan (TitanVisual).
	if bool(_kind.get("titan", false)):
		var titan := TitanVisual.new()
		add_child(titan)
		titan.build(float(_kind.height), _kind.color)
		return titan
	if bool(_kind.get("fox", false)):
		var nine := FoxSummonVisual.make_summon(self, float(_kind.height))
		fox = FoxSummon.new(self, nine)
		return nine
	if bool(_kind.get("mech", false)):
		var golem := MechGolemVisual.new()
		add_child(golem)
		golem.build(float(_kind.height) * (MechGolemVisual.TITAN_SCALE if skill_id == "titan_golem" else 1.0), skill_id == "titan_golem")
		return golem
	return super._make_visual()


## Its summoner's guild's group in a guild war ("" for none).
var _team_group := ""


func _ready() -> void:
	super._ready()
	# A guild fighter's creature stands with its guild (gw_team0..3, GuildWarMatch).
	if caster is GuildFighter:
		_team_group = "gw_team%d" % (caster as GuildFighter).team
		add_to_group(_team_group)
	_label.modulate = _kind.color
	if fox != null:
		# Whole from the start (it leaps out of its gate), at its rank's size, with no spirit's glow.
		_pop.kill()
		visual.scale = Vector3.ONE * size_mult
		_label.position.y = visual.height * size_mult + 0.55
		_bar.position.y = visual.height * size_mult + 0.28
		return
	var glow := ShaderMaterial.new()
	glow.shader = Summon.SPIRIT_SHADER
	glow.set_shader_parameter("color", (_kind.color as Color).lightened(0.15))
	for node in visual.find_children("*", "MeshInstance3D", true, false) if not (visual is TitanVisual or visual is MechGolemVisual) else []:
		(node as MeshInstance3D).material_overlay = glow
	SummonAura.attach(visual, _kind_id, _kind, rank)
	get_tree().create_timer(0.45).timeout.connect(func():
		if is_instance_valid(self) and is_instance_valid(visual):
			create_tween().tween_property(visual, "scale", Vector3.ONE * (1.0 if is_fairy() else size_mult), 0.25)
		, CONNECT_ONE_SHOT)


func _formation() -> Vector3:
	var angle := TAU * float(_slot) / float(_slots) - PI * 0.5
	return Vector3(cos(angle), 0.0, sin(angle)) * 2.6


## The enemy fairy's spot: the mirror of Summon._fairy_spot around her caster, 2.0 m
## behind the way the caster faces (so beyond him from whoever he fights), sweeping
## the same slow pendulum.
func _fairy_spot() -> Vector3:
	var yaw := float(caster._yaw) if caster else 0.0
	var a := sin(_age * 0.45) * deg_to_rad(70.0)
	return Vector3(sin(a) * Summon.FAIRY_ORBIT, 0.0, -cos(a) * Summon.FAIRY_ORBIT).rotated(Vector3.UP, yaw)


func _caster_alive() -> bool:
	return caster != null and is_instance_valid(caster) and not caster.is_dead() and not caster.duel_over


func _physics_process(delta: float) -> void:
	if _dead:
		return
	life -= delta
	if not _caster_alive() or life <= 0.0:
		_expire()
		return
	home = caster.global_position
	hostile = true
	_returning = false
	for id in _move_cds:
		_move_cds[id] = maxf(0.0, float(_move_cds[id]) - delta)
	## ★500 buffs: its caster's covenant (ATK / DEF / HP / speed), regen / cleanse (AscendBuffsB).
	_ascend_wait -= delta
	if _ascend_wait <= 0.0:
		_ascend_wait = 0.25
		AscendBuffsB.sync_summon(self, caster)
	if is_fairy():
		_tick_fairy(delta)
		return
	if fox != null:
		var leaping := fox.arriving()
		_winding = fox.tick(delta) or (_stun <= 0.0 and fox.try_farewell())
		face_dir = face_dir if _winding else Vector3.INF
		if leaping:
			return
	super._physics_process(delta)


## ★500 buff: covenant_of_beasts — its swings come quicker by the covenant's boost.
func _strike() -> void:
	super._strike()
	_attack_timer /= 1.0 + float(get_meta(&"ascend_boost", 0.0))


## The fox goes for whoever its summoner may strike (in a guild war every other guild's fighters
## and the gate before them); every other creature for the hero's side alone, as ever.
func _targets() -> Array[Node3D]:
	return caster._targets() if fox != null and _caster_alive() else super._targets()


## The fox bites: it has no wind-up of a wild monster's.
func _begin_attack(in_reach := true) -> void:
	if fox == null:
		super._begin_attack(in_reach)
		return
	_attack_timer = 0.3
	if in_reach and is_instance_valid(_victim):
		_attack_timer = float(spec.get("interval", 1.3)) / (1.0 + float(get_meta(&"ascend_boost", 0.0)))
		fox.bite(_victim)


func apply_stun(seconds: float) -> void:
	super.apply_stun(seconds)
	if fox != null:
		fox.interrupt()


func apply_freeze(seconds: float) -> void:
	super.apply_freeze(seconds)
	if fox != null:
		fox.interrupt()


## Called off (its summoner calls another).
func dismiss() -> void:
	_expire()


func _exit_tree() -> void:
	if fox != null:
		fox.stop()


## No wandering: a summon without a victim walks back beside its summoner.
func _wander(delta: float) -> Vector3:
	var to := home + _formation() - global_position
	to.y = 0.0
	if to.length() < 0.8:
		return Vector3.ZERO
	return to.normalized() * _speed * 1.6


func _chase(target: Node3D, delta: float, speed_factor: float) -> Vector3:
	var out := super._chase(target, delta, speed_factor)
	if not _winding and _stun <= 0.0:
		var distance := _flat_distance(target.global_position)
		if fox != null:
			if fox.try_move(target, distance - (target as Mob).body_radius() if target is Mob else distance):
				_winding = true
				return Vector3.ZERO
			return out
		for move in LegendMoves.moves(_kind_id):
			if float(_move_cds.get(move.id, 0.0)) > 0.0:
				continue
			var reach := float(move.radius) * 0.9 if String(move.shape) == "self" else minf(8.0, float(_kind.range) * (1.0 + 0.5 * (size_mult - 1.0)) + 1.0)
			if distance <= reach:
				_cast_move(move, target)
				return Vector3.ZERO
	return out


## The move is warned with a danger circle (dodgeable) and lands when the clip comes down.
func _cast_move(move: Dictionary, target: Node3D) -> void:
	_move_cds[move.id] = float(move.cd) * 1.2
	_winding = true
	_attack_timer = maxf(_attack_timer, float(move.lock) + 0.4)
	var center := global_position if String(move.shape) == "self" else target.global_position
	center.y = 0.0
	var radius := float(move.radius) * (1.0 + 0.3 * (size_mult - 1.0))
	var warn := float(move.impact) + 0.5
	VfxKit.danger_circle(get_parent(), center, radius, warn)
	visual.flash(Color(1.0, 0.3, 0.2), warn)
	visual.action(String(move.clip), int((float(move.lock) + 0.5) * 1000.0), float(move.lock) / (float(move.lock) + 0.5))
	_anim_lock = GameClock.msec() + int((float(move.lock) + 0.5) * 1000.0)
	if String(move.style) in LegendMoves.OWN_WINDUP:
		LegendMoves.windup_vfx(get_parent(), String(move.style), center, radius, warn, self)
	get_tree().create_timer(warn).timeout.connect(func():
		_winding = false
		if _dead or _expired:
			return
		LegendMoves.impact_vfx(get_parent(), String(move.style), center, radius)
		for t in _targets():
			if _flat_distance_from(t.global_position, center) <= radius:
				_deliver(t, float(stats.atk) * float(move.power) * randf_range(0.92, 1.08))
				LegendMoves.afflict(move, t, self)
		, CONNECT_ONE_SHOT)


## War-scaled like every fighter's hit; the hero keeps the BurstGuard protection.
func _deliver(victim: Node3D, raw: float, max_distance := 99.0) -> void:
	if _dead or _expired or not _alive(victim):
		return
	if _flat_distance(victim.global_position) > max_distance:
		return
	raw *= war_scale
	if war_scale > 1.0 and victim == hero and "stats" in hero:
		var amount := maxi(1, int(round(HeroStats.mitigate(raw, float(hero.stats.def)))))
		var allowed := BurstGuard.take(hero.get_instance_id(), amount, int(hero.stats.max_hp))
		if allowed < amount:
			raw *= float(allowed) / float(amount)
	# (The fox strikes the war's other fighters too: its summoner answers for that, as for its own blows.)
	Mob.strike(victim, raw, caster if fox != null and victim is GuildFighter else self)
	## ★500 buff: covenant_of_beasts — the Titan's slam strikes all round its victim.
	if bool(_kind.get("titan", false)) and not _splashing:
		_splashing = true
		VfxKit.shockwave(get_parent(), victim.global_position + Vector3(0, 0.1, 0), _kind.color, AscendBuffsB.TITAN_SPLASH)
		for t in _targets():
			if t != victim and _flat_distance_from(t.global_position, victim.global_position) <= AscendBuffsB.TITAN_SPLASH:
				_deliver(t, raw * 0.6 / war_scale)
		_splashing = false


## Like Summon._tick_fairy: she drifts sideways to her spot behind the caster, always
## facing the hero (her caster's foe), hovering with a bob, and heals on her clock.
func _tick_fairy(delta: float) -> void:
	_age += delta
	var goal := home + _fairy_spot()
	var to := goal - global_position
	to.y = 0.0
	var desired := Vector3.ZERO
	if to.length() > Summon.FAIRY_DEADBAND:
		desired = to.normalized() * _speed * 1.8
	var face := (hero.global_position if hero and is_instance_valid(hero) else home) - global_position
	if face.length_squared() > 0.001:
		_yaw = lerp_angle(_yaw, atan2(face.x, face.z), 1.0 - exp(-9.0 * delta))
	if _twirl == null or not _twirl.is_running():
		visual.rotation.y = _yaw
	visual.play("idle")
	var horizontal := Vector3(velocity.x, 0, velocity.z).move_toward(desired, 12.0 * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	velocity.y = -0.5 if is_on_floor() else velocity.y - _gravity * delta
	move_and_slide()
	visual.position.y = sin(Time.get_ticks_msec() * 0.0022) * 0.12
	_heal_timer -= delta
	if _heal_timer <= 0.0:
		_heal_timer = Summon.FAIRY_EVERY
		visual.action("attack", 700)
		_twirl = Summon.fairy_twirl(visual)
		AudioManager.play_sfx(&"fairy_twirl", -9.0)
		var color: Color = _kind.color
		VfxKit.impact_ring(get_parent(), global_position + Vector3(0, 0.7, 0), color, 3.0, 0.8)
		BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.6, 0), "ฮีล +%d%%" % int(Summon.FAIRY_HEAL * 100.0), color, 0.9)
		caster._heal(Summon.FAIRY_HEAL)
		AudioManager.play_sfx(&"fairy_heal", -6.0)


## War-scaled like its summoner's own body, and in a war or duel one hit and one pile-on
## are capped like every fighter's: a swarm still wins, but not in one beat.
func take_hit(amount: int, crit: bool, color := Color.WHITE, attacker: Node = null) -> bool:
	if _dead or _expired or CoilWard.blocks(self, attacker):
		return false
	amount = CoilWard.soften(self, int(ceil(float(amount) * war_scale)), attacker)
	if war_scale > 1.0:
		amount = BurstGuard.take(get_instance_id(), amount, max_hp)
	return super.take_hit(amount, crit, color, attacker)


func take_damage(raw: float, attacker: Node = null) -> void:
	if _dead or _expired:
		return
	take_hit(maxi(1, int(round(HeroStats.mitigate(raw, float(stats.def))))), false, Color.WHITE, attacker)


## Killed: no loot, no EXP, not a fallen fighter — it just fades.
func _die() -> void:
	if _dead:
		return
	_dead = true
	hostile = false
	set_targeted(false)
	_label.visible = false
	_bar.visible = false
	_alert.visible = false
	collision_layer = 0
	remove_from_group("mobs")
	if _team_group != "":
		remove_from_group(_team_group)
	BurstGuard.forget(get_instance_id())
	BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.4, 0), "ซัมมอนถูกสังหาร", Color("ffb0b0"), 1.1)
	VfxKit.sparks(get_parent(), hit_point(), _kind.color, 24, 4.0, 0.7)
	_vanish()


## Time is up, or the summoner fell: fade out quietly.
func _expire() -> void:
	if _expired or _dead:
		return
	_expired = true
	_dead = true
	hostile = false
	set_targeted(false)
	_label.visible = false
	_bar.visible = false
	collision_layer = 0
	remove_from_group("mobs")
	if _team_group != "":
		remove_from_group(_team_group)
	BurstGuard.forget(get_instance_id())
	VfxArt.motes(get_parent(), global_position + Vector3(0, 0.8, 0), (_kind.color as Color).lightened(0.3), "star", 10, 0.8, 1.6, 0.9)
	_vanish()


func _vanish() -> void:
	var tween := create_tween()
	if fox != null:
		# It bows (or falls) and burns away into foxfire.
		tween.tween_interval(fox.leave(not _expired) + 0.05)
		tween.tween_callback(queue_free)
		return
	## ★500 buff: covenant_of_beasts — the Titan crumbles into the ground instead of shrinking.
	if visual is TitanVisual:
		tween.tween_interval((visual as TitanVisual).crumble())
	elif visual is MechGolemVisual:
		tween.tween_interval((visual as MechGolemVisual).crumble())
	else:
		tween.tween_property(visual, "scale", Vector3.ONE * 0.05, 0.35)
	tween.tween_callback(queue_free)
