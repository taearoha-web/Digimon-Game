extends Node3D
## The Lancer's full Chatur set skill, ร่างเทพสงครามสี่กร (chatur_indra_vajra): the hero turns
## into the four-armed war god for 10 s. The stamp, twelve thrusts by itself and the last
## fourfold one add up to the skill's whole multiplier for every foe that stays in front (one
## alone or in a pack), at most twelve foes a blow; the normal attacks they stand for go to
## the main target alone and the hero throws none; the body, the camera and the mount come
## back; a dying foe, a falling, freed, homecoming or travelling caster stop it cleanly; a
## companion and an AI player deal the same; the Thai text tells the numbers.
##   godot --headless --path . res://tests/integration/chatur_wargod_test.tscn
const CLS := &"lancer"
const ID := "chatur_indra_vajra"
const Ult := preload("res://combat/chatur_ult/chatur_indra_vajra.gd")
const WarGod := preload("res://combat/chatur_ult/_war_god.gd")
const Figure := preload("res://combat/chatur_ult/_war_god_figure.gd")
const Fx := preload("res://combat/chatur_ult/_war_god_fx.gd")
const Probe := preload("res://tests/tools/class_dps_probe.gd")
var checks := 0
var failures := 0


class RecHero:
	extends Hero
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		var key := mob.get_instance_id()
		var list: Array = log.get(key, [])
		list.append([mult, String(skill.get("id", "")), (skill.get("fx", {}) as Dictionary).duplicate()])
		log[key] = list
		super._deal(mob, mult, color, vfx, melee, skill)


class RecAlly:
	extends Companion
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill: Variant, a := true) -> void:
		var key := mob.get_instance_id()
		var list: Array = log.get(key, [])
		list.append([mult, "", {}])
		log[key] = list
		super._deal(mob, mult, color, vfx, melee, skill, a)


