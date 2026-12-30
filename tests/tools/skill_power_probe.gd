extends Node
## The damage one cast of every attack skill really does, class by class: a Lv.100 ★500 hero
## in the whole Chatur set (every skill open), no crits, on a post with five more round it.
## Prints for each skill its multiplier, what the post lost and what all six lost, both in
## plain blows (one basic hit on the same post), so classes and skills compare.
##   godot --headless --path . res://tests/tools/skill_power_probe.tscn -- [class,class...] [all+lone+great+kit]
## "all" measures every stage of every line, not only the last; "lone" leaves the post by
## itself (some ultimates share their blows out over a pack); "great" is ★200 and up only, "kit" the lines without the star skills.
## "stay" measures what leaves a creature on the field over a whole minute (STAY), its first ten seconds apart.
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const TestHero := preload("res://tests/integration/test_hero.gd")
const POOL := 1000000000000000
const STAY := 62.0

var main: Node
var hero: Hero
var posts: Array[Mob] = []
var lost := []
var modes: Array = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var classes: Array = Array(args[0].split(",")) if args.size() > 0 and args[0] != "" else ClassData.IDS.map(func(c): return String(c))
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.ult_cutin = false
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	modes = Array(args[1].split("+")) if args.size() > 1 else []
	for cls in classes:
		await _class(StringName(cls), modes.has("all"))
	get_tree().quit()


func _physics_process(_delta: float) -> void:
	for i in posts.size():
		var post := posts[i]
		if not is_instance_valid(post):
			continue
		lost[i] += float(post.max_hp - post.hp)
		post.hp = post.max_hp
		post.global_position = post.get_meta("post")
		post.home = post.get_meta("post")
		post._returning = false
	if hero != null and is_instance_valid(hero):
		hero.engaged = false
		Game.profile.hp = hero.stats.max_hp
		Game.profile.mp = hero.stats.max_mp


func _fresh(center: Vector3) -> void:
	for post in posts:
		if is_instance_valid(post):
			post.remove_from_group("mobs")
			post.queue_free()
	posts.clear()
	lost.clear()
	var camp: Dictionary = main.zone._camps[0]
	for i in 1 if modes.has("lone") else 6:
		var at := center + (Vector3.ZERO if i == 0 else Vector3(cos(TAU * i / 5.0), 0, sin(TAU * i / 5.0)) * 1.8)
		var mob := Mob.new()
		mob.setup(StringName(camp.monsters[0]), int(camp.levels[0]), at, hero)
		mob.position = at + Vector3(0, 0.3, 0)
		mob.set_meta("post", mob.position)
		main.zone.add_child(mob)
		mob.max_hp = POOL
		mob.hp = POOL
		mob._stun = 9999.0
		posts.append(mob)
		lost.append(0.0)


