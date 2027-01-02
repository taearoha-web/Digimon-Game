class_name Companion
extends CharacterBody3D
## An AI party member: follows the hero, helps against whatever the hero is
## fighting, uses its class skills (the priest heals and buffs the hero) and
## shares EXP. Monsters attack it like the hero; when it falls it gets back up
## after a while.

const WarGod := preload("res://combat/chatur_ult/_war_god.gd")

var member: Dictionary = {}
var _kit: Array = []
var _kit_level := -1
var _loadout: Array = []
var _loadout_key: Array = []
var index := 0
var hero: Hero
var field: Node3D
var visual: HeroVisual
var stats: Dictionary = {}
var data: Dictionary = {}
var target: Mob
var mp := 0.0
var cooldowns: Dictionary = {}

var _facing := 0.0
var _attack_timer := 0.5
var _cast_until := 0
var _combo := 0
var _think := 0.0
var _book := BuffBook.new()
var _label: Label3D
var _equip_sig := ""
## The class the body was built for (a world player changes job at Lv.10).
var _built_class: StringName = &""
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 18.0))
const POTION_STOCK := 5
const MP_POTION_STOCK := 3

var damage_dealt := 0
var _potion_cd := 0.0
var hp := 1
var max_hp := 1
var _dead := false
var _revive_timer := 0.0
var _invulnerable_until := 0
var _since_hurt := 99.0
var _bar: FieldHpBar
var _summons: Array = []
var _slow_until := 0
const SUMMON_LIMIT := 3
## The name label's alpha while it fights (a target, or hit in the last LABEL_CALM_AFTER
## seconds), so the hero stands out in the middle of a party fight; full again when calm.
const LABEL_BUSY_ALPHA := 0.35
const LABEL_CALM_AFTER := 4.0
var _label_alpha := 1.0
## The mount it rides (MountVisual; null on foot). Only world players (FieldPlayer)
## ever get on one: the same seated riding as the hero (MountVisual.carry, SaddlePose;
## GuildFighter rides the same way).
var mount: MountVisual
const LABEL_Y := 2.75
const BAR_Y := 3.05

const ASCEND_RECHECK := 20.0

const ULT_PACK := 3
const ULT_PATIENCE := 12.0
var _ascend_level := -1
var _ascend_stars := -1
var _ascend_ok := false
var _ascend_at := -1000.0

var _ult_wait_since := -1

var _ult_art := true


func setup(p_member: Dictionary, p_index: int, p_hero: Hero, p_field: Node3D) -> void:
	member = p_member
	index = p_index
	hero = p_hero
	field = p_field


func _ready() -> void:
	add_to_group("companions")
	collision_layer = 0
	collision_mask = 1 << 0
	floor_snap_length = 0.5
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.7
	shape.shape = capsule
	shape.position = Vector3(0, 0.85, 0)
	add_child(shape)
	visual = HeroVisual.new()
	visual.decor_light = _light_decor()
	visual.costume = _costume_id()
	add_child(visual)
	_built_class = StringName(member["class"])
	visual.setup(_built_class, "", true, _party_equip(), _visual_look())
	_equip_sig = _signature()
	MeshKit.blob_shadow(self, 0.8)
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.pixel_size = 0.0046 * BattleVfx.text_scale
	_label.font_size = 44
	_label.outline_size = 12
	_label.modulate = Color("8ff0ff")
	_label.position = Vector3(0, LABEL_Y + _crown_lift(), 0)
	_label.visibility_range_end = 30.0
	_label.no_depth_test = true
	_label.render_priority = 2
	add_child(_label)
	_bar = FieldHpBar.new()
	_bar.position = Vector3(0, BAR_Y + visual.crown_lift(LABEL_Y), 0)
	_bar.visible = false
	add_child(_bar)
	refresh()
	hp = max_hp
	mp = float(stats.max_mp)
	Game.party_changed.connect(_on_party_changed)
	_sync_raven()


## The hero's party changed (stances, members' sheets): re-read its stats.
func _on_party_changed() -> void:
	refresh()


## Whether it is in a fight right now (its name label fades then).
func label_busy() -> bool:
	if _dead:
		return false
	return (target != null and is_instance_valid(target) and not target.is_dead()) or _since_hurt < LABEL_CALM_AFTER


## Eases the name label towards LABEL_BUSY_ALPHA in a fight and back to full when calm.
func fade_label(delta: float) -> void:
	if not is_instance_valid(_label):
		return
	var goal := LABEL_BUSY_ALPHA if label_busy() else 1.0
	_label_alpha = move_toward(_label_alpha, goal, delta * 2.5)
	_label.modulate.a = _label_alpha
	_label.outline_modulate.a = _label_alpha


## An AI Dark Lord's raven always joins its fights, hunting on its own (auto).
func _sync_raven() -> void:
	if _built_class == &"darklord":
		DarkRaven.ensure(self).attack = true
	else:
		DarkRaven.remove(self)


## Hook for the field-side announcement of a job change (FieldPlayer).
func _class_changed() -> void:
	pass


func _signature() -> String:
	return "%s|%d|%d" % [member.name, int(member.level) / 3, Game.party_stars(member) / 10]


func _level_text() -> String:
	var stars := Game.party_stars(member)
	return "%s Lv.%d%s" % [member.name, int(member.level), " ★%d" % stars if stars > 0 else ""]


func refresh() -> void:
	if not is_instance_valid(visual):
		return
	var pp := _party_profile()
	stats = HeroStats.compute(pp)
	visual.set_mantra_level(int(member.get("level", 1)))
	data = JobData.resolve(StringName(member["class"]), int(pp.adv))
	_label.text = _level_text()
	var sig := _signature()
	if StringName(member["class"]) != _built_class:
		# A class change (rare now: world players play their class from Lv.1): the new body, weapon and pet.
		_built_class = StringName(member["class"])
		_equip_sig = sig
		visual.setup(_built_class, "", true, _party_equip(), _visual_look())
		_sync_raven()
		_class_changed()
	elif sig != _equip_sig:
		_equip_sig = sig
		visual.set_equipment(_party_equip())
		_raise_labels(visual.position.y if mount != null else 0.0)
	mp = minf(mp, float(stats.max_mp))
	var ratio := float(hp) / float(max_hp) if max_hp > 0 else 1.0
	max_hp = int(float(stats.max_hp) * (1.0 + _book.total("hp") + legend_aura()))
	hp = clampi(int(round(ratio * max_hp)), 1 if not _dead else 0, max_hp)
	_update_bar()


## เบ่งเลือด on a companion: its maximum follows the buff (a ceiling, no HP is filled
## in); when it ends the HP above the normal maximum goes.
func _sync_hp_buff() -> void:
	if stats.is_empty():
		return
	var target := int(float(stats.max_hp) * (1.0 + _book.total("hp") + legend_aura()))
	if target == max_hp:
		return
	max_hp = target
	hp = mini(hp, max_hp)
	_update_bar()


func is_dead() -> bool:
	return _dead


func _update_bar() -> void:
	if _bar:
		_bar.set_ratio(float(hp) / float(maxi(1, max_hp)))
		_bar.visible = hp < max_hp and not _dead


## The party's roles give HP or MP back (ClassRoles: พรแห่งแสง, พันธะวิญญาณ, เงามืด).
func role_restore(kind: String, amount: int) -> void:
	if _dead or amount <= 0:
		return
	if kind == "hp":
		if hp < max_hp:
			hp = mini(max_hp, hp + amount)
			_update_bar()
	else:
		mp = minf(float(stats.max_mp), mp + float(amount))


## Monsters hit companions just like the hero.
func take_damage(raw: float, _attacker: Node = null) -> void:
	if _dead or Time.get_ticks_msec() < _invulnerable_until or hero.safe_zone:
		return
	# มังกรขดพิทักษ์: behind the coiled dragon's wall a monster's blow does nothing (CoilWard).
	if CoilWard.blocks(self, _attacker):
		return
	if randf() < minf(float(stats.dodge) + _book.total("dodge") + ClassRoles.dodge_bonus(self), HeroStats.MAX_DODGE):
		BattleVfx.floating_text(field, global_position + Vector3(0, 2.4, 0), "หลบ!", Color("9fe8ff"), 0.8)
		return
	## ★500 buffs: dark fire on it (more taken), aegis_of_eternity's guardian takes its share (AscendBuffsB).
	raw = AscendBuffsB.intercept(self, _book.buffs, raw * AscendBuffsB.taken_mult(self), _attacker)
	var amount := maxi(1, int(round(HeroStats.mitigate(raw, ClassRoles.pierced(_attacker, float(stats.def) * (1.0 + _book.total("def") + legend_aura()))))))
	amount = ClassRoles.guard(self, amount)
	amount = CoilWard.soften(self, amount, _attacker, _book.buffs, float(stats.get("guard", 0.0)))
	amount = BuffBook.absorb(_book.buffs,amount, float(stats.get("guard", 0.0)))
	hp = maxi(0, hp - amount)
	_since_hurt = 0.0
	BattleVfx.other_number(field, global_position + Vector3(0, 2.4, 0), str(amount), Color("ff7a8a"), 1.0)
	visual.flash()
	_update_bar()
	if Time.get_ticks_msec() >= _cast_until:
		visual.action("Hit_A", 1.2)
	if hp <= 0:
		_die()


