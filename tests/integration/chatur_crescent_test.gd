extends Node3D
## ระบำเสี้ยวจันทร์ (chatur_moon_goddess), the Moon Goddess's skill of the full Chatur set: eight
## crescent blades dance round the caster, who walks, attacks and casts as she likes.
##   * five cuts of the dance on every foe within the blades' reach of her there and then, one
##     great last cut within 12 m; the shares add up to 1, for one foe and for each of a pack;
##   * a foe outside the ring is missed till she walks up to it; at most 12 foes a cast;
##   * a foe that dies, a caster that falls, leaves the map or is freed: it stops cleanly;
##   * nothing stays on the field; a companion and an AI player dance it too, and close in;
##   * the text of the skill page says what the numbers do.
##   godot --headless --path . res://tests/integration/chatur_crescent_test.tscn [-- one part, as _stops]
const Ult := preload("res://combat/chatur_ult/chatur_moon_goddess.gd")
const Dance := preload("res://combat/chatur_ult/_crescent_dance.gd")
const CLS := &"lunar"
const ID := "chatur_moon_goddess"
const STEP := 1.0 / 60.0
const EPS := 0.0005

var checks := 0
var failures := 0


class RecHero:
	extends Hero
	## Per struck mob: the multipliers of the hero's hits with this skill.
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		if String(skill.get("id", "")) == ID:
			(log.get_or_add(mob.get_instance_id(), []) as Array).append(mult)
		super._deal(mob, mult, color, vfx, melee, skill)


