extends Node3D
## ป้อมปราการเดินได้, the Mechanic's Chatur skill (WalkingFort, combat/chatur_ult/
## chatur_vishvakarman.gd): the blows of its ten seconds add up to one whole skill on a lone
## foe and on each of a pack (12 at once); its guard (himself 40 %, a friend beside it 20 %) is
## no buff and takes no buff slot; he stands on its top, walks, fires the great gun, and the
## camera, his body and his mount come back as they were; a fall, a dead foe or a map change
## stop it cleanly; a companion, a duel rival and a guild fighter use it the same way; one cast
## never fells a player of equal gear; another player's (RemotePlayer) is seen walking here too,
## hurts nothing here and guards the hero of its party; the Thai text agrees with the numbers.
##   godot --headless --path . res://tests/integration/chatur_fort_test.tscn
const CLS := &"mechanic"
const Rig := preload("res://combat/chatur_ult/_fort_rig.gd")
const Sculpt := preload("res://combat/chatur_ult/_fort_sculpt.gd")
const TestHero := preload("res://tests/integration/test_hero.gd")
var ID: String = ChaturSkillData.IDS[CLS]
var checks := 0
var failures := 0


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## Waits till the clock of the running skill reads `at`.
func _until(ult: Node, at: float) -> void:
	while is_instance_valid(ult) and not ult.is_queued_for_deletion() and float(ult.clock) < at:
		await get_tree().process_frame


