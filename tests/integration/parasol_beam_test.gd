extends Node3D
## The Parasol's held beam (ParasolBeam, skills prism_ray and aurora_ray): twenty strikes over
## ten seconds that add up to the skill's multiplier on every foe of the straight strip and
## nobody else; it turns after its target at a limited rate, takes the next foe near the
## line, follows the stick; every way it ends; one rule for the hero, a companion, a rival,
## a guild fighter, and a picture only for the players of other games; the star set's 15%.
##   godot --headless --path . res://tests/integration/parasol_beam_test.tscn
const P := &"parasol"
const ATK := 1000.0
const TestHero := preload("res://tests/integration/test_hero.gd")
## The hero's level: at 60 the beam line stands at its first stage, at 100 at its second.
var level := 60
var checks := 0
var failures := 0


class RecHero:
	extends Hero
	var log := {}
	var stick := Vector3.ZERO
	func _deal(mob: Mob, mult: float, color: Color, vfx: StringName, melee: bool, skill := {}) -> void:
		if not skill.is_empty():
			var list: Array = log.get(mob.get_instance_id(), [])
			list.append(mult)
			log[mob.get_instance_id()] = list
		super._deal(mob, mult, color, vfx, melee, skill)
	func _read_move() -> Vector3:
		return stick


class RecRival:
	extends Rival
	var log := []
	func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
		log.append(mult)
		super._hit(victim, mult, color, fx)


class RecFighter:
	extends GuildFighter
	var log := []
	func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
		log.append(mult)
		super._hit(victim, mult, color, fx)


