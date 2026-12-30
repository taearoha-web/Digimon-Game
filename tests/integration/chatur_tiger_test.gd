extends Node3D
## หมัดพันพยัคฆ์, the Muay Thai fighter's skill of the full Chatur set (chatur_kalpa_tiger.gd),
## does what its description says:
##   the plan     thirty punches in five bursts, each faster, and the last; the shares add up
##                to 1; the Thai text gives the numbers of the data;
##   the blows    one foe alone, and each of a pack of twelve, take the whole in six blows;
##                a foe out of reach none;
##   the last     throws an ordinary foe, never a boss nor the rest of the pack;
##   the dash     ends in punching range, before a wall, not from the saddle;
##   the star     falls: the next foe takes its place; none left: straight to the last punch;
##   cut short    the caster falls or changes map: nothing goes on, body and wings given back;
##   everyone     a companion and a guild fighter cast it whole; low quality too;
## and nothing of it stays on the field.
##   godot --headless --path . res://tests/integration/chatur_tiger_test.tscn
const STEP := 1.0 / 60.0
const CLS := &"muaythai"
const ID := "chatur_kalpa_tiger"
const Ult := preload("res://combat/chatur_ult/chatur_kalpa_tiger.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const Tiger := preload("res://combat/chatur_ult/_tiger_kit.gd")
var checks := 0
var failures := 0


class RecHero:
	extends Hero
	## Per struck mob: the multipliers of its blows.
	var log := {}
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		var list: Array = log.get(mob.get_instance_id(), [])
		list.append(mult)
		log[mob.get_instance_id()] = list
		super._deal(mob, mult, color, vfx, melee, skill)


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
	GameSettings.combat_hitstop = false
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	_plan()
	await _blows()
	await _last()
	await _dash()
	await _star()
	await _cut_short()
	await _everyone()
	await _whole_cast()
	Game.has_profile = false
	print("CHATUR TIGER: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


# ---------------------------------------------------------------------------
# The stage
# ---------------------------------------------------------------------------

func _hero(field: Node3D, at := Vector3.ZERO) -> RecHero:
	Game.new_profile(CLS, "Tiger QA")
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile.paragon = {"level": JobData.ASCEND_STARS, "points": JobData.ASCEND_STARS, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 0}
	Game.profile.party = []
	Game.profile.equip = {"wings": StarProgression.item(CLS, 100, "wings", Game.rng)}
	Game.profile.flags["wing_mode"] = HeroVisual.WING_FLY
	Game.profile.mp = 100000
	var hero := RecHero.new()
	hero.field = field
	hero.position = at
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.refresh_stats()
	Game.profile.hp = int(hero.stats.max_hp)
	return hero


func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	var camera := Camera3D.new()
	camera.fov = 40.0
	field.add_child(camera)
	camera.position = Vector3(0, 16, 15)
	camera.look_at(Vector3(0, 1, 0))
	camera.make_current()
	return field


func _mob(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"forest_orc", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.hp = 1000000000000
	mob.max_hp = mob.hp
	return mob


func _skill() -> Dictionary:
	return ChaturSkillData.pool(CLS)[0]


func _cast(hero: Hero, target: Mob) -> Node:
	var node := AscendUlt.hero_cast(hero, _skill(), target.global_position if target else hero.global_position, target)
	node.set_process(false)
	node.set_physics_process(false)
	return node


## Steps a cast by hand.
func _run(node: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds and is_instance_valid(node) and not bool(node.get("gone")):
		node._physics_process(STEP)
		node._process(STEP)
		t += STEP


func _frames(n := 3) -> void:
	for i in n:
		await get_tree().process_frame


func _whole(dealt: Dictionary, foe: Node) -> bool:
	return is_equal_approx(float(dealt.get(foe.get_instance_id(), 0.0)), 1.0)


## What of the skill is still on [param field].
func _left(field: Node) -> Array[String]:
	var out: Array[String] = []
	for child in field.get_children():
		if child.is_queued_for_deletion():
			continue
		if child is GodRangedKit or child is CanvasLayer or child is StarSkillArt or String(child.name).begins_with("AscendUlt"):
			out.append(String(child.name))
	return out


## The body is as it was before the cast: its clip its own, upright, its wings open.
func _given_back(hero: Hero, note: String) -> void:
	var visual := hero.visual
	check(not visual.has_meta(Tiger.FIGHTS) and not visual.has_meta(Tiger.WINGS), "%s: the body is let go" % note)
	check(visual.wing_mode == HeroVisual.WING_FLY, "%s: the wings open again (%d)" % [note, visual.wing_mode])
	check(visual.model.transform.basis.y.normalized().dot(Vector3.UP) > 0.99 and absf(visual.model.transform.origin.x) < 0.01 and absf(visual.model.transform.origin.z) < 0.01, "%s: the body stands straight" % note)


# ---------------------------------------------------------------------------
# The plan
# ---------------------------------------------------------------------------

func _plan() -> void:
	var beats := ChaturSkillData.beats(CLS)
	var total := 0.0
	var light := {}
	for beat in beats:
		total += float(beat[1])
	for i in beats.size() - 1:
		light[int(round(float(beats[i][1]) * 100.0))] = true
	check(is_equal_approx(total, 1.0), "the shares add up to 1 (%.3f)" % total)
	check(Ult.BURSTS.size() == beats.size() - 1, "a burst for every blow but the last")
	var hits := Ult.punches(beats)
	check(hits.size() == 29, "29 punches before the last (%d)" % hits.size())
	check(hits[0] >= Ult.DASH_FROM + Ult.DASH_TIME, "the first lands after the run (%.2f s)" % hits[0])
	var n := 0
	var before := INF
	for b in Ult.BURSTS.size():
		var gap := hits[n + 1] - hits[n]
		n += int(Ult.BURSTS[b])
		check(is_equal_approx(hits[n - 1], float(beats[b][0])), "burst %d ends on its blow" % b)
		check(gap < before and gap > 0.04, "burst %d is faster than the one before, still countable (%.3f s)" % [b, gap])
		before = gap
	check(hits.back() < Ult.STILL_AT and Ult.STILL_AT < Ult.LUNGE_AT and Ult.LUNGE_AT < float(beats.back()[0]), "then stillness, then the last punch")
	var skill := _skill()
	var fx: Array = ChaturSkillData.FX[CLS]
	check(String(skill.name) == "หมัดพันพยัคฆ์" and is_equal_approx(float(skill.mult), SkillLadder.great(CLS, SkillLadder.CHATUR)), "its name, and its step of the ladder")
	var text := String(skill.desc)
	check(light.size() == 1, "every burst has the same share")
	for part: String in ["%d หมัด " % (hits.size() + 1), "%d หมัดแรก" % hits.size(), "%d ชุด " % (beats.size() - 1), "ชุดละ %d%%" % int(light.keys()[0]), "ทะลุร่าง %d%%" % int(round(float(beats.back()[1]) * 100.0)),
			ChaturSkillData.fx_text(fx[0]), ChaturSkillData.fx_text(fx[1]), "กระเด็น %d เมตร" % int(Ult.THROW), "รัศมี %d เมตร" % int(ChaturSkillData.REACH), "สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES, "ครบ %d ชิ้น" % ChaturSkillData.FULL]:
		check(part in text, "the description says '%s'" % part)
	check(not ("ผนึก" in text) and not ("เสา" in text) and not ("ผนึก" in String(ChaturSkillData.SCENES[CLS])), "and nothing of a seal or pillars")
	check(AscendUlt.script_for(skill) == Ult, "the skill plays this script")


# ---------------------------------------------------------------------------
# The blows
# ---------------------------------------------------------------------------

func _blows() -> void:
	for quality: int in [2, 0]:
		GameSettings.quality = quality
		for many: int in [1, 12]:
			var field := _field()
			var hero := _hero(field)
			var foes: Array[Mob] = []
			for i in many:
				var a: float = TAU * i / many
				foes.append(_mob(field, hero, Vector3(sin(a), 0, cos(a)) * (3.0 + 0.6 * i)))
			var far := _mob(field, hero, Vector3(0, 0, -18))
			await _frames()
			var node := _cast(hero, foes[0])
			var dealt: Dictionary = node.dealt
			_run(node, float(ChaturSkillData.beats(CLS)[0][0]) - 0.1)
			check(dealt.is_empty(), "nothing lands before the first burst is in")
			_run(node, 0.15)
			check(is_equal_approx(float(dealt.get(foes[0].get_instance_id(), 0.0)), 0.1), "the first burst: a tenth")
			_run(node, 3.0)
			var note := "quality %d, %d foes" % [quality, many]
			var total := Kit.hero_total(hero, _skill())
			for foe in foes:
				var list: Array = hero.log.get(foe.get_instance_id(), [])
				check(_whole(dealt, foe) and list.size() == 6, "%s: the whole in six blows (%s)" % [note, str(list)])
				check(absf(float(list.reduce(func(sum: float, m: float) -> float: return sum + m, 0.0)) / total - 1.0) < 0.001, "%s: the skill's whole power" % note)
				check(foe.hp < foe.max_hp and foe._stun >= 1.9 and foe.debuff_left("shred") > 6.5, "%s: hurt, stunned, its armour broken" % note)
			check(far.hp == far.max_hp and not dealt.has(far.get_instance_id()), "%s: 18 m away nothing" % note)
			_run(node, 3.0)
			await _frames()
			check(not is_instance_valid(node), "%s: the cast ends" % note)
			_given_back(hero, note)
			await get_tree().create_timer(0.7).timeout
			check(_left(field).is_empty(), "%s: nothing stays (%s)" % [note, str(_left(field))])
			field.queue_free()
			await _frames()
	GameSettings.quality = 2


func _last() -> void:
	for boss: bool in [false, true]:
		var field := _field()
		var hero := _hero(field)
		var foe := _mob(field, hero, Vector3(0, 0, -4))
		var other := _mob(field, hero, Vector3(4, 0, -4))
		foe.is_boss = boss
		await _frames()
		var node := _cast(hero, foe)
		_run(node, 3.1)
		check(foe.velocity.length() < 0.5, "it stands under the flurry")
		_run(node, 0.1)
		var flat := Vector2(foe.velocity.x, foe.velocity.z)
		if boss:
			check(flat.length() < 0.5, "a boss is not thrown (%.1f m/s)" % flat.length())
		else:
			var gap := foe.global_position - hero.global_position
			check(absf(flat.length_squared() / (2.0 * MuayThai.SLIDE_DECAY) - Ult.THROW) < 0.01, "an ordinary foe slides %.1f m" % (flat.length_squared() / (2.0 * MuayThai.SLIDE_DECAY)))
			check(flat.normalized().dot(Vector2(gap.x, gap.z).normalized()) > 0.99, "away from the boxer")
		check(Vector2(other.velocity.x, other.velocity.z).length() < 0.5, "the others stay where they are")
		field.queue_free()
		await _frames()


func _dash() -> void:
	# In the open.
	var field := _field()
	var hero := _hero(field, Vector3(0, 0, 9))
	var foe := _mob(field, hero, Vector3.ZERO)
	await _frames()
	_run(_cast(hero, foe), 0.3)
	var gap := Vector2(hero.global_position.x, hero.global_position.z).length()
	check(absf(gap - Ult.ARM - foe.body_radius()) < 0.15, "it runs 9 m into punching range (%.2f m)" % gap)
	var ahead := Kit.facing(hero)
	check(ahead.dot(Kit.flat(foe.global_position - hero.global_position).normalized()) > 0.95, "and faces its target")
	field.queue_free()
	await _frames()
	# A wall between.
	field = _field()
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30, 6, 0.6)
	shape.shape = box
	wall.add_child(shape)
	field.add_child(wall)
	wall.position = Vector3(0, 2, 5)
	hero = _hero(field, Vector3(0, 0, 9))
	foe = _mob(field, hero, Vector3.ZERO)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_run(_cast(hero, foe), 1.0)
	check(hero.global_position.z > 5.2, "a wall stops it (z %.2f)" % hero.global_position.z)
	field.queue_free()
	await _frames()


func _star() -> void:
	var field := _field()
	var hero := _hero(field)
	var foes: Array[Mob] = [_mob(field, hero, Vector3(0, 0, -3)), _mob(field, hero, Vector3(3, 0, -5))]
	await _frames()
	var node := _cast(hero, foes[0])
	_run(node, 1.0)
	check(node.star == foes[0], "the aimed foe is the star")
	foes[0]._dead = true
	_run(node, 0.05)
	check(node.star == foes[1], "the next foe takes its place")
	_run(node, 0.4)
	var gap := Kit.flat(foes[1].global_position - hero.global_position).length()
	check(gap < Ult.ARM + foes[1].body_radius() + 1.0, "and the boxer closes in on it (%.2f m)" % gap)
	foes[1]._dead = true
	var steps := 0
	while is_instance_valid(node) and not node.finished and steps < 400:
		_run(node, STEP * 0.5)
		steps += 1
	check(steps * STEP < 0.85, "no foe left: straight to the last punch (%.2f s)" % (steps * STEP))
	_run(node, 3.0)
	await _frames()
	check(not is_instance_valid(node), "and it ends")
	field.queue_free()
	await _frames()


func _cut_short() -> void:
	for at: float in [0.12, 1.2, 2.8, 3.4]:
		for why: String in ["falls", "map"]:
			var field := _field()
			var hero := _hero(field)
			var foe := _mob(field, hero, Vector3(0, 0, -4))
			await _frames()
			var node := _cast(hero, foe)
			var dealt: Dictionary = node.dealt
			_run(node, at)
			var had := float(dealt.get(foe.get_instance_id(), 0.0))
			if why == "falls":
				hero._dead = true
			else:
				Game.current_zone = &"elsewhere"
			_run(node, 1.0)
			await _frames()
			var note := "%s at %.1f s" % [why, at]
			check(not is_instance_valid(node), "%s: the cast ends" % note)
			check(is_equal_approx(float(dealt.get(foe.get_instance_id(), 0.0)), had), "%s: no blow after it" % note)
			_given_back(hero, note)
			check(hero._cast_until <= Time.get_ticks_msec() + 300, "%s: the hero is free again" % note)
			await get_tree().create_timer(0.75).timeout
			check(_left(field).is_empty(), "%s: nothing stays (%s)" % [note, str(_left(field))])
			Game.current_zone = &"meadow"
			field.queue_free()
			await _frames()
	# The caster itself gone.
	var field := _field()
	var hero := _hero(field)
	var foe := _mob(field, hero, Vector3(0, 0, -4))
	await _frames()
	var node := _cast(hero, foe)
	_run(node, 1.0)
	hero.free()
	_run(node, 0.1)
	await _frames()
	check(not is_instance_valid(node), "a freed caster ends it")
	field.queue_free()
	await _frames()


func _everyone() -> void:
	var field := _field()
	var hero := _hero(field, Vector3(20, 0, 20))
	# A companion.
	var buddy := Companion.new()
	buddy.setup({"name": "QA", "class": CLS, "level": 100, "stars": 0, "stance": "follow"}, 0, hero, field)
	field.add_child(buddy)
	buddy.set_physics_process(false)
	buddy.set_process(false)
	buddy.global_position = Vector3.ZERO
	var foes: Array[Mob] = [_mob(field, hero, Vector3(0, 0, -5)), _mob(field, hero, Vector3(4, 0, -4))]
	await _frames()
	check(AscendUlt.ally_cast(buddy, _skill(), foes[0].global_position, foes[0]), "a companion casts it")
	var node := field.get_node("AscendUlt_" + ID)
	node.set_process(false)
	node.set_physics_process(false)
	var dealt: Dictionary = node.dealt
	_run(node, 1.0)
	check(buddy._cast_until > Time.get_ticks_msec(), "it fights on through the flurry")
	check(Kit.flat(foes[0].global_position - buddy.global_position).length() < Ult.ARM + foes[0].body_radius() + 0.2, "in punching range")
	_run(node, 4.0)
	check(_whole(dealt, foes[0]) and _whole(dealt, foes[1]), "the companion's lands whole (%s)" % str(dealt.values()))
	check(Vector2(foes[0].velocity.x, foes[0].velocity.z).length() > 10.0, "and throws its target")
	await _frames()
	check(not is_instance_valid(node) and not buddy.visual.has_meta(Tiger.FIGHTS), "and lets go of the body")
	buddy.free()
	for foe in foes:
		foe.free()
	# A guild fighter, on the hero.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var fighter := GuildFighter.new()
	fighter.setup_fighter(GuildWarData.make_fighter(CLS, 2, "QA", rng), GuildFighter.TEAM_ENEMY, hero, Vector3(20, 0, 14), "[QA]")
	field.add_child(fighter)
	fighter.set_physics_process(false)
	fighter.global_position = Vector3(20, 0, 14)
	fighter._frozen = false
	fighter._guard_until = 0
	await _frames()
	Game.profile.hp = 2000000000
	check(AscendUlt.rival_cast(fighter, _skill(), hero.global_position, hero), "a guild fighter casts it")
	node = field.get_node("AscendUlt_" + ID)
	node.set_process(false)
	node.set_physics_process(false)
	dealt = node.dealt
	_run(node, 1.0)
	Game.profile.hp = 2000000000
	check(fighter._cast_until > GameClock.msec(), "it fights on through the flurry")
	_run(node, 2.0)
	Game.profile.hp = 2000000000
	_run(node, 3.0)
	check(_whole(dealt, hero), "the guild fighter's lands whole (%s)" % str(dealt.values()))
	await _frames()
	check(not is_instance_valid(node), "and ends")
	await get_tree().create_timer(0.7).timeout
	check(_left(field).is_empty(), "nothing of theirs stays (%s)" % str(_left(field)))
	field.queue_free()
	await _frames()


## The real thing, from the button to the end: wind-up, wings, art, lock.
func _whole_cast() -> void:
	var field := _field()
	var hero := _hero(field)
	for slot in ItemData.EQUIP_SLOTS:
		Game.profile.equip[slot] = ChaturGear.item(String(CLS), slot)
	for stage in SkillBook.stages(String(CLS)):
		Game.books()[String(stage.id)] = 1
	hero.refresh_stats()
	Game.profile.mp = 100000
	check(Game.skill_unlocked(_skill()), "the full set opens the skill")
	var foe := _mob(field, hero, Vector3(0, 0, -4))
	hero.target = foe
	await _frames()
	hero._cast(_skill())
	await _frames(20)
	var gather := field.find_child("Gather", true, false)
	check(gather != null and gather.get_node_or_null("Arms") != null, "the wind-up is drawn, paws over both fists")
	check(hero.visual.wing_mode == HeroVisual.WING_FOLD, "the wings fold")
	Engine.time_scale = 2.0
	var node: Node = null
	var ran := false
	var seen := {}
	var until := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		if not is_instance_valid(node):
			if ran:
				break
			node = field.get_node_or_null("AscendUlt_" + ID)
			ran = node != null
		else:
			for piece in node.get_children():
				if (piece as Node3D).visible:
					seen[String(piece.name).rstrip("0123456789")] = true
			if node.clock > 0.2 and node.clock < 3.0:
				check(hero._cast_until > Time.get_ticks_msec(), "the hero is held through it") if not seen.has("held") else null
				seen["held"] = true
	Engine.time_scale = 1.0
	check(ran and not is_instance_valid(node), "it runs and ends")
	for piece in ["Paws", "Cuts", "Arms", "Head", "Bang"]:
		check(seen.has(piece), "%s was seen" % piece)
	check((hero.log.get(foe.get_instance_id(), []) as Array).size() == 6, "six blows and no other")
	await get_tree().create_timer(1.0).timeout
	check(_left(field).is_empty(), "nothing stays (%s)" % str(_left(field)))
	_given_back(hero, "the whole cast")
	field.queue_free()
	await _frames()
