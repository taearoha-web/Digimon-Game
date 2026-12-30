extends Node3D
## อัญเชิญจิ้งจอกเก้าหาง (chatur_naga_king), the Summoner's skill of the full Chatur set:
##   * the page's Thai text agrees with the numbers of the code;
##   * the fox leaps in and lands once: half of the whole on twelve foes at most, with its stun;
##   * it stays a minute, one at a time, follows its summoner and leaves by itself, by its
##     summoner's fall, a change of map or a new call, and leaves nothing on the field;
##   * all of the world boss's six moves come in one stay, each on a foe once, twelve foes at most;
##     what it does to one foe stays within a summon's share (MOST of the whole);
##   * it is a Summon to every system: no monster of the field, no world boss, not in a save, not
##     fed to หลอมรวมอสูร, no summon's place taken;
##   * it fights other players by the rules of the other summons, as attacker and as target: a
##     duel with an AI fighter, an online duel, the guild war (never its own guild), a safe zone;
##     and an AI summoner's own fox does the same to the hero.
##   godot --headless --path . res://tests/integration/chatur_fox_test.tscn
const Ult := preload("res://combat/chatur_ult/chatur_naga_king.gd")
const Fx := preload("res://combat/fox_summon_fx.gd")
const CLS := &"summoner"
const ID := "chatur_naga_king"
const STEP := 1.0 / 30.0
## The most of the skill's whole one foe takes in a stay, bites and all.
const MOST := 1.6
const SIX := ["กรงเล็บฉีกจันทร์", "ฝนเพลิงจิ้งจอก", "เก้าหางฟาดพสุธา", "ปลุกวิญญาณจิ้งจอก", "ลำแสงเก้าหางล้างผลาญ", "จันทร์สีเลือดล้างภพ"]

var checks := 0
var failures := 0


class RecHero:
	extends Hero
	## The multipliers of the cast's own blows, per struck foe.
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		log.get_or_add(mob.get_instance_id(), []).append(mult)
		super._deal(mob, mult, color, vfx, melee, skill)


class FakeSocket:
	extends RefCounted
	var sent: Array = []
	func send_text(text: String) -> void:
		sent.append(JSON.parse_string(text))
	func poll() -> Array:
		return []
	func of(type: String) -> Array:
		return sent.filter(func(f): return String(f.get("t", "")) == type)


class DuelField:
	extends Node3D
	signal banner_requested(text: String)


class RemoteDouble:
	extends Node3D
	var player_id := ""
	func _ready() -> void:
		add_to_group("remote_players")
	func hit_flash(_color: Color) -> void:
		pass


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
	Game.current_zone = &"meadow"
	_text()
	await _arrival()
	await _stay()
	await _pack()
	await _cut_short()
	await _one_of_the_summons()
	await _duel()
	await _ai_summoner()
	await _guild_war()
	await _online_duel()
	Game.has_profile = false
	print("CHATUR FOX: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


# ---------------------------------------------------------------------------
# The stage
# ---------------------------------------------------------------------------

func _profile() -> void:
	Game.new_profile(CLS, "Fox QA")
	# (A new profile stands in the village, where nothing fights.)
	Game.current_zone = &"meadow"
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 0}
	Game.profile.party = []
	Game.profile.equip = {}
	for slot in ChaturGear.SLOTS:
		Game.profile.equip[slot] = ChaturGear.item(String(CLS), slot)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	return field


func _hero(field: Node3D, at := Vector3.ZERO) -> RecHero:
	var hero := RecHero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.set_process(false)
	hero.global_position = at
	hero.refresh_stats()
	hero.stats["dodge"] = 0.0
	Game.profile.hp = int(hero.stats.max_hp)
	return hero