## Drinks potions when low, from the hero's bag first (own stock refills free in the village).
func _use_potions() -> void:
	if hero.safe_zone:
		member["potions"] = POTION_STOCK
		member["mp_potions"] = MP_POTION_STOCK
		return
	if _potion_cd > 0.0 or Time.get_ticks_msec() < _cast_until:
		return
	var hp_threshold := 0.55 if String(member.get("trait", "")) == "careful" else 0.5
	# Potions are shared with the hero: the bag first, the companion's own free stock after.
	var hp_left := int(member.get("potions", POTION_STOCK))
	var mp_left := int(member.get("mp_potions", MP_POTION_STOCK))
	if float(hp) / float(max_hp) < hp_threshold:
		var value := Game.take_potion_for_ally("hp", max_hp - hp)
		if value > 0:
			_drink_hp(float(value) / float(max_hp))
		elif hp_left > 0:
			member["potions"] = hp_left - 1
			_drink_hp(0.4)
	elif mp < float(stats.max_mp) * 0.2:
		var value := Game.take_potion_for_ally("mp", int(float(stats.max_mp) - mp))
		if value > 0:
			_drink_mp(float(value))
		elif mp_left > 0:
			member["mp_potions"] = mp_left - 1
			_drink_mp(float(stats.max_mp) * 0.5)


func _drink_hp(fraction: float) -> void:
	_potion_cd = 6.0
	heal_fraction(fraction)
	BattleVfx.floating_text(field, global_position + Vector3(0, 3.1, 0), "ดื่มยา!", Color("ff8a9a"), 0.9)
	AudioManager.play_sfx(&"heal", -4.0)


func _drink_mp(amount: float) -> void:
	_potion_cd = 6.0
	mp = minf(float(stats.max_mp), mp + amount)
	BattleVfx.floating_text(field, global_position + Vector3(0, 3.1, 0), "ดื่มยามานา!", Color("7ab0ff"), 0.9)
	AudioManager.play_sfx(&"heal", -4.0)


## A boss or a legend summon mires the companion: half speed for a while.
func apply_slow(seconds: float) -> void:
	if _dead:
		return
	_slow_until = maxi(_slow_until, Time.get_ticks_msec() + int(seconds * 1000.0))


const IceHold := preload("res://combat/ice_hold.gd")
var _ice_left := 0.0


## Stopped dead inside a block of ice (เหมันต์ปะทะอัคคี, IceHold): a player keeps 40 % of the
## time (Mob.ice_hold). It neither walks, fights nor drinks until it breaks.
func ice_hold(seconds: float, cover := 0.0) -> void:
	if _dead or hero.safe_zone or Time.get_ticks_msec() < _invulnerable_until:
		return
	if not iced():
		BattleVfx.floating_text(field, global_position + Vector3(0, 2.7, 0), "แข็ง!", Color("bff4ff"), 0.9)
	_ice_left = maxf(_ice_left, seconds * 0.4)
	ParasolBeam.stop(self)
	IceHold.put(self, _ice_left, cover)


func ice_left() -> float:
	return _ice_left


func iced() -> bool:
	return _ice_left > 0.0 and not _dead


func _summons_alive(skill_id: String) -> int:
	_summons = _summons.filter(func(s): return is_instance_valid(s) and not s.is_dead())
	var n := 0
	for s in _summons:
		if s.skill_id == skill_id:
			n += 1
	return n


## Calls the skill's creatures beside the companion (the same skill's earlier ones are replaced).
func _summon(skill: Dictionary, mult: float) -> void:
	var spec: Dictionary = skill.summon
	_summons = _summons.filter(func(s): return is_instance_valid(s) and not s.is_dead())
	for old in _summons.duplicate():
		if old.skill_id == skill.id:
			old.queue_free()
			_summons.erase(old)
	var count := int(spec.get("count", 1))
	var p_rank := maxi(1, int(_party_profile().get("skills", {}).get(ClassData.rank_id(skill), 1)))
	for i in count:
		if FoxSummon.others(_summons) >= SUMMON_LIMIT:
			break
		var s := Summon.new()
		s.setup(self, String(skill.id), spec, mult * HeroStats.SKILL_POWER, i, count, p_rank)
		field.add_child(s)
		_summons.append(s)


func heal_fraction(fraction: float) -> void:
	if _dead:
		return
	var before := hp
	hp = mini(max_hp, hp + int(float(max_hp) * fraction * AscendBuffsB.heal_mult(self)))
	if hp > before:
		VfxKit.heal(field, global_position)
		BattleVfx.floating_text(field, global_position + Vector3(0, 2.6, 0), "+%d" % (hp - before), Color("6dff9a"), 0.9)
	_update_bar()


func _die() -> void:
	if not _dead and (AscendBuffsB.hold_on(self) or EternalDawnJudgment.spare(self)):
		return
	dismount()
	_dead = true
	_ice_left = 0.0
	target = null
	_revive_timer = 14.0
	visual.hold_last_frame("Death_A")
	_label.text = "%s ล้มแล้ว..." % member.name
	_bar.visible = false
	BattleVfx.floating_text(field, global_position + Vector3(0, 2.8, 0), "ล้มแล้ว!", Color("ff7a8a"), 1.2)
	Game.say("%s ล้มแล้ว! จะลุกขึ้นมาใน %d วินาที" % [member.name, int(_revive_timer)], &"warning")


func _revive() -> void:
	_dead = false
	hp = int(float(max_hp) * 0.6)
	_invulnerable_until = Time.get_ticks_msec() + 2500
	visual.release()
	visual.play("Idle")
	global_position = hero.global_position + Vector3(3.0, 0.3, -0.6).rotated(Vector3.UP, hero.camera_rig.yaw if hero.camera_rig else 0.0)
	_label.text = _level_text()
	VfxKit.level_up(field, global_position)
	BattleVfx.floating_text(field, global_position + Vector3(0, 3.0, 0), "กลับมาสู้!", Color("8ff0ff"), 1.2)
	_update_bar()


func level_up_fx() -> void:
	VfxKit.level_up(field, global_position)
	refresh()


## A buff cast by the hero reaches the companion too.
func receive_party_buff(buff: Dictionary, color: Color, label := "", skill_id := "") -> void:
	var prepared := buff.duplicate()
	if prepared.has("shield"): prepared["shield_left"]=int(max_hp*float(prepared.shield))
	_book.add(prepared, color, label, true, skill_id)
	# Persistent buff halo and the skill silhouette carry this feedback.


