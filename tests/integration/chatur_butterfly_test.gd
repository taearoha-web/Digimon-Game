extends Node3D
## ผีเสื้อแก้วพันตัว, the Parasol mage's จตุรเทพ skill (combat/chatur_ult/chatur_mekhala.gd): what
## its words say is what it does.
##   the blows      three pulses, the shatter, the second burst: at most six, one whole
##   the foes       one or a pack, each takes the whole; of twenty, the twelve nearest
##   cut short      a foe that falls, a caster that falls, leaves or changes map: no error
##   the casters    hero, companion, guild fighter; every quality
##   afterwards     nothing stays on the field, the umbrella is shut, the wings are back
##   godot --headless --path . res://tests/integration/chatur_butterfly_test.tscn
const STEP := 1.0 / 60.0
const CLS := &"parasol"
const ID := "chatur_mekhala"
const Stage := preload("res://combat/chatur_ult/_butterfly_stage.gd")
const Glass := preload("res://combat/chatur_ult/_glass_butterfly.gd")
var checks := 0
var failures := 0
var skill := {}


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
	skill = ClassData.find_skill(CLS, ID)
	_words()
	_glass()
	await _windup()
	await _one()
	await _pack()
	await _falls()
	await _cut_short()
	await _others()
	Game.has_profile = false
	print("BUTTERFLIES: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


# ---------------------------------------------------------------------------
# The field
# ---------------------------------------------------------------------------

func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	return field


func _hero(field: Node3D) -> Hero:
	Game.new_profile(CLS, "Butterfly QA")
	Game.current_zone = &"meadow"
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.party = []
	Game.profile.hp = 100000
	Game.profile.mp = 100000
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.refresh_stats()
	Game.profile.hp = int(hero.stats.max_hp)
	return hero


func _mob(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"eclipse_warrior", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.max_hp = 1000000000
	mob.hp = mob.max_hp
	return mob


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _run(node: Variant, until: float) -> void:
	while is_instance_valid(node) and not bool(node.gone) and float(node.clock) < until:
		node._process(STEP)


func _cast(hero: Hero, target: Mob) -> Node:
	var node := AscendUlt.hero_cast(hero, skill, target.global_position if target else hero.global_position, target)
	node.set_process(false)
	return node


func _share(dealt: Dictionary, mob: Node) -> float:
	return float(dealt.get(mob.get_instance_id(), 0.0))


func _stages(field: Node3D) -> Array:
	return field.get_children().filter(func(n: Node) -> bool: return n.get_script() == Stage and not n.is_queued_for_deletion())


## Nothing of the cast is left on the field, and the mage is as before.
func _clean(field: Node3D, note: String, wait := 1.8) -> void:
	await _wait(wait)
	var left := []
	for child in field.get_children():
		if child is GodRangedKit or child is CanvasLayer or child is StarSkillArt or child.get_script() == Stage \
				or String(child.name).begins_with("LoneButterfly") or String(child.name).begins_with("AscendUlt_"):
			left.append(String(child.name))
	check(left.is_empty(), "%s: nothing is left on the field (%s)" % [note, ", ".join(left)])


func _rested(hero: Hero, mode: int, note: String) -> void:
	check(not hero.visual.has_meta(UmbrellaPose.HELD), "%s: the umbrella is let go" % note)
	check(hero.visual.wing_mode == mode, "%s: the mage's own wings are as before" % note)
	if UmbrellaPose.of(hero.visual) != null:
		check(UmbrellaPose.openness(hero.visual) < 0.05, "%s: and shut (%.2f)" % [note, UmbrellaPose.openness(hero.visual)])


# ---------------------------------------------------------------------------
# What is said
# ---------------------------------------------------------------------------

func _words() -> void:
	var beats: Array = ChaturSkillData.beats(CLS)
	check(beats.size() <= 6, "at most six blows (%d)" % beats.size())
	var whole := 0.0
	var light := 0.0
	for beat: Array in beats:
		whole += float(beat[1])
	for i in 3:
		light += float(beats[i][1])
	check(is_equal_approx(whole, 1.0), "the shares make one whole (%.3f)" % whole)
	check(is_equal_approx(light, 0.25) and is_equal_approx(float(beats[3][1]), 0.55) and is_equal_approx(float(beats[4][1]), 0.2), "0.25 in the pulses, 0.55 in the shatter, 0.20 in the last burst")
	for i in 3:
		check(is_equal_approx(float(beats[i][0]), Stage.PULSES[i]), "the butterflies glow with blow %d" % i)
	check(absf(float(beats[3][0]) - Stage.SHATTER) < 0.05 and absf(float(beats[4][0]) - Stage.SHATTER - Stage.AGAIN) < 0.08, "the glass breaks with the great blows")
	check(ChaturSkillData.NAMES[CLS] == "ผีเสื้อแก้วพันตัว" and String(skill.name) == "ผีเสื้อแก้วพันตัว", "its name")
	check(is_equal_approx(float(skill.mult), 116.0), "x116 in all (%s)" % str(skill.mult))
	var words: String = ChaturSkillData.desc(CLS)
	check(String(skill.desc) == words, "the skill book tells it")
	var fx: Array = ChaturSkillData.FX[CLS]
	for part: String in ["ในระยะ %d เมตร" % int(ChaturSkillData.REACH), "สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES, "3 จังหวะ รวม %d%%" % int(round(light * 100.0)),
			"(%s ทุกจังหวะ)" % ChaturSkillData.fx_text(fx[0]), "%d%% (%s)" % [int(round(float(beats[3][1]) * 100.0)), ChaturSkillData.fx_text(fx[1])],
			"ระเบิดซ้ำ %d%% (%s)" % [int(round(float(beats[4][1]) * 100.0)), ChaturSkillData.fx_text(fx[0])]]:
		check(words.contains(part), "the words hold '%s'" % part)
	for old: String in ["เมขลา", "สายฟ้า", "ผนึก", "3 ระลอก"]:
		check(not words.contains(old) and not String(ChaturSkillData.SCENES[CLS]).contains(old), "nothing is left of the old skill's '%s'" % old)
	for id in [&"glass_note", &"glass_click", &"glass_shatter", &"parasol_open", &"parasol_rainbow", &"parasol_petal", &"parasol_spin"]:
		check(AudioManager.has_sound(id), "%s can be heard" % id)


## The meshes are blown once, and stay light.
func _glass() -> void:
	Stage.warm()
	check(Glass.butterfly() == Glass.butterfly(), "the glass is kept")
	var tris := {}
	for kind in ["wings", "butterfly", "mote", "razors", "band"]:
		tris[kind] = ((Glass as GDScript).call(kind) as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() / 3
	print("triangles: ", tris)
	for grade in 3:
		var count: Array = Stage.COUNT[grade]
		var all := int(count[0]) * int(tris.butterfly) + int(count[1]) * int(tris.mote)
		print("quality %d: %d butterflies, %d triangles" % [grade, int(count[0]) + int(count[1]), all])
		check(all <= [12000, 70000, 115000][grade], "quality %d draws %d triangles of butterflies" % [grade, all])


# ---------------------------------------------------------------------------
# The casts
# ---------------------------------------------------------------------------

## The wind-up is drawn, and goes at once when the cast is broken off.
func _windup() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 4))
	await _frames()
	var art := StarSkillArt.telegraph(hero, skill, mob.global_position, 1.5)
	check(art != null, "the skill has a wind-up")
	var root := field.find_child("StarGodChatur_" + ID, false, false)
	check(root != null and root.find_child("LoneButterfly", true, false) != null, "one butterfly comes to the umbrella's tip")
	await _frames(4)
	hero.visual._cancel_skill_motion()
	await _clean(field, "a wind-up broken off", 0.4)
	field.queue_free()
	await _frames()


func _one() -> void:
	for quality: int in [2, 1, 0]:
		GameSettings.quality = quality
		var note := "quality %d" % quality
		var field := _field()
		var hero := _hero(field)
		var mode := hero.visual.wing_mode
		var mob := _mob(field, hero, Vector3(0, 0, 5))
		await _frames()
		var node := _cast(hero, mob)
		var dealt: Dictionary = node.dealt
		var beats: Array = ChaturSkillData.beats(CLS)
		var stages := _stages(field)
		check(stages.size() == 1, "%s: the wings open" % note)
		if stages.size() == 1:
			var draws: int = stages[0].get_child_count()
			print("%s: %d pieces, one draw each" % [note, draws])
			check(draws <= ([4, 8, 8][quality]), "%s: %d draws" % [note, draws])
		_run(node, float(beats[0][0]) - 0.1)
		check(mob.hp == mob.max_hp, "%s: the river itself hurts no one" % note)
		var sum := 0.0
		for i in beats.size():
			_run(node, float(beats[i][0]) + 0.05)
			sum += float(beats[i][1])
			check(is_equal_approx(_share(dealt, mob), sum), "%s: blow %d of 5 lands at %.2f s (%.2f)" % [note, i + 1, float(beats[i][0]), _share(dealt, mob)])
			if i == 0:
				check(mob._stun == 0.0, "%s: a pulse does not stun" % note)
			if i == 3:
				check(mob._stun >= 1.9 and mob.debuff_left("shred") > 7.5, "%s: the shatter stuns 2 s and breaks armour 8 s (%.2f, %.2f)" % [note, mob._stun, mob.debuff_left("shred")])
		check(mob.hp < mob.max_hp, "%s: and it hurts" % note)
		_run(node, 99.0)
		await _clean(field, note)
		_rested(hero, mode, note)
		field.queue_free()
		await _frames()
	GameSettings.quality = 2


## Each of a pack takes the whole; of twenty foes, the twelve nearest.
func _pack() -> void:
	for n: int in [7, 20]:
		var field := _field()
		var hero := _hero(field)
		var mobs := []
		for i in n:
			var a := TAU * i / 7.0
			mobs.append(_mob(field, hero, Vector3(sin(a), 0, cos(a)) * (2.0 + 0.45 * i)))
		var far := _mob(field, hero, Vector3(0, 0, 19))
		await _frames()
		var node := _cast(hero, mobs[0])
		var dealt: Dictionary = node.dealt
		var beats: Array = ChaturSkillData.beats(CLS)
		_run(node, float(beats[0][0]) + 0.02)
		var struck: int = mobs.filter(func(m: Mob) -> bool: return m.hp < m.max_hp).size()
		check(struck == mini(n, ChaturSkillData.MAX_FOES), "%d foes: %d are struck at once" % [n, struck])
		_run(node, 99.0)
		var whole := mobs.filter(func(m: Mob) -> bool: return is_equal_approx(_share(dealt, m), 1.0))
		print("%d foes: %d take the whole" % [n, whole.size()])
		check(whole.size() == struck and dealt.size() == struck, "%d foes: each struck foe takes the whole (%d of %d)" % [n, whole.size(), struck])
		check(whole == mobs.slice(0, struck), "%d foes: the nearest ones" % n)
		check(far.hp == far.max_hp, "%d foes: one 19 m away is untouched" % n)
		await _clean(field, "%d foes" % n)
		field.queue_free()
		await _frames()


## A foe that falls, or is gone, gives its butterflies back; the others take their whole.
func _falls() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs := [_mob(field, hero, Vector3(0, 0, 4)), _mob(field, hero, Vector3(3, 0, 4)), _mob(field, hero, Vector3(-3, 0, 4))]
	await _frames()
	var node := _cast(hero, mobs[0])
	var dealt: Dictionary = node.dealt
	var stage: Node = _stages(field)[0]
	var kept: int = mobs[2].get_instance_id()
	mobs[0].hp = 1
	_run(node, 2.6)
	check(mobs[0].is_dead(), "the first pulse kills the weak one")
	mobs[1].free()
	_run(node, 3.0)
	check(stage._stand[0].y > 2.5 and stage._stand[1].y > 2.5 and stage._stand[2].y < 0.0, "the butterflies of the fallen fly back (%s)" % str([stage._stand[0].y, stage._stand[1].y, stage._stand[2].y]))
	_run(node, 99.0)
	check(is_equal_approx(float(dealt.get(kept, 0.0)), 1.0), "the one that stands takes the whole (%s)" % str(dealt.get(kept)))
	await _clean(field, "two foes fell")
	# No foe at all: the wings still open and close.
	for mob in field.get_children():
		if mob is Mob:
			mob.free()
	node = _cast(hero, null)
	_run(node, 99.0)
	await _clean(field, "no foe")
	field.queue_free()
	await _frames()


## The caster falls, leaves the fight or the map, or the whole field goes, at every stage.
func _cut_short() -> void:
	for at: float in [0.4, 1.6, 3.1, 3.85, 4.2, 5.4]:
		for how: String in ["dies", "leaves", "map"]:
			var field := _field()
			var hero := _hero(field)
			var mode := hero.visual.wing_mode
			var mob := _mob(field, hero, Vector3(0, 0, 4))
			await _frames()
			var node := _cast(hero, mob)
			_run(node, at)
			var hp := mob.hp
			match how:
				"dies": hero._dead = true
				"leaves": hero.safe_zone = true
				"map": Game.current_zone = &"town"
			node._process(STEP)
			var note := "%s at %.1f s" % [how, at]
			check(bool(node.gone), "%s: the cast stops" % note)
			await _clean(field, note, 0.5)
			check(not is_instance_valid(node) and mob.hp == hp, "%s: and strikes no more" % note)
			_rested(hero, mode, note)
			Game.current_zone = &"meadow"
			field.queue_free()
			await _frames()
	# The field is freed under it.
	var gone := _field()
	var last := _hero(gone)
	var cast := _cast(last, _mob(gone, last, Vector3(0, 0, 4)))
	_run(cast, 2.0)
	gone.queue_free()
	await _frames()
	check(not is_instance_valid(cast), "the field takes the cast with it")


## A companion's and a guild fighter's casts land the same; theirs are the lean ones.
func _others() -> void:
	var field := _field()
	var hero := _hero(field)
	var mobs := [_mob(field, hero, Vector3(0, 0, 4)), _mob(field, hero, Vector3(4, 0, 2))]
	var buddy := Companion.new()
	buddy.setup({"name": "QA", "class": CLS, "level": 100, "stars": 0, "stance": "follow"}, 0, hero, field)
	field.add_child(buddy)
	buddy.set_physics_process(false)
	buddy.set_process(false)
	buddy.global_position = Vector3(2, 0, 0)
	await _frames()
	check(AscendUlt.ally_cast(buddy, skill, mobs[0].global_position, mobs[0]), "a companion casts it")
	var node := field.find_child("AscendUlt_" + ID, false, false)
	node.set_process(false)
	var dealt: Dictionary = node.dealt
	var stage: Node = _stages(field)[0]
	check(stage.lean and stage._swarm_nodes.size() == 1 and stage.get_child_count() <= 4, "a companion's is the lean one (%d draws)" % stage.get_child_count())
	_run(node, 99.0)
	for mob: Mob in mobs:
		check(is_equal_approx(_share(dealt, mob), 1.0), "a companion's cast lands whole (%s)" % str(_share(dealt, mob)))
	await _clean(field, "a companion's cast")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var foe := GuildFighter.new()
	foe.setup_fighter(GuildWarData.make_fighter(CLS, 2, "QA", rng), GuildFighter.TEAM_ENEMY, hero, Vector3(0, 0, -4), "[QA]")
	field.add_child(foe)
	foe.set_physics_process(false)
	foe.global_position = Vector3(0, 0, -4)
	foe._frozen = false
	foe._guard_until = 0
	await _frames()
	check(AscendUlt.rival_cast(foe, skill, hero.global_position, hero), "a guild fighter casts it")
	node = field.find_child("AscendUlt_" + ID, false, false)
	check(node != null, "and it runs")
	if node:
		node.set_process(false)
		dealt = node.dealt
		_run(node, 99.0)
		check(not dealt.is_empty() and is_equal_approx(_share(dealt, hero), 1.0), "a guild fighter's cast lands whole on the hero (%s)" % str(dealt.values()))
	await _clean(field, "a guild fighter's cast")
	field.queue_free()
	await _frames()