class RecMate:
	extends Companion
	var log := []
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
	GameSettings.quality = 1
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	_data()
	for id in ["prism_ray", "aurora_ray"]:
		level = 100 if id == "aurora_ray" else 60
		await _whole(id)
	level = 60
	await _turning()
	await _endings()
	await _beside_it()
	await _auto()
	level = 100
	await _set_bonus()
	await _mates()
	await _others()
	await _pictures()
	await _frames(3)
	check(ParasolBeam._live.is_empty(), "no beam is left registered (%d)" % ParasolBeam._live.size())
	check(ParasolBeamArt.alive == 0, "no beam picture is left (%d)" % ParasolBeamArt.alive)
	check(ParasolBeam._loops == 0, "no held sound is left (%d)" % ParasolBeam._loops)
	Game.has_profile = false
	print("PARASOL BEAM: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _wait(secs: float) -> void:
	await get_tree().create_timer(secs).timeout


func skill_of(id: String) -> Dictionary:
	return ClassData.find_skill(P, id)


func _profile() -> void:
	Game.new_profile(P, "Beam QA")
	Game.profile.level = level
	Game.profile.adv = JobData.ASCEND_ADV if level >= 100 else 2
	Game.profile.paragon = {"level": 0, "points": 0, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.look = {"gender": 1}
	Game.profile.party = []
	Game.profile.equip = {}
	TestHero.ready_skills()
	Game.profile.loadout = ["prism_ray", "petal_bolt", "petal_whirl"]
	Game.profile.loadout.resize(ClassData.BAR)
	for i in ClassData.BAR:
		if Game.profile.loadout[i] == null:
			Game.profile.loadout[i] = ""
	Game.profile.hp = 1000000000
	Game.profile.mp = 1000000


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
	hero.global_position = Vector3.ZERO
	hero.refresh_stats()
	hero.stats["atk"] = ATK
	hero.stats["crit"] = 0.0
	hero.stats["dodge"] = 0.0
	hero.stats["max_mp"] = 1000000
	hero.stats["max_hp"] = 2000000000
	Game.profile.hp = 2000000000
	Game.profile.mp = 1000000
	return hero


func _mob(field: Node3D, hero: Node3D, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"eclipse_warrior", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.hp = 2000000000
	mob.max_hp = mob.hp
	mob.stats["def"] = 0.0
	return mob


func _drop(field: Node3D) -> void:
	field.queue_free()
	await field.tree_exited
	await _frames()


## The beam's own clock, stepped by hand (its caster stands still).
func _step(beam: ParasolBeam, secs: float, dt := 0.05) -> void:
	beam.set_physics_process(false)
	var left := secs
	while left > 0.0001 and is_instance_valid(beam) and not beam._over:
		beam._physics_process(minf(dt, left))
		left -= dt


static func _sum(list: Array) -> float:
	var s := 0.0
	for v in list:
		s += float(v)
	return s


# --- The data and its words ----------------------------------------------------------

func _data() -> void:
	for id in ["prism_ray", "aurora_ray"]:
		var skill := skill_of(id)
		check(ParasolBeam.is_beam(skill) and ParasolBeam.ticks(skill) == 20, "%s is a beam of twenty strikes" % id)
		check(is_equal_approx(float(skill.beam.secs), 10.0) and String(skill.desc).contains("10 วินาที"), "%s burns the ten seconds it says" % id)
		var rows := SkillRank.table(skill)
		check(String(rows[0][0]).contains("รวม 10 วิ"), "%s: its damage row is the whole (%s)" % [id, rows[0][0]])
		check(int(rows[0][1][0]) == int(round(float(skill.mult) * HeroStats.SKILL_POWER * 100.0)), "%s: and its number is the multiplier's (%s)" % [id, rows[0][1][0]])
		check(not AscendBuffs.echoes(skill), "%s never echoes over itself" % id)
	for sound in [&"beam_gather", &"beam_hold", &"beam_end"]:
		check(AudioManager.has_sound(sound), "the sound %s is there" % sound)


# --- The whole beam ------------------------------------------------------------------

func _whole(id: String) -> void:
	var field := _field()
	var hero := _hero(field)
	var skill := skill_of(id)
	var spec: Dictionary = skill.beam
	var near := _mob(field, hero, Vector3(0, 0, 5.0))
	var far := _mob(field, hero, Vector3(0.4, 0, float(spec.len) - 0.6))
	var edge := _mob(field, hero, Vector3(float(spec.w) + near.body_radius() - 0.1, 0, 8.0))
	var off := _mob(field, hero, Vector3(float(spec.w) + near.body_radius() + 0.4, 0, 6.0))
	var behind := _mob(field, hero, Vector3(0, 0, -3.0))
	var beyond := _mob(field, hero, Vector3(0, 0, float(spec.len) + 0.8))
	hero.set_target(near)
	await _frames()
	var mp := int(Game.profile.mp)
	check(hero.use_skill(Game.class_data().skills.find(_on_bar(id))) == "", "%s: the button starts it" % id)
	hero._combat_step(0.016)
	var beam := ParasolBeam.of(hero)
	check(beam != null, "%s: a beam stands for the hero" % id)
	if beam == null:
		await _drop(field)
		return
	check(int(Game.profile.mp) < mp and is_equal_approx(float(hero.cooldowns.get(id, 0.0)), hero.cooldown_of(skill)), "%s: its MP and cooldown go at the cast" % id)
	check(beam.clock < 0.0 and beam.strikes == 0, "%s: it gathers first" % id)
	var nodes := field.get_child_count()
	_step(beam, float(skill.hit_delay) + 0.02)
	check(beam.strikes == 1, "%s: the first light strikes at once (%d)" % [id, beam.strikes])
	_step(beam, 5.0)
	check(beam.strikes == 11, "%s: a strike each half second (%d)" % [id, beam.strikes])
	check(absf(ParasolBeam.left(hero, skill) - 5.0) < 0.2, "%s: the button's ring reads the time left (%.2f)" % [id, ParasolBeam.left(hero, skill)])
	if id == "aurora_ray":
		check(near.debuff_left("shred") > 0.5, "aurora: the armour stays cracked while it burns (%.2f)" % near.debuff_left("shred"))
		check(off.debuff_left("shred") <= 0.0, "aurora: only on the line")
	await _wait(2.2)
	check(field.get_child_count() <= nodes + 4, "%s: no node is left by its strikes (%d -> %d)" % [id, nodes, field.get_child_count()])
	_step(beam, 5.2)
	check(ParasolBeam.of(hero) == null, "%s: it is over after its ten seconds" % id)
	var whole := float(skill.mult) * hero.rank_mult(skill)
	for pair in [[near, "the first"], [far, "the last"], [edge, "one touched on its side"]]:
		var got: Array = hero.log.get((pair[0] as Mob).get_instance_id(), [])
		check(got.size() == 20, "%s: twenty strikes on %s in line (%d)" % [id, pair[1], got.size()])
		check(absf(_sum(got) / whole - 1.0) < 0.001, "%s: together the skill's multiplier on %s (%.3f of %.3f)" % [id, pair[1], _sum(got), whole])
		var lost := float((pair[0] as Mob).max_hp - (pair[0] as Mob).hp)
		var due := ATK * whole * HeroStats.SKILL_POWER * HeroStats.mitigate(1000.0, 0.0) / 1000.0
		check(absf(lost / due - 1.0) < 0.25, "%s: and the damage it says (%.0f of %.0f)" % [id, lost, due])
	for pair in [[off, "beside it"], [behind, "behind the caster"], [beyond, "past its end"]]:
		check((pair[0] as Mob).hp == (pair[0] as Mob).max_hp, "%s: nobody %s is hurt" % [id, pair[1]])
	await _drop(field)


## The skill as it sits on the bar (put there when it is not).
func _on_bar(id: String) -> Dictionary:
	for s in Game.class_data().skills:
		if String((s as Dictionary).get("id", "")) == id:
			return s
	return {}


func _fire(hero: Hero, target: Mob, id := "prism_ray") -> ParasolBeam:
	hero.cooldowns.clear()
	hero._cast_until = 0
	hero.set_target(target)
	hero._cast(skill_of(id))
	var beam := ParasolBeam.of(hero)
	if beam != null:
		_step(beam, float(skill_of(id).hit_delay) + 0.02)
	hero._cast_until = 0
	return beam


# --- Turning -------------------------------------------------------------------------

func _turning() -> void:
	var field := _field()
	var hero := _hero(field)
	var first := _mob(field, hero, Vector3(0, 0, 6.0))
	var side := _mob(field, hero, Vector3(6.0, 0, 0.5))
	var beam := _fire(hero, first)
	check(absf(beam.yaw) < 0.05, "it opens on its target (%.2f)" % beam.yaw)
	hero.set_target(side)
	var worst := 0.0
	for i in 60:
		var was := beam.yaw
		_step(beam, 0.02, 0.02)
		worst = maxf(worst, absf(wrapf(beam.yaw - was, -PI, PI)) / 0.02)
		if i == 14:
			check(beam.yaw > 0.05 and beam.yaw < 0.9, "it sweeps, it does not snap (%.2f after 0.3 s)" % beam.yaw)
	check(worst <= ParasolBeam.TURN + 0.01, "never faster than its turn (%.2f)" % worst)
	_step(beam, 1.0)
	check(absf(wrapf(beam.yaw - atan2(6.0, 0.5), -PI, PI)) < 0.05, "and comes to rest on it (%.2f)" % beam.yaw)
	check(absf(wrapf(hero.facing() - beam.yaw, -PI, PI)) < 0.01 and absf(wrapf(hero.visual.rotation.y - beam.yaw, -PI, PI)) < 0.01, "the hero faces along it")
	check(hero.log.get(side.get_instance_id(), []).size() > 0, "and strikes there")
	# The target falls: the next foe near the line, not one behind the caster.
	var next := _mob(field, hero, Vector3(6.0, 0, 3.5))
	_mob(field, hero, Vector3(-3.0, 0, -2.0))
	side._dead = true
	first._dead = true
	check(ParasolBeam.next_for(hero) == next, "a fallen target gives way to the next foe near the line")
	hero._on_target_lost()
	_step(beam, 1.0)
	check(absf(wrapf(beam.yaw - atan2(6.0, 3.5), -PI, PI)) < 0.06, "the beam turns to it (%.2f)" % beam.yaw)
	# No foe near the line: it keeps its heading; with the stick it turns along.
	next._dead = true
	hero.target = null
	var kept := beam.yaw
	_step(beam, 0.6)
	check(absf(wrapf(beam.yaw - kept, -PI, PI)) < 0.12, "with nobody near the line it stays (%.2f -> %.2f)" % [kept, beam.yaw])
	hero.stick = Vector3(0, 0, 1)
	_step(beam, 2.0)
	check(absf(beam.yaw) < 0.08, "with no target it turns with the stick (%.2f)" % beam.yaw)
	hero.stick = Vector3.ZERO
	await _drop(field)


# --- Every way it ends -----------------------------------------------------------------

func _endings() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 6.0))
	var index: int = Game.class_data().skills.find(_on_bar("prism_ray"))
	var beam := _fire(hero, mob)
	check(index >= 0 and hero.use_skill(index) == "beam" and ParasolBeam.running(hero), "the tail of its own tap does not end it")
	_step(beam, 1.0)
	var struck: int = hero.log[mob.get_instance_id()].size()
	check(hero.use_skill(index) == "beam" and not ParasolBeam.running(hero), "its button pressed again ends it")
	check(float(hero.cooldowns.get("prism_ray", 0.0)) > 0.0, "and the cooldown runs on")
	await _frames(3)
	check(not is_instance_valid(beam) and hero.log[mob.get_instance_id()].size() == struck, "and nothing strikes after it")
	# Another skill: once it is really cast.
	_fire(hero, mob)
	hero._cast(skill_of("petal_bolt"))
	check(not ParasolBeam.running(hero), "another skill ends it")
	_fire(hero, mob)
	hero.cooldowns["petal_whirl"] = 5.0
	hero._cast(skill_of("petal_whirl"))
	check(ParasolBeam.running(hero), "a skill still cooling down does not")
	# A second beam takes the first one's place.
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	TestHero.ready_skills()
	_fire(hero, mob, "aurora_ray")
	check(ParasolBeam.of(hero) != null and String(ParasolBeam.of(hero).skill.id) == "aurora_ray", "the greater beam takes the lesser one's place")
	# A safe zone, a jump, death, the field let go.
	hero.safe_zone = true
	_step(ParasolBeam.of(hero), 0.1)
	check(not ParasolBeam.running(hero), "a safe zone ends it")
	hero.safe_zone = false
	beam = _fire(hero, mob)
	hero.global_position += Vector3(0, 0, -9.0)
	_step(beam, 0.1)
	check(not ParasolBeam.running(hero), "being carried off ends it")
	hero.global_position = Vector3.ZERO
	beam = _fire(hero, mob)
	hero._dead = true
	_step(beam, 0.1)
	check(not ParasolBeam.running(hero), "death ends it")
	hero._dead = false
	_fire(hero, mob)
	await _drop(field)
	check(ParasolBeam._live.is_empty(), "leaving the field ends it")


# --- What goes on beside it --------------------------------------------------------------

func _beside_it() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 6.0))
	check(is_equal_approx(ParasolBeam.pace(hero), 1.0), "a hero without a beam keeps its pace")
	_fire(hero, mob)
	check(is_equal_approx(ParasolBeam.pace(hero), 0.45), "with it he walks at 45%")
	hero._attack_timer = 0.0
	hero._basic_attack()
	check(ParasolBeam.running(hero) and Time.get_ticks_msec() >= hero._cast_until, "a plain attack goes out beside it without a stop")
	var hp := mob.hp
	await _wait(0.9)
	check(mob.hp < hp, "and lands")
	check(ParasolBeam.wire(hero) == "skill:prism_ray" and Online._hero_anim(hero) == "skill:prism_ray", "other games hear of it as long as it burns (%s)" % Online._hero_anim(hero))
	ParasolBeam.stop(hero)
	check(not Online._hero_anim(hero).begins_with("skill:prism"), "and no longer")
	await _drop(field)