func _physics_process(delta: float) -> void:
	if hero == null or not is_instance_valid(hero) or stats.is_empty():
		return
	# A broken move (NaN) puts the companion back beside the hero instead of poisoning the
	# camera, the minimap and every distance check that looks at it.
	if not global_position.is_finite() or not velocity.is_finite():
		velocity = Vector3.ZERO
		global_position = hero.global_position + Vector3(1.5, 0.2, 0.0) if hero.global_position.is_finite() else Vector3.ZERO
	_book.tick(self, not _dead, func(): return BuffAura.measure_top(visual, self))
	## ★500 buffs: sovereign_awakening's drain, zenith_hawkeye's stillness (AscendBuffs).
	AscendBuffs.tick(self, delta)
	## ★500 buffs: halo_of_eternity's regen + cleanse, aegis_of_eternity's regen, dark fire on it (AscendBuffsB).
	AscendBuffsB.tick(self, delta)
	_sync_hp_buff()
	fade_label(delta)
	if _dead:
		velocity.x = 0.0
		velocity.z = 0.0
		velocity.y = -0.5 if is_on_floor() else velocity.y - _gravity * delta
		move_and_slide()
		_revive_timer -= delta
		# In the dragon tomb the fallen stand again at the boss's phase changes only (DragonRun).
		if _revive_timer <= 0.0 and not hero.is_dead() and not DragonBoss.holds_fallen():
			_revive()
		return
	if _ice_left > 0.0:
		_ice_left -= delta
		velocity = Vector3(0.0, -0.5 if is_on_floor() else velocity.y - _gravity * delta, 0.0)
		move_and_slide()
		return
	_since_hurt += delta
	_potion_cd = maxf(0.0, _potion_cd - delta)
	_use_potions()
	var regen := 0.03 if hero.safe_zone else (0.012 if _since_hurt > 5.0 else 0.0)
	if regen > 0.0 and hp < max_hp:
		hp = mini(max_hp, hp + maxi(1, int(float(max_hp) * regen * delta)))
		_update_bar()
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_think -= delta
	mp = minf(float(stats.max_mp), mp + float(stats.max_mp) * 0.02 * delta)
	ClassRoles.regen(self, delta)
	if not cooldowns.is_empty():
		var step := delta * ClassRoles.cd_rate(self)
		for id in cooldowns:
			cooldowns[id] = maxf(0.0, float(cooldowns[id]) - step)
	var casting := Time.get_ticks_msec() < _cast_until
	var desired := Vector3.ZERO
	if _think <= 0.0:
		_think = 0.35
		target = _pick_target()
	# The party raid's boss (RaidBoss): out of its circle warnings first.
	var escape := RaidBoss.danger_escape(global_position) if RaidBoss.active != null else Vector3.INF
	# The dragon tomb's boss (DragonBoss): apart from a marked player, out of the claw's cone.
	if not escape.is_finite() and DragonBoss.active != null:
		escape = DragonBoss.danger_escape(global_position, self)
	# The nine-tailed fox's warnings (FoxGang): out of them, or a stand on safe ground.
	var fox_step := FoxRaid.active.gang.dodge(self, delta) if FoxRaid.active != null and not hero.safe_zone else Vector3.INF
	if escape.is_finite():
		_face(escape, delta, 14.0)
		desired = escape * float(stats.speed) * 1.25
	elif fox_step.is_finite():
		desired = fox_step
	elif not casting:
		if target != null and is_instance_valid(target) and not target.is_dead() and not hero.safe_zone:
			desired = _fight(delta)
		else:
			desired = _follow(delta)
	if mount != null:
		desired *= 1.0 + MountData.speed_bonus(mount.id)
	desired *= ParasolBeam.pace(self)
	velocity.x = lerpf(velocity.x, desired.x, 1.0 - exp(-14.0 * delta))
	velocity.z = lerpf(velocity.z, desired.z, 1.0 - exp(-14.0 * delta))
	velocity.y = -0.5 if is_on_floor() else velocity.y - _gravity * delta
	move_and_slide()
	hero.keep_inside(self, Hero.EDGE_SLACK)
	var speed := Vector3(velocity.x, 0, velocity.z).length()
	# On the top of its walking fortress it stands; the legs walk (WalkingFort).
	if WalkingFort.carry(self):
		return
	if mount != null:
		var lift := MountVisual.carry(mount, visual, _facing, speed, float(stats.speed) * (1.0 + MountData.speed_bonus(mount.id)), "Idle")
		_raise_labels(lift)
	elif speed > 0.6:
		visual.play(ParasolBeam.gait(self, visual), 0.12, clampf(speed / 5.4, 0.8, 1.5))
	else:
		visual.play(_rest_anim())


# --- Riding (MountData, MountVisual) ---------------------------------------------

func is_riding() -> bool:
	return mount != null


## True where this field allows riding (MountData.zone_allows: not the arena, ranked
## duels or the tower; the guild war allows it).
func can_ride_here() -> bool:
	return not (field is Zone) or MountData.zone_allows((field as Zone).data)


## Gets on mount `id` (or swaps the ridden body to it). False when it can't ride now.
func ride_mount(id: String) -> bool:
	if _dead or WalkingFort.of(self) != null or WarGod.active(self) or not MountData.exists(id) or not can_ride_here() or not is_instance_valid(visual):
		return false
	if mount != null:
		if mount.id != id:
			mount.build(id)
		return true
	mount = MountVisual.mount_up(self, self, visual, id, _facing)
	return true


## Back on foot.
func dismount() -> void:
	if mount == null:
		return
	MountVisual.step_down(self, mount, visual, not _dead)
	mount = null
	_raise_labels(0.0)


## The name label and HP bar ride up with the seat.
func _raise_labels(lift: float) -> void:
	if is_instance_valid(_label):
		_label.position.y = LABEL_Y + lift + _crown_lift()
	if is_instance_valid(_bar):
		_bar.position.y = BAR_Y + lift + (visual.crown_lift(LABEL_Y) if is_instance_valid(visual) else 0.0)


## How far the label rises over the worn headpiece or the costume's crown.
func _crown_lift() -> float:
	return maxf(CostumeArt.plate_lift(_costume_id()), visual.crown_lift(LABEL_Y) if is_instance_valid(visual) else 0.0)


## The clip it stands still in (a stall keeper may sit).
func _rest_anim() -> String:
	return "Idle"


## The reward-shop costume this character wears ("" for none; FieldPlayer: world_cosmetics).
func _costume_id() -> String:
	return ""


## The cheap enhancement dressing (HeroVisual.decor_light): the party keeps the full one.
func _light_decor() -> bool:
	return false


func _pick_target() -> Mob:
	if hero.safe_zone:
		return null
	# The dragon tomb (DragonBoss): while the boss hides behind its crystals, the crystals.
	if DragonBoss.active != null:
		var crystal := DragonBoss.priority_target(global_position)
		if crystal != null:
			return crystal
	var stance := String(member.get("stance", "follow"))
	var best: Mob = null
	if stance == "aggressive":
		# บุกลุย: hunts on its own anywhere in the field, however far from the hero (the
		# party shares every kill's EXP wherever it falls, Game.share_party_exp), and
		# spreads out: a monster another member is already on counts as farther away.
		if target != null and is_instance_valid(target) and not target.is_dead() \
				and _flat(target.global_position - global_position).length() < ROAM_REACH:
			return target
		var taken := {}
		for node in get_tree().get_nodes_in_group("companions"):
			if node != self and node is Companion and (node as Companion).target != null:
				taken[(node as Companion).target] = true
		var near_d := ROAM_REACH
		for node in get_tree().get_nodes_in_group("mobs"):
			var m := node as Mob
			if m and not m.is_dead():
				var dd := _flat(m.global_position - global_position).length() + (ROAM_SHARED if taken.has(m) else 0.0)
				if dd < near_d:
					near_d = dd
					best = m
		if best:
			return best
	elif stance == "guard":
		# Only helps with what is attacking the hero.
		if hero.target != null and is_instance_valid(hero.target) and not hero.target.is_dead() and hero.target.hostile:
			return hero.target
		var guard_d := 7.0
		for node in get_tree().get_nodes_in_group("mobs"):
			var m := node as Mob
			if m and not m.is_dead() and m.hostile:
				var dd := _flat(m.global_position - hero.global_position).length()
				if dd < guard_d:
					guard_d = dd
					best = m
		return best
	# A Defender peels first: the monster hitting a party mate (the hero or another member).
	if String(member.get("class", "")) == "defender":
		var peel := _peel_target()
		if peel != null:
			return peel
	if hero.target != null and is_instance_valid(hero.target) and not hero.target.is_dead() \
			and _flat(hero.target.global_position - global_position).length() < 28.0:
		return hero.target
	var best_d := 13.0
	for node in get_tree().get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob == null or mob.is_dead():
			continue
		var d := _flat(mob.global_position - hero.global_position).length() - mob.girth_slack()
		if d < best_d and (mob.hostile or d < 7.0):
			best_d = d
			best = mob
	return best


## The hostile monster nearest the hero that is going for a party mate other than this
## Defender (null when none is): the Defender takes it on and taunts it off.
func _peel_target() -> Mob:
	var best: Mob = null
	var best_d := 14.0
	for node in get_tree().get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob == null or mob.is_dead() or not mob.hostile:
			continue
		var victim: Variant = mob._victim
		if victim == null or not is_instance_valid(victim) or victim == self:
			continue
		if not (victim == hero or (victim is Companion and (victim as Node).is_in_group("companions"))):
			continue
		var d := _flat(mob.global_position - hero.global_position).length()
		if d < best_d:
			best_d = d
			best = mob
	return best


