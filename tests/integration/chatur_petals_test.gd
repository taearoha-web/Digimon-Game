extends Node3D
## พายุกลีบโลหิต (chatur_shadow_reaper), the Assassin's Chatur skill: the body comes apart into
## petals, cuts every foe four times, stands again behind them and strikes the last cut.
##   - the shares add up to 1, the last is the biggest, and the Thai text says the numbers;
##   - one foe or a pack: every struck foe takes the whole; 12 of 20 are struck;
##   - as petals the assassin is hidden, takes no damage and cannot act;
##   - it is shown and free again however the cast ends: its end, a fall, a map change, the
##     cast freed, the field freed, on a mount;
##   - it stands again past the foes, never through a wall, never past the field's edge;
##   - an AI fighter, a companion and a guild fighter cast the same;
##   - nothing is left on the field.
##   godot --headless --path . res://tests/integration/chatur_petals_test.tscn
const ID := "chatur_shadow_reaper"
const Ult := preload("res://combat/chatur_ult/chatur_shadow_reaper.gd")
const Petals := preload("res://combat/chatur_ult/_blood_petals.gd")
const FAST := 3.0
var checks := 0
var failures := 0
var info := {}


class RecHero:
	extends Hero
	var log := {}
	## Struck, but it does not fall (an AI's whole cast on it is counted).
	var immortal := false
	func take_damage(raw: float, attacker: Node = null) -> void:
		if not immortal:
			super.take_damage(raw, attacker)
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		var list: Array = log.get(mob.get_instance_id(), [])
		list.append(mult)
		log[mob.get_instance_id()] = list
		super._deal(mob, mult, color, vfx, melee, skill)


class RecRival:
	extends Rival
	var log: Array = []
	func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
		log.append(mult)
		super._hit(victim, mult, color, fx)