class RecRival:
	extends Rival
	var log := {}
	func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
		(log.get_or_add(victim.get_instance_id(), []) as Array).append(mult)
		super._hit(victim, mult, color, fx)


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("  FAIL: ", note)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var only := args[0] if args.size() > 0 else ""
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	_data()
	for part: Callable in [_one_and_pack, _walked_up_to, _twelve_of_twenty, _stops, _real_cast, _ai, _lean]:
		if only == "" or String(part.get_method()).contains(only):
			await part.call()
	Game.has_profile = false
	print("CHATUR CRESCENT: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


# ---------------------------------------------------------------------------
# The stage
# ---------------------------------------------------------------------------

func _profile() -> void:
	Game.new_profile(CLS, "Crescent QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 1}
	Game.profile.party = []
	Game.profile.equip = {}
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		Game.profile.equip[slot] = ChaturGear.item(String(CLS), slot)
	Game.profile.hp = 1000000000
	Game.profile.mp = 1000000


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	return field


func _hero(field: Node3D) -> RecHero:
	_profile()
	var hero := RecHero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.refresh_stats()
	hero.stats["dodge"] = 0.0
	Game.profile.hp = int(hero.stats.max_hp)
	Game.profile.mp = 1000000
	return hero


func _mob(field: Node3D, hero: Node3D, at: Vector3, hp := 1000000000000) -> Mob:
	var mob := Mob.new()
	mob.setup(&"forest_orc", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.hp = hp
	mob.max_hp = hp
	return mob


func _rival(field: Node3D, hero: Node3D, at: Vector3) -> RecRival:
	var rival := RecRival.new()
	rival.setup_rival({"member": {"class": String(CLS), "name": "AI QA", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}, at, hero, "QA")
	field.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = at
	return rival


func _skill() -> Dictionary:
	return ClassData.find_skill(CLS, ID)


## The skill at its release, driven by hand.
func _open(field: Node3D, hero: Hero) -> Ult:
	var ult := AscendUlt.hero_cast(hero, _skill(), hero.global_position, null) as Ult
	ult.set_process(false)
	return ult


func _run(ult: Ult, to: float) -> void:
	while is_instance_valid(ult) and not ult.gone and ult.clock < to:
		ult._process(STEP)


## What a foe took, as shares of the whole.
func _shares(log: Dictionary, who: Object, total: float) -> Array:
	return (log.get(who.get_instance_id(), []) as Array).map(func(m): return float(m) / total)


func _sum(list: Array) -> float:
	return list.reduce(func(a, b): return a + b, 0.0)


func _near(a: float, b: float) -> bool:
	return absf(a - b) <= EPS


## What of the skill still stands on the field.
func _left(field: Node) -> Array:
	return field.get_children().filter(func(n): return not n.is_queued_for_deletion() and (String(n.name).contains(ID) or n.get_script() == Dance or String(n.name).begins_with("Chatur"))).map(func(n): return String(n.name))


func _clear(field: Node) -> void:
	field.queue_free()
	await _frames(3)


# ---------------------------------------------------------------------------
# The numbers and the words
# ---------------------------------------------------------------------------

func _data() -> void:
	var beats := ChaturSkillData.beats(CLS)
	var shares := beats.map(func(b): return float(b[1]))
	check(beats.size() == 6, "six blows at most (%d)" % beats.size())
	check(_near(_sum(shares), 1.0), "the shares add up to 1 (%.3f)" % _sum(shares))
	check(float(shares.back()) == float(shares.max()) and shares.slice(0, 5).all(func(s): return float(s) < float(shares.back())), "the last cut is the greatest")
	for i in range(1, beats.size()):
		check(float(beats[i][0]) > float(beats[i - 1][0]), "blow %d comes after the one before it" % i)
	check(float(beats[4][0]) < Dance.CLOSE and is_equal_approx(float(beats[5][0]), Dance.HIT), "the pulses fall in the dance, the last cut as the great moon strikes the ground")
	var skill := _skill()
	check(String(skill.name) == "ระบำเสี้ยวจันทร์" and ChaturSkillData.NAMES[CLS] == skill.name, "its name (%s)" % skill.name)
	check(is_equal_approx(float(skill.mult), SkillLadder.great(CLS, SkillLadder.CHATUR)), "the multiplier of the ladder (x%.0f)" % float(skill.mult))
	var words := String(skill.desc)
	check(words.contains(String(ChaturSkillData.HOW[CLS])), "the page tells how it goes")
	check(not words.contains("จุติ") and not words.contains("ผนึก") and not words.contains("ระลอก"), "nothing of the old skill in the page's words")
	for part in ["%d ใบ" % Dance.BLADES, "%d ครั้ง" % (beats.size() - 1), "ระยะ %s เมตร" % String.num(Ult.BLADES, 1), "ครั้งละ %d%%" % roundi(float(shares[0]) * 100.0),
			"ระยะ %d เมตร" % int(ChaturSkillData.REACH), "%d%% (" % roundi(float(shares.back()) * 100.0), "สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES, "เดิน โจมตี และใช้สกิลอื่นได้"]:
		check(words.contains(part), "the page says '%s'" % part)
	var fx: Array = ChaturSkillData.FX[CLS]
	check(words.contains("ช้าลง %d วิ" % int(fx[0].slow)), "the page says how long a pulse slows")
	check(words.contains("มึน %s วิ" % str(fx[1].stun)) and words.contains("เกราะแตก %d%% นาน %d วิ" % [roundi(float(fx[1].shred[0]) * 100.0), int(fx[1].shred[1])]), "and what the last cut does")
	check(AscendUlt.lead(skill) <= 0.3, "the caster is free soon after the release (%.2f s)" % AscendUlt.lead(skill))
	for note in Dance.SOUNDS:
		check(AudioManager.has_sound(note[1]), "its sound %s is there" % note[1])


# ---------------------------------------------------------------------------
# Who is cut
# ---------------------------------------------------------------------------

func _one_and_pack() -> void:
	for count in [1, 9]:
		var field := _field()
		var hero := _hero(field)
		var mobs: Array[Mob] = []
		for i in count:
			mobs.append(_mob(field, hero, Vector3.RIGHT.rotated(Vector3.UP, TAU * i / count) * (2.0 + 0.4 * i)))
		await _frames()
		var ult := _open(field, hero)
		_run(ult, 99.0)
		var total := ult.total_mult if is_instance_valid(ult) else 0.0
		for mob in mobs:
			var got := _shares(hero.log, mob, total)
			check(got.size() == 6 and _near(_sum(got), 1.0), "%d foe(s): each takes the whole in six cuts (%s)" % [count, str(got)])
		await _frames(4)
		check(_left(field).is_empty(), "nothing of it stays on the field (%s)" % str(_left(field)))
		check(not hero.has_meta(ChaturSkillData.CLOSE_IN), "the caster keeps her distance again")
		await _clear(field)


## A foe outside the ring is missed till she comes to it.
func _walked_up_to() -> void:
	var field := _field()
	var hero := _hero(field)
	var near := _mob(field, hero, Vector3(3, 0, 0))
	var far := _mob(field, hero, Vector3(9, 0, 0))
	var out := _mob(field, hero, Vector3(-20, 0, 0))
	await _frames()
	var beats := ChaturSkillData.beats(CLS)
	var ult := _open(field, hero)
	_run(ult, float(beats[1][0]) + 0.05)
	check(_shares(hero.log, near, ult.total_mult).size() == 2 and _shares(hero.log, far, ult.total_mult).is_empty(), "two cuts: the near foe is cut, the one outside the ring is not")
	# She walks: the blades go with her, without lag.
	hero.global_position = Vector3(6.0, 0, 0)
	ult._process(STEP)
	await get_tree().process_frame
	check(is_instance_valid(ult.dance) and ult.dance.global_position.distance_to(hero.global_position) < 0.01, "the blades follow her")
	_run(ult, float(beats[2][0]) + 0.05)
	check(_shares(hero.log, far, ult.total_mult).size() == 1, "walked up to, it is cut at once")
	check(_shares(hero.log, near, ult.total_mult).size() == 3, "and the first one still, within reach")
	hero.global_position = Vector3(14.0, 0, 0)
	_run(ult, float(beats[4][0]) + 0.05)
	check(_shares(hero.log, near, ult.total_mult).size() == 3, "left behind, it is cut no more")
	# The great moon falls where she stands; the struck ground does not walk off with her.
	_run(ult, Dance.HIT - 0.05)
	check(_shares(hero.log, far, ult.total_mult).size() == 3, "the great moon hangs: nothing is struck yet")
	_run(ult, Dance.HIT + 0.05)
	await get_tree().process_frame
	var dance: Node3D = ult.dance
	check(is_instance_valid(dance) and dance.get_node_or_null("Seal") != null and dance.get_node_or_null("Shards") != null and not (dance.get_node("Moon") as Node3D).visible, "it lies broken on the ground")
	hero.global_position = Vector3(17.0, 0, 0)
	await get_tree().process_frame
	check(is_instance_valid(dance) and absf(dance.global_position.x - 14.0) < 0.01, "the struck ground stays where it is")
	hero.global_position = Vector3(14.0, 0, 0)
	_run(ult, 99.0)
	var total := ult.total_mult
	check(_near(_sum(_shares(hero.log, far, total)), 0.1 * 3 + 0.5), "it took what it was near for (%s)" % str(_shares(hero.log, far, total)))
	check(_near(_sum(_shares(hero.log, near, total)), 0.3 + 0.5), "and the last cut reaches 12 m (%s)" % str(_shares(hero.log, near, total)))
	check(_shares(hero.log, out, total).is_empty(), "a foe 34 m away is never struck")
	await _clear(field)


func _twelve_of_twenty() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs: Array[Mob] = []
	for i in 20:
		mobs.append(_mob(field, hero, Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 20.0) * (1.6 + 0.18 * i)))
	await _frames()
	var ult := _open(field, hero)
	_run(ult, 99.0)
	var struck := mobs.filter(func(m): return hero.log.has(m.get_instance_id()))
	check(struck.size() == ChaturSkillData.MAX_FOES, "12 of 20 foes are struck (%d)" % struck.size())
	check(struck == mobs.slice(0, 12), "the nearest first")
	check(struck.all(func(m): return _near(_sum(_shares(hero.log, m, ult.total_mult)), 1.0)), "each of them takes the whole")
	await _clear(field)
	# Met on the way: new ones only till twelve have been struck in all.
	field = _field()
	hero = _hero(field)
	mobs.clear()
	for i in 20:
		mobs.append(_mob(field, hero, Vector3((0.0 if i < 8 else 30.0) + 0.2 * (i % 8), 0, 2.0)))
	await _frames()
	ult = _open(field, hero)
	_run(ult, 2.5)
	hero.global_position = Vector3(30, 0, 0)
	_run(ult, 99.0)
	struck = mobs.filter(func(m): return hero.log.has(m.get_instance_id()))
	check(struck.size() == ChaturSkillData.MAX_FOES, "8 foes, then 4 of the 12 she walks up to (%d)" % struck.size())
	await _clear(field)


# ---------------------------------------------------------------------------
# Cut short
# ---------------------------------------------------------------------------

func _stops() -> void:
	# A foe that falls, one that is gone.
	var field := _field()
	var hero := _hero(field)
	var weak := _mob(field, hero, Vector3(2, 0, 0), 1)
	var gone := _mob(field, hero, Vector3(0, 0, 2))
	var tough := _mob(field, hero, Vector3(-2, 0, 0))
	await _frames()
	var ult := _open(field, hero)
	_run(ult, 1.0)
	check(weak.is_dead() and _shares(hero.log, weak, ult.total_mult).size() == 1, "the weak one falls at the first cut")
	var weak_id := weak.get_instance_id()
	gone.free()
	_run(ult, 99.0)
	check((hero.log[weak_id] as Array).size() == 1, "and is struck no more")
	check(_near(_sum(_shares(hero.log, tough, ult.total_mult)), 1.0), "the other takes the whole all the same")
	await _clear(field)
	# The caster falls, leaves the map, is freed.
	for how in ["falls", "leaves the map", "is freed"]:
		field = _field()
		hero = _hero(field)
		var mob := _mob(field, hero, Vector3(2, 0, 0))
		await _frames()
		ult = _open(field, hero)
		_run(ult, 2.4)
		var dance: Node = ult.dance
		var before := _shares(hero.log, mob, ult.total_mult).size()
		check(before == 2 and is_instance_valid(dance), "%s: two cuts before it" % how)
		var log := hero.log
		match how:
			"falls": hero._dead = true
			"leaves the map": Game.current_zone = &"village"
			"is freed": hero.free()
		_run(ult, 99.0)
		check((log[mob.get_instance_id()] as Array).size() == before, "the caster %s: no blow after it" % how)
		Game.current_zone = &"meadow"
		await get_tree().create_timer(0.5).timeout
		await _frames(3)
		check(_left(field).is_empty() and not is_instance_valid(dance), "the caster %s: the blades are gone (%s)" % [how, str(_left(field))])
		await _clear(field)


# ---------------------------------------------------------------------------
# The real casts
# ---------------------------------------------------------------------------

## The hero's own: the moon in the wind-up, then she is free while the blades turn.
func _real_cast() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 4))
	hero.target = mob
	await _frames()
	var skill := _skill()
	hero._cast_now(skill)
	await get_tree().create_timer(0.5).timeout
	var dance := Dance.of(hero)
	check(dance != null and dance.clock < 0.0, "the moon stands behind her in the wind-up")
	check(not hero.log.has(mob.get_instance_id()), "no blow before the release")
	await get_tree().create_timer(float(skill.hit_delay) - 0.5 + 0.45).timeout
	var ult := field.get_node_or_null("AscendUlt_" + ID) as Ult
	check(ult != null and ult.dance == dance and is_instance_valid(dance), "the skill takes the same blades over")
	check(Time.get_ticks_msec() >= hero._cast_until, "she is free 0.45 s after the release")
	check(ChaturSkillData.closing_in(hero, 8.5) < Ult.BLADES, "her own fighting distance lies within the blades")
	# Another skill of hers while they turn.
	var other := {}
	var index := -1
	var all: Array = Game.class_data().skills
	for i in all.size():
		if int(all[i].get("star", 0)) == 0 and String(all[i].shape) == "single" and Game.skill_unlocked(all[i]):
			other = all[i]
			index = i
			break
	check(index >= 0, "she knows another skill")
	var hp := mob.hp
	check(hero.use_skill(index) == "", "she may cast %s meanwhile" % other.get("name", "?"))
	hero._cast_now(other)
	check(float(hero.cooldowns.get(other.id, 0.0)) > 0.0 and is_instance_valid(ult) and not ult.gone, "it is cast, and the blades turn on")
	# And her basic attack and her feet.
	hero.global_position = Vector3(1.5, 0, 1.0)
	await get_tree().create_timer(0.6).timeout
	check(is_instance_valid(dance) and dance.global_position.distance_to(hero.global_position) < 0.05, "they go where she goes")
	check(mob.hp < hp and hero.log.has(mob.get_instance_id()), "and cut")
	var draws := dance.get_children().filter(func(n): return n is GeometryInstance3D and (n as GeometryInstance3D).visible).size()
	check(draws <= 4, "eight blades, ribbons and shadows in few draws (%d)" % draws)
	await _clear(field)
	# Cancelled in the wind-up: the moon goes with it.
	field = _field()
	hero = _hero(field)
	hero.target = _mob(field, hero, Vector3(0, 0, 4))
	await _frames()
	hero._cast_now(skill)
	await get_tree().create_timer(0.5).timeout
	hero._dead = true
	await get_tree().create_timer(2.4).timeout
	check(_left(field).is_empty() and hero.log.is_empty(), "a caster who falls in the wind-up leaves nothing (%s)" % str(_left(field)))
	await _clear(field)


## A companion's, and an AI player's on the hero.
func _ai() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 3))
	var ally := Companion.new()
	ally.setup({"name": "Lune", "class": CLS, "level": 100, "stars": 500, "stance": "follow"}, 0, hero, field)
	field.add_child(ally)
	ally.set_physics_process(false)
	ally.global_position = Vector3.ZERO
	await _frames()
	var skill := _skill()
	var hp := mob.hp
	check(AscendUlt.ally_cast(ally, skill, mob.global_position, mob), "a companion's cast plays it")
	var ult := field.get_node_or_null("AscendUlt_" + ID) as Ult
	if ult != null:
		ult.set_process(false)
		_run(ult, 99.0)
		check(_near(float(ult.dealt.get(mob.get_instance_id(), 0.0)), 1.0) and mob.hp < hp, "and cuts the whole of it")
	mob.free()
	await _frames(4)
	var rival := _rival(field, hero, Vector3(3, 0, 0))
	await _frames()
	rival.start_fight()
	rival._dodge = 0.0
	rival.mp = 99999.0
	var ranked := rival._ranked(skill)
	check(rival._shape_score(ranked, "burst", 7.5, 1.0) > 0.0 and rival._shape_score(ranked, "burst", 10.0, 1.0) <= 0.0, "an AI player calls the blades when its foe is near, not 10 m off")
	hero.stats["dodge"] = 0.0
	Game.profile.hp = 1000000000
	check(AscendUlt.rival_cast(rival, ranked, hero.global_position, hero), "an AI player's cast plays it")
	ult = null
	for node in field.get_children():
		if node is Ult and not node.by_hero:
			ult = node
	check(ult != null, "on the field")
	if ult != null:
		ult.set_process(false)
		_run(ult, 1.2)
		check(ChaturSkillData.closing_in(rival, 7.2) < Ult.BLADES, "it closes in while they turn")
		_run(ult, 99.0)
		var got := _shares(rival.log, hero, ult.total_mult)
		check(got.size() == 6 and _near(_sum(got), 1.0), "the hero beside it takes the whole (%s)" % str(got))
		check(not rival.has_meta(ChaturSkillData.CLOSE_IN), "and then keeps its distance again")
	# Its real cast, wind-up and all.
	rival.log.clear()
	# (The hits driven by hand above have filled the effects budget: they fade first.)
	await get_tree().create_timer(2.5).timeout
	rival._cast(ranked, hero)
	await get_tree().create_timer(0.4).timeout
	check(Dance.of(rival) != null, "its wind-up calls the moon round the fighter itself")
	await get_tree().create_timer(float(ranked.hit_delay) + 1.2).timeout
	check(rival.log.has(hero.get_instance_id()), "its real cast cuts the hero")
	await _clear(field)


