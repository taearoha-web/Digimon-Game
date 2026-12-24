extends Node3D
## Which cast leaves objects behind for good: every skill of the classes named (all of them
## without a name) cast twice to fill its caches, then `repeat` times more, each run alone;
## prints those after which more objects, resources or nodes are alive than before.
##   godot --headless --path . res://tests/tools/cast_leaks.tscn -- [class,class] [repeat] [wait seconds]
## With "storm" as the 4th argument the casts come from anywhere to anywhere instead, all the
## classes' pools `repeat` rounds over, and after each round the static containers that grew
## are listed with the new keys: a cache keyed by a distance or an angle never stops growing.
const Counts := [Performance.OBJECT_COUNT, Performance.OBJECT_RESOURCE_COUNT, Performance.OBJECT_NODE_COUNT, Performance.OBJECT_ORPHAN_NODE_COUNT]
var field: Node3D
var caster: Node3D


func _counts() -> Array:
	return Counts.map(func(m: int) -> int: return int(Performance.get_monitor(m)))


const Census := preload("res://tests/tools/growth_census.gd")


func _cast(skill: Dictionary, from := Vector3.ZERO, to := Vector3(3, 0, 0)) -> void:
	SkillShow.anticipate(field, skill, from, float(skill.hit_delay))
	SkillShow.play(field, skill, to, from)
	match String(skill.id):
		"armageddon": ArmageddonSequence.launch(field, caster, Vector3.ZERO, float(skill.radius), float(skill.mult), func(_i, _a, _r, _m): pass)
		"thunder_storm": ThunderStormSequence.launch(field, caster, Vector3.ZERO, float(skill.radius), func(): return [], func(_v): pass)
		"judgment_ray": JudgmentRaySequence.launch(field, caster, caster, 1.05, func(_v): pass)
	BattleVfx.play_impact(field, skill.vfx, to + Vector3.UP)
	SkillTableau.contact(field, skill, to)


## Rounds of every class's pool, from random spots to random spots.
func _storm(families: Array, rounds: int) -> void:
	seed(7)
	var was := {}
	var keys := {}
	for k in rounds:
		for family in families:
			for skill in ClassData.pool(StringName(family)):
				var from := Vector3(randf_range(-8, 8), randf_range(0, 0.6), randf_range(-8, 8))
				_cast(skill, from, from + Vector3(randf_range(-9, 9), randf_range(-0.4, 0.4), randf_range(-9, 9)))
				await get_tree().create_timer(1.0).timeout
		await get_tree().create_timer(65.0).timeout
		var now := Census.statics()
		print("ROUND %d counts %s budget %s" % [k, _counts(), VfxBudget.counters()])
		for line in Census.grown(was, now, 1) if k > 0 else []:
			print("GREW r%d %s" % [k, line])
			var at := String(line).split(" ")[0].split(":")
			var held: Variant = load("res://" + at[0]).get(at[1])
			if held is Dictionary:
				var fresh: Array = held.keys().filter(func(q): return not (keys.get(line.split(" ")[0], {}) as Dictionary).has(q))
				print("   new keys %s" % str(fresh).left(300))
		for name in now:
			var at := String(name).split(":")
			var held: Variant = load("res://" + at[0]).get(at[1])
			if held is Dictionary and held.size() < 5000:
				var set := {}
				for q in held:
					set[q] = true
				keys[name] = set
		was = now


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var families: Array = Array(args[0].split(",")) if args.size() > 0 and args[0] != "" else ClassData.CLASSES.keys()
	var repeat := int(args[1]) if args.size() > 1 else 4
	var wait := float(args[2]) if args.size() > 2 else 12.5
	GameSettings.load_settings()
	GameSettings.quality = 2
	field = Node3D.new()
	add_child(field)
	caster = Node3D.new()
	field.add_child(caster)
	var camera := Camera3D.new()
	add_child(camera)
	camera.position = Vector3(13, 17, 17)
	camera.look_at(Vector3(0, 2, 0))
	VfxArt.warm_up()
	VfxKit.warm_shaders(field, Vector3.ZERO)
	Engine.time_scale = 20.0
	await get_tree().create_timer(10.0).timeout
	if args.size() > 3 and args[3] == "storm":
		await _storm(families, repeat)
		families = []
	for family in families:
		var pool: Array = ClassData.pool(StringName(family))
		if OS.get_environment("TOON_SKILL") != "":
			pool = pool.filter(func(k): return String(k.id) in OS.get_environment("TOON_SKILL").split(","))
		var first := _counts()
		for skill in pool:
			for k in 2:
				_cast(skill)
				await get_tree().create_timer(wait).timeout
			var before := _counts()
			for k in repeat:
				_cast(skill)
				await get_tree().create_timer(wait).timeout
				if OS.get_environment("TOON_SKILL") != "":
					print("  %s cast %d: %s" % [skill.id, k, _counts()])
			var after := _counts()
			var budget := VfxBudget.counters()
			if after != before or budget.values() != [0, 0, 0] or field.get_child_count() > 1:
				print("LEFT %s %s: objects %+d resources %+d nodes %+d orphans %+d per %d casts, budget %s, children %d" % [family, skill.id, after[0] - before[0], after[1] - before[1], after[2] - before[2], after[3] - before[3], repeat, budget, field.get_child_count() - 1])
		print("CLASS %s: %d skills, first %s last %s" % [family, pool.size(), first, _counts()])
	print("CAST LEAKS done")
	get_tree().quit()