class RecCompanion:
	extends Companion
	var log: Array = []
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill: Variant, art := true) -> void:
		log.append(mult)
		super._deal(mob, mult, color, vfx, melee, skill, art)


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	_profile()
	info = {"member": {"class": "assassin", "name": "QA", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}
	_text()
	Engine.time_scale = FAST
	await _whole()
	await _twenty()
	await _petals()
	await _walls()
	await _broken()
	await _mounted()
	await _others()
	await _wait(0.6)
	Engine.time_scale = 1.0
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "the budget is back %s" % VfxBudget.counters())
	Game.has_profile = false
	print("CHATUR PETALS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _profile() -> void:
	Game.new_profile(&"assassin", "Ult QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 0}
	Game.profile.party = []
	Game.profile.equip = {}
	# The whole seven-piece Chatur set: without it the skill is not there.
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		Game.profile.equip[slot] = ChaturGear.item("assassin", slot)
	Game.profile.hp = 100000000
	Game.profile.mp = 100000000


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _skill() -> Dictionary:
	return ChaturSkillData.pool(&"assassin")[0]


func _field() -> Array:
	_profile()
	var field := Node3D.new()
	add_child(field)
	var camera := Camera3D.new()
	field.add_child(camera)
	camera.fov = 40
	camera.position = Vector3(0, 16, 15)
	camera.look_at(Vector3.ZERO)
	camera.make_current()
	var hero := RecHero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.position = Vector3.ZERO
	hero.stats["dodge"] = 0.0
	return [field, hero]


func _mob(field: Node3D, hero: Hero, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"dawn_stag", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.max_hp = 1000000000000
	mob.hp = mob.max_hp
	return mob


## Seven foes round a point 6 m ahead (-Z).
func _pack(field: Node3D, hero: Hero) -> Array[Mob]:
	var out: Array[Mob] = []
	for i in 7:
		var a := TAU * i / 6.0
		out.append(_mob(field, hero, Vector3(cos(a) * 2.6, 0, -6.0 + sin(a) * 2.6) if i < 6 else Vector3(0, 0, -6)))
	return out


func _wall(field: Node3D, at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	field.add_child(body)
	body.position = at


func _ult(field: Node) -> Node:
	return field.get_node_or_null("AscendUlt_" + ID)


func _until(field: Node, clock: float) -> void:
	while is_instance_valid(field) and _ult(field) != null and float(_ult(field).clock) < clock:
		await get_tree().process_frame


func _done(field: Node) -> bool:
	var end := Time.get_ticks_msec() + 12000
	while Time.get_ticks_msec() < end:
		if not is_instance_valid(field) or _ult(field) == null:
			return true
		await get_tree().process_frame
	return false


func _free(field: Node) -> void:
	field.queue_free()
	await field.tree_exited
	await get_tree().process_frame


## What the skill drew, still under [param field].
func _left(field: Node) -> int:
	var n := 0
	for node in field.get_children():
		if node.is_queued_for_deletion():
			continue
		if String(node.name).begins_with("Chatur") or String(node.name).begins_with("StarGodChatur") or String(node.name).begins_with("AscendUlt_"):
			n += 1
	return n


func _sum(list: Array) -> float:
	var total := 0.0
	for m in list:
		total += float(m)
	return total


## Shown, itself again, and free to act within [param seconds] of real time.
func _is_back(who: Node3D, label: String) -> void:
	check(who.visible, "%s: the figure is shown again" % label)
	await get_tree().create_timer(0.4, true, false, true).timeout
	if who is Hero:
		check(Time.get_ticks_msec() >= (who as Hero)._cast_until, "%s: the hero is free to act" % label)
		check(Time.get_ticks_msec() >= (who as Hero)._invulnerable_until, "%s: and can be hurt" % label)
	elif who is Rival:
		check(GameClock.msec() >= (who as Rival).untouchable_until, "%s: the fighter can be hurt" % label)
	var visual := Petals.visual_of(who)
	if is_instance_valid(visual) and visual.anim:
		check(not (visual.current == Ult.CLIP and is_zero_approx(visual.anim.speed_scale)), "%s: it does not stand frozen" % label)


# ---------------------------------------------------------------------------
# The numbers and the words
# ---------------------------------------------------------------------------

func _text() -> void:
	var beats := ChaturSkillData.beats(&"assassin")
	var total := 0.0
	for beat: Array in beats:
		total += float(beat[1])
	check(is_equal_approx(total, 1.0), "the shares add up to 1 (%.3f)" % total)
	check(beats.size() <= 6, "at most 6 blows (%d)" % beats.size())
	for i in beats.size() - 1:
		check(float(beats[i][1]) < float(beats.back()[1]) and float(beats[i][0]) < float(beats[i + 1][0]), "blow %d is before the last one and smaller" % i)
	var skill := _skill()
	var how := String(ChaturSkillData.HOW[&"assassin"])
	check(String(skill.desc).ends_with(how), "the description is its own")
	check(String(skill.name) == "พายุกลีบโลหิต", "its name (%s)" % skill.name)
	var shares: Array[String] = []
	for i in beats.size() - 1:
		shares.append("%d%%" % int(round(float(beats[i][1]) * 100.0)))
	var fx: Array = ChaturSkillData.FX[&"assassin"]
	for words: String in ["เชือดทุกตัว %d ครั้ง" % (beats.size() - 1), " ".join(shares), "อีก %d%%" % int(round(float(beats.back()[1]) * 100.0)),
			"ระยะ %d เมตร" % int(ChaturSkillData.REACH), "ศัตรูสูงสุด %d ตัว" % ChaturSkillData.MAX_FOES,
			"เลือดไหล %d วิ" % int(fx[0].burn[1]), "มึน %s วิ" % ChaturSkillData._num(float(fx[1].stun)),
			"เกราะแตก %d%% นาน %d วิ" % [int(round(float(fx[1].shred[0]) * 100.0)), int(fx[1].shred[1])]]:
		check(how.contains(words), "the text says: %s" % words)
	for cls in ChaturSkillData.IDS:
		for old in ["เคียวมัจจุราช", "มัจจุราชเงา"]:
			check(not ChaturSkillData.desc(cls).contains(old) and not String(ChaturSkillData.NAMES[cls]).contains(old), "no word of the old skill (%s)" % cls)


# ---------------------------------------------------------------------------
# Damage
# ---------------------------------------------------------------------------

func _whole() -> void:
	# One foe, cast for real from the wind-up on.
	var parts := _field()
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var one := _mob(field, hero, Vector3(0, 0, -5))
	hero.target = one
	await get_tree().process_frame
	var skill := hero._ranked(_skill())
	var full := float(skill.mult) * hero.rank_mult(skill)
	# (At the game's own pace: the sequence's lock runs by the clock on the wall.)
	Engine.time_scale = 1.0
	hero._cast(_skill())
	check(hero.get_node_or_null("StarCast_" + ID) != null, "the cast starts")
	check(field.get_node_or_null("StarGodChatur_" + ID) != null, "the wind-up is drawn")
	var end := Time.get_ticks_msec() + 8000
	while _ult(field) == null and Time.get_ticks_msec() < end:
		await get_tree().process_frame
	check(_ult(field) != null, "the storm takes over at the release")
	check(await _done(field), "it ends by itself")
	var log: Array = hero.log.get(one.get_instance_id(), [])
	check(log.size() == ChaturSkillData.beats(&"assassin").size() and absf(_sum(log) - full) < full * 0.001, "one foe takes the whole (%.2f of %.2f, %d blows)" % [_sum(log), full, log.size()])
	check(not log.is_empty() and float(log.back()) > full * 0.5, "the last cut is the biggest")
	check(one.hp < one.max_hp, "it does damage")
	check(hero.global_position.z < one.global_position.z - 1.0, "the assassin stands behind it (z %.2f)" % hero.global_position.z)
	check(absf(wrapf(hero._facing - PI, -PI, PI)) < 0.1, "its back turned (%.2f)" % hero._facing)
	await _is_back(hero, "the end")
	Engine.time_scale = FAST
	await _wait(Petals.END)
	check(_left(field) == 0, "nothing is left on the field (%d)" % _left(field))
	await _free(field)
	# A pack; one of them dies in the middle.
	parts = _field()
	field = parts[0]
	hero = parts[1]
	var pack := _pack(field, hero)
	await get_tree().process_frame
	AscendUlt.hero_cast(hero, skill, hero.global_position, pack[0])
	await _until(field, 1.8)
	pack[3]._dead = true
	check(await _done(field), "a foe that dies does not stop it")
	for i in pack.size():
		log = hero.log.get(pack[i].get_instance_id(), [])
		if i == 3:
			check(log.size() == 2, "the dead one is struck no more (%d)" % log.size())
		else:
			check(absf(_sum(log) - full) < full * 0.001, "foe %d of the pack takes the whole (%.2f of %.2f)" % [i, _sum(log), full])
	for mob in pack:
		check(hero.global_position.z < mob.global_position.z - 0.9, "the assassin stands past every foe")
	await _free(field)


func _twenty() -> void:
	var parts := _field()
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var all: Array[Mob] = []
	for i in 20:
		var a := TAU * float(i) / 20.0
		all.append(_mob(field, hero, Vector3(cos(a), 0, sin(a)) * (4.0 + 0.3 * float(i))))
	var far := _mob(field, hero, Vector3(0, 0, 16))
	await get_tree().process_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, all[0])
	await _done(field)
	var struck := all.filter(func(m: Mob) -> bool: return hero.log.has(m.get_instance_id())).size()
	check(struck == ChaturSkillData.MAX_FOES, "12 of 20 are struck (%d)" % struck)
	check(not hero.log.has(far.get_instance_id()), "never one out of its reach")
	await _is_back(hero, "twenty foes")
	await _free(field)
	# Nobody in reach.
	parts = _field()
	field = parts[0]
	hero = parts[1]
	await get_tree().process_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, null)
	check(await _done(field) and hero.log.is_empty(), "nobody in reach: it ends, nobody is struck")
	check(hero.global_position.length() < 0.05, "and the assassin stands where it was")
	await _is_back(hero, "nobody")
	await _free(field)


# ---------------------------------------------------------------------------
# While it is petals
# ---------------------------------------------------------------------------

func _petals() -> void:
	var parts := _field()
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var pack := _pack(field, hero)
	await get_tree().process_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
	for at: float in [0.3, 1.5, 3.0]:
		await _until(field, at)
		var before := int(Game.profile.hp)
		check(not hero.visible and _ult(field).dissolved(), "%.1f s: the body is gone" % at)
		hero.take_damage(100000.0, pack[1])
		check(int(Game.profile.hp) == before, "%.1f s: no attack hurts it" % at)
		check(Time.get_ticks_msec() < hero._cast_until, "%.1f s: it cannot act" % at)
	var storm := field.get_node_or_null("ChaturPetals")
	check(storm != null and storm.find_children("*", "GeometryInstance3D", true, false).filter(func(n): return n.visible and n.get_parent() == storm).size() <= 4, "the storm is at most four draws beside the figure's own")
	await _until(field, Petals.WHOLE + 0.05)
	check(hero.visible and not _ult(field).dissolved(), "it stands again before the last cut")
	await _done(field)
	await _is_back(hero, "petals")
	var hp := int(Game.profile.hp)
	hero.take_damage(1000000.0, pack[1])
	check(int(Game.profile.hp) < hp, "afterwards it can be hurt again")
	await _free(field)


# ---------------------------------------------------------------------------
# Where it stands again
# ---------------------------------------------------------------------------

func _walls() -> void:
	# A wall across the field behind the pack: it stands on this side of it.
	var parts := _field()
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var pack := _pack(field, hero)
	_wall(field, Vector3(0, 2, -9.6), Vector3(60, 6, 1))
	await get_tree().physics_frame
	await get_tree().physics_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
	await _done(field)
	check(hero.global_position.z > -9.1, "a wall is not passed (z %.2f)" % hero.global_position.z)
	check(hero.visible, "a wall: shown again")
	await _free(field)
	# Shut in a cell: it stays inside.
	parts = _field()
	field = parts[0]
	hero = parts[1]
	pack = _pack(field, hero)
	for side: Array in [[Vector3(0, 2, -2), Vector3(5, 6, 0.6)], [Vector3(0, 2, 2), Vector3(5, 6, 0.6)], [Vector3(-2, 2, 0), Vector3(0.6, 6, 5)], [Vector3(2, 2, 0), Vector3(0.6, 6, 5)]]:
		_wall(field, side[0], side[1])
	await get_tree().physics_frame
	await get_tree().physics_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
	await _done(field)
	check(absf(hero.global_position.x) < 1.8 and absf(hero.global_position.z) < 1.8, "shut in, it stays in (%s)" % hero.global_position)
	await _free(field)
	# The edge of the field behind the pack.
	parts = _field()
	field = parts[0]
	hero = parts[1]
	hero.field_radius = 9.0
	pack = _pack(field, hero)
	await get_tree().process_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
	await _done(field)
	check(Vector2(hero.global_position.x, hero.global_position.z).length() <= 9.01, "never past the field's edge (%.2f)" % hero.global_position.length())
	await _free(field)


# ---------------------------------------------------------------------------
# Cut short
# ---------------------------------------------------------------------------

func _broken() -> void:
	for way: String in ["falls", "changes map", "the cast is freed", "enters the safe zone"]:
		for at: float in [0.3, 2.2, 3.5, 3.9]:
			var parts := _field()
			var field: Node3D = parts[0]
			var hero: RecHero = parts[1]
			var pack := _pack(field, hero)
			await get_tree().process_frame
			AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
			await _until(field, at)
			var struck := (hero.log.get(pack[0].get_instance_id(), []) as Array).size()
			var zone := Game.current_zone
			match way:
				"falls": hero._dead = true
				"changes map": Game.current_zone = &"qa_elsewhere"
				"the cast is freed": _ult(field).queue_free()
				"enters the safe zone": hero.safe_zone = true
			await get_tree().process_frame
			await get_tree().process_frame
			var label := "%s at %.1f s" % [way, at]
			check(_ult(field) == null, "%s: the cast is over" % label)
			await _is_back(hero, label)
			await _wait(1.0)
			check((hero.log.get(pack[0].get_instance_id(), []) as Array).size() == struck, "%s: no blow after it" % label)
			if at < 3.8:
				check(_left(field) == 0, "%s: the storm is gone (%d)" % [label, _left(field)])
			Game.current_zone = zone
			await _free(field)
	# The caster freed, then the field.
	for whole in [false, true]:
		var parts := _field()
		var field: Node3D = parts[0]
		var hero: RecHero = parts[1]
		var pack := _pack(field, hero)
		await get_tree().process_frame
		AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
		await _until(field, 1.0)
		if not whole:
			hero.queue_free()
			await _wait(0.6)
			check(_left(field) == 0, "the caster freed: nothing is left (%d)" % _left(field))
		await _free(field)
		var after := get_tree().root.find_children("AscendUlt_*", "", true, false) + get_tree().root.find_children("ChaturPetals", "", true, false)
		check(after.is_empty(), "nothing outlives the field")


func _mounted() -> void:
	var parts := _field()
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var pack := _pack(field, hero)
	Game.profile["mounts"] = {"fire_drake": 1}
	Game.profile["mount"] = "fire_drake"
	check(hero.ride(true) and hero.is_riding(), "in the saddle")
	await get_tree().process_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
	await _until(field, 1.0)
	check(not hero.mount.is_visible_in_tree(), "the mount is petals too")
	await _done(field)
	check(hero.is_riding() and hero.mount.is_visible_in_tree() and hero.visual.is_visible_in_tree(), "rider and mount are back")
	await _is_back(hero, "in the saddle")
	await _free(field)
	parts = _field()
	field = parts[0]
	hero = parts[1]
	pack = _pack(field, hero)
	await get_tree().process_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
	# A clip of its own in the middle (a hit, an emote) must not stay frozen either.
	await _until(field, 4.0)
	hero.visual.action("Idle", 1.0)
	await _done(field)
	await _is_back(hero, "another clip")
	await _free(field)
	# Twice in a row.
	parts = _field()
	field = parts[0]
	hero = parts[1]
	pack = _pack(field, hero)
	await get_tree().process_frame
	for i in 2:
		AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
		await _done(field)
		await _is_back(hero, "cast %d" % (i + 1))
	await _free(field)


# ---------------------------------------------------------------------------
# The other casters
# ---------------------------------------------------------------------------

func _others() -> void:
	# An AI fighter against the hero.
	var parts := _field()
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	hero.position = Vector3(0, 0, -5)
	hero.immortal = true
	var rival := RecRival.new()
	rival.setup_rival(info, Vector3.ZERO, hero, "QA")
	field.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = Vector3.ZERO
	rival._frozen = false
	rival._dodge = 0.0
	await get_tree().process_frame
	var skill := rival._ranked(_skill())
	var full := Ult.Kit.rival_total(rival, skill)
	rival._resolve(skill, hero, hero.global_position)
	check(_ult(field) != null, "an AI fighter's cast plays the storm")
	await _until(field, 1.0)
	check(not rival.visible, "the fighter's body is gone")
	check(not range(40).any(func(_i: int) -> bool: return rival.take_hit(1000, false)), "no hit lands on its petals")
	check(await _done(field), "its storm ends")
	check(absf(_sum(rival.log) - full) < full * 0.001, "the hero takes the whole of it (%.2f of %.2f)" % [_sum(rival.log), full])
	check(rival.global_position.z < hero.global_position.z - 1.0, "it stands behind the hero (z %.2f)" % rival.global_position.z)
	await _is_back(rival, "the fighter")
	# (An assassin shrugs some blows off: one of them must land.)
	check(range(40).any(func(_i: int) -> bool: return rival.take_hit(1000, false)), "and it can be hit again")
	rival._resolve(skill, hero, hero.global_position)
	await _until(field, 1.0)
	rival._dead = true
	await get_tree().process_frame
	await get_tree().process_frame
	check(_ult(field) == null, "a fallen fighter's storm stops")
	await _is_back(rival, "the fallen fighter")
	await _free(field)
	# A guild fighter as petals counts as guarded.
	parts = _field()
	field = parts[0]
	hero = parts[1]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var fighter := GuildFighter.new()
	fighter.setup_fighter(GuildWarData.make_fighter(&"assassin", 2, "QA", rng), GuildFighter.TEAM_ENEMY, hero, Vector3(0, 0, 4), "[QA]")
	field.add_child(fighter)
	fighter.set_physics_process(false)
	fighter._frozen = false
	fighter._guard_until = 0
	fighter._dodge = 0.0
	check(not fighter.under_guard(), "a guild fighter stands unguarded")
	fighter.untouchable_until = GameClock.msec() + 1000
	check(fighter.under_guard() and not fighter.take_hit(1000, false), "as petals nothing strikes it")
	fighter.untouchable_until = 0
	check(not fighter.under_guard(), "and then it can be struck")
	await _free(field)
	# A companion.
	parts = _field()
	field = parts[0]
	hero = parts[1]
	hero.position = Vector3(3, 0, 3)
	var pack := _pack(field, hero)
	var ally := RecCompanion.new()
	ally.setup({"name": "QA", "class": &"assassin", "level": 100, "stars": 500, "stance": "follow"}, 0, hero, field)
	field.add_child(ally)
	ally.set_physics_process(false)
	ally.global_position = Vector3.ZERO
	await get_tree().process_frame
	skill = _skill().duplicate(true)
	check(AscendUlt.ally_cast(ally, skill, ally.global_position, pack[0]), "a companion casts it")
	await _until(field, 1.0)
	check(not ally.visible, "the companion's body is gone")
	check(Time.get_ticks_msec() < ally._cast_until and Time.get_ticks_msec() < ally._invulnerable_until, "it neither acts nor is hurt")
	check(await _done(field), "the companion's storm ends")
	full = Ult.Kit.ally_total(ally, skill)
	check(absf(_sum(ally.log) - full * pack.size()) < full * 0.01, "each of the pack takes the whole of it (%.2f of %.2f)" % [_sum(ally.log), full * pack.size()])
	await _is_back(ally, "the companion")
	await _free(field)
	# The low quality: the hero's storm is lean, an AI's is its petals alone.
	GameSettings.quality = 0
	parts = _field()
	field = parts[0]
	hero = parts[1]
	pack = _pack(field, hero)
	await get_tree().process_frame
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, pack[0])
	await _until(field, 0.5)
	var storm: Node = field.get_node_or_null("ChaturPetals")
	check(storm != null and not storm.rich and not storm.bare, "the low quality: fewer petals")
	await _done(field)
	await _is_back(hero, "the low quality")
	await _wait(Petals.END)
	check(_left(field) == 0, "the low quality: nothing is left (%d)" % _left(field))
	GameSettings.quality = 2
	await _free(field)