class RecRival:
	extends Rival
	var log := {}
	func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
		var key := victim.get_instance_id()
		var list: Array = log.get(key, [])
		list.append([mult, "", fx])
		log[key] = list
		super._hit(victim, mult, color, fx)


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func profile() -> void:
	Game.new_profile(CLS, "War God QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 0}
	Game.profile.party = []
	Game.profile.equip = {}
	for slot in ItemData.EQUIP_SLOTS:
		Game.profile.equip[slot] = ChaturGear.item(String(CLS), slot)
	for s in SkillBook.stages(String(CLS)):
		Game.books()[String(s.id)] = 1
	for key in ["str", "int", "dex", "vit"]:
		Game.profile.attrs[key] = maxi(int(Game.profile.attrs.get(key, 0)), 600)
	Game.profile.hp = 100000000
	Game.profile.mp = 100000


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	GameSettings.combat_hitstop = false
	ZoneData.ensure()
	_data()
	await _alone()
	await _pack()
	await _fan()
	await _attacks_and_mount()
	await _foe_dies()
	for how in ["freed", "dead", "town", "travel"]:
		await _cut_short(how)
	await _again()
	await _ally()
	await _rival()
	await _fair()
	await _fighter()
	await _poor_phone()
	Engine.time_scale = 1.0
	MemoryGuard.force(-1, get_tree())
	Game.has_profile = false
	print("CHATUR WAR GOD: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


# --- What it says --------------------------------------------------------------------------

func _data() -> void:
	var skill := ClassData.find_skill(CLS, ID)
	check(String(skill.name) == "ร่างเทพสงครามสี่กร" and ChaturSkillData.NAMES[CLS] == String(skill.name), "its new name (%s)" % skill.get("name", ""))
	check(AscendUlt.handles(skill), "it plays by its own script")
	var beats := ChaturSkillData.beats(CLS)
	var sum := 0.0
	var most := 0.0
	for b: Array in beats:
		sum += float(b[1])
		most = maxf(most, float(b[1]))
	check(absf(sum - 1.0) < 0.0001, "the shares add up to the whole (%.4f)" % sum)
	check(is_equal_approx(float(beats.back()[1]), most) and is_equal_approx(most, 0.4), "the last thrust is the biggest blow, 0.4 of it")
	check(beats.size() == Ult.THRUSTS + 2, "the stamp, %d thrusts, the last (%d)" % [Ult.THRUSTS, beats.size()])
	check(is_equal_approx(float(beats[0][0]), Ult.STAMP) and is_equal_approx(float(beats.back()[0]), Ult.LAST), "the table's times are the form's own")
	for i in Ult.THRUSTS:
		check(absf(float(beats[i + 1][0]) - (Ult.FIRST + Ult.EVERY * i + Figure.HIT)) < 0.011, "thrust %d at %.2f s" % [i, float(beats[i + 1][0])])
		check(int(beats[i + 1][2]) == Ult.FX_SPEAR + i % 4, "thrust %d carries its spear's mark" % i)
	check(Ult.FIRST + Ult.EVERY * (Ult.THRUSTS - 1) <= Ult.GATHER - Figure.HIT - 0.1, "all twelve fit before the spears are drawn back")
	check(is_equal_approx(Ult.FORM, 10.0), "the giant stands 10 s")
	check(is_equal_approx(float(skill.mult), SkillLadder.great(CLS, SkillLadder.CHATUR)), "the ladder's multiplier")
	# The Thai text against the numbers.
	var text := String(skill.desc)
	var fx: Array = ChaturSkillData.FX[CLS]
	for word: String in ["นาน %d วิ" % int(Ult.FORM), "ในระยะ %d เมตรโดน %d%%" % [int(Ult.STAMP_REACH), roundi(float(beats[0][1]) * 100.0)], "มึน %.1f วิ" % float(fx[0].stun),
			"ทุก %.2f วิ" % Ult.EVERY, "ในระยะ %.1f เมตร" % Ult.REACH, "สูงสุด %d ครั้ง ครั้งละ %d%%" % [Ult.THRUSTS, roundi(float(beats[1][1]) * 100.0)],
			"ติดไฟ %d วิ" % int(fx[2].burn[1]), "ช้าลง %.1f วิ" % float(fx[3].slow), "เกราะแตก %d%% นาน %d วิ) เป้า" % [roundi(float(fx[5].shred[0]) * 100.0), int(fx[5].shred[1])],
			"รอบตัว %d เมตรโดน %d%%" % [int(ChaturSkillData.REACH), roundi(float(beats.back()[1]) * 100.0)], "มึน %.1f วิ เกราะแตก %d%% นาน %d วิ" % [float(fx[1].stun), roundi(float(fx[1].shred[0]) * 100.0), int(fx[1].shred[1])],
			"สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES, "ขี่สัตว์ไม่ได้", "แรงตีปกติ"]:
		check(text.contains(word), "the text says '%s'" % word)
	for old: String in ["วชิระ", "อินทรา", "เอราวัณ", "ผนึกมณฑล", "3 ระลอก"]:
		check(not text.contains(old) and not String(ChaturSkillData.SCENES[CLS]).contains(old), "nothing of the old skill in the text (%s)" % old)


# --- The stage -----------------------------------------------------------------------------

func _field(spots: Array, hero_at := Vector3.ZERO, build := profile) -> Array:
	build.call()
	var field := Node3D.new()
	add_child(field)
	var camera := Camera3D.new()
	field.add_child(camera)
	camera.position = Vector3(0, 18, 16)
	camera.look_at(Vector3(0, 1, 0))
	camera.make_current()
	var hero := RecHero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.position = hero_at
	var mobs: Array[Mob] = []
	for spot in spots:
		var mob := Mob.new()
		mob.setup(&"dawn_stag", 100, spot, hero)
		mob.position = spot
		field.add_child(mob)
		mob.set_physics_process(false)
		mob.hp = 1000000000000
		mob.max_hp = mob.hp
		mobs.append(mob)
	hero.target = mobs[0] if not mobs.is_empty() else null
	return [field, hero, mobs]


func _ult(field: Node) -> Node:
	return field.get_node_or_null("AscendUlt_" + ID)


func _sum(list: Array) -> float:
	var t := 0.0
	for m: Array in list:
		t += float(m[0])
	return t


## Runs until [param node] is gone (or [param until] seconds of its clock).
func _run(node: Node, until := 99.0) -> void:
	Engine.time_scale = 4.0
	var frames := 0
	while is_instance_valid(node) and not node.is_queued_for_deletion() and float(node.clock) < until and frames < 20000:
		await get_tree().process_frame
		frames += 1
	Engine.time_scale = 1.0


func _release(field: Node3D, hero: Hero) -> Node:
	Game.profile.mp = 100000
	hero.cooldowns.clear()
	hero._cast_until = 0
	hero._cast(ClassData.find_skill(CLS, ID))
	var frames := 0
	var wound := false
	Engine.time_scale = 4.0
	while _ult(field) == null and frames < 20000:
		await get_tree().process_frame
		frames += 1
		wound = wound or not field.find_children("StarGodChatur_" + ID + "*", "", true, false).is_empty()
	Engine.time_scale = 1.0
	check(_ult(field) != null, "the cast is released")
	check(wound, "its own wind-up shows before the release")
	return _ult(field)


func _left(field: Node3D) -> Array:
	var out := []
	for node in field.find_children("*", "", true, false):
		var name_ := String(node.name)
		if name_.begins_with("WarGod") or name_.begins_with("AscendUlt_") or name_ == "ChaturTint" or name_.begins_with("StarGodChatur") or name_.begins_with("StarWindup"):
			out.append(name_)
	return out


func _close(field: Node3D) -> void:
	field.queue_free()
	await field.tree_exited
	await get_tree().process_frame
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "budget back %s" % VfxBudget.counters())


# --- One foe -------------------------------------------------------------------------------

func _alone() -> void:
	var parts := _field([Vector3(0, 0, 5.0)])
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var mob: Mob = parts[2][0]
	var skill := hero._ranked(ClassData.find_skill(CLS, ID))
	var full := float(skill.mult) * hero.rank_mult(skill)
	var node := await _release(field, hero)
	check(WarGod.active(hero) and hero.visual.visible, "the change begins with the lancer in sight")
	await _run(node, Ult.STAMP + 0.2)
	check(not hero.visual.visible, "the lancer is inside the giant")
	check(is_instance_valid(node.figure) and is_equal_approx(node.figure.build, 1.0), "the giant stands whole after the stamp")
	check(mob._stun > 0.0, "the stamp stuns")
	await _run(node, Ult.GATHER)
	check(int(node.thrown) == Ult.THRUSTS, "it threw all twelve (%d)" % int(node.thrown))
	await _run(node, Ult.BREAK + 0.1)
	check(hero.visual.visible and not WarGod.active(hero), "the lancer stands there again as the armour breaks")
	var plain := float(node.plain_mult())
	await _run(node)
	var list: Array = hero.log.get(mob.get_instance_id(), [])
	check(list.size() == Ult.THRUSTS + 2, "%d blows (%d)" % [Ult.THRUSTS + 2, list.size()])
	check(absf(_sum(list) - full - plain * Ult.THRUSTS) < full * 0.001, "a foe alone takes the whole and the normal attacks the thrusts stand for (%.2f: %.2f + 12 x %.3f)" % [_sum(list), full, plain])
	# Those are what a lancer throws in 10 s.
	var attack: Dictionary = Game.class_attack()
	var swings := 10.0 / (float(attack.interval) * (1.0 - hero._haste()))
	print("war god: 10 s of normal attacks here are %.1f swings of %.2f" % [swings, float(attack.mult)])
	check(absf(plain * Ult.THRUSTS * HeroStats.SKILL_POWER - swings * float(attack.mult)) < 0.01, "10 s of normal attacks, no more (%.2f of %.2f)" % [plain * Ult.THRUSTS * HeroStats.SKILL_POWER, swings * float(attack.mult)])
	var keys := []
	for blow: Array in list:
		check(String(blow[1]) == ID, "every blow is the skill's")
		keys.append((blow[2] as Dictionary).keys())
	check(keys[1] == ["burn"] and keys[2] == ["slow"] and keys[3] == [] and keys[4] == ["shred"], "fire burns, ice slows, light breaks armour (%s)" % [keys.slice(0, 5)])
	await get_tree().create_timer(2.2).timeout
	check(_left(field).is_empty(), "nothing is left on the field %s" % [_left(field)])
	await _close(field)


# --- A pack --------------------------------------------------------------------------------

func _pack() -> void:
	# Twenty foes, all in the fan and in reach, and one far off.
	var spots := [Vector3(0, 0, 4.0)]
	for i in 19:
		spots.append(Vector3(sin(lerpf(-0.8, 0.8, i / 18.0)), 0, cos(lerpf(-0.8, 0.8, i / 18.0))) * (4.6 + 0.06 * i))
	spots.append(Vector3(0, 0, 16.0))
	var parts := _field(spots)
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var mobs: Array = parts[2]
	var skill := hero._ranked(ClassData.find_skill(CLS, ID))
	var full := float(skill.mult) * hero.rank_mult(skill)
	var node := await _release(field, hero)
	var seen := []
	var was := 0
	Engine.time_scale = 4.0
	while is_instance_valid(node) and not node.is_queued_for_deletion():
		await get_tree().process_frame
		var blows := 0
		for key in hero.log:
			blows += (hero.log[key] as Array).size()
		if blows > was and is_instance_valid(node):
			seen.append(blows - was)
			was = blows
	Engine.time_scale = 1.0
	check(seen.size() == Ult.THRUSTS + 2 and seen.max() == ChaturSkillData.MAX_FOES and seen.min() == ChaturSkillData.MAX_FOES, "twelve of twenty foes a blow %s" % [seen])
	check(not hero.log.has((mobs[20] as Mob).get_instance_id()), "sixteen metres off nothing is struck")
	var whole := 0
	for i in 20:
		var list: Array = hero.log.get((mobs[i] as Mob).get_instance_id(), [])
		if list.size() == Ult.THRUSTS + 2:
			whole += 1
			if i > 0:
				check(absf(_sum(list) - full) < full * 0.001, "foe %d of the pack takes the whole (%.2f of %.2f)" % [i, _sum(list), full])
	check(whole == ChaturSkillData.MAX_FOES, "twelve foes of the pack take the whole (%d)" % whole)
	await get_tree().create_timer(2.0).timeout
	await _close(field)


# --- Its fan, its leaps of lightning --------------------------------------------------------

func _fan() -> void:
	# Before it, behind it, beside the fan next to one it strikes, and far to the side.
	var parts := _field([Vector3(0, 0, 6.0), Vector3(0, 0, -7.0), Vector3(6.0, 0, 1.0), Vector3(4.6, 0, 3.6), Vector3(0.5, 0, -1.4)])
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var mobs: Array = parts[2]
	var node := await _release(field, hero)
	await _run(node, Ult.GATHER)
	var counts := []
	for m: Mob in mobs:
		counts.append((hero.log.get(m.get_instance_id(), []) as Array).size())
	check(counts[0] == 13 and counts[3] == 13, "in front: the stamp and every thrust %s" % [counts])
	check(counts[1] == 0, "seven metres behind: none until the end %s" % [counts])
	check(counts[2] == 4, "beside the fan: the stamp and the three of lightning %s" % [counts])
	check(counts[4] == 13, "at its heels: every thrust %s" % [counts])
	await _run(node)
	check((hero.log.get((mobs[1] as Mob).get_instance_id(), []) as Array).size() == 1, "the last thrust strikes all round it")
	await get_tree().create_timer(2.0).timeout
	await _close(field)
	# Nobody in reach: it waits, and what it did not throw is not saved up.
	parts = _field([Vector3(0, 0, 11.5)])
	field = parts[0]
	hero = parts[1]
	node = await _release(field, hero)
	await _run(node, 5.0)
	check(int(node.thrown) == 0, "no thrust at the empty air")
	(parts[2][0] as Mob).position = Vector3(0, 0, 5.0)
	await _run(node)
	var full := float(hero._ranked(ClassData.find_skill(CLS, ID)).mult) * hero.rank_mult(ClassData.find_skill(CLS, ID))
	var list: Array = hero.log.get((parts[2][0] as Mob).get_instance_id(), [])
	check(list.size() >= 6 and list.size() < 10 and absf(float(list.back()[0]) - full * 0.4) < full * 0.001, "a foe that comes late takes the rest of the thrusts and the last one as it is (%d)" % list.size())
	await get_tree().create_timer(2.0).timeout
	await _close(field)


# --- What its caster does meanwhile ---------------------------------------------------------

func _attacks_and_mount() -> void:
	var parts := _field([Vector3(0, 0, 9.0)])
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	check(is_equal_approx(WarGod.reach(hero, 3.8), 3.8), "a lancer's own reach before")
	Game.profile["mounts"] = {"fire_drake": 1}
	Game.profile["mount"] = "fire_drake"
	check(hero.ride(true) and hero.is_riding(), "riding before the cast")
	var node := await _release(field, hero)
	await _run(node, 1.2)
	check(not hero.is_riding(), "off the mount for the form")
	check(is_equal_approx(WarGod.reach(hero, 3.8), WarGod.KEEP), "the giant keeps its distance")
	hero.engaged = true
	var way := hero._combat_step(0.016)
	check(way.z > 0.0, "it walks to a target out of its reach")
	(parts[2][0] as Mob).position = Vector3(0, 0, 5.0)
	hero._attack_timer = 0.0
	hero._cast_until = 0
	hero._combat_step(0.016)
	check(hero._attack_timer > 0.0 and hero._combo == 0, "no swing of its own in the form")
	check(not hero.ride(true), "a giant does not ride")
	var other: Dictionary = {}
	for s in Game.class_data().skills:
		if String(s.get("id", "")) != ID and float(s.get("mult", 0.0)) > 0.0:
			other = s
			break
	hero._cast(other)
	await _run(node, 3.0)
	var others := 0
	for blow: Array in hero.log.get((parts[2][0] as Mob).get_instance_id(), []):
		others += 1 if String(blow[1]) == String(other.id) else 0
	check(others > 0, "its other skills still work (%s)" % other.id)
	await _run(node)
	await get_tree().process_frame
	check(hero.is_riding(), "back in the saddle when it ends")
	hero._attack_timer = 0.0
	hero._cast_until = 0
	hero._basic_attack()
	check(hero._combo == 1, "its own swings are back afterwards")
	await get_tree().create_timer(2.2).timeout
	await _close(field)


func _foe_dies() -> void:
	var parts := _field([Vector3(0, 0, 5.0), Vector3(2.0, 0, 5.0)])
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var node := await _release(field, hero)
	await _run(node, 2.5)
	(parts[2][0] as Mob).free()
	hero.target = null
	(parts[2][1] as Mob).hp = 1
	await _run(node)
	check(not is_instance_valid(parts[2][1]) or (parts[2][1] as Mob).is_dead(), "the next foe takes over and falls")
	await get_tree().create_timer(2.0).timeout
	check(hero.visual.visible and _left(field).is_empty(), "with nobody left it ends as it should %s" % [_left(field)])
	await _close(field)


# --- Cut short ------------------------------------------------------------------------------

func _cut_short(how: String) -> void:
	var parts := _field([Vector3(0, 0, 5.0), Vector3(2.0, 0, 5.0)])
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var log := hero.log
	var rig := ThirdPersonCamera.new()
	field.add_child(rig)
	hero.camera_rig = rig
	var far := float(rig._target_distance)
	var lift := float(rig.height_offset)
	var plate := hero._name_plate.position.y if is_instance_valid(hero._name_plate) else 0.0
	var node := await _release(field, hero)
	await _run(node, 4.0)
	check(float(rig._target_distance) > far + 0.5 and float(rig.height_offset) > lift + 0.5, "%s: the camera stands back for the giant" % how)
	var before := 0
	for key in log:
		before += (log[key] as Array).size()
	check(before > 4, "%s: some blows landed before (%d)" % [how, before])
	var zone := Game.current_zone
	match how:
		"freed":
			hero.queue_free()
		"dead":
			hero._dead = true
		"town":
			hero.safe_zone = true
		"travel":
			Game.current_zone = &"somewhere_else"
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	check(not is_instance_valid(node) or node.is_queued_for_deletion(), "%s: it stops at once" % how)
	if how != "freed":
		check(hero.visual.visible and not WarGod.active(hero), "%s: the lancer's own body is back" % how)
		check(is_equal_approx(float(rig._target_distance), far) and is_equal_approx(float(rig.height_offset), lift), "%s: the camera is back where it was (%.2f, %.2f)" % [how, float(rig._target_distance) - far, float(rig.height_offset) - lift])
		check(is_equal_approx(hero._name_plate.position.y, plate), "%s: so is the name plate" % how)
	await get_tree().create_timer(2.4).timeout
	var after := 0
	for key in log:
		after += (log[key] as Array).size()
	check(after == before, "%s: no blow afterwards (%d -> %d)" % [how, before, after])
	check(_left(field).is_empty(), "%s: nothing of it is left %s" % [how, _left(field)])
	Game.current_zone = zone
	await _close(field)


## A second cast in the form (a cooldown reset) starts it anew.
func _again() -> void:
	var parts := _field([Vector3(0, 0, 5.0)])
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	var first := await _release(field, hero)
	await _run(first, 3.0)
	var skill := hero._ranked(ClassData.find_skill(CLS, ID))
	var second := AscendUlt.hero_cast(hero, skill, Vector3(0, 0, 5.0), hero.target)
	await get_tree().process_frame
	check(not is_instance_valid(first) or first.is_queued_for_deletion(), "a new form replaces the old one")
	check(WarGod.of(hero) == second and hero.visual.visible, "the new one begins from the lancer's own body")
	await _run(second)
	check(hero.visual.visible and not WarGod.active(hero), "and ends like any")
	await get_tree().create_timer(2.0).timeout
	await _close(field)


# --- Others ---------------------------------------------------------------------------------

func _ally() -> void:
	var parts := _field([Vector3(0, 0, 5.0)])
	var field: Node3D = parts[0]
	var hero: RecHero = parts[1]
	hero.position = Vector3(-4, 0, -2)
	var ally := RecAlly.new()
	ally.setup({"name": "Mate", "class": CLS, "level": 100, "stars": 500, "stance": "follow"}, 0, hero, field)
	field.add_child(ally)
	ally.set_physics_process(false)
	ally.global_position = Vector3.ZERO
	ally.target = parts[2][0]
	var skill: Dictionary = ally._ranked(ClassData.find_skill(CLS, ID)) if ally.has_method("_ranked") else ClassData.find_skill(CLS, ID)
	check(AscendUlt.ally_cast(ally, skill, Vector3(0, 0, 5.0), parts[2][0]), "a companion casts it")
	var node := _ult(field)
	await _run(node, 2.0)
	check(is_instance_valid(node.figure) and not ally.visual.visible and WarGod.active(ally), "a companion turns too")
	check(is_equal_approx(WarGod.reach(ally, 3.0), WarGod.KEEP), "and keeps the giant's distance")
	var plain := float(node.plain_mult())
	var full := float(node.total_mult)
	await _run(node)
	var list: Array = ally.log.get((parts[2][0] as Mob).get_instance_id(), [])
	check(list.size() == Ult.THRUSTS + 2 and absf(_sum(list) - full - plain * Ult.THRUSTS) < full * 0.001, "the companion's whole multiplier (%d blows, %.2f of %.2f)" % [list.size(), _sum(list), full + plain * Ult.THRUSTS])
	check(ally.visual.visible, "the companion's body is back")
	await get_tree().create_timer(2.0).timeout
	await _close(field)


func _rival() -> void:
	profile()
	var field := Node3D.new()
	add_child(field)
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.global_position = Vector3(0, 0, 5.0)
	var info := {"member": {"class": String(CLS), "name": "QA", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}
	var rival := RecRival.new()
	rival.setup_rival(info, Vector3.ZERO, hero, "QA")
	field.add_child(rival)
	rival.global_position = Vector3.ZERO
	rival.set_physics_process(false)
	await get_tree().process_frame
	rival.start_fight()
	hero.stats["dodge"] = 0.0
	Game.profile.hp = 1000000000
	var skill := rival._ranked(ClassData.find_skill(CLS, ID))
	var full := float(skill.mult) * HeroStats.SKILL_POWER * SkillRank.power(rival.skill_rank(skill))
	rival._resolve(skill, hero, hero.global_position)
	var node := _ult(field)
	check(node != null, "an AI player casts it")
	await _run(node, 2.0)
	check(is_instance_valid(node.figure) and WarGod.active(rival) and not rival._rv.hero_visual.visible, "an AI player turns too")
	rival._attack_timer = 0.0
	rival._basic_attack(hero)
	check(rival._combo == 0, "no swing of its own in the form")
	# Stunned, the giant holds still.
	var thrown := int(node.thrown)
	rival._stun = 1.6
	await _run(node, 3.4)
	check(int(node.thrown) <= thrown + 1, "a stunned giant does not thrust (%d -> %d)" % [thrown, int(node.thrown)])
	rival._stun = 0.0
	Game.profile.hp = 1000000000
	var plain := float(node.plain_mult())
	await _run(node)
	var list: Array = rival.log.get(hero.get_instance_id(), [])
	check(list.size() >= 11 and _sum(list) <= full + plain * Ult.THRUSTS + 0.01, "no more than the whole on a player (%d blows, %.2f of %.2f)" % [list.size(), _sum(list), full + plain * Ult.THRUSTS])
	check(absf(float(list.back()[0]) - full * 0.4) < full * 0.001, "the last thrust is 0.4 of it")
	check(rival._rv.hero_visual.visible and _ult(field) == null, "the AI player's body is back")
	await get_tree().create_timer(2.0).timeout
	await _close(field)


## A lancer as players build one (class_dps_probe): Lv.100 ★500, the whole Chatur set at its
## highest +, every skill at ★5.
func _built() -> void:
	Probe.build(CLS, 100, 500)
	for slot in ChaturGear.SLOTS:
		var piece: Dictionary = ChaturGear.item(String(CLS), slot)
		piece.plus = ItemData.MAX_PLUS
		Game.profile.equip[slot] = piece
	preload("res://tests/integration/test_hero.gd").ready_skills()
	Game.profile.hp = 100000000
	Game.profile.mp = 100000


## On a fighter of the very same gear, at the scale fights between players run at
## (GuildWarData.damage_scale): a whole cast, every thrust in front, with the crits it
## throws on average and the normal attacks it stands for, does not fell it from full HP.
func _fair() -> void:
	var took := {}
	for id: String in [ID, "dragon_emperor_lance"]:
		var parts := _field([], Vector3.ZERO, _built)
		var field: Node3D = parts[0]
		var hero: RecHero = parts[1]
		var info := {"member": {"class": String(CLS), "name": "QA", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
			"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}, "faithful": true}
		var rival := Rival.new()
		rival.setup_rival(info, Vector3(0, 0, 5.0), hero, "QA")
		rival.war_scale = GuildWarData.damage_scale
		field.add_child(rival)
		rival.global_position = Vector3(0, 0, 5.0)
		rival.set_physics_process(false)
		await get_tree().process_frame
		rival.start_fight()
		rival._dodge = 0.0
		hero.target = rival
		var crits := 1.0 + minf(float(hero.stats.crit), 1.0) * (hero.crit_mult() - 1.0)
		hero.stats["crit"] = 0.0
		var pool := 1000000000
		rival.hp = pool
		Game.profile.mp = 100000
		hero.cooldowns.clear()
		hero._cast_until = 0
		hero._cast(ClassData.find_skill(CLS, id))
		Engine.time_scale = 4.0
		var seen := false
		var frames := 0
		while frames < 60000:
			await get_tree().process_frame
			frames += 1
			var on := field.get_node_or_null("AscendUlt_" + id) != null
			seen = seen or on
			if seen and not on:
				break
		Engine.time_scale = 1.0
		took[id] = float(pool - int(rival.hp)) * crits / rival.max_hp
		print("%s on a fighter of the same gear: %d blows, %.0f%% of its %d HP (crits x%.2f, scale %.2f, atk %d, rank x%.2f)" % [id, (hero.log.get(rival.get_instance_id(), []) as Array).size(), 100.0 * took[id], rival.max_hp, crits, rival.war_scale, hero.stats.atk, hero.rank_mult(ClassData.find_skill(CLS, id))])
		await get_tree().create_timer(2.0).timeout
		await _close(field)
	check(float(took[ID]) > float(took["dragon_emperor_lance"]), "more than the ★500 there too")
	check(float(took[ID]) > 0.05 and float(took[ID]) < 1.0, "one cast does not fell a fighter of equal gear (%.0f%%)" % [100.0 * float(took[ID])])


## A guild war fighter turns, holds the giant's distance on foot, and falls in the form.
func _fighter() -> void:
	profile()
	var field := Node3D.new()
	add_child(field)
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.global_position = Vector3(0, 0, 5.0)
	var info := {"member": {"class": String(CLS), "name": "QA", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}
	var f := GuildFighter.new()
	f.setup_fighter(info, GuildFighter.TEAM_ENEMY, hero, Vector3.ZERO, "[QA]")
	field.add_child(f)
	f.global_position = Vector3.ZERO
	f.set_physics_process(false)
	await get_tree().process_frame
	f.start_fight()
	f.mp = 99999.0
	Game.profile.hp = 1000000000
	f._cast(f._ranked(ClassData.find_skill(CLS, ID)), hero)
	var frames := 0
	Engine.time_scale = 4.0
	while _ult(field) == null and frames < 20000:
		await get_tree().process_frame
		frames += 1
	Engine.time_scale = 1.0
	var node := _ult(field)
	check(node != null, "a guild fighter casts it")
	if node != null:
		await _run(node, 2.0)
		check(is_instance_valid(node.figure) and WarGod.active(f), "a guild fighter turns too")
		f._die()
		await get_tree().process_frame
		await get_tree().process_frame
		check(not is_instance_valid(node) or node.is_queued_for_deletion(), "a guild fighter's fall ends it")
	await get_tree().create_timer(2.0).timeout
	check(_left(field).is_empty(), "nothing of a fighter's giant is left %s" % [_left(field)])
	await _close(field)


## Low quality, a phone short of memory: the same blows, one giant, few pieces.
func _poor_phone() -> void:
	for mode in ["low", "pressure"]:
		GameSettings.quality = 0 if mode == "low" else 1
		if mode == "pressure":
			MemoryGuard.force(2, get_tree())
		var parts := _field([Vector3(0, 0, 5.0), Vector3(1.5, 0, 5.0)])
		var field: Node3D = parts[0]
		var hero: RecHero = parts[1]
		var skill := hero._ranked(ClassData.find_skill(CLS, ID))
		var full := float(skill.mult) * hero.rank_mult(skill)
		var node := await _release(field, hero)
		await _run(node, 2.0)
		check(is_instance_valid(node.figure), "%s: the player's own giant always stands" % mode)
		var most := 0
		Engine.time_scale = 4.0
		while is_instance_valid(node) and not node.is_queued_for_deletion():
			await get_tree().process_frame
			most = maxi(most, int(VfxBudget.counters().decorations))
		Engine.time_scale = 1.0
		check(most <= 12, "%s: few pieces at once (%d)" % [mode, most])
		var list: Array = hero.log.get((parts[2][1] as Mob).get_instance_id(), [])
		check(absf(_sum(list) - full) < full * 0.001, "%s: the same whole (%.2f of %.2f)" % [mode, _sum(list), full])
		await get_tree().create_timer(2.0).timeout
		await _close(field)
		MemoryGuard.force(-1, get_tree())
	GameSettings.quality = 2