func _class(cls: StringName, every: bool) -> void:
	Probe.build(cls, 100, 500)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for slot in ChaturGear.SLOTS:
		var piece: Dictionary = ChaturGear.item(String(cls), slot)
		piece.plus = ItemData.MAX_PLUS if EnhanceFx.can_enhance(piece) else 0
		Game.profile.equip[slot] = piece
	TestHero.ready_skills()
	await main.go(&"lotus_sanctum", true)
	await get_tree().create_timer(0.6).timeout
	hero = main.zone.hero
	hero._invulnerable_until = Time.get_ticks_msec() + 900000
	# The Dark Lord's raven strikes on its own: none of a cast's damage.
	if hero.raven != null:
		hero.set_raven_attack(false)
	for camp in main.zone._camps:
		camp.count = 0
		camp.mobs = []
	for node in get_tree().get_nodes_in_group("mobs"):
		node.remove_from_group("mobs")
		node.queue_free()
	var ground: Vector2 = main.zone._camps[0].pos
	var center := Vector3(ground.x, 0, ground.y)
	hero.stats["crit"] = 0.0
	hero.stats["cdr"] = 0.0
	# A plain blow on the post.
	_fresh(center)
	await get_tree().physics_frame
	var blow := HeroStats.mitigate(float(hero.stats.atk), float(posts[0].stats.get("def", 0.0)))
	var kit: Array = ClassData.pool(cls).filter(func(s): return float(s.get("mult", 0.0)) > 0.0)
	if not every:
		var last := {}
		for s in kit:
			if s.has("skill_line") and (not last.has(s.skill_line) or int(s.stage) > int(last[s.skill_line].stage)):
				last[s.skill_line] = s
		kit = kit.filter(func(s): return not s.has("skill_line") or String(last[s.skill_line].id) == String(s.id))
	if modes.has("great"):
		kit = kit.filter(func(s): return int(s.get("star", 0)) >= 200)
	if modes.has("stay"):
		kit = ClassData.pool(cls).filter(func(s): return String(s.shape) == "summon" and float(s.get("mult", 0.0)) > 0.0 or String(s.id) in ["covenant_of_beasts", String(ChaturSkillData.IDS[&"summoner"])])
	if modes.has("kit"):
		kit = kit.filter(func(s): return not s.has("star"))
	kit.sort_custom(func(a, b): return int(a.level) + int(a.get("star", 0)) < int(b.level) + int(b.get("star", 0)))
	print("POWER %s atk %d, a plain blow %d" % [cls, hero.stats.atk, blow])
	var got: Array = []
	for skill in kit:
		var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() < hero._cast_until and Time.get_ticks_msec() - t < 9000:
			await get_tree().process_frame
		_fresh(center)
		hero.cooldowns.clear()
		hero._buffs.clear()
		hero._pending = {}
		hero.stats["crit"] = 0.0
		hero.global_position = center + Vector3(0, 0.2, -2.8)
		await get_tree().process_frame
		hero.set_target(posts[0])
		hero._cast_until = 0
		hero.last_cast_id = ""
		for i in lost.size():
			lost[i] = 0.0
		hero._cast(skill)
		if hero.last_cast_id != String(skill.id):
			print("  %s %s NOT CAST (%s)" % [cls, skill.id, Game.skill_lock_reason(skill)])
			continue
		t = Time.get_ticks_msec()
		var before := 0.0
		var quiet := t
		var beam := ParasolBeam.is_beam(skill)
		var summon := String(skill.shape) == "summon"
		# (An ultimate's finale may come seconds after its opening blow.)
		var great := int(skill.get("star", 0)) >= 200
		# A full set's skill that keeps its blows for its end (the Defender's guard first).
		var ends := int((float(skill.hit_delay) + ChaturSkillData.ends_at(cls) + 1.0) * 1000.0) if ChaturSkillData.is_chatur(skill) else 0
		var struck_in := 0.0
		# (The Dark Lord's raven form ends in a blow of the same cast, 20 s after the ride.)
		while RavenForm.of(hero) != null or Time.get_ticks_msec() - t < maxi(ends + 2000, 12500 if beam else 15000 if great else 10000):
		var stay := modes.has("stay")
		var early := []
		while Time.get_ticks_msec() - t < (int(STAY * 1000.0) if stay else 12500 if beam else 15000 if great else 10000):
			await get_tree().process_frame
			# The coiled dragon bites whoever strikes the hero: here the posts, all the while.
			struck_in -= get_process_delta_time()
			if struck_in <= 0.0 and CoilWard.over(hero) != null:
				struck_in = 0.3
				for post in posts:
					CoilWard.blocks(hero, post)
			hero.stats["crit"] = 0.0 # (A buff of the skill's own builds the sheet anew.)
			var sum := 0.0
			for v in lost:
				sum += v
			if sum > before:
				before = sum
				quiet = Time.get_ticks_msec()
			if not summon and sum > 0.0 and Time.get_ticks_msec() - t > ends and Time.get_ticks_msec() - quiet > (4200 if great else 1600) and Time.get_ticks_msec() > hero._cast_until and not ParasolBeam.running(hero) and RavenForm.of(hero) == null:
			if stay and early.is_empty() and Time.get_ticks_msec() - t >= 10000:
				early = [float(lost[0]) / blow, sum / blow]
			if not stay and not summon and sum > 0.0 and Time.get_ticks_msec() - quiet > (4200 if great else 1600) and Time.get_ticks_msec() > hero._cast_until and not ParasolBeam.running(hero):
				break
		var all := 0.0
		for v in lost:
			all += v
		print("  %s %s %s Lv.%d ★%d%s cd%.0f mult %.1f | post %.1f six %.1f | %d" % [cls, skill.id, skill.shape, skill.level, int(skill.get("star", 0)),
			"C" if ChaturSkillData.is_chatur(skill) else "", skill.cd, skill.get("mult", 0.0), float(lost[0]) / blow, all / blow, lost[0]])
		if stay:
			print("    its first ten seconds: post %.1f six %.1f" % early)
		got.append([skill, float(lost[0]) / blow, all / blow])
		if summon or stay:
			hero._summons.clear()
			for node in get_tree().get_nodes_in_group("summons"):
				node.queue_free()
	_order(cls, got)
	hero = null


## The order the damage should rise in: an ordinary skill over every ordinary one of its own
## kind (one foe / a pack) of a lower level; each of ★200, ★300, ★500 and Chatur over all
## before it, on one foe and on a pack.
func _order(cls: StringName, got: Array) -> void:
	for a in got:
		var great := int(a[0].get("star", 0)) >= 200
		for b in got:
			var rank_a := int(a[0].level) + int(a[0].get("star", 0)) + (1 if ChaturSkillData.is_chatur(a[0]) else 0)
			var rank_b := int(b[0].level) + int(b[0].get("star", 0)) + (1 if ChaturSkillData.is_chatur(b[0]) else 0)
			if rank_a <= rank_b or "summon" in [String(a[0].shape), String(b[0].shape)] or ParasolBeam.is_beam(b[0]):
				continue
			var spread_a: bool = a[2] > a[1] * 1.5
			var spread_b: bool = b[2] > b[1] * 1.5
			if great and (a[1] < b[1] or a[2] < b[2]) or not great and spread_a == spread_b and a[2 if spread_a else 1] < b[2 if spread_a else 1] * 0.98:
				print("  WEAKER %s: %s (%.1f / %.1f) than %s (%.1f / %.1f)" % [cls, a[0].id, a[1], a[2], b[0].id, b[1], b[2]])
