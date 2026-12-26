extends Node3D
## Every boss acts its own way (BossActs, monsters/acts/<look>.gd): the boss of every map,
## the rare dragon, the raid's, the tomb's, the ascension trial's and the story's two.
## - its file: every pose moves bones it has, every act is made of poses it has and ends at
##   rest, it has a wake, plain blows, fidgets, a fall and the three wind-ups of scripted casts
## - its kit: three moves at least, no title and no last resort shared with another boss;
##   its own moves are telegraphed as the others are (3-12 circles, 0.9 s of warning, a hit in
##   the slam's range, a safe spot within 5 m)
## - on the field: each move is acted out (the body leaves rest and comes back), draws its
##   own art on every circle, stays cheap and leaves nothing behind; the roar holds the boss
##   for a moment; it falls and goes
##   godot --headless --path . res://tests/integration/boss_acts_test.tscn
## LOOKS=yeti_king,toad_king in the environment: only those.
const BOSSES := {
	&"mush_king": &"mush_king", &"fire_dragon": &"fire_dragon", &"sand_dragon": &"sand_dragon", &"yeti_king": &"yeti_king",
	&"magma_dragon": &"magma_dragon", &"bone_lord": &"bone_lord", &"toad_king": &"toad_king", &"storm_dragon": &"storm_dragon",
	&"gold_dragon": &"gold_dragon", &"abyss_dragon": &"abyss_dragon", &"void_emperor": &"void_emperor",
	&"dawn_ancient_stag": &"dawn_ancient_stag", &"crystal_horn_king": &"crystal_horn_king", &"sky_celestial_king": &"sky_celestial_king",
	&"eclipse_sovereign": &"eclipse_sovereign", &"lotus_seraph": &"lotus_seraph", &"tidal_tyrant": &"tidal_tyrant",
	&"dragon_god": &"dragon_god", &"heaven_monkey_king": &"heaven_monkey_king", &"judge_king": &"judge_king",
	&"prism_dragon": &"prism_dragon", &"trial_guardian": &"trial_guardian", &"shadow_seraph": &"shadow_seraph", &"shadow_queen": &"shadow_queen",
	&"raid_king": &"void_emperor", &"dungeon_dragon": &"abyss_dragon",
}
const CHANNELS := ["up", "fwd", "side", "pitch", "yaw", "roll", "turns", "squash", "grow", "eyes", "shake", "sway", "flap", "spin"]
## The moves of the bosses that keep their own script (RaidBoss, DragonBoss): cast by it,
## acted out and dressed by the file.
const SCRIPTED := {&"raid_king": ["raid_buster", "raid_rain", "raid_nova"], &"dungeon_dragon": ["tomb_cone", "tomb_spread"]}
## What a move may add to the screen at its busiest (nodes: circles, cast, art).
const MOST_NODES := 130

var checks := 0
var failures := 0
var _titles := {}


class Victim:
	extends Node3D
	var hits := 0
	func is_dead() -> bool: return false
	func take_damage(_amount: float, _source: Node) -> void: hits += 1
	func apply_slow(_s: float) -> void: pass
	func apply_freeze(_s: float) -> void: pass


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	GameSettings.quality = 1
	Engine.time_scale = 4.0
	ZoneData.ensure()
	var only := OS.get_environment("LOOKS")
	var looks: Array = []
	for look: StringName in BOSSES:
		if only == "" or String(look) in only.split(","):
			looks.append(look)
	if only == "":
		for zone_id: StringName in ZoneData.ZONES:
			var boss := StringName(ZoneData.ZONES[zone_id].get("boss", {}).get("monster", &""))
			if boss != &"" and MonsterData.MONSTERS.has(boss) and boss != &"nine_tail_fox":
				check(BOSSES.has(boss), "the boss of %s is in this test (%s)" % [zone_id, boss])
	var victim := Victim.new()
	add_child(victim)
	victim.position = Vector3(5, 0, 0)
	for look: StringName in looks:
		var acts := BossActs.of(String(look))
		check(acts != null, "%s has its own acts" % look)
		if acts == null:
			continue
		var mob: Mob = await _make(look, victim)
		_file(String(look), acts, mob)
		await _field(String(look), acts, mob, victim)
	Game.has_profile = false
	print("BOSS ACTS: ", checks, " checks, ", failures, " failures")
	get_tree().quit(failures)


func _make(look: StringName, victim: Victim) -> Mob:
	var mob := Mob.new()
	mob.setup(BOSSES[look], 60, Vector3.ZERO, victim)
	mob.is_boss = true
	if look == &"raid_king":
		mob.template = RaidData.boss_template(mob.template)
	elif look == &"dungeon_dragon":
		mob.template = DungeonData.boss_template(mob.template)
	add_child(mob)
	mob.set_physics_process(false)
	mob._victim = victim
	mob.hostile = true
	await get_tree().create_timer(0.5).timeout
	mob.visual.scale = Vector3.ONE
	return mob