func _follow(delta: float) -> Vector3:
	# Beside the hero (seen from the camera), never between camera and hero: left, right,
	# then a step ahead on either side for the third and fourth party members.
	var spots := [Vector3(-3.0, 0, -0.6), Vector3(3.0, 0, -0.6), Vector3(-2.2, 0, -3.6), Vector3(2.2, 0, -3.6)]
	var yaw := hero.camera_rig.yaw if hero.camera_rig else hero._facing
	var offset: Vector3 = (spots[index % spots.size()] as Vector3).rotated(Vector3.UP, yaw)
	if String(member.get("class", "")) in ["defender", "mechanic"]:
		offset = Vector3(0.9 * float(index % 2) - 0.45, 0, -3.4).rotated(Vector3.UP, yaw)
	var spot := hero.global_position + offset
	var to := _flat(spot - global_position)
	if to.length() > 30.0:
		global_position = spot + Vector3(0, 0.3, 0)
		return Vector3.ZERO
	if to.length() < 0.7:
		return Vector3.ZERO
	var way := to
	# Left behind in the village: round the houses, not into them.
	if hero.safe_zone and hero.field is Zone and (hero.field as Zone).is_town and to.length() > 6.0:
		way = _flat(_way_back.next(global_position, spot) - global_position)
	_face(way, delta, 12.0)
	var speed := float(stats.speed) * (1.35 if to.length() > 5.0 else 1.0) * (1.0 + _book.total("speed"))
	return way.normalized() * minf(speed, to.length() * 6.0)


## Its way to the hero through the village when it fell behind.
var _way_back := TownWalk.new()


func _fight(delta: float) -> Vector3:
	var attack: Dictionary = data.attack
	var to := _flat(target.global_position - global_position)
	var distance := to.length() - target.body_radius()
	var reach := WarGod.reach(self, ChaturSkillData.closing_in(self, WalkingFort.reach(self, float(attack.range)) * 0.85))
	_face(to, delta, 18.0)
	# Careful companions back off towards the hero when badly hurt.
	if String(member.get("trait", "")) == "careful" and float(hp) / float(max_hp) < 0.3 and not hero.is_dead():
		var back := _flat(hero.global_position - global_position)
		if back.length() > 2.5:
			_face(back, delta, 14.0)
			return back.normalized() * float(stats.speed) * 1.2
	if distance > reach:
		return to.normalized() * float(stats.speed) * 1.05 * AscendBuffs.run_mult(self) * AscendBuffsB.run_rate(self) ## ★500 buffs: zenith_hawkeye, aria_of_eternity
	if _try_skills(to.length() - target.girth_slack()):
		return Vector3.ZERO
	if _attack_timer <= 0.0:
		_basic_attack()
	return Vector3.ZERO


## Fights from where it stands: its target in reach is struck, nobody is walked after.
func strike_in_place(delta: float) -> Vector3:
	if target == null or not is_instance_valid(target) or target.is_dead() or hero.safe_zone:
		return Vector3.ZERO
	var to := _flat(target.global_position - global_position)
	_face(to, delta, 18.0)
	if to.length() - target.body_radius() > WarGod.reach(self, WalkingFort.reach(self, float((data.attack as Dictionary).range)) * 0.85) or Time.get_ticks_msec() < _cast_until:
		return Vector3.ZERO
	if not _try_skills(to.length() - target.girth_slack()) and _attack_timer <= 0.0:
		_basic_attack()
	return Vector3.ZERO


func _face(direction: Vector3, delta: float, rate: float) -> void:
	if direction.length_squared() < 0.0001:
		return
	_facing = lerp_angle(_facing, atan2(direction.x, direction.z), 1.0 - exp(-rate * delta))
	visual.rotation.y = _facing


func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v


# Whom the companion looks after is the hero; a world player (FieldPlayer) answers
# these for itself.
func _visual_look() -> Dictionary:
	return Game.party_look(member)


func _party_profile() -> Dictionary:
	return Game.party_profile(member)


func _party_equip() -> Dictionary:
	return Game.party_equip(member)


## The HP share of whoever the companion protects.
func _ally_hp_ratio() -> float:
	return float(Game.profile.hp) / float(maxi(1, hero.stats.max_hp))


## Whether there is a fight worth a buff or a summon.
func _in_combat() -> bool:
	return hero.target != null


func _heal_allies(fraction: float) -> void:
	hero.receive_heal(fraction)


## A party buff (BuffBook.reaches_party: a Priest's, a Bard's song or buff, เบ่งเลือด's max
## HP) reaches the whole party: the hero, the other members and every summon too.
func _buff_allies(buff: Dictionary, color: Color, label: String, skill_id: String) -> void:
	hero.receive_buff(buff, color, label, true, skill_id)
	if not is_inside_tree():
		return
	for node in get_tree().get_nodes_in_group("companions") + get_tree().get_nodes_in_group("summons"):
		if node != self and is_instance_valid(node) and node.has_method("receive_party_buff") and not node.is_dead():
			node.receive_party_buff(buff, color, label, skill_id)


## A self buff (any class but the Priest and the Bard) reaches the caster's own summons only.
func _buff_own_summons(buff: Dictionary, color: Color, label: String, skill_id: String) -> void:
	for s in _summons:
		if is_instance_valid(s) and s.has_method("receive_party_buff") and not s.is_dead():
			s.receive_party_buff(buff, color, label, skill_id)


## The song the party plays (the hero's song slot holds it), or {}.
func _song_entry() -> Dictionary:
	return hero.song_entry()


func _song_left() -> float:
	return hero.song_left()


## The buffs the party's song slots are counted on (the hero's).
func _song_buffs() -> Array:
	return hero.song_buffs()


## Whether a song of `family` may go in now: its family's slot is free, or the song
## there (the one it would take over from) is not the player's own and, unless
## `urgent`, is about to end.
func _song_slot_open(family: String, urgent: bool) -> bool:
	var there := BuffBook.song_to_replace(_song_buffs(), family)
	if there.is_empty():
		return true
	if not bool(there.get("ally", false)):
		return false
	return urgent or float(there.until) - float(Time.get_ticks_msec()) < 10000.0


## Whether the song playing is the hero's own: an AI Bard never sings over a player's song.
func _hero_sings() -> bool:
	var song := _song_entry()
	return not song.is_empty() and not bool(song.get("ally", false))


# ---------------------------------------------------------------------------
# Attacks
# ---------------------------------------------------------------------------

func _buffed_atk() -> float:
	return float(stats.atk) * (1.0 + _book.total("atk") + legend_aura())


## True while this member wears the Legendary Guild Wings (LegendWings): the hero near it
## gets the aura (Hero.refresh_stats); its own stats carry it (HeroStats.compute).
func wears_legend_wings() -> bool:
	return LegendWings.is_item(_party_equip().get("wings"))


## The Legendary Guild Wings' aura on this member from the hero: the hero wears a pair
## within LegendWings.AURA_RANGE (0 otherwise).
func legend_aura() -> float:
	if hero == null or not is_instance_valid(hero) or not Game.has_profile or not LegendWings.worn(Game.profile):
		return 0.0
	return LegendWings.AURA if global_position.distance_to(hero.global_position) <= LegendWings.AURA_RANGE else 0.0


func _basic_attack() -> void:
	# As the four-armed war god (the Lancer's Chatur skill) its spears strike by themselves.
	if WarGod.active(self):
		_attack_timer = 0.2
		return
	var attack: Dictionary = data.attack
	## ★500 buff: aria_of_eternity — attack speed (AscendBuffsB.attack_rate).
	_attack_timer = float(attack.interval) * 1.05 / AscendBuffsB.attack_rate(_book.buffs)
	var anims: Array = attack.anims
	var clip: String = WalkingFort.gesture(self, anims[_combo % anims.size()])
	_combo += 1
	# (Beside its own beam: no swing, no stop, as the hero's.)
	if not ParasolBeam.running(self):
		visual.action(clip, maxf(visual.anim.get_animation(clip).length / (float(attack.interval) * 0.9), 1.0) if visual.has_clip(clip) else 1.0)
		_cast_until = Time.get_ticks_msec() + int(float(attack.hit_delay) * 1000.0) + 60
	var mob_ref: WeakRef = weakref(target)
	var color: Color = attack.get("color", Color.WHITE)
	# From the top of its walking fortress the great gun fires the blow.
	if WalkingFort.great_gun(self, target, float(attack.hit_delay), func(foe: Node3D):
		if foe is Mob and not (foe as Mob).is_dead():
			_deal(foe as Mob, float(attack.mult), color, attack.vfx, true, null)):
		return
	get_tree().create_timer(float(attack.hit_delay)).timeout.connect(func():
		var mob: Mob = mob_ref.get_ref() as Mob
		if mob == null or mob.is_dead() or not is_instance_valid(self) or iced():
			return
		if bool(attack.projectile):
			# The gunslinger loads a rune round with every shot (RuneChamber), the same rule as the hero's.
			var basic := float(attack.mult) * RuneChamber.basic_mult(self)
			RuneChamber.on_basic(self)
			_shoot(mob, basic, color, attack.vfx, null)
		else:
			_deal(mob, float(attack.mult), color, attack.vfx, true, null)
	, CONNECT_ONE_SHOT)


