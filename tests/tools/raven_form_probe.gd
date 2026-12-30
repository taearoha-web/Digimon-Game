extends "res://tests/tools/class_dps_probe.gd"
## What the Dark Lord's merged form (RavenForm) is worth in a real fight: a Lv.100 ★500 hero in
## the whole Chatur set on auto with every star skill but the Chatur one, 20 s with the form
## (its shadows and its crossing included) against the same 20 s without, on one foe and on six.
##   godot --headless --path . res://tests/tools/raven_form_probe.tscn -- [ROUNDS]


var _played := 0.0


func _process(delta: float) -> void:
	_played += delta


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var rounds := int(args[0]) if args.size() > 0 else 2
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.ult_cutin = false
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	var cls := &"darklord"
	build(cls, 100, 500)
	for slot in ChaturGear.SLOTS:
		var piece: Dictionary = ChaturGear.item(String(cls), slot)
		piece.plus = ItemData.MAX_PLUS
		Game.profile.equip[slot] = piece
	await main.go(&"lotus_sanctum", true)
	await get_tree().create_timer(0.5).timeout
	var zone: Node = main.zone
	var hero: Hero = zone.hero
	for camp in zone._camps:
		camp.count = 0
		for mob in camp.mobs:
			if is_instance_valid(mob):
				mob.queue_free()
		camp.mobs = []
	var ground: Dictionary = zone._camps[0]
	hero._invulnerable_until = Time.get_ticks_msec() + 900000
	hero.set_auto(true)
	var skill := ClassData.find_skill(cls, String(ChaturSkillData.IDS[cls]))
	for count in [1, 6]:
		var bar := ascended_bar(cls, "single" if count == 1 else "pack")
		Game.profile.loadout = bar.map(func(id): return "" if String(id) == String(skill.id) else id)
		var sum := [0.0, 0.0]
		for k in rounds * 2:
			var with := k % 2
			for mob in _dummies:
				if is_instance_valid(mob):
					mob.remove_from_group("mobs")
					mob.queue_free()
			_dummies.clear()
			hero.global_position = Vector3(ground.pos.x, 0.2, ground.pos.y - 3.0)
			_fill(zone, hero, ground, count)
			await get_tree().create_timer(2.5).timeout
			hero.cooldowns.clear()
			hero._buffs.clear()
			hero.refresh_stats()
			seed(77 + k / 2)
			_last_hp.clear()
			_dealt = 0.0
			if with == 1:
				RavenForm.begin(hero, skill, preload("res://combat/ascend_ult/_ult_kit.gd").hero_total(hero, skill))
			# (The game's own seconds: on a busy machine the wall clock runs ahead of them.)
			_played = 0.0
			while _played < RavenForm.SECS + 0.1:
				await get_tree().process_frame
				Game.profile.hp = hero.stats.max_hp
				Game.profile.mp = hero.stats.max_mp
			sum[with] += _dealt
			print("  %d foes, %s: %.0f million in 20 s%s" % [count, "with the form" if with else "without", _dealt / 1.0e6, " (%s)" % str(RavenForm.last) if with else ""])
			if with == 1 and RavenForm.of(hero):
				RavenForm.end_on(hero)
		print("FORM %d foes: x%.2f of the damage without it" % [count, sum[1] / sum[0]])
	get_tree().quit()