# --- Auto hunting --------------------------------------------------------------------------

func _auto() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(0, 0, 6.0))
	var beam_skill := skill_of("prism_ray")
	mob.hp = 10
	check(not ParasolBeam.worth_casting(hero, beam_skill, mob), "ten seconds are not for one weak foe")
	var second := _mob(field, hero, Vector3(0.3, 0, 9.0))
	check(ParasolBeam.worth_casting(hero, beam_skill, mob), "two in a line are worth it")
	second._dead = true
	mob.hp = 2000000000
	check(ParasolBeam.worth_casting(hero, beam_skill, mob), "so is one that lasts")
	for s in Game.class_data().skills:
		if not (s as Dictionary).is_empty() and String(s.id) != "prism_ray":
			hero.cooldowns[s.id] = 9.0
	hero.set_target(mob)
	hero._auto_cast(1.0)
	check(String(hero._pending.get("id", "")) == "prism_ray", "auto hunting reaches for it when it is the one ready (%s)" % hero._pending.get("id", ""))
	hero._pending = {}
	_fire(hero, mob)
	hero.cooldowns.clear()
	hero.auto = true
	hero._auto_anchor_at(Vector3.ZERO)
	for i in 5:
		hero._auto_think()
	check(ParasolBeam.running(hero) and hero._pending.is_empty(), "and never casts over its own beam")
	hero.auto = false
	await _drop(field)