func _judgment_hit(victim: Node3D, skill: Dictionary) -> void:
	if is_instance_valid(victim) and victim is Mob and not victim.is_dead():
		_deal(victim, float(skill.mult), skill.color, skill.vfx, false, skill)


func _shoot(mob: Mob, mult: float, color: Color, vfx: StringName, skill: Variant) -> void:
	var from := visual.skill_emission_position() if skill is Dictionary else global_position + Vector3(0, 1.3, 0) + Vector3(sin(_facing), 0, cos(_facing)) * 0.6
	var to := mob.hit_point()
	var flight := clampf(from.distance_to(to) / 22.0, 0.1, 0.5)
	if skill is Dictionary and not skill.is_empty():
		SkillTableau.flight(field, skill, from, to, flight, 0.85)
	elif String(member["class"]) == "archer":
		VfxKit.arrow(field, color, from, to, flight)
	elif StringName(member["class"]) == RuneChamber.CLASS:
		var side := RuneChamber.next_side(self)
		flight = GunslingerSkillArt.basic_shot(field, self, global_position, _facing, to, side, RuneChamber.basic_mult(self) > 1.0)
		SkillSound.gun_shot(self, side, false)
	elif StringName(member["class"]) == LunarPhase.CLASS:
		flight = LunarSkillArt.basic_throw(field, self, global_position, _facing, to, LunarPhase.shown(self))
		SkillSound.moon_throw(self, false)
	elif StringName(member["class"]) == &"parasol":
		flight = ParasolSkillArt.basic_bolt(field, self, global_position, _facing, to)
		SkillSound.petal_flick(self, false)
	elif StringName(member["class"]) == &"bard" and BardSkillArt.basic_note(field, from, to, flight):
		pass # a plucked note flies in the plain bolt's place, on its clock
	else:
		VfxKit.projectile(field, color, from, to, flight, 0.35, VfxKit.variant_for(vfx))
	var mob_ref: WeakRef = weakref(mob)
	get_tree().create_timer(flight).timeout.connect(func():
		var victim: Mob = mob_ref.get_ref() as Mob
		if victim != null and not victim.is_dead():
			_deal(victim, mult, color, vfx, false, skill)
	, CONNECT_ONE_SHOT)


func _deal(mob: Mob, mult: float, color: Color, _vfx: StringName, melee: bool, skill: Variant, art := true) -> void:
	if not art and (not is_instance_valid(mob) or mob.is_dead()):
		return
	var raw := _buffed_atk() * mult * randf_range(0.92, 1.08)
	if skill is Dictionary and not skill.is_empty():
		raw *= HeroStats.SKILL_POWER
		raw *= MuayThai.finisher(self, skill.get("fx", {}))
		raw *= RuneChamber.hit_mult(self, mob, skill.get("fx", {}))
	raw *= ClassRoles.outgoing(self, mob)
	## ★500 buffs: zenith_hawkeye's readied shot / veil_of_eternity's hunt — a sure crit (AscendBuffs).
	var sure := AscendBuffs.take_sure_crit(self, mob)
	var crit := sure >= 0.0 or randf() < float(stats.crit) * (1.0 + legend_aura()) + _book.total("crit") + ClassRoles.crit_bonus(self)
	if crit:
		raw *= HeroStats.CRIT_DAMAGE + maxf(sure, 0.0)
	var amount := maxi(1, int(round(HeroStats.mitigate(raw, ClassRoles.pierced(self, float(mob.stats.def))))))
	if not art:
		pass
	elif skill is Dictionary and not skill.is_empty():
		SkillTableau.contact(field, skill, mob.hit_point(), crit)
	else:
		VfxKit.impact(field, mob.hit_point(), color if color != Color.WHITE else Color("fff0c0"), 1.3 if crit else 0.9)
	damage_dealt += amount
	# Its numbers are drawn as someone else's (smaller, dimmer, capped): the hero's own read first.
	BattleVfx.dealing_other = true
	var killed := mob.take_hit(amount, crit, color, self)
	BattleVfx.dealing_other = false
	ClassRoles.after_hit(self, mob, amount)
	RavenForm.struck(self)
	## ★500 buff: crown_of_dual_realms — the hit sets dark fire (AscendBuffsB).
	AscendBuffsB.after_hit(self, _book.buffs, mob, _buffed_atk() * RavenForm.dealt(self))
	if skill is Dictionary and not skill.is_empty():
		MuayThai.skill_fx(self, mob, skill.get("fx", {}))
	if killed:
		AscendBuffs.on_kill(self, mob) ## ★500 buff: veil_of_eternity
		return
	if melee:
		mob.knock_back(global_position, 2.5)
	if skill is Dictionary:
		var fx: Dictionary = skill.get("fx", {})
		if fx.has("repel"):
			mob.shove_out(global_position, Mob.REPEL_DISTANCE)
		if fx.has("pull"):
			mob.pull_in(global_position, Mob.PULL_DISTANCE)
		if fx.get("raven_mark") is Array:
			ClassRoles.raven_mark(self, mob, fx.raven_mark)
		if fx.has("stun"):
			mob.apply_stun(float(fx.stun))
		if fx.has("taunt") and mob.has_method("taunt"):
			# A Defender companion draws the fight off the hero.
			mob.taunt(self, float(fx.taunt))
		if fx.get("shred") is Array:
			mob.apply_shred(float(fx.shred[0]), float(fx.shred[1]))
		if fx.get("weaken") is Array:
			mob.apply_weaken(float(fx.weaken[0]), float(fx.weaken[1]))
		if fx.has("slow"):
			mob.apply_slow(float(fx.slow))
		if fx.has("burn"):
			mob.apply_burn(HeroStats.burn_dps(_buffed_atk() * RavenForm.dealt(self), float(fx.burn[0]), float(mob.stats.def)), float(fx.burn[1]))
			mob.burn_source = self


## The raven goes for this member's target while it fights (DarkRaven).
func raven_target() -> Mob:
	if _dead or not is_instance_valid(target) or target.is_dead():
		return null
	return target if _flat(target.global_position - global_position).length() <= 16.0 + target.girth_slack() else null


func raven_strike(mob: Mob, group := false) -> void:
	if _dead or not is_instance_valid(mob) or mob.is_dead():
		return
	if group:
		for other in DarkRaven.pack(get_tree(), mob.global_position, DarkRaven.GROUP_RADIUS):
			_deal(other, Hero.RAVEN_MULT * Hero.GROUP_SHARE, DarkRaven.VIOLET, &"slash", false, null)
		return
	_deal(mob, Hero.RAVEN_MULT, DarkRaven.VIOLET, &"slash", false, null)


func _mobs_near(center: Vector3, radius: float) -> Array[Mob]:
	var out: Array[Mob] = []
	for node in get_tree().get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob and not mob.is_dead() and _flat(mob.global_position - center).length() <= radius + mob.body_radius():
			out.append(mob)
	return out


# ---------------------------------------------------------------------------
# Skills
# ---------------------------------------------------------------------------

## Picks a skill worth using right now. Returns true when one was started.
func _try_skills(distance: float) -> bool:
	# (It never puts out its own beam.)
	if Time.get_ticks_msec() < _cast_until or ParasolBeam.running(self):
		return false
	var hero_hp := _ally_hp_ratio()
	var best: Dictionary = {}
	var best_score := 0.0
	for skill in _bar_skills():
		var ascend := AscendSkillData.is_ascend(skill)
		if float(cooldowns.get(skill.id, 0.0)) > 0.0 or mp < float(skill.mp):
			continue
		var score := _ascend_score(skill, distance) if ascend else _score(skill, distance, hero_hp)
		if score > best_score:
			best_score = score
			best = skill
	if best.is_empty():
		return false
	_cast(best)
	return true