## The lean version, and many at once in a war.
func _lean() -> void:
	var field := _field()
	var hero := _hero(field)
	var rivals: Array[Rival] = []
	for i in 5:
		rivals.append(_rival(field, hero, Vector3(4.0 * i, 0, 6)))
	await _frames()
	for rival in rivals:
		rival.start_fight()
		AscendUlt.rival_cast(rival, rival._ranked(_skill()), hero.global_position, hero)
	await _frames(3)
	var dances := field.get_children().filter(func(n): return n.get_script() == Dance and not n.is_queued_for_deletion())
	check(dances.size() == 2, "of five AI dances at once two are drawn (%d)" % dances.size())
	check(dances.all(func(d): return not d.rich), "in the lean version")
	var rich: Mesh = Dance.mesh("blades")
	var lean: Mesh = Dance.mesh("blades_lean")
	check(lean.surface_get_array_len(0) < rich.surface_get_array_len(0) * 0.7, "a lighter mesh (%d of %d vertices)" % [lean.surface_get_array_len(0), rich.surface_get_array_len(0)])
	check(Dance.mesh("blades") == rich, "built once and kept")
	for path in ["blade", "ribbon", "shadow", "moon", "seal", "shard"]:
		check(ShaderWarm.MESH_SHADERS.has("res://shaders/crescent_%s.gdshader" % path), "the %s shader is warmed" % path)
	check(ShaderWarm.INSTANCED_SHADERS.has("res://shaders/crescent_cut.gdshader"), "and the cuts'")
	await _clear(field)
	GameSettings.quality = 0
	field = _field()
	hero = _hero(field)
	_mob(field, hero, Vector3(2, 0, 0))
	await _frames()
	var ult := _open(field, hero)
	check(is_instance_valid(ult.dance) and not ult.dance.rich and ult.dance.get_node_or_null("Shadows") == null, "the lowest quality still has the blades, without their shadows")
	_run(ult, 99.0)
	await _clear(field)
	GameSettings.quality = 2