# --- The star set -------------------------------------------------------------------------

func _set_bonus() -> void:
	var field := _field()
	var hero := _hero(field)
	var skill := skill_of("aurora_ray")
	var plain := ParasolBeam.strike_mult(hero, skill)
	var worn := {}
	for slot in ItemData.SLOTS.slice(0, 4):
		worn[slot] = Star350Gear.item("parasol", slot)
	Game.profile.equip = worn
	check(StarProgression.has_full_set(Game.profile, "parasol"), "four pieces of the class's set are worn")
	check(is_equal_approx(ParasolBeam.strike_mult(hero, skill) / plain, 1.15), "the set makes the beam 15%% stronger (x%.3f)" % (ParasolBeam.strike_mult(hero, skill) / plain))
	check(StarProgression.set_bonus_text("parasol").contains("ลำแสงแรงขึ้น 15%"), "as its line says")
	Game.profile.equip = {}
	var rival := _rival(field, hero, Vector3(0, 0, 8.0))
	var base := ParasolBeam.strike_mult(rival, skill)
	rival._star_sets = {"parasol": true}
	check(is_equal_approx(ParasolBeam.strike_mult(rival, skill) / base, 1.15), "the player's own character as an AI has it too")
	await _drop(field)


# --- The AI's ---------------------------------------------------------------------------------