func _steps(tag: String, steps: Array, names: Dictionary, ends_at_rest: bool) -> void:
	check(not steps.is_empty(), tag + ": has steps")
	for s: Array in steps:
		check(s.size() >= 2 and float(s[1]) > 0.0, "%s: %s takes time" % [tag, s[0]])
		if s[0] is String:
			check(s[0] == "rest" or names.has(s[0]), "%s: the pose %s is there" % [tag, s[0]])
	if ends_at_rest and not steps.is_empty():
		check(steps.back()[0] is String and steps.back()[0] == "rest", tag + ": ends at rest")


## The file by itself: poses, acts, kit, circles.
func _file(look: String, acts: BossActs, mob: Mob) -> void:
	var v := mob.visual as ToonMonsterVisual
	var names := acts.poses()
	for name_: String in names:
		check(name_ != "rest" and not (names[name_] as Dictionary).is_empty(), "%s: pose %s says something" % [look, name_])
		for key: String in names[name_]:
			var value: Variant = names[name_][key]
			var tag := "%s: pose %s, %s" % [look, name_, key]
			if value is Vector3:
				var bone := key.get_slice(":", 1) if key.contains(":") else key
				if BossActs.PAIRS.has(key):
					bone = String(BossActs.PAIRS[key]) + "_l"
				if key == "tails" or key == "segs":
					check(v._bone.keys().any(func(b: String) -> bool: return b.begins_with("tail" if key == "tails" else "seg")), tag + ": it has them")
				else:
					check(v.has_bone(bone), tag + ": the body has this bone")
				check(not key.contains(":") or key.begins_with("s:") or key.begins_with("p:"), tag + ": a scale or a shift")
			else:
				check((value is float or value is int) and key in CHANNELS, tag + ": a channel of the body")
	var all := acts.acts()
	var kit := acts.kit(mob.template)
	var script_moves: Array = SCRIPTED.get(StringName(look), [])
	check(kit.is_empty() if not script_moves.is_empty() else kit.size() >= 3, "%s: three moves of its own, none beside a script's (%s)" % [look, kit])
	for move: String in kit + script_moves:
		check(all.has(move), "%s: acts out %s" % [look, move])
	for key in ["rear", "crouch", "raise"]:
		check(all.has(key), "%s: a wind-up for scripted casts (%s)" % [look, key])
	for key: String in all:
		var list: Array = all[key] if all[key] is Array else [all[key]]
		for act: Dictionary in list:
			var tag := "%s %s" % [look, key]
			if key in ["roar", "fidget", "die"]:
				check(act.has("play"), tag + ": plays through")
				_steps(tag, act.get("play", []), names, key != "die")
			else:
				check(act.has("windup") and act.has("release"), tag + ": winds up and lets go")
				_steps(tag, act.get("windup", []), names, false)
				_steps(tag, act.get("release", []), names, true)
	check(all.get("attack") is Array and (all.attack as Array).size() >= 2, "%s: two plain blows, taken in turn" % look)
	check(all.has("roar") and all.has("fidget") and all.has("die"), "%s: it wakes, waits and falls its own way" % look)
	if all.has("roar"):
		var secs := 0.0
		for s: Array in all.roar.play:
			secs += float(s[1])
		check(secs >= 0.8 and secs <= 2.0, "%s: the roar is a moment, not a break (%.1f s)" % [look, secs])
	for move: String in acts.moves():
		var info: Dictionary = acts.moves()[move]
		check(move.begins_with(look + ":") and BossAttack.STYLE_COLORS.has(String(info.get("style", ""))) and info.has("slow"), "%s: well declared" % move)
		check(move in kit, "%s: used in its kit" % move)
		var title := String(info.get("th", ""))
		check(title.length() >= 4 and not _titles.has(title), "%s: a name of its own (%s)" % [move, title])
		_titles[title] = move
		for shared: String in BossAttack.MOVES:
			check(String(BossAttack.MOVES[shared].th) != title, "%s: not named like %s" % [move, shared])
		_circles(acts, move)


## The rules every telegraphed move keeps (boss_attack_test).
func _circles(acts: BossActs, move: String) -> void:
	var rng := RandomNumberGenerator.new()
	for seed_ in 6:
		rng.seed = 7 + seed_
		for far: float in [3.0, 7.0]:
			var hero := Vector3.RIGHT * far
			var shots := acts.plan(move, Vector3.ZERO, Vector3.RIGHT, hero, Vector3.RIGHT * 4.0, rng)
			var tag := "%s at %.0f m" % [move, far]
			check(shots.size() >= 3 and shots.size() <= 12, "%s: 3..12 circles (%d)" % [tag, shots.size()])
			var first := 99.0
			var last := 0.0
			var worst := 0.0
			for shot in shots:
				first = minf(first, float(shot.at))
				last = maxf(last, float(shot.at))
				worst = maxf(worst, float(shot.dmg))
			check(first >= 0.9 and last <= 4.0, "%s: 0.9 s of warning, over in 4 (%.2f, %.2f)" % [tag, first, last])
			check(worst >= 1.0 and worst <= 1.6, "%s: a hit in the slam's range (%.2f)" % [tag, worst])
			check(_safe(shots, hero), tag + ": a safe spot within 5 m of the hero")


