extends Node3D
## The Mage's Chatur skill เหมันต์ปะทะอัคคี (chatur_infinite_arcana, _ice_fire.gd, ice_hold.gd):
## its five blows add up to the whole multiplier, on one foe and on each of a pack, twelve at
## most; the closing ice holds an ordinary monster 10 s, a boss, a player's fighter and the
## hero itself 4 s, stopped in the middle of what they did, and lets them go on after; the
## later blows never renew it; a foe that dies in its ice, a mage that falls or a field that
## goes leave nothing behind; what its card says is what the code does.
##   godot --headless --path . res://tests/integration/chatur_icefire_test.tscn
const ID := "chatur_infinite_arcana"
const CLS := &"mage"
const IceFire := preload("res://combat/chatur_ult/_ice_fire.gd")
const IceHold := preload("res://combat/ice_hold.gd")
const TOP := 100000000
const SPEED := 3.0

var checks := 0
var failures := 0
## Game seconds, counted by the frames.
var now := 0.0


class RecHero:
	extends Hero
	## Per struck mob: the multipliers of its blows.
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		var list: Array = log.get(mob.get_instance_id(), [])
		list.append(mult)
		log[mob.get_instance_id()] = list
		super._deal(mob, mult, color, vfx, melee, skill)


class Wire:
	extends RefCounted
	var sent: Array = []
	func send_text(text: String) -> void:
		sent.append(JSON.parse_string(text))
	func poll() -> Array:
		return []


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _process(delta: float) -> void:
	now += delta


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	_words()
	await _shares(1)
	await _shares(20)
	await _times()
	await _early_death()
	await _fallen_mage()
	await _field_gone()
	await _struck_hero()
	await _online()
	Engine.time_scale = 1.0
	Game.has_profile = false
	print("CHATUR ICEFIRE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _skill() -> Dictionary:
	return ClassData.find_skill(CLS, ID)


## The card's numbers against the code's.
func _words() -> void:
	var skill := _skill()
	var beats := ChaturSkillData.beats(CLS)
	var sum := 0.0
	for b in beats:
		sum += float(b[1])
	check(is_equal_approx(sum, 1.0) and beats.size() <= 6, "%d blows add up to 1 (%.3f)" % [beats.size(), sum])
	var ice := float(beats[0][1]) + float(beats[1][1]) + float(beats[2][1])
	check(absf(ice - 0.3) < 0.011 and float(beats[3][1]) > 0.5, "the ice is %.2f of it, the star's blow the biggest (%.2f)" % [ice, float(beats[3][1])])
	check([beats[0][0], beats[1][0], beats[2][0], beats[3][0]] == [IceFire.SPROUT, IceFire.SWELL, IceFire.SHUT, IceFire.HIT], "the blows and the scene keep one clock")
	check(is_equal_approx(float(skill.mult), SkillLadder.great(CLS, SkillLadder.CHATUR)), "the whole multiplier is the ladder's (%.2f)" % float(skill.mult))
	check(String(skill.name) == "เหมันต์ปะทะอัคคี" and String(skill.id) == ID, "its name and its old id")
	var text := String(skill.desc)
	var want: Array[String] = ["รัศมี %d เมตร" % int(ChaturSkillData.REACH), "สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES,
		"มอนสเตอร์ %d วิ" % int(ChaturSkillData.ICE), "ผู้เล่นและบอส %d วิ" % int(ChaturSkillData.ICE * 0.4),
		"โจมตี 3 ครั้ง %d%% %d%% และ %d%%" % [_pc(beats[0]), _pc(beats[1]), _pc(beats[2])], "ลูกไฟชน %d%%" % _pc(beats[3]), "ปิดท้าย %d%%" % _pc(beats[4])]
	var fx: Array = ChaturSkillData.FX[CLS]
	want.append("ช้าลง %d วิ" % int(fx[0].slow))
	want.append("เกราะแตก %d%% นาน %d วิ" % [int(round(float(fx[1].shred[0]) * 100.0)), int(fx[1].shred[1])])
	want.append("ติดไฟ %d วิ" % int(fx[2].burn[1]))
	for w in want:
		check(text.contains(w), "the card says '%s'" % w)
	check(not fx.any(func(row): return row.has("stun")) and not text.contains("มึน"), "no stun beside the ice")
	check(float(fx[1].burn[1]) == float(fx[2].burn[1]), "one burn time")
	for old in ["อนันต", "ระลอก", "ซูเปอร์โนวา"]:
		check(not text.contains(old) and not String(ChaturSkillData.SCENES[CLS]).contains(old), "nothing of the old skill (%s)" % old)


func _pc(beat: Array) -> int:
	return int(round(float(beat[1]) * 100.0))


func _profile() -> void:
	Game.new_profile(CLS, "Icefire QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 0}
	Game.profile.party = []
	Game.profile.equip = {}
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		Game.profile.equip[slot] = ChaturGear.item(String(CLS), slot)
	Game.profile.hp = 100000
	Game.profile.mp = 100000


## [field, hero, mobs]: a floor, the game's camera angle, the hero at the middle.
func _stage(spots: Array, kinds := []) -> Array:
	_profile()
	var field := Node3D.new()
	add_child(field)
	var camera := Camera3D.new()
	camera.fov = 40.0
	field.add_child(camera)
	camera.position = Vector3(0, 16, 15)
	camera.look_at(Vector3(0, 1, 0))
	camera.make_current()
	var floor_ := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = WorldBoundaryShape3D.new()
	floor_.add_child(shape)
	field.add_child(floor_)
	var hero := RecHero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	var mobs: Array[Mob] = []
	for i in spots.size():
		var mob := Mob.new()
		mob.setup(kinds[i] if i < kinds.size() else &"forest_orc", 100, spots[i], hero)
		mob.position = spots[i]
		field.add_child(mob)
		mob.set_physics_process(false)
		_thick(mob)
		mobs.append(mob)
	return [field, hero, mobs]


func _thick(mob: Mob) -> void:
	mob.max_hp = TOP
	mob.hp = TOP
	mob.stats.atk = 0.0


func _wait(seconds: float) -> void:
	var until := now + seconds
	while now < until:
		await get_tree().process_frame


## The skill let go at once (its wind-up is the hero's star cast, seen in _struck_hero).
func _release(hero: Hero, target: Mob) -> Node:
	AscendUlt.hero_cast(hero, hero._ranked(_skill()), hero.global_position, target)
	return hero.field.get_node_or_null("AscendUlt_" + ID)


func _left(field: Node) -> Array:
	return field.get_children().filter(func(c): return not c.is_queued_for_deletion() and ["IceFire", "AscendUlt", "ChaturTint", "StarGod", "StarWindup"].any(func(n): return String(c.name).contains(n)))


## One foe, then a pack: whom it strikes and with how much.
func _shares(count: int) -> void:
	var spots: Array = []
	for i in count:
		var a := TAU * float(i) / float(count)
		spots.append(Vector3(sin(a), 0, cos(a)) * (3.0 + 0.4 * float(i)))
	var parts := _stage(spots)
	var hero: RecHero = parts[1]
	var mobs: Array = parts[2]
	await get_tree().process_frame
	var skill := hero._ranked(_skill())
	var full := float(skill.mult) * hero.rank_mult(skill)
	Engine.time_scale = SPEED
	var cast := _release(hero, mobs[0])
	check(cast != null, "the cast stands on the field")
	await _wait(2.0)
	var held := mobs.filter(func(m): return m.iced()).size()
	await _wait(IceFire.GONE)
	var struck := mobs.filter(func(m): return hero.log.has(m.get_instance_id()))
	check(struck.size() == mini(count, ChaturSkillData.MAX_FOES) and held == struck.size(), "%d of %d foes struck, %d held" % [struck.size(), count, held])
	for mob in struck:
		var list: Array = hero.log[mob.get_instance_id()]
		var total := 0.0
		for m in list:
			total += float(m)
		check(list.size() == 5 and absf(total - full) < full * 0.01, "a foe takes the whole in 5 blows (%.2f of %.2f in %d)" % [total, full, list.size()])
	check(_left(parts[0]).is_empty(), "nothing of it stays on the field %s" % str(_left(parts[0]).map(func(n): return n.name)))
	Engine.time_scale = 1.0
	parts[0].queue_free()
	await parts[0].tree_exited
	await get_tree().process_frame


func _fighter(field: Node3D, hero: Hero, team: int, at: Vector3) -> GuildFighter:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var f := GuildFighter.new()
	f.setup_fighter(GuildWarData.make_fighter(CLS, 2, "QA", rng), team, hero, at, "[QA]")
	field.add_child(f)
	f.global_position = at
	f._frozen = false
	f._dodge = 0.0
	f._guard_until = 0
	f.set_physics_process(false)
	_thick(f)
	return f


## How long each is held, that it stands dead still meanwhile, and goes on after.
func _times() -> void:
	var parts := _stage([Vector3(-3, 0, -5), Vector3(3.5, 0, -5), Vector3(0, 0, -6.5)], [&"forest_orc", &"mush_king"])
	var hero: RecHero = parts[1]
	var fighter := _fighter(parts[0], hero, GuildFighter.TEAM_ENEMY, Vector3(0, 0, -3.5))
	var bodies: Array = [parts[2][0], parts[2][1], fighter]
	var names := ["a monster", "a boss", "a player's fighter"]
	var want := [ChaturSkillData.ICE, ChaturSkillData.ICE * 0.4, ChaturSkillData.ICE * 0.4]
	check(not bodies[0].is_boss and bodies[1].is_boss and fighter is Rival, "a plain monster, a boss and a fighter")
	await get_tree().process_frame
	Engine.time_scale = SPEED
	# (The monster and the boss live their own life; the fighter's war is not here.)
	for mob in [bodies[0], bodies[1]]:
		mob.set_physics_process(true)
	fighter.set_physics_process(true)
	_release(hero, bodies[0])
	var began := [-1.0, -1.0, -1.0]
	var ended := [-1.0, -1.0, -1.0]
	var pose := [Transform3D.IDENTITY, Transform3D.IDENTITY, Transform3D.IDENTITY]
	var stirred := [0.0, 0.0, 0.0]
	var stop := now + 13.5
	while now < stop:
		await get_tree().process_frame
		for i in 3:
			var held: bool = bodies[i].iced()
			if held and began[i] < 0.0:
				began[i] = now
				pose[i] = bodies[i].visual.global_transform
				check(bodies[i].visual.process_mode == Node.PROCESS_MODE_DISABLED, "%s: its body stops at once" % names[i])
			elif held:
				stirred[i] = maxf(stirred[i], (bodies[i].visual.global_position - pose[i].origin).length() + bodies[i].visual.global_basis.x.distance_to(pose[i].basis.x))
			elif began[i] > 0.0 and ended[i] < 0.0:
				ended[i] = now
				check(bodies[i].visual.process_mode == Node.PROCESS_MODE_INHERIT, "%s: it moves again" % names[i])
	for i in 3:
		var took: float = ended[i] - began[i]
		print("  %s held %.2f s, stirred %.3f m" % [names[i], took, stirred[i]])
		check(began[i] > 0.0 and absf(took - want[i]) < 0.25, "%s is held %.1f s (%.2f)" % [names[i], want[i], took])
		check(stirred[i] < 0.12, "%s stands still in its ice (%.3f)" % [names[i], stirred[i]])
		check(IceHold.on(bodies[i]) == null and bodies[i].find_children("IceHold*", "", false, false).is_empty(), "%s: no ice is left on it" % names[i])
		check(bodies[i]._stun <= 0.0, "%s: free" % names[i])
	check(_left(parts[0]).is_empty(), "the field is clean")
	# What nothing stuns today stays so.
	var fox := Mob.new()
	fox.template = {"fox": true}
	fox.ice_hold(10.0)
	check(fox._stun == 0.0 and fox.get_child_count() == 0, "the rooted fox is not held")
	fox.free()
	Engine.time_scale = 1.0
	parts[0].queue_free()
	await parts[0].tree_exited


## One foe dies in the mountain, one in its own block after it broke.
func _early_death() -> void:
	var parts := _stage([Vector3(-1, 0, -5), Vector3(1, 0, -5), Vector3(0, 0, -6)])
	var hero: RecHero = parts[1]
	var mobs: Array = parts[2]
	var ids := mobs.map(func(m): return m.get_instance_id())
	await get_tree().process_frame
	Engine.time_scale = SPEED
	_release(hero, mobs[2])
	await _wait(2.0)
	check(mobs[0].iced(), "held")
	mobs[0].take_hit(TOP * 2, false, Color.WHITE, hero)
	await _wait(0.1)
	check(mobs[0].is_dead() and not mobs[0].iced() and mobs[0].visual.process_mode == Node.PROCESS_MODE_INHERIT, "dead: out of the ice, its fall plays")
	await _wait(2.4)
	mobs[1].take_hit(TOP * 2, false, Color.WHITE, hero)
	await _wait(0.6)
	check(mobs[1].is_dead() and not mobs[1].iced() and mobs[1].find_children("IceHold*", "", false, false).is_empty(), "its own block falls off a dead one")
	check(hero.log[ids[0]].size() == 3 and hero.log[ids[2]].size() == 5, "no blow on the dead, all on the living")
	await _wait(2.5)
	check(_left(parts[0]).is_empty(), "nothing stays after them")
	Engine.time_scale = 1.0
	parts[0].queue_free()
	await parts[0].tree_exited


## The mage falls after the ice has closed: no star, no blow; the foes keep their time.
func _fallen_mage() -> void:
	var parts := _stage([Vector3(0, 0, -5)])
	var hero: RecHero = parts[1]
	var mob: Mob = parts[2][0]
	await get_tree().process_frame
	Engine.time_scale = SPEED
	_release(hero, mob)
	await _wait(1.8)
	hero._dead = true
	await _wait(0.8)
	check(_left(parts[0]).is_empty(), "the mage falls: its scene is gone %s" % str(_left(parts[0]).map(func(n): return n.name)))
	check(mob.iced() and IceHold.on(mob)._shell.visible, "the held foe shows its own block")
	await _wait(2.5)
	check(hero.log[mob.get_instance_id()].size() == 3, "and no blow comes after")
	Engine.time_scale = 1.0
	parts[0].queue_free()
	await parts[0].tree_exited


## The map changes in the middle of it, and the hero's own wind-up is broken off.
func _field_gone() -> void:
	var parts := _stage([Vector3(0, 0, -5)])
	var hero: RecHero = parts[1]
	await get_tree().process_frame
	_release(hero, parts[2][0])
	await _wait(1.6)
	parts[0].queue_free()
	await parts[0].tree_exited
	await get_tree().process_frame
	await get_tree().process_frame
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "the field goes: the budget is back %s" % VfxBudget.counters())
	parts = _stage([Vector3(0, 0, -5)])
	hero = parts[1]
	await get_tree().process_frame
	check(Game.skill_unlocked(_skill()), "the whole set opens the skill")
	hero._cast(_skill())
	await _wait(0.4)
	check(not parts[0].get_children().filter(func(c): return String(c.name).begins_with("StarGodChatur_")).is_empty(), "the wind-up is drawn")
	hero.ice_hold(10.0)
	await _wait(1.5)
	check(parts[0].get_node_or_null("AscendUlt_" + ID) == null and hero.log.is_empty(), "a mage frozen while winding up loses the cast")
	check(_left(parts[0]).is_empty(), "and its lights go out")
	parts[0].queue_free()
	await parts[0].tree_exited


## An AI mage's cast on the hero: held 4 s, no walking, skill or potion; then free.
func _struck_hero() -> void:
	var parts := _stage([])
	var hero: RecHero = parts[1]
	var mage := _fighter(parts[0], hero, GuildFighter.TEAM_ENEMY, Vector3(0, 0, -5))
	mage.stats.atk = 1.0
	await get_tree().process_frame
	hero.refresh_stats()
	Game.profile.hp = int(hero.stats.max_hp)
	hero.set_physics_process(true)
	hero._invulnerable_until = 0
	Engine.time_scale = 2.0
	mage._cast(_skill(), hero)
	var began := -1.0
	var took := -1.0
	var at := Vector3.ZERO
	var stop := now + 8.0
	while now < stop:
		await get_tree().process_frame
		Game.profile.hp = int(hero.stats.max_hp)
		if hero.iced() and began < 0.0:
			began = now
			at = hero.global_position
			check(hero.visual.process_mode == Node.PROCESS_MODE_DISABLED and IceHold.on(hero) != null, "the hero stops in its own block")
			hero.cooldowns.clear()
			hero._cast_until = 0
			check(hero.use_skill(0) != "", "no skill goes off")
			Game.profile.hp = 1
			hero.potion_cd = 0.0
			hero.use_potion("hp")
			check(int(Game.profile.hp) == 1, "no potion either")
			hero.velocity = Vector3(5, 0, 0)
		elif not hero.iced() and began > 0.0 and took < 0.0:
			took = now - began
			check(hero.global_position.distance_to(at) < 0.1, "it did not move (%.2f m)" % hero.global_position.distance_to(at))
	print("  the hero held %.2f s by an AI mage" % took)
	check(absf(took - ChaturSkillData.ICE * 0.4) < 0.25, "an AI mage holds the hero 4 s (%.2f)" % took)
	check(hero.visual.process_mode == Node.PROCESS_MODE_INHERIT and hero.find_children("IceHold*", "", false, false).is_empty(), "and it is free again after it")
	Engine.time_scale = 1.0
	parts[0].queue_free()
	await parts[0].tree_exited


## A party member's ice on the host's monster, and a real opponent's in a duel.
func _online() -> void:
	var parts := _stage([Vector3(0, 0, -5)])
	var hero: RecHero = parts[1]
	var mob: Mob = parts[2][0]
	await get_tree().process_frame
	var sync := EntitySync.new()
	sync._apply_fx(mob, {"ice": 99.0}, null)
	check(mob.iced() and is_equal_approx(mob._stun, ChaturSkillData.ICE), "a member's ice holds the host's monster 10 s, never more (%.1f)" % mob._stun)
	sync.free()
	var duel := OnlineDuel.new()
	duel.hero = hero
	hero._invulnerable_until = 0
	duel.take_ice("x")
	check(not hero.iced(), "junk is dropped")
	duel.take_ice(500.0)
	check(is_equal_approx(hero.ice_left(), ChaturSkillData.ICE * 0.4), "a duel opponent's ice holds the hero 4 s, never more (%.1f)" % hero.ice_left())
	hero._ice_left = 0.0
	duel.take_ice(10.0)
	check(not hero.iced(), "and not twice in a row")
	var line := Wire.new()
	Online.use_transport(line)
	duel.state = "count"
	check(not duel.send_ice(10.0) and not line.sent.any(func(f): return String(f.get("t", "")) == "pvp_hit"), "no ice before the fight")
	duel.state = "fight"
	duel.opponent = "p2"
	duel.send_ice(10.0)
	var frame: Dictionary = line.sent.back() if not line.sent.is_empty() else {}
	check(String(frame.get("t", "")) == "pvp_hit" and frame.get("fx", {}).get("ice", 0.0) == 10.0 and int(frame.get("dmg", -1)) == 0, "the hero's ice goes to the opponent's game")
	duel.free()
	parts[0].queue_free()
	await parts[0].tree_exited
