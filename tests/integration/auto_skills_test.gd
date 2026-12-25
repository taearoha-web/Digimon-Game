extends Node3D
## Every class uses its whole bar: the bar a player gets by itself (Game.fill_loadout) at
## four stages, each slot pressed by hand goes off, and a minute and a half of auto hunting
## against a foe that lasts casts every attack of it, none of them holding the hero most of
## the time (the Parasol's ten-second beam once took the whole fight: it outlasts its own
## cooldown). Real casts (Hero._cast), the clock moved on by hand.
##   godot --headless --path . res://tests/integration/auto_skills_test.tscn
const TestHero := preload("res://tests/integration/test_hero.gd")
const STAGES := [[50, 2, 0], [100, 4, 60], [100, 4, 160], [100, 6, 500]]
const SECONDS := 90.0
## Auto thinks this often (Hero._auto_step).
const THINK := 0.3
## No skill holds the hero for more of the time than this.
const MOST := 0.45

var checks := 0
var failures := 0


class StillHero:
	extends Hero
	func _read_move() -> Vector3:
		return Vector3.ZERO


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 0
	GameSettings.ult_cutin = false
	ZoneData.ensure()
	Game.current_zone = &"meadow"
	for cls in ClassData.IDS:
		for stage in STAGES:
			await _stage(cls, stage)
	await _idle_beam()
	check(ParasolBeam._live.is_empty(), "no beam is left registered")
	Game.has_profile = false
	print("AUTO SKILLS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _hero(cls: StringName, stage: Array, field: Node3D) -> Hero:
	Game.new_profile(cls, "Auto QA")
	var p := Game.profile
	p.level = stage[0]
	p.adv = stage[1]
	p.paragon = {"level": stage[2], "points": 0, "spent": 0, "exp": 0, "alloc": {}}
	p.party = []
	p.equip = {}
	TestHero.ready_skills()
	p.loadout = []
	p["bar_off"] = []
	Game.fill_loadout()
	var hero := StillHero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.global_position = Vector3.ZERO
	hero.refresh_stats()
	hero.stats["max_mp"] = 100000000
	hero.stats["max_hp"] = 2000000000
	p.hp = 2000000000
	p.mp = 100000000
	return hero


func _foe(field: Node3D, hero: Hero, at: Vector3) -> Mob:
	var mob := Mob.new()
	mob.setup(&"eclipse_warrior", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.max_hp = 1000000000000000
	mob.hp = mob.max_hp
	return mob


## [param secs] go by for everything auto reads off a clock.
func _pass(hero: Hero, secs: float) -> void:
	var ms := int(secs * 1000.0)
	for id in hero.cooldowns.keys():
		hero.cooldowns[id] = maxf(0.0, float(hero.cooldowns[id]) - secs)
	for id in hero._auto_waits.keys():
		hero._auto_waits[id] = int(hero._auto_waits[id]) - ms
	if hero.has_meta(ParasolBeam.OVER_KEY):
		hero.set_meta(ParasolBeam.OVER_KEY, int(hero.get_meta(ParasolBeam.OVER_KEY)) - ms)
	hero._cast_until = 0


func _stage(cls: StringName, stage: Array) -> void:
	var field := Node3D.new()
	add_child(field)
	var hero := _hero(cls, stage, field)
	var foe := _foe(field, hero, Vector3(0, 0, 2.0))
	await get_tree().process_frame
	hero.set_target(foe)
	var tag := "%s Lv.%d ★%d" % [cls, stage[0], stage[2]]
	var skills: Array = Game.class_data().skills
	# By hand.
	for i in skills.size():
		var skill: Dictionary = skills[i]
		if skill.is_empty() or (bool(skill.get("requires_wings", false)) and not hero.visual.has_wings()):
			continue
		hero.cooldowns.clear()
		hero._cast_until = 0
		hero._pending = {}
		hero.last_cast_id = ""
		var said := hero.use_skill(i)
		check(said == "" and (hero.last_cast_id == String(skill.id) or String(hero._pending.get("id", "")) == String(skill.id)), "%s: slot %s (%s) goes off by hand (%s)" % [tag, ClassData.slot_name(i), skill.id, said])
	hero.cooldowns.clear()
	hero._cast_until = 0
	hero._pending = {}
	hero._auto_waits.clear()
	hero._buffs.clear()
	# On auto.
	var held := {}
	var casts := {}
	var t := 0.0
	var turns := 0
	while t < SECONDS:
		Game.profile.mp = 100000000
		foe.hp = foe.max_hp
		hero.last_cast_id = ""
		hero._auto_cast(1.0)
		if not hero._pending.is_empty():
			var picked: Dictionary = hero._pending
			hero._pending = {}
			hero._cast(picked)
		var id := hero.last_cast_id
		var spent := THINK
		if id != "":
			casts[id] = int(casts.get(id, 0)) + 1
			spent = maxf(float(hero._cast_until - Time.get_ticks_msec()) / 1000.0, 0.0)
			var beam := ParasolBeam.of(hero)
			if beam != null:
				_pass(hero, beam.secs)
				held[id] = float(held.get(id, 0.0)) + beam.secs
				t += beam.secs
				beam.finish()
			held[id] = float(held.get(id, 0.0)) + spent
			# (Auto thinks again up to a step after the cast is over.)
			spent += THINK * 0.5
		_pass(hero, spent)
		t += spent
		turns += 1
		if turns % 12 == 0:
			await get_tree().process_frame
	for skill in skills:
		if skill.is_empty() or float(skill.get("mult", 0.0)) <= 0.0 or (skill.get("fx", {}) as Dictionary).has("recall") or String(skill.shape) == "self":
			continue
		if bool(skill.get("requires_wings", false)) and not hero.visual.has_wings():
			continue
		check(int(casts.get(String(skill.id), 0)) >= (1 if String(skill.shape) == "summon" else 2), "%s: auto casts %s (%s)" % [tag, skill.id, casts])
	for id in held:
		check(float(held[id]) / t <= MOST, "%s: %s holds %d%% of the time (%s)" % [tag, id, roundi(100.0 * float(held[id]) / t), casts])
	field.queue_free()
	await field.tree_exited
	await get_tree().process_frame


## Auto's beam goes out once nobody stands in it, a player's own is held to its end; with
## no other attack on the bar auto may light it again at once.
func _idle_beam() -> void:
	for auto in [true, false]:
		var field := Node3D.new()
		add_child(field)
		var hero := _hero(&"parasol", [100, 4, 0], field)
		var foe := _foe(field, hero, Vector3(0, 0, 4.0))
		await get_tree().process_frame
		hero.auto = auto
		var beam := ParasolBeam.open(hero, ClassData.find_skill(&"parasol", "aurora_ray"), foe)
		beam.set_physics_process(false)
		for i in 60:
			if not beam._over:
				beam._physics_process(0.05)
		check(not beam._over, "it burns while it strikes (auto %s)" % auto)
		foe.global_position = Vector3(0, 0, 60.0)
		for i in 60:
			if not beam._over:
				beam._physics_process(0.05)
		check(beam._over == auto, "three seconds of empty air: over %s, auto %s" % [beam._over, auto])
		if not beam._over:
			beam.finish()
		foe.global_position = Vector3(0, 0, 4.0)
		var skill := ClassData.find_skill(&"parasol", "aurora_ray")
		check(not ParasolBeam.worth_casting(hero, skill, foe), "the rest of the bar has its time first")
		hero.set_meta(ParasolBeam.OVER_KEY, Time.get_ticks_msec() - int(ParasolBeam.REST_MAX * 1000.0) - 50)
		check(ParasolBeam.worth_casting(hero, skill, foe), "then it may burn again")
		Game.profile.loadout = ["prism_ray", "", "", "", "", "", "", "", "", "", ""]
		hero.set_meta(ParasolBeam.OVER_KEY, Time.get_ticks_msec())
		check(ParasolBeam.worth_casting(hero, skill, foe), "alone on the bar it needs no rest")
		field.queue_free()
		await field.tree_exited
		await get_tree().process_frame