func _rival(field: Node3D, hero: Hero, at: Vector3) -> RecRival:
	var info := {"member": {"class": String(P), "name": "AI QA", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}, "faithful": true}
	var rival := RecRival.new()
	rival.setup_rival(info, at, hero, "QA")
	field.add_child(rival)
	rival.global_position = at
	rival.set_physics_process(false)
	rival.start_fight()
	rival.rstats["atk"] = ATK
	rival.rstats["crit"] = 0.0
	rival._dodge = 0.0
	return rival


func _mates() -> void:
	var field := _field()
	var hero := _hero(field)
	var mate := RecMate.new()
	mate.setup({"name": "Mate", "class": P, "level": 100, "stars": 0, "stance": "follow"}, 0, hero, field)
	field.add_child(mate)
	mate.set_physics_process(false)
	mate.global_position = Vector3(3, 0, 0)
	mate.stats.crit = 0.0
	mate.mp = 100000.0
	var mob := _mob(field, hero, Vector3(3, 0, 6.0))
	mate.target = mob
	var skill := skill_of("aurora_ray")
	check(mate._bar_skills().any(func(s): return ParasolBeam.is_beam(s)), "a companion has a beam on its bar")
	check(mate._shape_score(skill, 6.0, 1.0) > 0.0 and mate._shape_score(skill, 20.0, 1.0) == 0.0, "it wants it for a foe that lasts, in reach only")
	mate._cast(skill)
	var beam := ParasolBeam.of(mate)
	check(beam != null, "a companion fires it")
	if beam != null:
		mate._cast_until = 0
		check(not mate._try_skills(6.0) and ParasolBeam.running(mate), "and does not put it out itself")
		_step(beam, 10.8)
		check(mate.log.size() == 20 and absf(_sum(mate.log) / float(skill.mult) - 1.0) < 0.001, "twenty strikes, the whole multiplier (%d, %.2f)" % [mate.log.size(), _sum(mate.log)])
		check(not ParasolBeam.running(mate), "then it is over")
	await _drop(field)