## The skills on this member's bar, under the hero's limit: three buffs (the Ascension's
## in place of the kit's last one) and ClassData.ai_bar's eight others. Kept until its
## level, stars or full Chatur set change.
func _bar_skills() -> Array:
	var stars := Game.party_stars(member)
	# (Asked every step of a fight: only what it wears is read, not its whole sheet.)
	var full := stars >= ChaturSkillData.STAR and ChaturGear.worn_count(_party_equip(), String(member["class"])) >= ChaturSkillData.FULL
	var key := [int(member.level), stars, ascended(), full]
	if key == _loadout_key:
		return _loadout
	_loadout_key = key
	var kit := _buff_kit().duplicate()
	var out: Array = []
	for skill in data.skills:
		var known := false
		if ChaturSkillData.is_chatur(skill):
			known = full and stars >= int(skill.star) and int(skill.get("level", 1)) <= int(member.level)
		elif AscendSkillData.is_ascend(skill):
			known = ascended() and int(skill.get("level", 1)) <= int(member.level)
			if known and ClassData.in_buff_slot(skill):
				out = _one_buff_less(out, kit)
		else:
			known = ClassData.ai_allows(skill, kit) and not skill.has("star") and ClassData.knows(skill, int(member.level) + 9, _tier(), 0)
		if known:
			out.append(skill)
	_loadout = ClassData.ai_bar(out)
	return _loadout


## [param skills] with room for one more buff: with three on already, the kit's last pick
## (never the class's signature) goes.
func _one_buff_less(skills: Array, kit: Array) -> Array:
	var buffs := skills.filter(func(s): return ClassData.in_buff_slot(s) and not ClassData.is_signature(s))
	if skills.filter(func(s): return ClassData.in_buff_slot(s)).size() < ClassData.BUFF_SLOTS or buffs.is_empty():
		return skills
	buffs.sort_custom(func(a, b): return kit.find(ClassData.rank_id(a)) > kit.find(ClassData.rank_id(b)))
	return skills.filter(func(s): return s != buffs[0])


func ascended() -> bool:
	var level := int(member.get("level", 1))
	var stars := Game.party_stars(member)
	if level < Game.MAX_LEVEL or stars < JobData.ASCEND_STARS:
		return false
	var now := Time.get_ticks_msec() * 0.001
	if level != _ascend_level or stars != _ascend_stars or now - _ascend_at >= ASCEND_RECHECK:
		_ascend_level = level
		_ascend_stars = stars
		_ascend_at = now
		_ascend_ok = WorldPlayers.ascended_of(member)
	return _ascend_ok


func skill_rank(skill: Dictionary) -> int:
	return maxi(1, int(_party_profile().get("skills", {}).get(ClassData.rank_id(skill), 1)))


func ult_ok(cast_field: Node) -> bool:
	if _dead or is_queued_for_deletion() or not is_inside_tree():
		return false
	if not is_instance_valid(cast_field) or field != cast_field or get_parent() != cast_field:
		return false
	if is_in_group("companions") and is_instance_valid(hero) and hero.safe_zone:
		return false
	return true


func _ascend_score(skill: Dictionary, distance: float) -> float:
	if not AscendSkillData.is_ult(skill):
		if not _in_combat() or BuffBook.contains(_book.buffs, String(skill.id), false):
			return 0.0
		return 9.0
	if target == null or not is_instance_valid(target) or target.is_dead():
		return 0.0
	var reach := float(skill.get("radius", 10.0))
	var burst := String(skill.shape) == "burst"
	if distance > (float(skill.get("near", reach)) + target.body_radius() if burst else float(skill.get("range", 13.0))):
		return 0.0
	var now := Time.get_ticks_msec()
	if _ult_wait_since < 0:
		_ult_wait_since = now
	var near := _mobs_near(global_position if burst else target.global_position, reach)
	if CoilWard.is_skill(skill):
		var hostile := near.filter(func(m): return m.hostile or m == target)
		return 9.5 if CoilWard.worth(self, hostile.size(), hostile.any(func(m): return m.is_boss or bool(m.template.get("elite", false))), minf(_ally_hp_ratio(), float(hp) / float(maxi(1, max_hp)))) else 0.0
	var worthy := target.is_boss or bool(target.template.get("elite", false)) or near.size() >= ULT_PACK
	for mob in near:
		worthy = worthy or mob.is_boss
	if worthy:
		return 9.5
	return 7.0 if now - _ult_wait_since >= int(ULT_PATIENCE * 1000.0) else 0.0


## The three buff skills this party member brings (ClassData.ai_buff_kit).
func _buff_kit() -> Array:
	var lv := int(member.get("level", 1)) + 9
	if _kit_level != lv:
		_kit_level = lv
		_kit = ClassData.ai_buff_kit(StringName(member["class"]), lv, String(member.get("name", "")))
	return _kit


## Companions advance on their own: job at Lv.20, master at Lv.40.
func _tier() -> int:
	return 1 + JobData.adv_for_level(int(member.level))


func _score(skill: Dictionary, distance: float, hero_hp: float) -> float:
	var fx: Dictionary = skill.get("fx", {})
	if BuffBook.is_song_skill(skill):
		return _song_score(skill, hero_hp)
	var score := _shape_score(skill, distance, hero_hp)
	# A marking skill (shred / weaken) opens the fight while the target is unmarked,
	# and waits behind the other skills while its marks are still up.
	if Mob.carries_mark(fx) and _mark_in_reach(skill, distance):
		if Mob.lacks_mark(target, fx, 1.0):
			return maxf(score, 6.5) + (0.5 if target.is_boss else 0.0)
		return maxf(0.5, score - 2.0)
	return score


## A song for the party (an attack and a ward song play together): never one already
## playing with 10 s left,
## never over the player's own song, the strongest attack song first in a fight, and a
## healing song at once when the hero is badly hurt.
func _song_score(skill: Dictionary, hero_hp: float) -> float:
	var fx: Dictionary = skill.fx
	var playing := BuffBook.song_left_of(_song_buffs(), String(skill.id))
	var family := BuffBook.skill_song_family(skill)
	if fx.has("heal") and hero_hp < 0.45 and playing <= 0.0 and _song_slot_open(family, true):
		return 10.0
	if playing >= 10.0 or not _in_combat() or not _song_slot_open(family, false):
		return 0.0
	return 7.0 + float(fx.buff.get("atk", 0.0)) + 0.5 * float(fx.buff.get("crit", 0.0)) + 0.001 * float(member.get("level", 1))


## Whether a marking skill would reach the target now (a burst needs a monster in its ring).
func _mark_in_reach(skill: Dictionary, distance: float) -> bool:
	if target == null or not is_instance_valid(target) or target.is_dead():
		return false
	if String(skill.shape) == "burst":
		return not _mobs_near(global_position, float(skill.radius)).is_empty()
	return distance <= float(skill.get("range", 3.0))


## บุกลุย: how far from itself a party member looks for monsters, and how much farther a
## monster another member already fights counts (so the party spreads out).
const ROAM_REACH := 70.0
const ROAM_SHARED := 18.0
## How far a party member may drift from the hero before an AI Dark Lord recalls it.
const RECALL_DISTANCE := 14.0
## An AI Dark Lord hunting on its own (บุกลุย) this far from the hero, with at least
## RALLY_PACK monsters on it, summons the hero and the party to its fight (MU style).
const RALLY_PACK := 3
const RALLY_PACK_RADIUS := 8.0
## Which way the next Summon goes: "hero" pulls the party to the hero, "self" pulls the
## hero and the party to this Dark Lord (_rally_to_me).
var _recall_mode := "hero"


## The Summon (recall) skill this member knows, {} for none (not a Dark Lord, too low).
func summon_skill() -> Dictionary:
	for skill in _bar_skills():
		if (skill as Dictionary).get("fx", {}).has("recall"):
			return skill
	return {}


## The rally button (รวมพล, HUD): Summon now, the party to the hero. "" when it was cast,
## else why not (Thai).
func order_summon() -> String:
	var skill := summon_skill()
	if skill.is_empty():
		return "ยังไม่มีสกิล Summon"
	if _dead:
		return "ล้มอยู่"
	var wait := float(cooldowns.get(skill.id, 0.0))
	if wait > 0.0:
		return "พร้อมในอีก %d วินาที" % ceili(wait)
	if mp < float(skill.mp):
		return "มานาไม่พอ"
	_recall_mode = "hero"
	_cast(skill)
	return ""