func _mob(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"eclipse_warrior", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.hp = 1000000000000
	mob.max_hp = mob.hp
	return mob


func _skill() -> Dictionary:
	return ClassData.find_skill(CLS, ID)


func _tick(node: Variant, delta: float) -> void:
	if node == null or not is_instance_valid(node) or (node as Node).is_queued_for_deletion():
		return
	if node is SummonMob:
		(node as SummonMob)._physics_process(delta)
	else:
		(node as Node)._process(delta)


## Runs the cast and the creature together, by hand.
func _run(nodes: Array, seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		for node: Variant in nodes:
			if node != null and is_instance_valid(node) and node.get("gone") != true:
				_tick(node, STEP)
		t += STEP


## Casts it at [param at] and holds both nodes for _run: [the cast, the fox].
func _cast(hero: Hero, at: Vector3, target: Mob) -> Array:
	var ult := AscendUlt.hero_cast(hero, _skill(), at, target)
	if ult == null:
		return [null, null]
	ult.set_process(false)
	var fox: Node3D = ult.get("fox")
	if fox != null:
		fox.set_process(false)
		fox.set_physics_process(false)
	return [ult, fox]


func _mind(fox: Node3D) -> FoxSummon:
	return fox.get("fox")


## The fox's lights under [param field] (by their group: a second one of a name is renamed).
func _lights(field: Node) -> Array:
	return get_tree().get_nodes_in_group(Fx.K.GROUP).filter(func(n): return field.is_ancestor_of(n) and not n.is_queued_for_deletion())


## Nothing of the fox or its art under [param field].
func _clean(field: Node) -> Array:
	var left: Array = _lights(field).map(func(n): return String(n.name))
	for node in field.find_children("*", "", true, false):
		if node.is_queued_for_deletion():
			continue
		var called := String(node.name)
		if called.begins_with("SummonedNineTail") or called.begins_with("Fox") or called.begins_with("AscendUlt_") or FoxSummon.is_fox(node):
			left.append(called)
	return left


func _near(a: float, b: float) -> bool:
	return absf(a - b) < 0.001


# ---------------------------------------------------------------------------
# What the page says
# ---------------------------------------------------------------------------

func _text() -> void:
	var skill := _skill()
	var desc := String(skill.desc)
	check(String(skill.name) == "อัญเชิญจิ้งจอกเก้าหาง" and AscendUlt.handles(skill), "its name, and a script of its own (%s)" % skill.name)
	check(ChaturSkillData.BEATS.has(CLS) and ChaturSkillData.beats(CLS).size() == 1, "its landing is its one beat")
	var beat: Array = ChaturSkillData.beats(CLS)[0]
	var fx: Array = ChaturSkillData.FX[CLS]
	check(desc.contains("%d%% ของพลังสกิล มึน %d วิ เกราะแตก %d%% นาน %d วิ" % [int(round(float(beat[1]) * 100.0)), int(fx[1].stun), int(round(float(fx[1].shred[0]) * 100.0)), int(fx[1].shred[1])]), "the landing's share, stun and shred are the code's")
	check(desc.contains("รัศมี %d ม." % int(Ult.LAND)) and desc.contains("สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES), "so are its radius and its foes")
	check(desc.contains("%d วิ (มีได้ทีละ 1 ตัว)" % int(FoxSummon.SECS)), "a minute, one at a time")
	check(desc.contains("ไม่เกิน %d ตัว" % FoxSummon.MAX_FOES), "a move's most foes")
	var low := 1.0
	var high := 0.0
	for kind in FoxSummon.ORDER:
		low = minf(low, float(FoxSummon.SHARE[kind]))
		high = maxf(high, float(FoxSummon.SHARE[kind]))
	check(desc.contains("ท่าละ %d-%d%% ของพลังสกิล" % [int(round(low * 100.0)), int(round(high * 100.0))]), "the five moves' shares (%.3f to %.3f)" % [low, high])
	check(desc.contains("%d ท่า" % FoxSummon.ORDER.size()) and desc.contains("ศัตรูรอบตัว %d%% ของพลังสกิล" % int(round(float(FoxSummon.SHARE.moon) * 100.0))), "the moon's share")
	check(desc.contains("ช้าลง %s วิ" % str(float(fx[0].slow))), "the tails' slow")
	check(desc.contains("สูงสุด %s เท่า" % str(Summon.size_for_rank(5))) and is_equal_approx(Summon.size_for_rank(1), 1.0), "a person's size at its first rank, 1.5 times at the fifth")
	for name in SIX:
		check(desc.contains(name), "it names %s" % name)
	for kind in FoxSummon.ORDER + ["moon"]:
		check(FoxMoves.title(kind) in SIX, "%s keeps the boss's name (%s)" % [kind, FoxMoves.title(kind)])
	for cls in ClassData.IDS:
		for s in ClassData.pool(cls):
			check(not String(s.name).contains("นาคราช") and not String(s.desc).contains("นาคราช"), "%s: no word of the old skill" % s.id)
	check(String(ClassData.find_skill(CLS, "primordial_beast_court").desc).contains("จิ้งจอกเก้าหางไม่ถูกหลอม"), "หลอมรวมอสูร says it spares the fox")


# ---------------------------------------------------------------------------
# Its coming
# ---------------------------------------------------------------------------

func _arrival() -> void:
	_profile()
	var field := _field()
	var hero := _hero(field)
	var skill := _skill()
	var total := float(skill.mult) * hero.rank_mult(skill)
	var mobs: Array[Mob] = []
	for i in 20:
		mobs.append(_mob(field, hero, Vector3(cos(i * 0.7) * (1.0 + i * 0.2), 0, 6.0 + sin(i * 0.7) * (1.0 + i * 0.2))))
	await _frames()
	var pair := _cast(hero, mobs[0].global_position, mobs[0])
	var fox: Summon = pair[1]
	check(fox != null and FoxSummon.is_fox(fox) and fox.get_parent() == field, "the cast calls the fox")
	if fox == null:
		return
	check(not ((fox as Node) is Mob) and not fox.is_in_group("mobs") and fox.is_in_group("summons"), "a summon, never a monster of the field")
	check(not fox.has_meta(FoxShrineData.META), "not the world boss to any system")
	check(hero._summons.has(fox), "it is among its summoner's creatures")
	check(_mind(fox).arriving() and hero.log.is_empty(), "nobody is struck before it lands")
	_run(pair, 0.4)
	check(hero.log.is_empty() and _mind(fox).arriving(), "it is in the air")
	_run(pair, 0.4)
	check(hero.log.size() == 12, "its landing strikes twelve of twenty (%d)" % hero.log.size())
	check(hero.log.has(mobs[0].get_instance_id()), "the target among them")
	var once := true
	var full := true
	for list: Array in hero.log.values():
		once = once and list.size() == 1
		full = full and _near(float(list[0]) / total, float(ChaturSkillData.beats(CLS)[0][1]))
	check(once and full, "one blow each, half of the whole")
	check(mobs.filter(func(m): return m._stun > 0.0).size() == 12, "and stunned")
	check((fox.global_position - mobs[0].global_position).length() < 4.0, "it lands beside its target")
	var size := fox.scale.y * float(Summon.KINDS.nine_tail.height)
	check(size >= 2.4 and size <= 3.4, "a person's size at the first rank (%.1f m to the tips of its ears)" % size)
	# Nobody there: it comes all the same.
	field.queue_free()
	await _frames(3)
	var empty := _field()
	_profile()
	var alone := _hero(empty)
	await _frames()
	var lone := _cast(alone, Vector3(0, 0, 5), null)
	_run(lone, 3.0)
	check(is_instance_valid(lone[1]) and alone.log.is_empty() and not _mind(lone[1]).arriving(), "with no foe near it comes and waits by its summoner")
	empty.queue_free()
	await _frames(3)


# ---------------------------------------------------------------------------
# Its minute
# ---------------------------------------------------------------------------

func _stay() -> void:
	_profile()
	var field := _field()
	var hero := _hero(field)
	var foe := _mob(field, hero, Vector3(0, 0, 6))
	await _frames()
	var pair := _cast(hero, foe.global_position, foe)
	var fox: Summon = pair[1]
	var mind := _mind(fox)
	var blows := {}
	mind.struck.connect(func(kind: String, _foe: Node3D, _share: float): blows[kind] = int(blows.get(kind, 0)) + 1)
	var t := 0.0
	var gone := -1.0
	while t < 66.0:
		_run(pair, STEP)
		t += STEP
		if gone < 0.0 and (not is_instance_valid(fox) or fox._fading):
			gone = t
			break
	check(gone >= FoxSummon.SECS - 1.0 and gone <= FoxSummon.SECS + 3.0, "it stays a minute (%.1f s)" % gone)
	for kind in FoxSummon.ORDER:
		check(int(mind.done.get(kind, 0)) >= 2, "%s comes in its stay (%d times)" % [kind, int(mind.done.get(kind, 0))])
		check(int(blows.get(kind, 0)) == int(mind.done.get(kind, 0)) or kind in ["rain", "beam", "claw"] and int(blows.get(kind, 0)) >= 1, "%s strikes its foe once a time (%d of %d)" % [kind, int(blows.get(kind, 0)), int(mind.done.get(kind, 0))])
	check(int(mind.done.get("moon", 0)) == 1 and int(blows.get("moon", 0)) == 1, "the blood moon once, at the end")
	var moves := float(mind.dealt.get(foe.get_instance_id(), 0.0))
	var all := float(ChaturSkillData.beats(CLS)[0][1]) + moves
	check(all > 1.0 and all <= MOST, "all it does to one foe: %.2f of the whole (%.2f in %d moves and %d bites)" % [all, moves, mind.done.values().reduce(func(a, b): return a + b, 0), int(blows.get("bite", 0))])
	print("  its stay: %.3f of the whole on one foe (%s)" % [all, blows])
	await get_tree().create_timer(3.4).timeout
	check(not is_instance_valid(fox), "then it is gone")
	check(hero._summons.filter(func(s): return is_instance_valid(s)).is_empty(), "from its summoner's list too")
	check(_clean(field).is_empty(), "and nothing of it is left on the field (%s)" % str(_clean(field)))
	# It follows its summoner when there is nobody to fight.
	foe.queue_free()
	await _frames()
	var two := _cast(hero, Vector3(0, 0, 4), null)
	_run(two, 2.5)
	hero.global_position = Vector3(14, 0, -6)
	_run(two, 6.0)
	check(is_instance_valid(two[1]) and (two[1].global_position - hero.global_position).length() < 6.0, "it follows its summoner (%.1f m off)" % (two[1].global_position - hero.global_position).length())
	field.queue_free()
	await _frames(3)


## Twenty round it: no move strikes more than twelve, nobody twice by one move.
func _pack() -> void:
	_profile()
	var field := _field()
	var hero := _hero(field)
	var mobs: Array[Mob] = []
	for i in 20:
		mobs.append(_mob(field, hero, Vector3(cos(TAU * i / 20.0) * (2.0 + (i % 3)), 0, 5.0 + sin(TAU * i / 20.0) * (2.0 + (i % 3)))))
	await _frames()
	var pair := _cast(hero, mobs[0].global_position, mobs[0])
	var mind := _mind(pair[1])
	var now := {"kind": "", "hit": {}}
	var worst := {}
	var twice := [false]
	mind.began.connect(func(kind: String):
		now.kind = kind
		now.hit = {})
	mind.struck.connect(func(kind: String, foe: Node3D, _share: float):
		if kind == "bite":
			return
		twice[0] = twice[0] or now.hit.has(foe.get_instance_id())
		now.hit[foe.get_instance_id()] = true
		worst[kind] = maxi(int(worst.get(kind, 0)), now.hit.size()))
	_run(pair, 62.0)
	check(not twice[0], "no foe is struck twice by one move")
	for kind in FoxSummon.ORDER + ["moon"]:
		check(int(worst.get(kind, 0)) >= 2 and int(worst.get(kind, 0)) <= FoxSummon.MAX_FOES, "%s strikes a pack, twelve at most (%d of 20)" % [kind, int(worst.get(kind, 0))])
	check(int(worst.get("moon", 0)) == FoxSummon.MAX_FOES, "the moon takes twelve of twenty")
	field.queue_free()
	await _frames(3)


# ---------------------------------------------------------------------------
# Cut short
# ---------------------------------------------------------------------------

func _cut_short() -> void:
	# Its foe dies while it is in the air, and in the middle of each move.
	_profile()
	var field := _field()
	var hero := _hero(field)
	var foe := _mob(field, hero, Vector3(0, 0, 6))
	await _frames()
	var pair := _cast(hero, foe.global_position, foe)
	_run(pair, 0.3)
	foe.free()
	_run(pair, 2.0)
	check(is_instance_valid(pair[1]) and hero.log.is_empty(), "its target gone while it leaps, it lands and strikes nobody (%s, %s)" % [is_instance_valid(pair[1]), hero.log])
	var mind := _mind(pair[1])
	for kind in FoxSummon.ORDER + ["moon"]:
		var prey := _mob(field, hero, pair[1].global_position + Vector3(0, 0, 2.4))
		mind._cut()
		mind._begin(kind, prey)
		check(mind.move() == kind, "%s begins" % kind)
		_run(pair, 0.2)
		prey.free()
		_run(pair, 4.0)
		check(is_instance_valid(pair[1]) and not mind.busy(), "%s ends though its foe is gone (%s)" % [kind, mind.move()])
	# Felled in the middle of its beam: the beam goes with it.
	var last := _mob(field, hero, pair[1].global_position + Vector3(0, 0, 4))
	mind._cut()
	# (The beams of the moves before end by the real clock: only this one counts.)
	var before := _lights(field).map(func(n): return n.get_instance_id())
	var burning := func() -> int: return _lights(field).filter(func(n): return n.has_node("Beam") and not before.has(n.get_instance_id())).size()
	mind._begin("beam", last)
	_run(pair, float(FoxSummon.LEAD.beam) + 0.2)
	check(burning.call() == 1, "the beam burns (%d)" % burning.call())
	pair[1].take_damage(1.0e12)
	await _frames()
	check(pair[1].is_dead() and burning.call() == 0, "felled in its beam, it takes the beam along (%d)" % burning.call())
	last.free()
	# Its summoner falls while it leaps.
	hero.log.clear()
	var witness := _mob(field, hero, Vector3(0, 0, 6))
	await _frames()
	pair = _cast(hero, witness.global_position, witness)
	_run(pair, 0.3)
	Game.profile.hp = 0
	hero._dead = true
	_run(pair, 1.0)
	check(hero.log.is_empty(), "its summoner fallen, its landing strikes nobody")
	await get_tree().create_timer(3.4).timeout
	check(not is_instance_valid(pair[1]), "and it leaves with its summoner")
	field.queue_free()
	await _frames(3)
	# Its summoner leaves the field with it in the air, and later in its stay.
	for wait in [0.3, 4.0]:
		_profile()
		var place := _field()
		var who := _hero(place)
		var prey := _mob(place, who, Vector3(0, 0, 6))
		await _frames()
		var cast := _cast(who, prey.global_position, prey)
		_run(cast, wait)
		var hp := prey.hp
		who.queue_free()
		await _frames()
		_run(cast, 1.0)
		await _frames(3)
		check(prey.hp == hp and not is_instance_valid(cast[1]), "its summoner gone after %.1f s, it is gone, with no blow more" % wait)
		check(_clean(place).filter(func(n): return n == "SummonedNineTail" or n.begins_with("AscendUlt_")).is_empty(), "nothing goes on without it")
		place.queue_free()
		await _frames(3)
	# Another map: the cast stops, and the field takes the fox with it.
	_profile()
	var here := _field()
	var h := _hero(here)
	var m := _mob(here, h, Vector3(0, 0, 6))
	await _frames()
	var c := _cast(h, m.global_position, m)
	_run(c, 0.3)
	Game.current_zone = &"forest"
	_run(c, 0.6)
	check(h.log.is_empty(), "a change of map during the leap: no blow lands")
	here.queue_free()
	await _frames(3)
	Game.current_zone = &"meadow"
	check(get_tree().get_nodes_in_group("summons").is_empty(), "no fox crosses to the next map")


# ---------------------------------------------------------------------------
# One of the summons
# ---------------------------------------------------------------------------

func _one_of_the_summons() -> void:
	_profile()
	var field := _field()
	var hero := _hero(field)
	var foe := _mob(field, hero, Vector3(0, 0, 6))
	await _frames()
	var first := _cast(hero, foe.global_position, foe)
	_run(first, 3.0)
	# A second call: one at a time.
	var second := _cast(hero, foe.global_position, foe)
	_run([first[1]] + second, 1.0)
	check(hero._summons.filter(func(s): return FoxSummon.is_fox(s)).size() == 1 and hero._summons.has(second[1]), "one at a time: a new call sends the first away")
	check(first[1].is_dead() or first[1]._fading, "the first leaves the fight at once")
	# It takes no other summon's place, and none pushes it out.
	for i in 3:
		hero._summon(ClassData.find_skill(CLS, "moonwolf_pact"), 1.0)
	await _frames()
	check(is_instance_valid(second[1]) and hero._summons.has(second[1]), "calling others never sends it away")
	check(FoxSummon.others(hero._summons) <= 5 and FoxSummon.others(hero._summons) >= 1, "and it leaves the others their places (%d)" % FoxSummon.others(hero._summons))
	# หลอมรวมอสูร feeds on the others and spares it.
	var fusion := AscendUlt.hero_cast(hero, ClassData.find_skill(CLS, "primordial_beast_court"), foe.global_position, foe) as PrimordialBeastCourt
	fusion.set_process(false)
	check(fusion.fed >= 1 and hero._summons == [second[1]] and not second[1].is_dead(), "หลอมรวมอสูร takes the others (%d) and spares the fox" % fusion.fed)
	fusion.queue_free()
	# A safe zone: it stands by.
	var mind := _mind(second[1])
	_run(second, 1.0)
	hero.safe_zone = true
	mind._cut()
	mind._rest = 0.0
	var before := foe.hp
	_run(second, 4.0)
	check(foe.hp == before and not mind.busy(), "in a safe zone it starts nothing")
	hero.safe_zone = false
	# Nothing of it in the save.
	Game.current_zone = &"meadow"
	var text := JSON.stringify(Game.profile)
	check(not text.contains("nine_tail") and not text.contains("SummonedNineTail"), "the save keeps no fox")
	# The class's covenant lengthens and strengthens it like the others.
	var spec := {"kind": FoxSummon.KIND, "count": 1, "secs": FoxSummon.SECS, "interval": 1.3}
	var plain := Summon.new()
	plain.setup(hero, ID, spec, 1.0, 0, 1, 1)
	var hp := float(hero.stats.max_hp)
	var share := float(plain.max_hp) / hp
	check(share >= 1.2 and share <= Summon.LEGEND_HP_SHARE * SkillRank.summon_hp_scale(5), "its health %.1f of its summoner's: no less than a legend's of the first rank, no more than one of the fifth" % share)
	plain.free()
	# Dismissed by name.
	second[1].dismiss()
	await get_tree().create_timer(3.4).timeout
	check(not is_instance_valid(second[1]), "dismissed, it burns away")
	field.queue_free()
	await _frames(3)


# ---------------------------------------------------------------------------
# Against other players
# ---------------------------------------------------------------------------

func _info() -> Dictionary:
	var kept: Dictionary = Game.profile
	_profile()
	var p: Dictionary = Game.profile.duplicate(true)
	Game.profile = kept
	return {"member": {"class": String(CLS), "name": "AI QA", "level": 100}, "profile": p, "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}


func _rival(field: Node3D, hero: Hero, at: Vector3) -> Rival:
	var rival := Rival.new()
	rival.setup_rival(_info(), at, hero, "QA")
	field.add_child(rival)
	rival.global_position = at
	rival.set_physics_process(false)
	# (A new profile on the way: the hero's sheet is its own again.)
	hero.refresh_stats()
	hero.stats["dodge"] = 0.0
	Game.profile.hp = int(hero.stats.max_hp)
	return rival


## The hero's fox against an AI player of equal gear.
func _duel() -> void:
	_profile()
	var field := _field()
	var hero := _hero(field)
	var rival := _rival(field, hero, Vector3(0, 0, 6))
	await _frames()
	rival.start_fight()
	rival._dodge = 0.0
	var skill := _skill()
	var pair := _cast(hero, rival.global_position, rival)
	var fox: Summon = pair[1]
	var mind := _mind(fox)
	check(is_equal_approx(mind.share_on(rival), SkillLadder.pvp(CLS, SkillLadder.CHATUR)) and is_equal_approx(mind.share_on(_mob(field, hero, Vector3(60, 0, 60))), 1.0) and is_equal_approx(mind.focus_on(rival), 1.0), "another player takes the skill's PvP share, a monster the whole")
	var kinds := {}
	mind.struck.connect(func(kind: String, foe: Node3D, _share: float):
		if foe == rival:
			kinds[kind] = true)
	var full := rival.max_hp
	rival.hp = full
	BurstGuard.clear()
	_run(pair, 1.0)
	check(rival.hp < full, "its landing hurts the other player (%d of %d left)" % [rival.hp, full])
	# (He is healed on the way: here every move is wanted.)
	var total := 0.0
	var t := 0.0
	var alive := rival.hp > 0
	while t < 61.0 and is_instance_valid(fox) and not fox._fading:
		var was := rival.hp
		_run(pair, STEP)
		t += STEP
		total += float(was - rival.hp) / float(full)
		alive = alive and not rival.is_dead()
		rival.hp = full
	for kind in FoxSummon.ORDER + ["moon"]:
		check(kinds.has(kind), "%s strikes another player" % kind)
	check(alive, "no one blow of it fells a player")
	print("  duel: the whole stay took %.2f of a player's full HP beside the landing" % total)
	# As a target: he picks it, hurts it and can fell it.
	BurstGuard.clear()
	pair = _cast(hero, rival.global_position, rival)
	fox = pair[1]
	_run(pair, 2.0)
	check(rival._targets().has(fox), "an enemy may pick it as a target")
	var hp := fox.hp
	rival._hit(fox, 1.0, Color.WHITE)
	check(fox.hp < hp, "his blows hurt it (%d of %d left)" % [fox.hp, fox.max_hp])
	var blows := 1
	while not fox.is_dead() and blows < 4000:
		rival._hit(fox, 1.0, Color.WHITE)
		blows += 1
	check(fox.is_dead(), "and fell it, after %d plain blows" % blows)
	rival.stop_fight()
	field.queue_free()
	await _frames(3)
	BurstGuard.clear()


## An AI summoner's fox: a SummonMob, the hero's enemy, by the same rules.
func _ai_summoner() -> void:
	_profile()
	var field := _field()
	var hero := _hero(field)
	var rival := _rival(field, hero, Vector3(0, 0, 6))
	await _frames()
	rival.start_fight()
	Game.profile.hp = int(hero.stats.max_hp)
	BurstGuard.clear()
	var skill := rival._ranked(_skill())
	check(AscendUlt.rival_cast(rival, skill, hero.global_position, hero), "an AI summoner casts it")
	var ult: Node = field.get_node_or_null("AscendUlt_" + ID)
	var fox: Node3D = ult.get("fox") if ult != null else null
	check(fox is SummonMob and FoxSummon.is_fox(fox) and rival._summons.has(fox), "its fox is on the enemy's side")
	if fox == null:
		return
	ult.set_process(false)
	fox.set_physics_process(false)
	check(not (fox as SummonMob).is_boss and not fox.has_meta(FoxShrineData.META) and (fox as SummonMob).monster_id != FoxShrineData.BOSS, "and no world boss")
	var mind := _mind(fox)
	var kinds := {}
	mind.struck.connect(func(kind: String, foe: Node3D, _share: float):
		if foe == hero:
			kinds[kind] = true)
	var pair := [ult, fox]
	var full := int(hero.stats.max_hp)
	_run(pair, 1.0)
	check(int(Game.profile.hp) < full and int(Game.profile.hp) > 0, "its landing hurts the hero and leaves it standing (%d of %d)" % [int(Game.profile.hp), full])
	var t := 0.0
	var fell := false
	while t < 61.0 and is_instance_valid(fox) and not (fox as SummonMob)._dead:
		hero._invulnerable_until = 0
		_run(pair, STEP)
		t += STEP
		fell = fell or int(Game.profile.hp) <= 0
		Game.profile.hp = full
	for kind in FoxSummon.ORDER + ["moon"]:
		check(kinds.has(kind), "the AI's fox: %s strikes the hero" % kind)
	check(not fell, "none of its blows fells a full hero")
	check(t >= FoxSummon.SECS - 5.0, "it stays its minute (%.1f s)" % t)
	await get_tree().create_timer(3.4).timeout
	check(not is_instance_valid(fox), "and leaves the field")
	# The hero can strike it down; a stun breaks what it gathers.
	AscendUlt.rival_cast(rival, skill, hero.global_position, hero)
	ult = field.get_node_or_null("AscendUlt_" + ID)
	fox = ult.get("fox")
	ult.set_process(false)
	fox.set_physics_process(false)
	_run([ult, fox], 2.2)
	mind = _mind(fox)
	mind._cut()
	mind._begin("beam", hero)
	(fox as SummonMob).apply_stun(1.0)
	check(mind.move() == "", "a stun breaks its wind-up")
	(fox as SummonMob).take_hit((fox as SummonMob).hp + 1, false, Color.WHITE, hero)
	check((fox as SummonMob).is_dead(), "the hero can fell it")
	rival.stop_fight()
	check(rival._summons.is_empty(), "the fight over, its creatures go")
	field.queue_free()
	await _frames(3)
	BurstGuard.clear()


## The siege: the hero's fox and an ally's strike the other guild only, an enemy's strikes us.
func _guild_war() -> void:
	_profile()
	Game.guildwar_party_chosen = false
	Game.current_zone = &"guildwar"
	Game.guildwar_save_checkpoint(7, GuildWarData.DURATION, false, [0, 0], 0, 0, 0, {"gates": [0, 0, 0, 0, 0], "owner": -1})
	Game.guildwar_resuming = true
	var zone := Zone.new()
	zone.zone_id = &"guildwar"
	add_child(zone)
	var m: GuildWarMatch = zone.gw_match
	check(m != null and GuildWarMatch.in_war(), "a guild war is on")
	if m == null:
		zone.queue_free()
		return
	if m.ally_leader == null:
		m.ally_leader = GuildWarMatch.pick_leader(m.allies)
		m.ally_leader.make_leader()
	m._timer = 0.05
	for i in 30:
		await _frames(1)
		if m.state == "fight":
			break
	var hero: Hero = m.hero
	hero.set_physics_process(false)
	for f in m.allies + m.enemies:
		f.set_physics_process(false)
		f._guard_until = 0
	hero.grace(0.0)
	var spot := GuildWarMatch.hero_camp() + Vector3(0, 0, -30)
	var ally: GuildFighter = m.allies[0]
	var enemies: Array = m.enemies.slice(0, 3)
	var skill := _skill()
	var away := GuildWarMatch.hero_camp() + Vector3(0, 0, 60)
	for f in m.allies + m.enemies:
		f.global_position = away
	ally.global_position = spot + Vector3(1.5, 0, 0)
	hero.global_position = spot
	hero.safe_zone = false
	for i in enemies.size():
		(enemies[i] as GuildFighter).global_position = spot + Vector3(-2.0 + 2.0 * i, 0, -5.0)
	# (Nobody falls here: each of them is needed to the end.)
	for f in m.allies + m.enemies:
		f.max_hp *= 100
	var full := func(list: Array) -> void:
		for f in list:
			f.hp = f.max_hp
	full.call(m.allies + m.enemies)
	var ult := AscendUlt.hero_cast(hero, skill, enemies[0].global_position, enemies[0])
	var fox: Node3D = ult.get("fox")
	ult.set_process(false)
	fox.set_process(false)
	_run([ult, fox], 9.0)
	check(enemies.all(func(e): return int(e.hp) < int(e.max_hp)), "the hero's fox strikes the enemy guild (%s)" % str(enemies.map(func(e): return snappedf(float(e.hp) / e.max_hp, 0.01))))
	check(m.allies.all(func(a): return int(a.hp) == int(a.max_hp)), "never its own guild")
	fox.call("dismiss")
	# A fighter under the guard of its camp takes nothing.
	full.call(enemies)
	for e in enemies:
		e._guard_until = GameClock.msec() + 60000
	ult = AscendUlt.hero_cast(hero, skill, enemies[0].global_position, enemies[0])
	fox = ult.get("fox")
	ult.set_process(false)
	fox.set_process(false)
	_run([ult, fox], 6.0)
	check(enemies.all(func(e): return int(e.hp) == int(e.max_hp)), "a fighter under the guard of its camp takes nothing")
	fox.call("dismiss")
	for e in enemies:
		e._guard_until = 0
	# An ally's: a Summon, the hero's side.
	full.call(m.allies + m.enemies)
	check(AscendUlt.rival_cast(ally, skill, enemies[0].global_position, enemies[0]), "an allied fighter casts it")
	fox = ally._summons.back() if not ally._summons.is_empty() else null
	check(fox is Summon and FoxSummon.is_fox(fox), "its fox is a friend")
	if fox != null:
		ult = ally.get_parent().get_node_or_null("AscendUlt_" + ID)
		fox.set_process(false)
		if ult != null:
			ult.set_process(false)
		var hp := int(Game.profile.hp)
		_run([ult, fox], 9.0)
		check(enemies.any(func(e): return int(e.hp) < int(e.max_hp)) and m.allies.all(func(a): return int(a.hp) == int(a.max_hp)) and int(Game.profile.hp) >= hp, "it strikes the other guild, never ours")
		ally._dismiss_summons()
	# An enemy's: it goes for our fighters and the hero, never for its own guild.
	await _frames()
	full.call(m.allies + m.enemies)
	hero.refresh_stats()
	Game.profile.hp = int(hero.stats.max_hp)
	var foe: GuildFighter = enemies[0]
	foe._victim = hero
	check(AscendUlt.rival_cast(foe, skill, hero.global_position, hero), "an enemy fighter casts it")
	fox = foe._summons.back() if not foe._summons.is_empty() else null
	check(fox is SummonMob and FoxSummon.is_fox(fox), "its fox is an enemy")
	if fox != null:
		ult = foe.get_parent().get_node_or_null("AscendUlt_" + ID)
		fox.set_physics_process(false)
		if ult != null:
			ult.set_process(false)
		_run([ult, fox], 9.0)
		check(int(Game.profile.hp) < int(hero.stats.max_hp), "it strikes the hero")
		check(int(ally.hp) < int(ally.max_hp), "and the fighter beside it (%d of %d)" % [ally.hp, ally.max_hp])
		check(m.enemies.filter(func(e): return e.team == foe.team).all(func(e): return int(e.hp) == int(e.max_hp)), "never its own guild")
		foe._dismiss_summons()
	# Shut gates and lords: the summoner's own rules.
	var barred: Array = get_tree().get_nodes_in_group("mobs").filter(func(g): return g is CastleGate and not (g as CastleGate).open_to(hero))
	var reach := FoxSummon.Kit.foes(hero, true)
	check(barred.all(func(g): return not reach.has(g)), "a gate not open to its guild is no foe of it (%d such)" % barred.size())
	zone.queue_free()
	await _frames(4)
	check(get_tree().get_nodes_in_group("summons").is_empty(), "the war over, no fox is left")
	Game.guildwar_resuming = false
	Game.current_zone = &"meadow"


## An online duel: its blows go to the opponent's own game, in the hero's name.
func _online_duel() -> void:
	_profile()
	var socket := FakeSocket.new()
	var field := DuelField.new()
	add_child(field)
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.global_position = Vector3.ZERO
	var remote := RemoteDouble.new()
	remote.player_id = "p2"
	field.add_child(remote)
	remote.global_position = Vector3(0, 0, 6)
	await _frames()
	hero.refresh_stats()
	Game.profile.hp = int(hero.stats.max_hp)
	Online.use_transport(socket)
	Online._dispatch({"t": "welcome", "you": {"id": "me", "user": "qa"}, "party": null, "players": [
		{"id": "p2", "user": "mali_acc", "name": "Mali", "zone": "meadow", "level": 100, "hp": 9000, "max_hp": 10000}]})
	var duel := OnlineDuel.new()
	duel.hero_lookup = func(): return hero
	duel.remote_lookup = func(id: String): return remote if id == "p2" else null
	add_child(duel)
	Online._dispatch({"t": "duel_req", "from": "p2"})
	duel.answer(true)
	await get_tree().create_timer(OnlineDuel.COUNTDOWN + 0.3).timeout
	check(duel.state == "fight" and is_instance_valid(duel.proxy), "an online duel is on (%s; %s)" % [duel.state, duel.duel_problem("p2")])
	if duel.state == "fight":
		var pair := _cast(hero, remote.global_position, duel.proxy)
		_run(pair, 1.0)
		var sent := socket.of("pvp_hit").size()
		check(sent == 1, "its landing goes out as one pvp_hit (%d)" % sent)
		_run(pair, 20.0)
		check(socket.of("pvp_hit").size() > sent, "and so do its moves (%d)" % (socket.of("pvp_hit").size() - sent))
		check(duel.proxy.hp == 9000, "the opponent's own game takes them")
	duel.queue_free()
	field.queue_free()
	await _frames(3)
	Online.use_transport(null)