func profile(cls := CLS) -> void:
	Game.new_profile(cls, "Fort QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": 500, "points": 0, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.party = []
	Game.profile.equip = {}
	for slot in ChaturGear.SLOTS:
		var piece: Dictionary = ChaturGear.item(String(cls), slot)
		piece.plus = ItemData.MAX_PLUS
		Game.profile.equip[slot] = piece
	Game.profile.hp = 100000000
	Game.profile.mp = 100000000
	TestHero.ready_skills()


func skill(cls := CLS) -> Dictionary:
	return ClassData.find_skill(cls, String(ChaturSkillData.IDS[cls]))


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(80, 1, 80)
	shape.shape = box
	floor_body.add_child(shape)
	floor_body.position = Vector3(0, -0.5, 0)
	field.add_child(floor_body)
	return field


func _hero(field: Node3D) -> Hero:
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.global_position = Vector3.ZERO
	hero.refresh_stats()
	Game.profile.hp = int(hero.stats.max_hp)
	hero.stats["crit"] = 0.0
	hero.stats["dodge"] = 0.0
	return hero


func _camera(field: Node3D, hero: Hero) -> ThirdPersonCamera:
	var cam := ThirdPersonCamera.new()
	field.add_child(cam)
	cam.target = hero
	hero.camera_rig = cam
	return cam


func _foe(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var t := Mob.new()
	t.setup(&"dawn_stag", 100, at, hero)
	t.position = at
	field.add_child(t)
	t.set_physics_process(false)
	t.max_hp = 1000000000000
	t.hp = t.max_hp
	return t


func _ult(field: Node3D) -> Node:
	for node in field.get_children():
		if node.name.begins_with("AscendUlt_" + ID) and not node.is_queued_for_deletion():
			return node
	return null


## The hero's cast from the button to its release; the running skill.
func _cast(hero: Hero, field: Node3D, target: Mob) -> Node:
	hero.set_target(target)
	hero.engaged = false
	hero._cast_until = 0
	hero.cooldowns.clear()
	Game.profile.mp = int(hero.stats.max_mp)
	hero._cast(skill())
	var end := Time.get_ticks_msec() + 4000
	while _ult(field) == null and Time.get_ticks_msec() < end:
		await get_tree().process_frame
	return _ult(field)


## What of a fortress is still on the field or beside it.
func _left(under: Node) -> Array:
	var out: Array = []
	for node in under.find_children("*", "", true, false):
		if node.is_queued_for_deletion():
			continue
		var made: Variant = node.get_script()
		if node is WalkingFort or made == Rig or String(node.name).begins_with("WalkingFortFx") or String(node.name).begins_with("AscendUlt_") \
				or (String(node.name).begins_with("ChaturFort") and node != self) or String(node.name).begins_with("StarGodChatur_"):
			out.append(String(node.name))
	return out


func _drop(field: Node3D) -> void:
	field.queue_free()
	await field.tree_exited
	await get_tree().process_frame


## What gets through to `who` of a blow of 100000 after its guards.
func _through(who: Node) -> float:
	return float(ClassRoles.guard(who, 100000)) / 100000.0


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.combat_hitstop = false
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	Engine.time_scale = 1.0
	_text()
	_meshes()
	await _lone()
	await _pack()
	await _fall()
	await _low_quality()
	await _map_change()
	await _ai_side()
	await _duel()
	await _other_player()
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "the budget is back %s" % VfxBudget.counters())
	Game.has_profile = false
	print("CHATUR FORT: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


# ---------------------------------------------------------------------------

func _text() -> void:
	var s := skill()
	var beats := ChaturSkillData.beats(CLS)
	var sum := 0.0
	var most := 0.0
	for b in beats:
		sum += float(b[1])
		most = maxf(most, float(b[1]))
	check(is_equal_approx(sum, 1.0), "the blows add up to one whole skill (%.3f)" % sum)
	check(is_equal_approx(most, float(beats.back()[1])), "the last blow is the greatest")
	check(is_equal_approx(float(s.mult), SkillLadder.great(CLS, SkillLadder.CHATUR)), "its total is its step of the ladder (x%.1f)" % float(s.mult))
	check(is_equal_approx(float(beats[0][0]), WalkingFort.BUILT) and is_equal_approx(float(beats.back()[0]), WalkingFort.BUILT + WalkingFort.SECS), "it stands %.0f s, from the blast to the last salvo" % WalkingFort.SECS)
	var d := String(s.desc)
	check(String(s.name) == "ป้อมปราการเดินได้" and not d.contains("วิษณุ") and not d.contains("ระลอก"), "the new name, and nothing of the old skill (%s)" % s.name)
	var guns := beats.slice(1, beats.size() - 2)
	var pct := func(v: float) -> String: return "%d%%" % int(round(v * 100.0))
	for part: String in ["%d วินาที" % int(WalkingFort.SECS), "คุณรับความเสียหายลดลง " + String(pct.call(WalkingFort.GUARD)),
			"ห่างป้อมไม่เกิน %d เมตรรับลดลง %s" % [int(WalkingFort.FRIEND_REACH), pct.call(WalkingFort.FRIEND_GUARD)], "ไกล %d เมตร" % int(WalkingFort.GUN_RANGE),
			"รัศมี %d เมตร" % int(ChaturSkillData.REACH), "ตอนประกอบเสร็จ " + String(pct.call(beats[0][1])),
			"ยิงเอง %d ชุด ชุดละ %s" % [guns.size(), pct.call(guns[0][1])], "กระทืบพื้น " + String(pct.call(beats[beats.size() - 2][1])),
			"พร้อมกัน " + String(pct.call(beats.back()[1])), "สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES,
			ChaturSkillData.fx_text(ChaturSkillData.FX[CLS][0]), ChaturSkillData.fx_text(ChaturSkillData.FX[CLS][1])]:
		check(d.contains(part), "the text says \"%s\"" % part)
	for b in guns:
		check(is_equal_approx(float(b[1]), float(guns[0][1])) and int(b[2]) == 0, "every broadside is alike")
	check(int(beats[beats.size() - 2][2]) == 1 and int(beats.back()[2]) == 0, "the stamp stuns and cracks, the fire burns")


func _meshes() -> void:
	var from := Time.get_ticks_usec()
	var tris := Sculpt.tris()
	print("  the sculpture and its plan: built in %d ms" % ((Time.get_ticks_usec() - from) / 1000))
	check(Sculpt.body().get_surface_count() == 1 and tris < 17000, "the whole fortress is one draw (%d triangles)" % tris)
	check(Sculpt.body() == Sculpt.body() and Sculpt.blueprint() == Sculpt.blueprint(), "built once and shared")


## One foe, the hero on the top: the damage, the guard, the slots, the walk, the camera.
func _lone() -> void:
	profile()
	var field := _field()
	var hero := _hero(field)
	var cam := _camera(field, hero)
	await get_tree().process_frame
	await get_tree().physics_frame
	var foe := _foe(field, hero, Vector3(0, 0, 3.0))
	# A plain blow to compare with, and three buffs of his own.
	hero.set_target(foe)
	hero._basic_attack()
	await _wait(1.0)
	var plain := foe.max_hp - foe.hp
	check(plain > 0, "a plain blow lands")
	for i in 3:
		hero.receive_buff({"atk": 0.0, "guard": 0.05, "secs": 60.0}, Color.WHITE, "QA %d" % i, false, "qa_buff_%d" % i)
	hero.stats["crit"] = 0.0
	hero.stats["dodge"] = 0.0
	var bare := _through(hero)
	var hurt := await _hurt(hero)
	var height := cam.height_offset
	var far := float(cam._target_distance)
	var span := [cam.min_distance, cam.max_distance]
	foe.global_position = Vector3(0, 0, 8.0)
	foe.hp = foe.max_hp
	var ult := await _cast(hero, field, foe)
	check(ult != null, "the skill plays its own fortress")
	if ult == null:
		await _drop(field)
		return
	var dealt: Dictionary = ult.dealt
	var fort := WalkingFort.of(hero)
	check(fort != null and fort.shown and is_equal_approx(_through(hero), bare), "it builds itself, and guards nobody yet")
	await _until(ult, 1.5)
	hero.stats["crit"] = 0.0
	hero.stats["dodge"] = 0.0
	check(fort.guarding() and is_equal_approx(_through(hero), bare * (1.0 - WalkingFort.GUARD)), "built: he takes %.0f%% less (%.3f of %.3f)" % [WalkingFort.GUARD * 100.0, _through(hero), bare])
	var less := await _hurt(hero)
	check(absf(float(less) / maxf(float(hurt), 1.0) - (1.0 - WalkingFort.GUARD)) < 0.02, "a real blow does as well (%d, before %d)" % [less, hurt])
	var ids := hero._buffs.map(func(b): return String(b.skill_id)).filter(func(i): return String(i).begins_with("qa_buff"))
	check(ids.size() == 3 and BuffBook.group_count(hero._buffs, false) == BuffBook.own_limit("mechanic"), "it is no buff: his three stay (%s)" % str(ids))
	hero.receive_buff({"atk": 0.0, "secs": 60.0}, Color.WHITE, "QA 9", false, "qa_buff_9")
	check(fort.guarding() and is_equal_approx(_through(hero), bare * (1.0 - WalkingFort.GUARD)), "and a fourth buff does not push it out")
	hero.stats["crit"] = 0.0
	hero.stats["dodge"] = 0.0
	var up := hero.visual.global_position.y - hero.global_position.y
	check(up > 4.0 and up < 6.0, "he stands on its top (%.2f m)" % up)
	check(cam.height_offset > height + 1.0 and float(cam._target_distance) > far + 2.0, "the camera rises and draws back")
	check(not hero.ride(true), "nobody mounts up there")
	# The great gun: a plain blow from far beyond the hammer's reach.
	while Time.get_ticks_msec() < hero._cast_until:
		await get_tree().process_frame
	await _until(ult, 2.45)
	var was := foe.hp
	hero.set_target(foe)
	hero.engaged = false
	hero._basic_attack()
	await _wait(0.75)
	var gun := was - foe.hp
	check(absf(float(gun) / float(plain) - 1.0) < 0.35, "the great gun strikes as a plain blow does, 8 m away (%d, plain %d)" % [gun, plain])
	hero.set_target(null)
	# He walks it about: the feet on the ground do not slide.
	var from := hero.global_position
	var slid := 0.0
	var steps := 0
	hero.move_input = Vector2(1, 0)
	var foot: PackedVector3Array = fort.rig._foot.duplicate()
	var swing: PackedFloat32Array = fort.rig._swing.duplicate()
	var end := Time.get_ticks_msec() + 1300
	while Time.get_ticks_msec() < end:
		await get_tree().process_frame
		for i in 4:
			if swing[i] >= 1.0 and fort.rig._swing[i] >= 1.0:
				slid = maxf(slid, foot[i].distance_to(fort.rig._foot[i]))
			elif swing[i] < 1.0 and fort.rig._swing[i] >= 1.0:
				steps += 1
		foot = fort.rig._foot.duplicate()
		swing = fort.rig._swing.duplicate()
	hero.move_input = Vector2.ZERO
	var walked := hero.global_position.distance_to(from)
	check(walked > 0.8 * 1.3 * float(hero.stats.speed), "he walks as fast as ever (%.1f m in 1.3 s, speed %.1f)" % [walked, float(hero.stats.speed)])
	check(steps >= 4 and slid < 0.001, "on stepping legs, the planted feet still (%d steps, slid %.4f)" % [steps, slid])
	check(fort.rig.global_position.distance_to(hero.global_position) < 0.3, "the fortress goes with him")
	# Back beside the foe for the rest.
	hero.global_position = Vector3(0, hero.global_position.y, 0)
	await _until(ult, 10.0)
	check(fort.guarding(), "it guards to the last salvo")
	await _until(ult, WalkingFort.BUILT + WalkingFort.SECS + 0.1)
	check(not fort.guarding() and is_equal_approx(_through(hero), bare), "and no longer")
	var key := foe.get_instance_id()
	check(dealt.size() == 1 and is_equal_approx(float(dealt.get(key, 0.0)), 1.0), "a lone foe takes the whole of it (%.3f)" % float(dealt.get(key, 0.0)))
	await _wait(2.0)
	check(WalkingFort.of(hero) == null and _left(field).is_empty(), "nothing is left on the field %s" % str(_left(field)))
	check(hero.visual.position.length() < 0.6, "he stands on his own feet (%s)" % str(hero.visual.position))
	var off: Array = [cam.height_offset - height, float(cam._target_distance) - far, cam.min_distance - float(span[0]), cam.max_distance - float(span[1])]
	check(off.all(func(d): return absf(float(d)) < 0.001), "the camera is where it was (off by %s)" % str(off))
	check(Time.get_ticks_msec() >= hero._cast_until, "and he is free to act")
	from = hero.global_position
	hero.move_input = Vector2(-1, 0)
	await _wait(0.5)
	hero.move_input = Vector2.ZERO
	check(hero.global_position.distance_to(from) > 1.0, "and to walk")
	await _drop(field)


## What a blow of a fixed strength takes off the hero.
func _hurt(hero: Hero) -> int:
	hero._invulnerable_until = 0
	hero.stats["dodge"] = 0.0
	Game.profile.hp = int(hero.stats.max_hp)
	var before := int(Game.profile.hp)
	hero.take_damage(float(hero.stats.max_hp) * 0.2)
	var lost := before - int(Game.profile.hp)
	Game.profile.hp = int(hero.stats.max_hp)
	await get_tree().process_frame
	return lost


## Twenty foes round a rider: off the mount, twelve take the whole each, one of them dies and
## the next one steps into its place, back in the saddle.
func _pack() -> void:
	profile()
	Game.profile["mounts"] = {"fire_drake": 1}
	Game.profile["mount"] = "fire_drake"
	var field := _field()
	var hero := _hero(field)
	await get_tree().process_frame
	await get_tree().physics_frame
	check(hero.ride(true) and hero.is_riding(), "riding before the cast")
	var foes: Array[Mob] = []
	for i in 20:
		var a := TAU * float(i) / 20.0
		foes.append(_foe(field, hero, Vector3(sin(a), 0, cos(a)) * (3.0 + 0.4 * float(i))))
	var ult := await _cast(hero, field, foes[0])
	if ult == null:
		check(false, "a rider casts it")
		await _drop(field)
		return
	var dealt: Dictionary = ult.dealt
	await _until(ult, 1.4)
	check(not hero.is_riding() and WalkingFort.of(hero) != null, "off the mount for the fortress")
	check(dealt.size() == ChaturSkillData.MAX_FOES, "twelve of twenty at once (%d)" % dealt.size())
	var first := dealt.keys()
	await _until(ult, 5.0)
	foes[2]._die()
	await _until(ult, WalkingFort.BUILT + WalkingFort.SECS + 0.1)
	var whole := 0
	for id in first:
		if is_equal_approx(float(dealt.get(id, 0.0)), 1.0):
			whole += 1
	check(whole == ChaturSkillData.MAX_FOES - 1, "each of them that lived took the whole (%d)" % whole)
	check(dealt.size() == ChaturSkillData.MAX_FOES + 1, "a dead foe's place goes to the next (%d struck in all)" % dealt.size())
	await _wait(2.1)
	check(_left(field).is_empty() and hero.is_riding(), "gone, and he is back in the saddle %s" % str(_left(field)))
	await _drop(field)


## He falls on its top.
func _fall() -> void:
	profile()
	var field := _field()
	var hero := _hero(field)
	var cam := _camera(field, hero)
	await get_tree().process_frame
	await get_tree().physics_frame
	var foe := _foe(field, hero, Vector3(0, 0, 4.0))
	var height := cam.height_offset
	var far := float(cam._target_distance)
	# Twice in a row: the second cast's fortress takes the first one's place.
	var ult := await _cast(hero, field, foe)
	await _until(ult, 0.6)
	var old := WalkingFort.of(hero)
	hero._cast_until = 0
	hero.cooldowns.clear()
	hero._cast(skill())
	await _wait(float(skill().hit_delay) + 2.0)
	var fort := WalkingFort.of(hero)
	check(fort != null and fort != old and fort.firing() and WalkingFort._all.size() == 1, "cast again, the new one stands and fires and the old one is gone")
	hero._die()
	await get_tree().process_frame
	await get_tree().process_frame
	var hp := foe.hp
	check(WalkingFort.of(hero) == null and is_equal_approx(_through(hero), 1.0), "his fall ends it at once, guard and all")
	check(absf(cam.height_offset - height) < 0.001 and absf(float(cam._target_distance) - far) < 0.001, "the camera comes back")
	await _wait(1.6)
	check(_left(field).is_empty(), "it falls apart and is gone %s" % str(_left(field)))
	check(hero.visual.position.length() < 0.6, "he lies on the ground (%s)" % str(hero.visual.position))
	check(foe.hp >= hp - int(float(foe.max_hp) * 0.001), "no gun fires for a fallen man")
	hero.revive()
	await _wait(0.2)
	check(WalkingFort.of(hero) == null and hero.visual.position.length() < 0.6, "revived as himself")
	await _drop(field)


## The lowest quality: the fortress stands all the same; a safe zone ends it.
func _low_quality() -> void:
	GameSettings.quality = 0
	profile()
	var field := _field()
	var hero := _hero(field)
	await get_tree().process_frame
	await get_tree().physics_frame
	var foe := _foe(field, hero, Vector3(0, 0, 4.0))
	var ult := await _cast(hero, field, foe)
	await _until(ult, 3.0)
	var fort := WalkingFort.of(hero)
	check(fort != null and fort.guarding() and hero.visual.global_position.y - hero.global_position.y > 4.0, "at the lowest quality too he stands on it")
	if fort != null and fort.rig != null:
		var t := Time.get_ticks_usec()
		for i in 200:
			fort.rig.step(0.0, hero.global_position, 0.0)
		print("  posing it: %d us a frame" % ((Time.get_ticks_usec() - t) / 200))
	hero.safe_zone = true
	await get_tree().process_frame
	await get_tree().process_frame
	check(WalkingFort.of(hero) == null, "a safe zone ends it")
	await _wait(1.6)
	check(_left(field).is_empty() and hero.visual.position.length() < 0.6, "and nothing is left %s" % str(_left(field)))
	hero.safe_zone = false
	await _drop(field)
	GameSettings.quality = 2


func _map_change() -> void:
	profile()
	Game.current_zone = &"eclipse_realm"
	var zone := Zone.new()
	zone.zone_id = &"eclipse_realm"
	add_child(zone)
	await get_tree().process_frame
	await get_tree().process_frame
	var hero := zone.hero
	hero.grace(60.0)
	var ult := await _cast(hero, zone, null)
	if ult == null:
		# A burst with nobody near: the hero needs a mark.
		var near: Mob = null
		for node in get_tree().get_nodes_in_group("mobs"):
			var mob := node as Mob
			if mob and not mob.is_dead() and (near == null or mob.global_position.distance_to(hero.global_position) < near.global_position.distance_to(hero.global_position)):
				near = mob
		if near:
			hero.global_position = near.global_position + Vector3(0, 0, 3.0)
		ult = await _cast(hero, zone, near)
	check(ult != null, "cast in a real field")
	if ult != null:
		await _until(ult, 3.0)
		check(WalkingFort.of(hero) != null and hero.visual.global_position.y - hero.global_position.y > 4.0, "it walks a real field")
	zone.queue_free()
	await zone.tree_exited
	await get_tree().process_frame
	await _wait(0.4)
	check(_left(get_tree().root).is_empty() and WalkingFort._all.is_empty(), "leaving the map leaves nothing of it %s" % str(_left(get_tree().root)))


func _info(cls: StringName) -> Dictionary:
	profile(cls)
	return {"member": {"class": String(cls), "name": "QA " + String(cls), "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}


func _fighter(field: Node3D, team: int, at: Vector3, hero: Node3D, cls := CLS) -> GuildFighter:
	var info := _info(cls)
	profile()
	var f := GuildFighter.new()
	f.setup_fighter(info, team, hero, at, "[QA]")
	field.add_child(f)
	f.set_physics_process(false)
	f.global_position = at
	f._frozen = false
	f._dodge = 0.0
	return f


## A party companion's fortress, and a guild fighter's, on one field.
func _ai_side() -> void:
	profile()
	var field := _field()
	var hero := _hero(field)
	hero.set_physics_process(false)
	await get_tree().process_frame
	var foe := _foe(field, hero, Vector3(0, 0, 5.0))
	var pal := Companion.new()
	pal.setup({"name": "ช่าง QA", "class": CLS, "level": 100, "stars": 500, "stance": "follow"}, 0, hero, field)
	field.add_child(pal)
	pal.set_physics_process(false)
	pal.global_position = Vector3(2, 0, 0)
	pal.target = foe
	var bare := [_through(hero), _through(pal)]
	check(AscendUlt.ally_cast(pal, skill(), foe.global_position, foe), "a companion casts it")
	var ult := _ult(field)
	var dealt: Dictionary = ult.dealt
	var enemy := _fighter(field, GuildFighter.TEAM_ENEMY, Vector3(0, 0, -16), hero)
	var mate := _fighter(field, GuildFighter.TEAM_ENEMY, Vector3(3, 0, -16), hero, &"priest")
	var other := _fighter(field, GuildFighter.TEAM_ALLY, Vector3(-3, 0, -16), hero, &"priest")
	await get_tree().process_frame
	var plain := [_through(enemy), _through(mate), _through(other)]
	check(AscendUlt.rival_cast(enemy, skill(), Vector3.ZERO, hero), "a guild fighter casts it")
	await _until(ult, 1.8)
	check(is_equal_approx(_through(pal), float(bare[1]) * 0.6) and is_equal_approx(_through(hero), float(bare[0]) * 0.8), "the companion takes 40%% less, the hero beside it 20%% (%.2f, %.2f)" % [_through(pal), _through(hero)])
	hero.global_position = Vector3(2, 0, 7.0)
	check(is_equal_approx(_through(hero), float(bare[0])), "seven metres off it guards him no more")
	hero.global_position = Vector3.ZERO
	check(is_equal_approx(_through(enemy), float(plain[0]) * 0.6) and is_equal_approx(_through(mate), float(plain[1]) * 0.8) and is_equal_approx(_through(other), float(plain[2])),
		"the guild fighter, its mate and not its enemy (%.2f, %.2f, %.2f)" % [_through(enemy), _through(mate), _through(other)])
	check(WalkingFort.reach(enemy, 2.6) == WalkingFort.GUN_RANGE and WalkingFort.reach(mate, 2.6) == 2.6, "from its top it strikes from afar")
	var lifted := pal.visual.global_position.y - pal.global_position.y
	check(lifted > 4.0, "the companion stands on it (%.2f)" % lifted)
	var draws := 0
	var fort := WalkingFort.of(enemy)
	if fort != null and fort.rig != null:
		draws = fort.rig.find_children("*", "GeometryInstance3D", true, false).filter(func(m): return m.visible).size()
	check(fort != null and draws <= 2, "an AI's fortress is one draw, two while it builds (%d)" % draws)
	enemy._die()
	await get_tree().process_frame
	await get_tree().process_frame
	check(WalkingFort.of(enemy) == null and is_equal_approx(_through(mate), float(plain[1])), "the guild fighter's fall ends it")
	await _until(ult, WalkingFort.BUILT + WalkingFort.SECS + 0.1)
	check(is_equal_approx(float(dealt.get(foe.get_instance_id(), 0.0)), 1.0), "the companion's foe takes the whole (%.3f)" % float(dealt.get(foe.get_instance_id(), 0.0)))
	await _wait(2.1)
	check(_left(field).is_empty() and WalkingFort.of(pal) == null and pal.visual.position.length() < 0.6, "nothing left of either %s" % str(_left(field)))
	await _drop(field)


## A duel: the rival's whole cast on a hero of its own gear, and the hero's on the rival.
func _duel() -> void:
	var info := _info(CLS)
	profile()
	var field := _field()
	var hero := _hero(field)
	hero.set_physics_process(false)
	hero.stats["def"] = float(hero.stats.def)
	var rival := Rival.new()
	rival.setup_rival(info, Vector3(0, 0, 5.0), hero, "QA")
	field.add_child(rival)
	rival.global_position = Vector3(0, 0, 5.0)
	rival.set_physics_process(false)
	await get_tree().process_frame
	rival.start_fight()
	rival.mp = 99999.0
	var full := int(hero.stats.max_hp)
	Game.profile.hp = full
	check(AscendUlt.rival_cast(rival, rival._ranked(skill()), hero.global_position, hero), "a duel rival casts it")
	var ult := _ult(field)
	var lost := 0
	var last := full
	await _until(ult, 0.05)
	while is_instance_valid(ult) and not ult.is_queued_for_deletion() and float(ult.clock) < WalkingFort.BUILT + WalkingFort.SECS + 0.2:
		await get_tree().process_frame
		var now := int(Game.profile.hp)
		if now < last:
			lost += last - now
		Game.profile.hp = full
		last = full
	print("  duel: the rival's cast takes %.1f%% of the hero's full HP" % (100.0 * float(lost) / float(full)))
	check(lost > 0 and lost < full, "one cast never fells a full-HP player of equal gear (%d of %d)" % [lost, full])
	await _wait(2.1)
	check(_left(field).is_empty(), "nothing left of the rival's %s" % str(_left(field)))
	# The hero's on the rival (a rival is a Mob to the hero).
	Game.profile.hp = full
	hero.set_physics_process(true)
	rival.max_hp = maxi(rival.max_hp, 1)
	var top := rival.max_hp
	rival.hp = top
	ult = await _cast(hero, field, rival)
	check(ult != null, "the hero casts it on a rival")
	var took := 0
	last = top
	while is_instance_valid(ult) and not ult.is_queued_for_deletion() and float(ult.clock) < WalkingFort.BUILT + WalkingFort.SECS + 0.2:
		await get_tree().process_frame
		if not is_instance_valid(rival):
			break
		if rival.hp < last:
			took += last - rival.hp
		rival.hp = top
		last = top
	print("  duel: the hero's cast takes %.1f%% of the rival's full HP" % (100.0 * float(took) / float(top)))
	check(took > 0 and took < top, "nor a rival (%d of %d)" % [took, top])
	await _wait(2.1)
	await _drop(field)


## Another real player's body on this screen.
func _other_player() -> void:
	profile()
	var field := _field()
	var hero := _hero(field)
	hero.set_physics_process(false)
	var foe := _foe(field, hero, Vector3(4, 0, 4))
	var remote := RemotePlayer.new()
	remote.setup({"id": "p2", "name": "Mali", "look": {"class": String(CLS), "adv": 5, "gender": 0}, "pos": [2.0, 0.0, 0.0], "level": 100})
	remote.hero = hero
	field.add_child(remote)
	await get_tree().process_frame
	var bare := _through(hero)
	remote._set_anim("skill:" + ID)
	await _wait(float(skill().hit_delay) + 1.8)
	remote._set_anim("attack")
	await _wait(0.4)
	var fort := WalkingFort.of(remote)
	check(fort != null and fort.shown and remote.visual.global_position.y - remote.global_position.y > 4.0, "another player's fortress is seen here, its commander on top")
	check(is_equal_approx(_through(hero), bare), "a stranger's guards nobody here")
	remote.set_party(true)
	check(is_equal_approx(_through(hero), bare * (1.0 - WalkingFort.FRIEND_GUARD)), "a party member's guards the hero beside it (%.2f of %.2f)" % [_through(hero), bare])
	await _wait(1.5)
	check(foe.hp == foe.max_hp, "their guns hurt nothing here (their own game deals it)")
	remote._set_anim("dead")
	await get_tree().process_frame
	await get_tree().process_frame
	check(WalkingFort.of(remote) == null, "their fall ends it")
	await _wait(1.6)
	check(_left(field).is_empty() and remote.visual.position.y < 0.6, "nothing left of it %s" % str(_left(field)))
	await _drop(field)
