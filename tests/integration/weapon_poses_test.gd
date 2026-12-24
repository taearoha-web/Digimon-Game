extends Node3D
## The clips a class plays on a body with its weapon in its hands (WeaponPoses): the same
## clips whether they are made at once or a few a frame ahead of somebody's arrival, or made
## again after nobody wore them for a while; what is worn is never let go of.
##   -- digest   only prints one number for all the clips of every class on every body

var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	var pairs: Array = []
	for gender in 2:
		for body in ChibiBodies.count(gender):
			for cls in ClassData.CLASSES:
				pairs.append([{"gender": gender, "body": body}, StringName(cls)])
	for cls in ClassData.CLASSES:
		pairs.append([{}, StringName(cls)])
	var all := HashingContext.new()
	all.start(HashingContext.HASH_SHA256)
	var sums := {}
	for pair: Array in pairs:
		var hero := _hero(pair)
		sums[pair] = _sum(hero.anim.get_animation_library(""))
		all.update((sums[pair] as String).to_utf8_buffer())
		hero.free()
	print("POSE DIGEST %s (%d)" % [all.finish().hex_encode(), pairs.size()])
	if OS.get_cmdline_user_args().has("digest"):
		get_tree().quit()
		return
	_by_steps(pairs, sums)
	_let_go(pairs, sums)
	print("weapon poses: %d checks, %d failures" % [checks, failures])
	get_tree().quit(mini(failures, 1))


func _hero(pair: Array) -> HeroVisual:
	var hero := HeroVisual.new()
	add_child(hero)
	hero.setup(pair[1], "", true, {}, pair[0])
	return hero


## Everything an AnimationPlayer reads of a library, as one number.
func _sum(library: AnimationLibrary) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	for clip in library.get_animation_list():
		var a := library.get_animation(clip)
		var said := "%s %s %s %s" % [clip, a.length, a.loop_mode, a.step]
		for t in a.get_track_count():
			# (var_to_bytes gives different bytes for the same track from one call to the next)
			var keys: Array = [a.track_get_type(t), a.track_get_interpolation_type(t), a.track_get_interpolation_loop_wrap(t), a.track_is_enabled(t)]
			for k in a.track_get_key_count(t):
				keys.append_array([a.track_get_key_time(t, k), a.track_get_key_transition(t, k), a.track_get_key_value(t, k)])
			said += "|%s %d %d" % [a.track_get_path(t), a.track_get_key_count(t), hash(keys)]
		ctx.update(said.to_utf8_buffer())
	return ctx.finish().hex_encode()


## As the crowd does it (WorldPresence._spawn_arrivals): the steps, then the hero.
func _by_steps(pairs: Array, sums: Dictionary) -> void:
	for pair: Array in pairs:
		var look: Dictionary = pair[0]
		if look.is_empty():
			continue
		var key: String = ChibiBodies.path(look) + ":" + String(pair[1])
		WeaponPoses._libraries.erase(key)
		var held: Array = []
		var longest := 0
		for step in WeaponPoses.ahead(pair[1], ChibiBodies.path(look), ChibiBodies.clips(int(look.gender))):
			var before: int = WeaponPoses._merging.library.get_animation_list().size() if WeaponPoses._merging != null else 0
			held.append(step.call())
			if WeaponPoses._merging != null:
				longest = maxi(longest, WeaponPoses._merging.library.get_animation_list().size() - before)
		check(WeaponPoses._libraries.has(key), "the steps make all of %s" % key)
		check(WeaponPoses._merging == null, "nothing is left half made")
		var made: AnimationLibrary = WeaponPoses._libraries.get(key)
		var hero := _hero(pair)
		check(hero.anim.get_animation_library("") == made, "the hero plays what the steps made")
		check(_sum(made) == sums[pair], "%s: the same clips by steps" % key)
		hero.free()
	check(WeaponPoses.ahead(&"mage", ChibiBodies.path({}), ChibiBodies.clips(0)).is_empty(), "nothing to do for a pair that is there")
	# Whoever comes in between finishes what the steps began.
	var first: Array = pairs[0]
	var path := ChibiBodies.path(first[0])
	WeaponPoses._libraries.erase(path + ":" + String(first[1]))
	var steps := WeaponPoses.ahead(first[1], path, ChibiBodies.clips(0))
	for i in 3:
		steps[i].call()
	var hero := _hero(first)
	check(_sum(hero.anim.get_animation_library("")) == sums[first], "a library begun by steps and finished at once is the same")
	for i in range(3, steps.size()):
		steps[i].call()
	check(WeaponPoses._merging == null and hero.anim.get_animation_library("") == WeaponPoses._libraries[path + ":" + String(first[1])], "the steps left over change nothing")
	hero.free()


## Housekeeping: what nobody wears goes after a while, what somebody wears stays.
func _let_go(pairs: Array, sums: Dictionary) -> void:
	var worn := _hero(pairs[3])
	var key: String = ChibiBodies.path(pairs[3][0]) + ":" + String(pairs[3][1])
	var had := WeaponPoses._libraries.size()
	check(had == pairs.size(), "a library for every pair (%d of %d)" % [had, pairs.size()])
	var before := OS.get_static_memory_usage()
	_sweep()
	check(WeaponPoses._libraries.size() == had, "nothing goes at the first sweep that finds it idle")
	_sweep()
	check(WeaponPoses._libraries.keys() == [key], "only the worn one stays (%s)" % [WeaponPoses._libraries.keys()])
	print("weapon poses: %.1f MB for %d pairs, let go of" % [(before - OS.get_static_memory_usage()) / 1048576.0, had])
	check(worn.anim.has_animation("Idle") and _sum(worn.anim.get_animation_library("")) == sums[pairs[3]], "and plays on")
	var back := _hero(pairs[5])
	check(_sum(back.anim.get_animation_library("")) == sums[pairs[5]], "one made again is the same")
	back.free()
	worn.free()


func _sweep() -> void:
	Housekeeping._play += Housekeeping.EVERY
	var job := Housekeeping._list().filter(func(j: Housekeeping.Job) -> bool: return j.what == "weapon poses")[0] as Housekeeping.Job
	while not job.step():
		pass
	Housekeeping._idle = Housekeeping._idle_now
