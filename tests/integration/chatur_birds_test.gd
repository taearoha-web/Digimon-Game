extends Node3D
## ฝูงนกล่าเหยื่อ, the Archer's จตุรเทพ skill (combat/chatur_ult/chatur_emerald_garuda.gd), does
## what its description says:
##   six pecks a foe and the great hawk add up to one whole, for one foe and for a pack
##   of 20 foes 12 are struck, the target among them; a fallen one's place goes to a newcomer,
##   and nobody takes more than the whole
##   the archer is free with the arrow: it walks and uses another skill while the birds hunt
##   the hunt follows foes that walk, and stops when the archer falls, leaves or is in town
##   a companion and a guild fighter cast it too; nothing is left on the field afterwards
##   godot --headless --path . res://tests/integration/chatur_birds_test.tscn
const STEP := 1.0 / 30.0
const CLS := &"archer"
const ID := "chatur_emerald_garuda"
const Ult := preload("res://combat/chatur_ult/chatur_emerald_garuda.gd")
const Flock := preload("res://combat/chatur_ult/_spirit_flock.gd")
var checks := 0
var failures := 0


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	ClassRoles.enabled = false
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	_plan()
	await _pack(1)
	await _pack(5)
	await _crowd()
	await _falling()
	await _free_archer()
	await _stops()
	await _others()
	Game.has_profile = false
	print("CHATUR BIRDS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _skill() -> Dictionary:
	return ClassData.find_skill(CLS, ID)


func _hero(field: Node3D) -> Hero:
	Game.new_profile(CLS, "Archer QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.party = []
	# The skill asks for the whole จตุรเทพ set (Game.skill_unlocked).
	for slot: String in ChaturGear.SLOTS:
		Game.profile.equip[slot] = ChaturGear.item("archer", slot)
	Game.profile.hp = 100000
	Game.profile.mp = 100000
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.refresh_stats()
	Game.profile.hp = int(hero.stats.max_hp)
	return hero


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	return field


func _mob(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"eclipse_warrior", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.hp = 1000000000
	mob.max_hp = mob.hp
	return mob


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _cast(hero: Hero, target: Mob) -> Node:
	var node := AscendUlt.hero_cast(hero, _skill(), target.global_position if target else hero.global_position, target)
	node.set_process(false)
	return node


## Runs the cast by hand up to [param until] on its own clock.
func _run(node: Node, until: float, each := Callable()) -> void:
	while is_instance_valid(node) and not bool(node.get("gone")) and float(node.get("clock")) < until - 0.0001:
		node._process(STEP)
		if each.is_valid():
			each.call()


func _whole(node: Node) -> float:
	return ChaturSkillData.ends_at(CLS) + float(node.linger()) + 0.2


func _birds(field: Node) -> int:
	return field.get_children().filter(func(c: Node) -> bool: return c.has_method("gather") and not c.is_queued_for_deletion()).size()


func _leftovers(field: Node3D, note: String) -> void:
	await get_tree().create_timer(2.4).timeout
	var left := []
	for child in field.get_children():
		if child is GodRangedKit or child is CanvasLayer or child is StarSkillArt or child.has_method("gather") or child.has_method("begin_hero"):
			left.append(String(child.name))
	check(left.is_empty(), "%s: nothing is left on the field (%s)" % [note, ", ".join(left)])


func _near(a: float, b: float) -> bool:
	return absf(a - b) < 0.0001


# ---------------------------------------------------------------------------

func _plan() -> void:
	var beats := ChaturSkillData.beats(CLS)
	var sum := 0.0
	var top := 0.0
	for b: Array in beats:
		sum += float(b[1])
		top = maxf(top, float(b[1]))
	check(_near(sum, 1.0), "the shares make one whole (%.3f)" % sum)
	check(_near(float(beats.back()[1]), top) and float(beats[0][1]) < top, "the hawk is the biggest blow")
	check(beats.size() == Ult.PECKS + 1 and beats.size() <= 8, "%d blows a foe" % beats.size())
	var skill := _skill()
	var text := String(skill.desc)
	var fx: Array = ChaturSkillData.FX[CLS]
	check(String(skill.name) == "ฝูงนกล่าเหยื่อ" and ChaturSkillData.NAMES[CLS] == skill.name, "its name")
	var hunt := Ult._at(0, Ult.PECKS - 1) + Ult.SPREAD - Ult._at(0, 0)
	for part: String in ["นกแสง %d ตัว" % Flock.COUNT, "นาน %d วิ ระหว่าง" % roundi(hunt), "ระยะ %d เมตร" % int(ChaturSkillData.REACH), "ตัวละ %d ครั้ง" % Ult.PECKS,
			"ครั้งละ %d%% ของพลังสกิล (%s)" % [roundi(float(beats[0][1]) * 100.0), ChaturSkillData.fx_text(fx[0])],
			"กลางวง %d%% (%s)" % [roundi(float(beats.back()[1]) * 100.0), ChaturSkillData.fx_text(fx[1])], "สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES,
			"ครบ %d ชิ้น" % ChaturSkillData.FULL]:
		check(text.contains(part), "the description says '%s'" % part)
	check(not text.contains("ครุฑ") and not text.contains("ผนึก") and not text.contains("ระลอก"), "and nothing of the old skill")
	check(AscendUlt.lead(skill) < 0.3, "the cast lets go of the archer with the arrow (%.2f s)" % AscendUlt.lead(skill))
	for cls in ChaturSkillData.IDS:
		var other: Dictionary = ChaturSkillData.pool(cls)[0]
		check(_near(AscendUlt.lead(other), AscendUlt.script_for(other).lead(other)), "%s keeps its own hold" % cls)
	check(GodSkillArt.signature(ID) != null and GodSkillArt.handles(skill), "its wind-up is drawn")


## One foe or a pack in reach: each takes the whole, in seven blows of its own.
func _pack(count: int) -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs: Array[Mob] = []
	for i in count:
		mobs.append(_mob(field, hero, Vector3(2.0 * i - 4.0, 0, 5)))
	var far := _mob(field, hero, Vector3(0, 0, 19))
	await _frames()
	var node := _cast(hero, mobs[0])
	check(node.marked.size() == count, "%d chosen (%d)" % [count, node.marked.size()])
	check(_birds(field) == 1, "the flock is on the field")
	var flock: Node3D = node._flock
	var dealt: Dictionary = node.dealt
	var last := {}
	var blows := {}
	var watch := {"aloft": 99, "hunting": 0, "samples": 0, "most": 0, "left": 99, "back": 0}
	for mob in mobs:
		last[mob] = mob.hp
		blows[mob] = 0
	_run(node, _whole(node), func() -> void:
		var most := 0
		for mob in mobs:
			if mob.hp < int(last[mob]):
				last[mob] = mob.hp
				blows[mob] += 1
				most += 1
		var t: float = node.clock
		if t > 1.2 and t < 7.3 and is_instance_valid(flock):
			var fly: Vector2i = flock.flying()
			watch.aloft = mini(watch.aloft, fly.x)
			watch.samples += 1
			watch.hunting += int(fly.y > 0)
			watch.most = maxi(watch.most, most)
		elif t >= 7.7 and is_instance_valid(flock):
			# (From the gathering on: the birds go into the hawk, and none comes back.)
			var now: int = flock.flying().x
			watch.back += int(now > int(watch.left))
			watch.left = now)
	for mob in mobs:
		check(_near(float(dealt.get(mob.get_instance_id(), 0.0)), 1.0), "%d foes: one whole each (%s)" % [count, str(dealt.get(mob.get_instance_id()))])
		check(blows[mob] == Ult.PECKS + 1, "%d foes: seven blows each (%d)" % [count, blows[mob]])
		check(mob._stun > 0.0 and mob.debuff_left("shred") > 7.0, "%d foes: the hawk stuns and breaks armour" % count)
	check(far.hp == far.max_hp, "a foe 19 m away is untouched")
	check(watch.aloft == Flock.COUNT, "%d foes: forty birds in the air all through the hunt (%d)" % [count, watch.aloft])
	check(watch.hunting > watch.samples * 0.6, "%d foes: birds on their way to a foe most of the time (%d of %d)" % [count, watch.hunting, watch.samples])
	check(watch.left == 0 and watch.back == 0, "%d foes: all of them go into the great hawk (%d left, back %d times)" % [count, watch.left, watch.back])
	check(watch.most <= 2, "%d foes: the pecks do not fall in one heap (%d at once)" % [count, watch.most])
	await _leftovers(field, "%d foes" % count)
	field.queue_free()
	await _frames()


## Twenty foes: twelve are struck, and no newcomer while twelve have been.
func _crowd() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs: Array[Mob] = []
	for i in 20:
		var a := TAU * float(i) / 20.0
		mobs.append(_mob(field, hero, Vector3(sin(a), 0, cos(a)) * (3.0 + 0.4 * i)))
	await _frames()
	var target := mobs[19]
	var node := _cast(hero, target)
	var dealt: Dictionary = node.dealt
	_run(node, 4.0)
	# Struck ones fall: their places stay empty, twelve have been struck.
	mobs[0].hp = 1
	mobs[0].take_hit(10, false, Color.WHITE, hero)
	_run(node, _whole(node))
	var hurt := mobs.filter(func(m: Mob) -> bool: return m.hp < m.max_hp).size()
	check(hurt == ChaturSkillData.MAX_FOES and dealt.size() == hurt, "of 20 foes 12 are struck (%d)" % hurt)
	check(_near(float(dealt.get(target.get_instance_id(), 0.0)), 1.0), "the target among them, though it stands farthest")
	for share: float in dealt.values():
		check(share <= 1.0001, "nobody takes more than the whole (%.2f)" % share)
	field.queue_free()
	await _frames()


## A foe falls before a bird touched it: a newcomer in reach takes its place, for what is left.
func _falling() -> void:
	var field := _field()
	var hero := _hero(field)
	var a := _mob(field, hero, Vector3(0, 0, 4))
	var b := _mob(field, hero, Vector3(3, 0, 4))
	await _frames()
	var node := _cast(hero, a)
	var dealt: Dictionary = node.dealt
	_run(node, 3.4)
	var had := float(dealt.get(b.get_instance_id(), 0.0))
	check(had > 0.05, "the second is struck too (%.2f)" % had)
	var late := _mob(field, hero, Vector3(-3, 0, 5))
	b.free()
	_run(node, 4.0)
	# The one left walks off, the birds after it.
	_run(node, 6.0, func() -> void: a.global_position += Vector3(0, 0, 4.0) * STEP)
	_run(node, _whole(node))
	check(_near(float(dealt.get(a.get_instance_id(), 0.0)), 1.0), "a foe that walks is hunted to the end (%s)" % str(dealt.get(a.get_instance_id())))
	var got := float(dealt.get(late.get_instance_id(), 0.0))
	check(got > 0.5 and got < 0.95, "a newcomer takes a fallen one's place, less than the whole (%.2f)" % got)
	await _leftovers(field, "a fallen foe")
	# Nobody about: the birds fly their hunt all the same, and nothing breaks.
	for mob: Mob in [a, late]:
		mob.free()
	node = _cast(hero, null)
	_run(node, _whole(node))
	check(node == null or not is_instance_valid(node) or node.gone, "with no foe it ends by itself")
	await _leftovers(field, "no foe")
	field.queue_free()
	await _frames()


## The real cast: held for the wind-up only, then the archer walks and casts on under the hunt.
func _free_archer() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 6))
	await _frames()
	hero.set_target(mob)
	var skill := _skill()
	check(Game.skill_unlocked(skill), "the set is worn, the skill is open")
	hero._cast_now(skill)
	var began := Time.get_ticks_msec()
	check(hero.casting_skill(), "the wind-up holds the archer")
	var node: Node = null
	while Time.get_ticks_msec() - began < 4000 and node == null:
		await get_tree().process_frame
		node = field.get_node_or_null("AscendUlt_" + ID)
	check(node != null, "the arrow is loosed")
	if node == null:
		return
	var loosed := Time.get_ticks_msec()
	while hero.casting_skill() and Time.get_ticks_msec() - loosed < 3000:
		await get_tree().process_frame
	var held := Time.get_ticks_msec() - loosed
	check(held < 450, "free %d ms after the release" % held)
	# It walks.
	var from := hero.global_position
	hero.move_input = Vector2(1, 0)
	for i in 20:
		hero._physics_process(1.0 / 60.0)
		await get_tree().physics_frame
	hero.move_input = Vector2.ZERO
	check(hero.global_position.distance_to(from) > 0.6, "it walks while the birds hunt (%.2f m)" % hero.global_position.distance_to(from))
	# It casts another skill.
	var other := {}
	for s: Dictionary in Game.class_data().skills:
		if not s.has("star") and String(s.shape) == "single" and Game.skill_unlocked(s):
			other = s
			break
	check(not other.is_empty(), "it knows another skill")
	Game.profile.mp = 100000
	hero.set_target(mob)
	hero._cast_now(other)
	check(hero.cooldown_ratio(other) > 0.5 and hero.casting_skill(), "it casts %s" % String(other.get("name", "")))
	await _frames(5)
	check(is_instance_valid(node) and not node.gone and _birds(field) == 1, "and the birds hunt on")
	var dealt: Dictionary = node.dealt
	node.set_process(false)
	_run(node, _whole(node))
	check(_near(float(dealt.get(mob.get_instance_id(), 0.0)), 1.0), "to the whole (%s)" % str(dealt))
	await _leftovers(field, "the real cast")
	field.queue_free()
	await _frames()


## The archer falls, changes the map, comes into a safe zone: no more blows, the birds go.
func _stops() -> void:
	for how in ["falls", "changes the map", "is in a safe zone"]:
		var field := _field()
		var hero := _hero(field)
		var mob := _mob(field, hero, Vector3(0, 0, 5))
		await _frames()
		var node := _cast(hero, mob)
		_run(node, 3.0)
		var hp := mob.hp
		check(hp < mob.max_hp, "%s: struck before" % how)
		match how:
			"falls": hero._dead = true
			"changes the map": Game.current_zone = &"forest"
			_: hero.safe_zone = true
		_run(node, 9.5)
		check(mob.hp == hp, "the archer %s: no more blows" % how)
		await get_tree().create_timer(0.7).timeout
		check(not is_instance_valid(node) and _birds(field) == 0, "the archer %s: the flock is gone within 0.7 s" % how)
		Game.current_zone = &"meadow"
		await _leftovers(field, "the archer %s" % how)
		field.queue_free()
		await _frames()


## A companion and a guild fighter cast it: the whole on each, the smaller flock.
func _others() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 5))
	var buddy := Companion.new()
	buddy.setup({"name": "QA", "class": CLS, "level": 100, "stars": 0, "stance": "follow"}, 0, hero, field)
	field.add_child(buddy)
	buddy.set_physics_process(false)
	buddy.set_process(false)
	buddy.global_position = Vector3(2, 0, 0)
	await _frames()
	check(AscendUlt.ally_cast(buddy, _skill(), mob.global_position, mob), "a companion casts it")
	var node := field.get_node("AscendUlt_" + ID)
	node.set_process(false)
	var dealt: Dictionary = node.dealt
	check(is_instance_valid(node._flock) and node._flock.flying().x <= Flock.LEAN and node._flock._n == Flock.LEAN, "with the smaller flock")
	_run(node, _whole(node))
	check(_near(float(dealt.get(mob.get_instance_id(), 0.0)), 1.0), "a companion's cast lands whole (%s)" % str(dealt.values()))
	check(mob.hp < mob.max_hp, "and hurts")
	await _frames()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var f := GuildFighter.new()
	f.setup_fighter(GuildWarData.make_fighter(CLS, 2, "QA", rng), GuildFighter.TEAM_ENEMY, hero, Vector3(0, 0, -4), "[QA]")
	field.add_child(f)
	f.set_physics_process(false)
	f.global_position = Vector3(0, 0, -4)
	f._frozen = false
	await _frames()
	var ai: Node = Ult.new()
	field.add_child(ai)
	ai.begin_rival(f, _skill(), hero.global_position, hero)
	ai.set_process(false)
	dealt = ai.dealt
	_run(ai, _whole(ai), func() -> void: Game.profile.hp = int(hero.stats.max_hp))
	check(_near(float(dealt.get(hero.get_instance_id(), 0.0)), 1.0), "a guild fighter's cast lands whole on the hero (%s)" % str(dealt.values()))
	await _leftovers(field, "an AI's cast")
	field.queue_free()
	await _frames()