func _safe(shots: Array[Dictionary], from: Vector3) -> bool:
	for ix in range(-10, 11):
		for iz in range(-10, 11):
			var p := from + Vector3(ix, 0, iz) * 0.5
			if (p - from).length() > 5.0:
				continue
			var covered := false
			for shot in shots:
				if (p - shot.pos).length() <= float(shot.r) + 0.4:
					covered = true
					break
			if not covered:
				return true
	return false


func _wait(cond: Callable, limit: float) -> bool:
	var t := 0.0
	while not cond.call() and t < limit:
		await get_tree().process_frame
		t += get_process_delta_time()
	return cond.call()


## The acts on the field.
func _field(look: String, acts: BossActs, mob: Mob, victim: Victim) -> void:
	var v := mob.visual as ToonMonsterVisual
	var before := get_child_count()
	for move in acts.kit(mob.template):
		mob._winding = false
		var nodes := get_tree().get_node_count()
		BossAttack.start(mob, move)
		var attack := mob.get_children().filter(func(n: Node) -> bool: return n is BossAttack).back() as BossAttack
		check(attack != null and v.casting and v.act_key == "cast", "%s %s: cast by its own act" % [look, move])
		if attack == null:
			continue
		var most := [0, 0.0]
		var over := func() -> bool:
			most[0] = maxi(most[0], get_tree().get_node_count() - nodes)
			most[1] = maxf(most[1], v.act_amount())
			return not is_instance_valid(attack) and v.act_key == "" and get_child_count() <= before
		var done: bool = await _wait(over, 12.0)
		check(most[1] > 0.6, "%s %s: the body really moves (%.2f)" % [look, move, most[1]])
		check(done, "%s %s: over, at rest, nothing left behind (%d left, act %s)" % [look, move, get_child_count() - before, v.act_key])
		check(most[0] <= MOST_NODES, "%s %s: cheap enough (%d nodes)" % [look, move, most[0]])
		var shot := {"pos": Vector3(4, 0, 0), "r": 2.0, "at": 1.2, "dmg": 1.0, "wave": 0}
		check(acts.strike(self, move, shot, 0, mob), "%s %s: strikes with its own art" % [look, move])
		await _wait(func() -> bool: return get_child_count() <= before, 6.0)
	for key: String in SCRIPTED.get(StringName(look), []):
		var cast := BossCast.begin(mob, null, key, 1.5)
		check(v.act_key == "cast", "%s %s: cast by its own act" % [look, key])
		await get_tree().create_timer(1.4).timeout
		check(v.act_amount() > 0.6, "%s %s: the body really moves (%.2f)" % [look, key, v.act_amount()])
		BossCast.release_on(mob)
		check(await _wait(func() -> bool: return not is_instance_valid(cast) and v.act_key == "" and get_child_count() <= before, 9.0), "%s %s: over, nothing left behind" % [look, key])
	# The plain blow, drawn back and let go.
	for i in 2:
		check(v.swing_windup(Mob.WINDUP) and v.act_key == "attack", "%s: draws back for a plain blow" % look)
		await get_tree().create_timer(Mob.WINDUP * 0.9).timeout
		check(v.act_amount() > 0.3, "%s: drawn back (%.2f)" % [look, v.act_amount()])
		v.busy_until = 0
		v.action("attack", 450)
		acts.blow(mob, victim.global_position)
		check(v.act_key == "blow", "%s: lets go" % look)
		check(await _wait(func() -> bool: return v.act_key == "" and get_child_count() <= before, 5.0), "%s: back at rest after the blow (%d left)" % [look, get_child_count() - before])
	for phase in 3:
		mob.phase = phase
		mob._winding = false
		mob._roar()
		check(v.act_key == "roar" and mob._roaring > 0.5, "%s: roars in phase %d and stands still" % [look, phase])
		check(await _wait(func() -> bool: return v.act_key == "" and get_child_count() <= before, 6.0), "%s: the roar passes (%d left)" % [look, get_child_count() - before])
	for key: String in BossProps._meshes:
		check(BossActs.of(key.get_slice("_", 0)) != null or BOSSES.keys().any(func(l: StringName) -> bool: return key.begins_with(String(l) + "_")), "prop %s is named after its boss" % key)
	mob.phase = 0
	mob._die()
	check(v.act_key == "die", "%s: falls its own way" % look)
	check(await _wait(func() -> bool: return not is_instance_valid(mob), 9.0), "%s: gone after it" % look)
	await _wait(func() -> bool: return get_child_count() < before, 6.0)