## Hunting on its own (บุกลุย) far from the hero, deep in a pack, while the hero has
## nothing to fight: worth summoning the hero and the party here.
func _rally_to_me() -> bool:
	if String(member.get("stance", "follow")) != "aggressive":
		return false
	if hero == null or not is_instance_valid(hero) or hero.safe_zone or hero.is_dead():
		return false
	if global_position.distance_to(hero.global_position) <= RECALL_DISTANCE:
		return false
	if _mobs_near(global_position, RALLY_PACK_RADIUS).size() < RALLY_PACK:
		return false
	return hero.mobs_in_range(7.0).is_empty()


## A party member (this one included) far from the hero, outside the village.
func _straggler() -> bool:
	if hero == null or not is_instance_valid(hero) or hero.safe_zone or hero.is_dead():
		return false
	for node in get_tree().get_nodes_in_group("companions"):
		var ally := node as Node3D
		# A member hunting on its own (บุกลุย) is meant to be far away.
		if ally is Companion and String((ally as Companion).member.get("stance", "follow")) == "aggressive":
			continue
		# Nor one told to wait where it stands (รอตรงนี้).
		if ally is FieldPlayer and (ally as FieldPlayer).hold_at.is_finite():
			continue
		if is_instance_valid(ally) and ally.global_position.distance_to(hero.global_position) > RECALL_DISTANCE:
			return true
	return false


func _shape_score(skill: Dictionary, distance: float, hero_hp: float) -> float:
	var fx: Dictionary = skill.get("fx", {})
	# Summon (recall) is never a reflex: an AI Dark Lord casts it on purpose, to pull
	# back a party member who has fallen far behind the hero.
	if fx.has("recall"):
		if _straggler():
			_recall_mode = "hero"
			return 9.5
		if _rally_to_me():
			_recall_mode = "self"
			return 9.6
		return 0.0
	# A provoke is worth most while the hero is the one being hurt.
	if fx.has("taunt") and (hero_hp < 0.6 or RaidBoss.wants_taunt(self, target) or DragonBoss.wants_taunt(self, target)) and distance <= float(skill.get("range", skill.get("radius", 3.0))) + 1.0:
		return 8.5
	# The dragon's claw is aimed at an unprotected mate: a party defence buff (a Priest's) now.
	if String(skill.shape) == "self" and fx.get("buff") is Dictionary and float(fx.buff.get("def", 0.0)) > 0.0 \
			and BuffBook.reaches_party(fx.buff) and DragonBoss.wants_ward(self):
		return 9.2
	if LunarPhase.is_lunar(self):
		hero_hp = minf(hero_hp, LunarPhase.lowest_hp(self))
		if LunarPhase.is_flip(skill):
			return LunarPhase.flip_score(self, hero_hp)
	match String(skill.shape):
		"summon":
			# A summoner companion fights through its creatures: call them as soon as there is a fight.
			if not _in_combat() or _summons_alive(String(skill.id)) > 0 or FoxSummon.others(_summons) >= SUMMON_LIMIT:
				return 0.0
			return 9.0 + float(skill.get("mult", 1.0)) * 0.2
		"self":
			# The Priest's Prayer heals its caster alone: for its own low HP only.
			if BuffBook.is_own_heal(skill):
				return 10.0 if float(hp) / float(max_hp) < 0.55 else 0.0
			# A stance (self_only) counts as a plain buff even when it also heals: its heal is its own.
			var stance := fx.get("buff") is Dictionary and BuffBook.is_self_only(fx.buff)
			if fx.has("heal") and ((hero_hp < 0.55 and not stance) or float(hp) / float(max_hp) < 0.45):
				return 10.0
			if fx.has("buff") and (not fx.has("heal") or stance) and BuffBook.group_count(_book.buffs, false) < BuffBook.own_limit(member.get("class", "")) and not BuffBook.contains(_book.buffs, String(skill.id), false) and _in_combat():
				return 6.0
			if fx.has("buff") and fx.has("heal") and hero_hp < 0.7:
				return 8.0
			return 0.0
		"burst":
			var n := _mobs_near(global_position, float(skill.radius)).size()
			return 3.0 + n * 1.5 if n >= 2 else 0.0
		"blast":
			var n := _mobs_near(target.global_position, float(skill.radius)).size()
			if distance > float(skill.range):
				return 0.0
			return 3.0 + n * 1.5 if n >= 2 else 1.0
		"beam":
			return ParasolBeam.score(self, skill, target, distance, 1.0)
		_:
			if distance > float(skill.get("range", 3.0)):
				return 0.0
			return 2.5 + float(skill.get("mult", 1.0)) * 0.2


func _cast(skill: Dictionary) -> void:
	## ★500 buff: arcane_singularity — an echo (AscendBuffs) costs no MP or cooldown.
	if not AscendBuffs.echoing(self):
		mp -= float(skill.mp)
		var cd := float(skill.cd) * 1.15
		cooldowns[skill.id] = minf(cd, ClassData.SKILL_CD_MAX) if ClassData.cd_capped(skill) else (float(skill.cd) if SkillRank.cd_fixed(skill) else cd)
		ParasolBeam.stop(self)
		AscendBuffs.roll_echo(self, skill)
	# The gunslinger's Rune Chamber: a rune skill spends the loaded rounds (RuneChamber).
	skill = RuneChamber.prime(self, skill)
	skill = LunarPhase.prime(self, skill)
	if skill.has("moon_heal_now"):
		var moon := float(skill.moon_heal_now) * ClassData.ai_heal_mult(StringName(member["class"]))
		_heal_allies(moon)
		heal_fraction(moon)
	var delay := float(skill.hit_delay)
	visual.skill_action(skill, delay)
	_cast_until = Time.get_ticks_msec() + int(delay * 1000.0) + 90
	_attack_timer = maxf(_attack_timer, delay + 0.2)
	var ult := AscendSkillData.is_ult(skill)
	if ult:
		_ult_wait_since = -1
		_cast_until = Time.get_ticks_msec() + int((delay + AscendUlt.lead(skill)) * 1000.0)
		_attack_timer = maxf(_attack_timer, delay + AscendUlt.lead(skill))
		_ult_art = AscendUlt.ai_art_room(delay + AscendUlt.lead(skill))
	var color: Color = skill.color
	var aim := target.global_position if target and is_instance_valid(target) else global_position + Vector3(sin(_facing), 0, cos(_facing)) * 4.0
	var snapshot: WeakRef = weakref(target) if is_instance_valid(target) else null
	if ParasolBeam.is_beam(skill):
		BattleVfx.floating_text(field, global_position + Vector3(0, 2.9, 0), String(skill.name), color, 0.5)
		ParasolBeam.open(self, skill, target if is_instance_valid(target) else null, delay)
		return
	if not ult or _ult_art:
		SkillShow.anticipate(field, skill, global_position, delay, aim, visual)
	var cast_sound := SkillSound.cast(skill)
	if cast_sound != &"skill_start":
		AudioManager.play_sfx(cast_sound, -8.0)
	if String(skill.id) == "judgment_ray":
		JudgmentRaySequence.launch(field, self, target, delay, _judgment_hit.bind(skill), visual)
		return
	if ult:
		pass
	elif skill.shape == "blast":
		SkillInk.telegraph(field, skill, Vector3(aim.x, global_position.y, aim.z), float(skill.radius), delay + (0.5 if skill.vfx == &"fireball" else 0.0))
	elif skill.shape == "burst":
		SkillInk.telegraph(field, skill, global_position, float(skill.radius), delay)
	BattleVfx.floating_text(field, global_position + Vector3(0, 2.9, 0), String(skill.name), color, 0.5)
	var cast := create_tween()
	cast.tween_interval(delay)
	cast.tween_callback(_finish_cast.bind(skill, snapshot, aim, weakref(field)))


func _finish_cast(skill: Dictionary, target_ref: WeakRef, aim: Vector3, field_ref: WeakRef) -> void:
	var cast_field := field_ref.get_ref() as Node3D
	if _dead or iced() or not is_instance_valid(cast_field) or cast_field != field or cast_field.is_queued_for_deletion():
		return
	var mob := target_ref.get_ref() as Mob if target_ref != null else null
	_resolve(skill, mob, aim)


