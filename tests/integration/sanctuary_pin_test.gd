extends Node3D
## วิหารศักดิ์สิทธิ์ holds its caster where it stands (SacredSanctuary.holds / Pin): while the
## channel runs nothing of a fight moves the Priest, be it the player, a companion or a guild
## fighter: a kick, a push, a repel, a pull and a slide already under way (MuayThai, WarPush,
## Mob), a monster's throw (MonsterMove), a carried wall (EternalBastionFall), the Dark Lord's
## Summon (Hero, FieldPlayer, GuildFighter), and whatever writes its velocity or its place
## (a drag, a swap, a launch). Every one of them does move it before the cast and after it.
## Damage, stun and death work as ever, a rule that moves people still does, the healing is
## unchanged, and nothing is left once it is over.
##   godot --headless --path . res://tests/integration/sanctuary_pin_test.tscn
const ID := SacredSanctuary.ID
const SEED := 515152
## Moved by more than this: it was displaced. Held within this: it was not.
const MOVED := 0.35
const HELD := 0.02

var failures := 0
var checks := 0
var hero: Hero
var mate: Companion
var bull: Mob
var skill: Dictionary = {}
var tried := {}


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _physics(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _ready() -> void:
	InputSetup.ensure_defaults()
	WorldEvents.festival_enabled = false
	Game.set_process(false)
	GameSettings.load_settings()
	Game.new_profile(&"priest", "Pin QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.profile["paragon"] = {"level": 200, "exp": 0, "points": 0, "spent": 0, "tree": StarTree.auto(200, "บุก")}
	Game.profile.hp = Game.stats_now().max_hp
	skill = ClassData.find_skill(&"priest", ID)
	_words()
	await _field()
	await _war()
	print("SANCTUARY PIN: %s | %d checks, %d failures | ways tried: %s" % ["PASS" if failures == 0 else "FAIL", checks, failures, ", ".join(tried.keys())])
	get_tree().quit(0 if failures == 0 else 1)


## The text says it, and its numbers are the ones the skill has.
func _words() -> void:
	var desc := String(skill.desc)
	check(desc.contains("ไม่กระเด็น") and desc.contains("ผลัก") and desc.contains("ดึง"), "the text says it cannot be thrown, pulled or pushed")
	for part in ["10 วิ", "8 ม.", "6%", "ทุก 2 วิ", "5 ครั้ง", "15%", "1 นาที"]:
		check(desc.contains(part), "the text keeps its numbers (%s)" % part)
	check(is_equal_approx(SacredSanctuary.HEAL, 0.06) and SacredSanctuary.BEATS == [0.0, 2.0, 4.0, 6.0, 8.0] and is_equal_approx(SacredSanctuary.HOLD, 10.0), "6 % on each of five breaths, two seconds apart, in ten")
	check(is_equal_approx(float(skill.radius), 8.0) and is_equal_approx(float(skill.fx.buff.guard), 0.15) and is_equal_approx(float(skill.fx.buff.secs), 60.0), "a ring of 8 m, 15 % guard for a minute")


# ---------------------------------------------------------------------------
# Every way of moving [param unit]
# ---------------------------------------------------------------------------
## Puts it back on its spot, still.
func _set_back(unit: Node3D, spot: Vector3) -> void:
	for c in unit.get_children():
		if c is MonsterMove.Shove or c is WarPush.Slide:
			c.free()
	unit.global_position = spot
	(unit as CharacterBody3D).velocity = Vector3.ZERO
	unit.remove_meta(WarPush.META)
	if unit is Mob:
		(unit as Mob)._stun = 0.0


## The furthest it gets from [param spot] in the quarter of a second after [param way] (in the
## air counts too); a velocity it was given and has not used counts as moved.
func _try(unit: Node3D, spot: Vector3, way: Callable) -> float:
	way.call(unit)
	var body := unit as CharacterBody3D
	var far := 0.0
	for i in 16:
		await get_tree().physics_frame
		if not is_instance_valid(unit):
			return INF
		far = maxf(far, maxf(_flat(unit.global_position, spot), absf(unit.global_position.y - spot.y) - 0.3))
		if Vector2(body.velocity.x, body.velocity.z).length() > 1.0 or body.velocity.y > 1.0:
			far = maxf(far, 1.0)
	return far


## Every way in [param ways] on [param unit]: it moves it, or ([param held]) it does not.
func _all(who: String, unit: Node3D, ways: Dictionary, held: bool, when: String) -> void:
	var spot := unit.global_position
	for way: String in ways:
		if not held:
			_set_back(unit, spot)
		else:
			_renew(unit)
			check(SacredSanctuary.pinned(unit), "%s, %s: it is pinned before the %s" % [who, when, way])
		var far := await _try(unit, spot, ways[way])
		tried[way] = true
		if held:
			check(far < HELD, "%s, %s: the %s moved it %.3f m" % [who, when, way, far])
		else:
			check(far > MOVED, "%s, %s: the %s moves it (%.2f m)" % [who, when, way, far])
	if not held:
		_set_back(unit, spot)


## A guild fighter's channel that nears its end while the ways are tried is begun anew.
func _renew(unit: Node3D) -> void:
	var cast := unit.get_node_or_null(SacredSanctuary.CAST_NAME)
	if unit is GuildFighter and (cast == null or float(cast.clock) > 8.0):
		SacredSanctuary.open(unit, skill)


## What moves anybody, whoever they are.
func _raw_ways() -> Dictionary:
	return {
		"monster's throw": func(u: Node3D) -> void: _throw(u),
		"drag (a place written)": func(u: Node3D) -> void: u.global_position += Vector3(1.5, 0, 0),
		"push (a speed written)": func(u: Node3D) -> void:
			(u as CharacterBody3D).velocity = Vector3(9, 0, 0)
			(u as CharacterBody3D).move_and_slide(),
		"launch into the air": func(u: Node3D) -> void: u.global_position += Vector3(0, 2.4, 0),
		"swap of places": func(u: Node3D) -> void:
			var there := bull.global_position
			bull.global_position = u.global_position
			u.global_position = there
			bull.global_position = there,
	}


## A bull's charge landing on it (MonsterMove, the real move's own throw).
func _throw(unit: Node3D) -> void:
	var move := MonsterMove.new()
	move.mob = bull
	move._knock(unit, {"pos": unit.global_position - Vector3(1, 0, 0), "shape": "circle", "knock": 2.2, "dir": Vector3(1, 0, 0)})
	move.mob = null
	move.free()


## The Defender's walking wall (EternalBastionFall), its face just behind the unit.
func _bastion(unit: Node3D) -> void:
	var wall: Node = load("res://combat/ascend_ult/eternal_bastion_fall.gd").new()
	wall.by_hero = true
	wall.forward = Vector3(1, 0, 0)
	wall.right = Vector3(0, 0, 1)
	wall.origin = unit.global_position - Vector3(1, 0, 0)
	wall.front = 2.0
	wall.met = [weakref(unit)]
	wall._carry()
	wall.free()


func _new_bull(parent: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"crystal_bull", 100, at, hero)
	mob.position = at
	parent.add_child(mob)
	mob.set_physics_process(false)
	return mob


func _roots(under: Node) -> int:
	return under.find_children("*" + ID + "*", "Node", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).size()


# ---------------------------------------------------------------------------
# A field: the player's Priest and a companion, both praying at once
# ---------------------------------------------------------------------------
func _field() -> void:
	var floor_ := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(200, 1, 200)
	shape.shape = box
	floor_.add_child(shape)
	floor_.position.y = -0.5
	add_child(floor_)
	hero = Hero.new()
	add_child(hero)
	hero.field = self
	hero.set_physics_process(false)
	mate = Companion.new()
	mate.hero = hero
	mate.field = self
	mate.member = {"class": &"priest", "name": "QA Mate", "level": 100}
	mate.stats = {"atk": 100.0}
	mate.max_hp = 100000
	mate.hp = 100000
	add_child(mate)
	mate.set_physics_process(false)
	mate.set_process(false)
	hero.global_position = Vector3(0, 0.05, 0)
	mate.global_position = Vector3(30, 0.05, 0)
	bull = _new_bull(self, Vector3(12, 0.1, 9))
	await _physics(3)
	var ways := _raw_ways()
	ways["kick"] = func(u: Node3D) -> void: MuayThai.kick(u, u.global_position - Vector3(1, 0, 0), 4.0)
	var hero_ways := ways.duplicate()
	hero_ways["Summon of an AI Dark Lord (gather_to)"] = func(_u: Node3D) -> void: hero.gather_to(bull)
	var mate_ways := ways.duplicate()
	mate_ways["Summon of the player (recall_party)"] = func(_u: Node3D) -> void: hero.recall_party()
	mate_ways["walking wall (EternalBastionFall)"] = func(u: Node3D) -> void: _bastion(u)
	await _all("the player", hero, hero_ways, false, "before the cast")
	mate.global_position = Vector3(30, 0.05, 0)
	await _all("a companion", mate, mate_ways, false, "before the cast")

	# The cast. A push already under way ends where it finds the Priest pinned.
	mate.global_position = Vector3(30, 0.05, 0)
	hero.global_position = Vector3(0, 0.05, 0)
	hero.receive_buff(skill.fx.buff, skill.color, skill.name, false, ID)
	var top: int = hero.stats.max_hp
	Game.profile.hp = int(top * 0.2)
	var hp0: int = Game.profile.hp
	_throw(hero)
	StarSkillSequence.launch(hero, skill, null, hero.global_position)
	SacredSanctuary.open(mate, skill)
	mate.hp = 1000
	check(SacredSanctuary.pinned(hero) and SacredSanctuary.pinned(mate), "both are pinned from the cast on (the player in its wind-up already)")
	var cast := hero.get_node(SacredSanctuary.CAST_NAME) as StarSkillSequence
	var spot := hero.global_position
	await _physics(20)
	check(_flat(hero.global_position, spot) < HELD, "a slide under way ends at the cast (%.3f m)" % _flat(hero.global_position, spot))
	while cast.clock < float(skill.hit_delay) + 0.3:
		await get_tree().process_frame
	await _all("the player", hero, hero_ways, true, "in the channel")
	await _all("a companion", mate, mate_ways, true, "in the channel")
	var pin: Variant = hero.get_meta(SacredSanctuary.PIN)
	check(pin.withstood >= hero_ways.size(), "every push was felt by its clasps (%d)" % pin.withstood)
	check(get_tree().root.find_children("StarContact_Held_*", "Node3D", true, false).size() <= 4, "the clasps answer a hail of pushes a few times, not every time")
	check(_roots(self) > 0, "the pillar stands")
	# Damage lands as ever, and does not end it.
	var wounded: int = Game.profile.hp
	for i in 40: # (A blow may be dodged.)
		if Game.profile.hp == wounded:
			Mob.strike(hero, 5000.0, bull)
	check(Game.profile.hp < wounded and SacredSanctuary.channeling(hero), "a blow wounds the Priest and does not end the channel")
	var lost: int = wounded - int(Game.profile.hp)
	# The ring: 8 m, and the companion (30 m off) is outside of it.
	mate.hp = 1000
	var near := SacredSanctuary.breathe(hero, mate.global_position + Vector3(7.8, 0, 0), 8.0)
	check(near == 1 and mate.hp == 1000 + int(mate.max_hp * 0.06), "a friend in the ring is healed 6 %% of its own HP (%d)" % (mate.hp - 1000))
	check(SacredSanctuary.breathe(hero, mate.global_position + Vector3(8.3, 0, 0), 8.0) == 0, "one outside of it is not")
	# (Those two breaths were drawn round the companion: the player, 30 m off, had none of them.)
	while is_instance_valid(cast) and not cast.is_queued_for_deletion():
		check(_flat(hero.global_position, spot) < HELD, "it stands till the last second")
		await _physics(10)
	var healed: int = int(Game.profile.hp) - hp0 + lost
	var one := int(float(top) * 0.06 * (1.2 if StarProgression.has_full_set(Game.profile, "priest") else 1.0) * AscendBuffsB.heal_mult(hero))
	check(absi(healed - 5 * one) <= 5, "five breaths healed the player %d (5 x %d)" % [healed, one])
	await _physics(40)
	check(not SacredSanctuary.pinned(hero) and not hero.has_meta(SacredSanctuary.PIN), "over: the player is let go")
	while SacredSanctuary.channeling(mate):
		await get_tree().process_frame
	await _physics(30)
	check(not mate.has_meta(SacredSanctuary.PIN), "over: the companion is let go")
	check(_roots(get_tree().root) == 0, "no node of it is left (%d)" % _roots(get_tree().root))
	await _all("the player", hero, hero_ways, false, "after the channel")
	mate.global_position = Vector3(30, 0.05, 0)
	await _all("a companion", mate, mate_ways, false, "after the channel")

	# A rule that moves people still does, and death ends it.
	SacredSanctuary.open(mate, skill)
	await _physics(5)
	mate.global_position += Vector3(SacredSanctuary.LEAP + 5.0, 0, 0)
	spot = mate.global_position
	await _physics(5)
	check(_flat(mate.global_position, spot) < HELD and not SacredSanctuary.pinned(mate) and not SacredSanctuary.channeling(mate), "a warp takes it along and closes the sanctuary")
	Game.profile.hp = int(top * 0.5)
	hero._cast_until = 0
	StarSkillSequence.launch(hero, skill, null, hero.global_position)
	await _physics(5)
	check(SacredSanctuary.pinned(hero), "pinned again by a second cast")
	hero._dead = true
	await _physics(5)
	check(not SacredSanctuary.pinned(hero) and not SacredSanctuary.channeling(hero), "death ends the pin with the channel")
	hero._dead = false
	bull.queue_free()
	mate.queue_free()
	hero.queue_free()
	floor_.queue_free()
	await _physics(30)


# ---------------------------------------------------------------------------
# A guild war: the pushes between players, on the player and on a guild fighter
# ---------------------------------------------------------------------------
func _war() -> void:
	Game.current_zone = &"guildwar"
	Game.guildwar_save_checkpoint(SEED, GuildWarData.DURATION, false, [0, 0], 0, 0, 0, {"gates": [0, 0, 0, 0, 0], "owner": -1})
	Game.guildwar_resuming = true
	Game.profile.hp = Game.stats_now().max_hp
	var zone := Zone.new()
	zone.zone_id = &"guildwar"
	add_child(zone)
	var m: GuildWarMatch = zone.gw_match
	check(m != null and GuildWarMatch.in_war(), "a guild war is on")
	if m == null:
		return
	hero = zone.hero
	m._timer = 0.05
	for i in 60:
		await get_tree().process_frame
		if m.state == "fight":
			break
	for f in m.all_fighters():
		f.set_physics_process(false)
		f._guard_until = 0
		f.velocity = Vector3.ZERO
		f._stun = 0.0
		f.global_position = f.spawn_point + Vector3(0, 0.3, 0)
	m.set_process(false)
	hero.set_physics_process(false)
	var foe: GuildFighter = m.enemies[1]
	var priest: GuildFighter = m.allies[1]
	var lord: GuildFighter = m.allies[2]
	var court := SiegeArena.ALTAR + Vector3(0, 0, 12.0)
	bull = _new_bull(zone, SiegeArena.on_floor(court + Vector3(9, 0, 2), 0.1))
	hero.global_position = SiegeArena.on_floor(court + Vector3(-7, 0, 0), 0.05)
	priest.global_position = SiegeArena.on_floor(court + Vector3(3, 0, 0), 0.05)
	hero._cast_until = 0
	var by := func(u: Node3D, away: float) -> void: foe.global_position = u.global_position - Vector3(away, 0, 0)
	var ways := {
		"war kick": func(u: Node3D) -> void:
			by.call(u, 1.5)
			MuayThai.kick(u, foe.global_position, 4.0, foe),
		"war pull": func(u: Node3D) -> void:
			by.call(u, 6.0)
			WarPush.pull(foe, u, foe.global_position, Mob.PULL_DISTANCE),
		"war repel": func(u: Node3D) -> void:
			by.call(u, 1.0)
			WarPush.repel(foe, u, foe.global_position, Mob.REPEL_DISTANCE),
	}
	var priest_ways := ways.duplicate()
	priest_ways["knock-back (Mob)"] = func(u: Node3D) -> void: _as_mob(u, func() -> void: (u as Mob).knock_back(u.global_position - Vector3(1, 0, 0), 8.0))
	priest_ways["repel (Mob)"] = func(u: Node3D) -> void: _as_mob(u, func() -> void: (u as Mob).shove_out(u.global_position - Vector3(1, 0, 0), Mob.REPEL_DISTANCE))
	priest_ways["pull (Mob)"] = func(u: Node3D) -> void: _as_mob(u, func() -> void: (u as Mob).pull_in(u.global_position - Vector3(6, 0, 0), Mob.PULL_DISTANCE))
	priest_ways["Summon of a guild fighter (_recall_party)"] = func(u: Node3D) -> void:
		# (Summon only calls people on towards the altar: the caller stands nearer to it.)
		lord.global_position = SiegeArena.on_floor(SiegeArena.ALTAR + Vector3(1, 0, 2.5), 0.1)
		var called: Array = lord._recall_targets()
		if called.has(u) or SacredSanctuary.pinned(u):
			lord._recall_party()
	priest_ways.merge(_raw_ways())
	priest_ways["monster's throw"] = func(u: Node3D) -> void: _as_mob(u, func() -> void: _throw(u))
	var hero_ways := ways.duplicate()
	hero_ways.merge(_raw_ways())
	await _all("the player in a war", hero, hero_ways, false, "before the cast")
	await _all("a guild fighter", priest, priest_ways, false, "before the cast")

	hero.receive_buff(skill.fx.buff, skill.color, skill.name, false, ID)
	StarSkillSequence.launch(hero, skill, null, hero.global_position)
	priest._buff_art.add(skill.fx.buff, skill.color, skill.name, false, ID)
	var cast := SacredSanctuary.open(priest, skill)
	await _physics(2)
	check(is_instance_valid(cast) and SacredSanctuary.pinned(priest) and SacredSanctuary.pinned(hero), "the guild fighter and the player pray")
	await _all("the player in a war", hero, hero_ways, true, "in the channel")
	await _all("a guild fighter", priest, priest_ways, true, "in the channel")
	# A stun and a wound are what they were: neither ends the channel (nor ever did).
	priest._stun = 0.0
	priest.apply_stun(2.0)
	check(priest._stun > 0.0, "a stun still takes (%.2f s)" % priest._stun)
	var before := priest.hp
	for i in 40: # (A blow may be dodged.)
		if priest.hp == before:
			priest.take_damage(float(priest.max_hp) * 0.05, foe)
	check(priest.hp < before, "a blow still wounds it")
	await _physics(5)
	check(SacredSanctuary.pinned(priest) and SacredSanctuary.channeling(priest), "stunned and wounded it prays on, as it did")
	# Sent home by the war's own rule: it goes.
	var was := priest.global_position
	priest.send_home()
	await _physics(5)
	check(_flat(priest.global_position, was) > 5.0 and not SacredSanctuary.pinned(priest) and not SacredSanctuary.channeling(priest), "sent home by the rules it goes, and its sanctuary closes")
	SacredSanctuary.release(hero)
	await _physics(30)
	check(not SacredSanctuary.pinned(hero), "the player is let go by a rule too")
	hero.global_position = SiegeArena.on_floor(court + Vector3(-7, 0, 0), 0.05)
	priest.global_position = SiegeArena.on_floor(court + Vector3(3, 0, 0), 0.05)
	hero._cast_until = 0
	await _all("the player in a war", hero, hero_ways, false, "after the channel")
	await _all("a guild fighter", priest, priest_ways, false, "after the channel")
	# Killed while it prays.
	priest._buff_art.add(skill.fx.buff, skill.color, skill.name, false, ID)
	SacredSanctuary.open(priest, skill)
	await _physics(3)
	check(SacredSanctuary.pinned(priest), "it prays again")
	priest.hp = 1
	priest._guard_until = 0
	for i in 40:
		if not priest.is_dead():
			priest.take_damage(float(priest.max_hp) * 50.0, foe)
	await _physics(5)
	check(priest.is_dead() and not SacredSanctuary.pinned(priest), "it can be killed in its sanctuary, and then nothing holds it")
	await _physics(40)
	check(_roots(zone) == 0, "no node of it is left in the war (%d)" % _roots(zone))


## A guild fighter is flagged like a boss so that monsters' knock-backs leave it be: the
## unit's own gate is tried without the flag.
func _as_mob(unit: Node3D, way: Callable) -> void:
	var mob := unit as Mob
	var flag := mob.is_boss
	mob.is_boss = false
	way.call()
	mob.is_boss = flag
