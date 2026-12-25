extends Node
## Which skills of the bar are really used, class by class: the bar a player of that level
## gets by itself (Game.fill_loadout), first every slot pressed by hand beside a training
## post (did it go off, did it strike), then auto hunting a real camp and auto against one
## foe that lasts, counting the casts of every slot and the share of the time each one held.
##   godot --headless --path . res://tests/tools/skill_use_probe.tscn -- LEVEL STARS ZONE SECONDS [class,class...] [camp+lone+hand]
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const TestHero := preload("res://tests/integration/test_hero.gd")
const POOL := 1000000000000000

var main: Node
var hero: Hero
var fired := {}
var spent := {}
var post: Mob
var hurt := 0.0
var parts: Array = ["camp", "lone", "hand"]
var _hp := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var level := int(args[0])
	var stars := int(args[1])
	var zone_id := StringName(args[2])
	var seconds := float(args[3])
	var classes: Array = Array(args[4].split(",")) if args.size() > 4 else ClassData.IDS.map(func(c): return String(c))
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	main.hud.visible = true
	if args.size() > 5:
		parts = Array(args[5].split("+"))
	for cls in classes:
		await _class(StringName(cls), level, stars, zone_id, seconds)
	get_tree().quit()


func _physics_process(_delta: float) -> void:
	if post != null and is_instance_valid(post):
		if post.hp < _hp:
			hurt += float(_hp - post.hp)
		post.hp = post.max_hp
		_hp = post.hp
		post.global_position = post.get_meta("post")
		post.home = post.get_meta("post")
		post._returning = false
	if hero != null and is_instance_valid(hero):
		Game.profile.hp = hero.stats.max_hp
		Game.profile.mp = maxi(int(Game.profile.mp), int(hero.stats.max_mp) / 2)


func _put_post(at: Vector3) -> void:
	post = Mob.new()
	var camp: Dictionary = main.zone._camps[0]
	post.setup(StringName(camp.monsters[0]), int(camp.levels[0]), at, hero)
	post.position = at + Vector3(0, 0.3, 0)
	post.set_meta("post", post.position)
	main.zone.add_child(post)
	post.max_hp = POOL
	post.hp = POOL
	_hp = POOL


func _clear() -> void:
	for camp in main.zone._camps:
		camp.count = 0
		camp.mobs = []
	for node in get_tree().get_nodes_in_group("mobs"):
		node.remove_from_group("mobs")
		node.queue_free()


func _rows(title: String, names: Array, secs: float) -> String:
	var total := 0
	for i in fired:
		total += int(fired[i])
	var out := "%s casts %d:" % [title, total]
	for i in names.size():
		if names[i] != "":
			out += " %s=%d%s" % [ClassData.slot_name(i), int(fired.get(i, 0)), ("(%d%%)" % roundi(100.0 * float(spent.get(i, 0.0)) / secs)) if float(spent.get(i, 0.0)) / secs > 0.2 else ""]
	return out


func _hunt(secs: float) -> void:
	fired = {}
	spent = {}
	var end := Time.get_ticks_msec() + int(secs * 1000.0)
	var last := Time.get_ticks_msec()
	var now_slot := -1
	hero.set_auto(true)
	while Time.get_ticks_msec() < end:
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		var beam := ParasolBeam.of(hero)
		if beam != null:
			for i in Game.class_data().skills.size():
				if String(Game.class_data().skills[i].get("id", "")) == String(beam.skill.id):
					now_slot = i
		elif hero.casting_skill():
			now_slot = _last
		else:
			now_slot = -1
		if now_slot >= 0:
			spent[now_slot] = float(spent.get(now_slot, 0.0)) + float(now - last) / 1000.0
		last = now
		if not hero.auto:
			hero.set_auto(true)
	hero.set_auto(false)


var _last := -1


func _class(cls: StringName, level: int, stars: int, zone_id: StringName, seconds: float) -> void:
	Probe.build(cls, level, stars)
	TestHero.ready_skills()
	Game.profile["loadout"] = []
	Game.profile["bar_off"] = []
	Game.fill_loadout()
	seed(hash(String(cls)))
	await main.go(zone_id, true)
	await get_tree().create_timer(0.6).timeout
	hero = main.zone.hero
	hero._invulnerable_until = Time.get_ticks_msec() + 600000
	hero.skill_fired.connect(func(i: int) -> void:
		_last = i
		fired[i] = int(fired.get(i, 0)) + 1)
	var skills: Array = Game.class_data().skills
	var names: Array = skills.map(func(s): return String(s.get("name", "")) if not s.is_empty() else "")
	var bar := []
	for i in skills.size():
		if not skills[i].is_empty():
			bar.append("%s %s[%s cd%.1f%s]" % [ClassData.slot_name(i), skills[i].id, skills[i].shape, hero.cooldown_of(skills[i]), " ★%d" % int(skills[i].star) if skills[i].has("star") else ""])
	print("BAR %s Lv.%d ★%d | %s" % [cls, level, stars, ", ".join(bar)])
	# 1. Auto in a real camp.
	var camp: Dictionary = main.zone._camps[0]
	hero.global_position = Vector3(camp.pos.x, 0.2, camp.pos.y)
	if parts.has("camp"):
		await _hunt(seconds)
		print("HUNT %s %s" % [cls, _rows("camp", names, seconds)])
	# 2. Auto against one foe that lasts.
	_clear()
	_put_post(Vector3(camp.pos.x, 0, camp.pos.y))
	hero.global_position = Vector3(camp.pos.x, 0.2, camp.pos.y - 4.0)
	await get_tree().create_timer(0.5).timeout
	if parts.has("lone"):
		hurt = 0.0
		await _hunt(seconds)
		print("BOSS %s %s | %.0f damage a second" % [cls, _rows("lone", names, seconds), hurt / seconds])
	# 3. Every slot by hand.
	var bad := []
	for i in skills.size() if parts.has("hand") else 0:
		var skill: Dictionary = skills[i]
		if skill.is_empty():
			continue
		ParasolBeam.stop(hero)
		var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() < hero._cast_until and Time.get_ticks_msec() - t < 8000:
			await get_tree().process_frame
		hero.cooldowns.clear()
		hero._buffs.clear()
		hero._pending = {}
		hero.set_target(post)
		hero.global_position = Vector3(camp.pos.x, 0.2, camp.pos.y - 3.0)
		fired = {}
		hurt = 0.0
		var said := hero.use_skill(i)
		t = Time.get_ticks_msec()
		while not fired.has(i) and Time.get_ticks_msec() - t < 3000:
			await get_tree().process_frame
		if not fired.has(i):
			bad.append("%s %s NOT CAST (%s)" % [ClassData.slot_name(i), skill.id, said])
			continue
		# (Its own strike or its summon's, not the plain swings: those are stopped.)
		hero.engaged = false
		if float(skill.get("mult", 0.0)) > 0.0 and String(skill.shape) != "summon":
			t = Time.get_ticks_msec()
			hurt = 0.0
			while hurt <= 0.0 and Time.get_ticks_msec() - t < 5000:
				hero.engaged = false
				await get_tree().process_frame
			if hurt <= 0.0:
				bad.append("%s %s cast but NO DAMAGE" % [ClassData.slot_name(i), skill.id])
	if parts.has("hand"):
		print("HAND %s %s" % [cls, "every slot casts" if bad.is_empty() else "; ".join(bad)])
	post.queue_free()
	post = null
	hero = null