func _resolve(skill: Dictionary, mob: Mob, aim: Vector3) -> void:
	if _dead or not is_instance_valid(field) or field.is_queued_for_deletion():
		return
	if ParasolBeam.is_beam(skill):
		ParasolBeam.open(self, skill, mob)
		return
	var color: Color = skill.color
	if String(skill.id) == "judgment_ray":
		JudgmentRaySequence.launch(field, self, mob, 0.001, _judgment_hit.bind(skill))
		return
	var mult := float(skill.get("mult", 0.0))
	var origin := visual.skill_emission_position()
	var forward := Vector3(sin(_facing), 0, cos(_facing))
	var alive := is_instance_valid(mob) and not mob.is_dead()
	if AscendSkillData.is_ult(skill):
		_resolve_ult(skill, mob if alive else null, aim)
		return
	var show_center := global_position
	if alive and String(skill.shape) in ["single", "chain", "fan", "blast"]:
		show_center = Vector3(mob.global_position.x, 0.0, mob.global_position.z)
	if String(skill.id) not in ["armageddon", "thunder_storm"]:
		# Companion fire blasts currently land at 0.5 s; other companion areas
		# resolve immediately. Share the art while respecting that real clock.
		var landing := 0.5 if String(skill.shape) == "blast" and skill.vfx == &"fireball" else 0.0
		SkillShow.play(field, skill, show_center, global_position, landing)
	MuayThai.ring_show(self, skill, show_center)
	var landing_sound := SkillSound.landing(skill)
	if landing_sound != &"":
		AudioManager.play_sfx(landing_sound, -8.0)
	match String(skill.shape):
		"self":
			_apply_self(skill)
		"summon":
			_summon(skill, mult)
		"single":
			if not alive:
				return
			if bool(skill.get("projectile", false)):
				_shoot(mob, mult, color, skill.vfx, skill)
			else:
				_deal(mob, mult, color, skill.vfx, true, skill)
				if skill.has("pierce"):
					var spec: Dictionary = skill.pierce
					for extra in Pierce.victims(get_tree(), global_position, mob.global_position, spec, mob):
						_deal(extra, mult * float(spec.get("k", 0.7)), color, skill.vfx, true, skill)
				elif skill.has("splash"):
					for other in _mobs_near(global_position, float(skill.length) + float(skill.radius)):
						var share := 0.0 if other == mob else Pierce.splash_share(skill, global_position, mob.global_position, other)
						if share > 0.0:
							_deal(other, mult * share, color, skill.vfx, false, skill)
		"fan":
			var list := _mobs_near(global_position, float(skill.range))
			if alive:
				list.erase(mob)
				list.push_front(mob)
			# A converging fan (the Dark Lord's ravens) sends the shots left over to the target.
			var shots := int(skill.hits) if alive and bool(skill.get("converge", false)) else mini(int(skill.hits), list.size())
			for i in shots:
				_shoot(list[i] if i < list.size() else mob, mult, color, skill.vfx, skill)
		"chain":
			var hit: Array[Mob] = []
			var current: Mob = mob if alive else null
			var from := origin
			for i in int(skill.hits):
				if current == null or not is_instance_valid(current) or current.is_dead():
					break
				SkillTableau.link(field, skill, from, current.hit_point())
				_deal(current, mult * pow(0.85, i), color, skill.vfx, false, skill)
				hit.append(current)
				from = current.hit_point()
				var next: Mob = null
				var best := 7.0
				for other in _mobs_near(current.global_position, 7.0):
					if not hit.has(other) and other.global_position.distance_to(current.global_position) < best:
						best = other.global_position.distance_to(current.global_position)
						next = other
				current = next
		"burst":
			var radius := float(skill.radius)
			for victim in _mobs_near(global_position, radius + 0.6):
				_deal(victim, mult, color, skill.vfx, true, skill)
			var fx: Dictionary = skill.get("fx", {})
			if fx.has("heal"):
				var weak := ClassData.ai_heal_mult(StringName(member["class"]))
				_heal_allies(float(fx.heal) * 0.6 * weak)
				heal_fraction(float(fx.heal) * 0.6 * weak)
		"blast":
			var center := Vector3(aim.x, 0.0, aim.z)
			if alive:
				center = Vector3(mob.global_position.x, 0.0, mob.global_position.z)
			var radius := float(skill.radius)
			if String(skill.id) == "thunder_storm":
				ThunderStormSequence.launch(field, self, center, radius, _storm_candidates, _storm_hit.bind(skill, mult))
			elif String(skill.id) == "armageddon":
				ArmageddonSequence.launch(field, self, center, radius, mult, _armageddon_impact.bind(skill))
			elif skill.vfx == &"fireball":
				VfxKit.meteor(field, center, color, 0.5, radius, func(): _blast(skill, center, radius, mult), String(skill.id) == "hell_meteor", GodSkillArt.owns(skill))
			else:
				_blast(skill, center, radius, mult)


func _resolve_ult(skill: Dictionary, mob: Mob, aim: Vector3) -> void:
	var at := mob.global_position if mob != null else aim
	at.y = 0.0
	if AscendUlt.handles(skill) and AscendUlt.ally_cast(self, skill, at, mob):
		return
	var mult := float(skill.get("mult", 0.0)) * SkillRank.power(skill_rank(skill))
	var color: Color = skill.color
	var burst := String(skill.shape) == "burst"
	var center := Vector3(global_position.x, 0.0, global_position.z) if burst else at
	if _ult_art:
		SkillShow.play(field, skill, center, global_position)
	MuayThai.ring_show(self, skill, center)
	var landing_sound := SkillSound.landing(skill)
	if landing_sound != &"":
		AudioManager.play_sfx_at(center, landing_sound, -8.0)
	var radius := float(skill.get("radius", 10.0)) + (0.6 if burst else 0.0)
	for victim in _mobs_near(center, radius):
		_deal(victim, mult, color, skill.vfx, true, skill, _ult_art)


func _armageddon_impact(index: int, center: Vector3, radius: float, mult: float, skill: Dictionary) -> void:
	if _dead or not is_instance_valid(field) or field.is_queued_for_deletion():
		return
	_blast(skill, center, radius, mult, index == 0)


func _blast(skill: Dictionary, center: Vector3, radius: float, mult: float, knockback := true) -> void:
	for victim in _mobs_near(center, radius):
		_deal(victim, mult, skill.color, skill.vfx, knockback, skill)


func _apply_self(skill: Dictionary) -> void:
	var fx: Dictionary = skill.get("fx", {})
	var color: Color = skill.color
	if fx.has("recall") and is_instance_valid(hero) and hero.is_inside_tree():
		if _recall_mode == "self" and not hero.is_dead():
			hero.gather_to(self)
			Game.say("%s ใช้ Summon เรียกทุกคนมาหา" % String(member.get("name", "ดาร์กลอร์ด")), &"info")
		else:
			hero.recall_party()
		_recall_mode = "hero"
	if fx.has("heal"):
		# An AI Priest heals at half strength (ClassData.AI_HEAL_MULT).
		var amount := float(fx.heal) * ClassData.ai_heal_mult(StringName(member["class"]))
		# A stance (self_only) keeps its heal to the caster too.
		if not (fx.get("buff") is Dictionary and BuffBook.is_self_only(fx.buff)):
			_heal_allies(amount)
		heal_fraction(amount)
		VfxKit.heal(field, global_position, color)
	if fx.has("buff"):
		var buff: Dictionary = fx.buff
		## ★500 buffs (AscendBuffsB): a song under aria_of_eternity, aegis_of_eternity's guardian.
		buff = AscendBuffsB.cast_buff(self, _book.buffs, buff)
		# The party-buff rule (BuffBook.reaches_party): only a Priest's or a Bard's buff and
		# เบ่งเลือด reach the party; any other class's stays on the caster (and its own
		# summons); a stance (self_only) stays on the one who cast it.
		if BuffBook.reaches_party(buff):
			_buff_allies(BuffBook.party_part(buff), color, String(skill.name), String(skill.id))
		elif not BuffBook.is_self_only(buff):
			_buff_own_summons(buff, color, String(skill.name), String(skill.id))
		if AscendSkillData.is_ascend(skill) and buff.has("shield"):
			buff = buff.duplicate()
			buff["shield_left"] = int(float(max_hp) * float(buff.shield))
		_book.add(buff, color, String(skill.name), false, String(skill.id), BuffBook.own_limit(member.get("class", "")))
		## ★500 buff: covenant_of_beasts — the Titan, the summons out now last longer.
		AscendBuffsB.after_cast(self, buff)
		# Persistent buff halo and the skill silhouette carry this feedback.


func _storm_candidates() -> Array:
	return get_tree().get_nodes_in_group("mobs")

func _storm_hit(victim: Node3D, skill: Dictionary, mult: float) -> void:
	if victim is Mob and not victim.is_dead():
		_deal(victim, mult, skill.color, skill.vfx, false, skill)