func _others() -> void:
	var field := _field()
	var hero := _hero(field)
	var skill := skill_of("prism_ray")
	# A rival in the arena, on the hero.
	var rival := _rival(field, hero, Vector3(0, 0, 7.0))
	rival._victim = hero
	rival._yaw = PI
	check(rival.usable().any(func(s): return ParasolBeam.is_beam(s)), "a rival has a beam on its bar")
	check(rival._shape_score(skill, "beam", 7.0, 1.0) > 0.0, "it wants it on a player")
	var hp := int(Game.profile.hp)
	hero._invulnerable_until = 0
	rival.mp = 100000.0
	rival._cast(skill, hero)
	var beam := ParasolBeam.of(rival)
	check(beam != null, "a rival fires it")
	if beam != null:
		check(not rival._try_skill(hero, 7.0), "and does not put it out itself")
		_step(beam, 3.02 + float(skill.hit_delay))
		check(rival.log.size() == 7 and int(Game.profile.hp) < hp, "it strikes the hero (%d)" % rival.log.size())
		check(absf(rival.log[0] / (float(skill.mult) * HeroStats.SKILL_POWER * SkillRank.power(rival.skill_rank(skill)) * SkillPath.mult(rival._profile, skill) / 20.0) - 1.0) < 0.001, "at the hero's own multipliers")
		rival._stun = 1.0
		_step(beam, 0.1)
		check(not ParasolBeam.running(rival), "a stun ends it")
		rival._stun = 0.0
		rival._cast(skill, hero)
		_step(ParasolBeam.of(rival), 1.0)
		rival.duel_over = true
		_step(ParasolBeam.of(rival), 0.1)
		check(not ParasolBeam.running(rival), "the duel's end ends it")
	rival.queue_free()
	# Two guilds.
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var caster := RecFighter.new()
	caster.setup_fighter(GuildWarData.make_fighter(P, 2, "QA beam", rng), 0, hero, Vector3(20, 0, 0), "[QA]")
	var foes := []
	for k in 2:
		var foe := GuildFighter.new()
		foe.setup_fighter(GuildWarData.make_fighter(&"warrior", 2, "QA foe %d" % k, rng), 1, hero, Vector3(20.2, 0, 5.0 + 4.0 * k), "[QA]")
		foes.append(foe)
	for f in [caster] + foes:
		field.add_child(f)
		f.set_physics_process(false)
		f.global_position = f.spawn_point
		f._frozen = false
		f.max_hp = 2000000000
		f.hp = f.max_hp
		f._dodge = 0.0
		f._guard_until = 0
	await _frames()
	caster.mp = 100000.0
	caster._victim = foes[0]
	caster._cast(skill, foes[0])
	beam = ParasolBeam.of(caster)
	check(beam != null, "a guild fighter fires it")
	if beam != null:
		_step(beam, 10.6)
		check(caster.log.size() == 40, "at everyone of the other guild in line (%d)" % caster.log.size())
		check(foes.all(func(f): return f.hp < f.max_hp), "and it hurts them")
	await _drop(field)


# --- Players of other games ---------------------------------------------------------------------

func _pictures() -> void:
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(4, 0, 5.0))
	var remote := RemotePlayer.new()
	remote.setup({"id": "p2", "name": "Mali", "look": {"class": String(P), "adv": 4, "gender": 1}, "pos": [4.0, 0.0, 0.0], "level": 100})
	field.add_child(remote)
	await _frames()
	remote._set_anim("skill:prism_ray")
	var beam := ParasolBeam.of(remote)
	check(beam != null and not beam.deals, "another player is seen firing it")
	if beam != null:
		_step(beam, 4.0)
		check(mob.hp == mob.max_hp and beam.strikes == 0, "their picture hurts nobody here")
		check(is_instance_valid(beam.art), "their beam is drawn")
		_step(beam, 6.6)
		check(not ParasolBeam.running(remote), "it burns its own ten seconds")
	remote._set_anim("run")
	remote._set_anim("skill:prism_ray")
	check(ParasolBeam.running(remote), "and again at the next cast")
	remote._set_anim("run")
	check(not ParasolBeam.running(remote), "put out early in their game, it goes out here")
	remote._set_anim("skill:aurora_ray")
	remote._set_anim("dead")
	check(not ParasolBeam.running(remote), "their fall ends it")
	await _drop(field)
