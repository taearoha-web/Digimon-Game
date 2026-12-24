extends Node
## The nine-tailed fox (FoxShrineData, FoxRaid) measured.
##   godot --headless --path . res://tests/tools/fox_probe.tscn -- attend [WINDOWS]
## prints for the next WINDOWS windows of the clock how many world players would be there at
## its start and in its middle, their levels, stars and classes.
##   … -- fight PEOPLE [CLASS] [STARS] [SECONDS] [auto|stand|none]
## runs the real fight in the real map with PEOPLE world players (the real attendees of a
## window) and the hero as class_dps_probe builds it (CLASS warrior, ★500), on auto: the
## fox's health and who stands every 15 s, then how long it took, who dealt what, how many
## fell. "none": no hero at all (it stands at the gate). Real time: the hero's and the
## companions' locks run on the wall clock.
##   … -- sample PEOPLE [CLASS] [STARS] [SECONDS] [auto|none]
## the same in about a minute: SECONDS (14) of each phase of the fox, its health lost there
## a second, and from that how long the whole fight lasts.
const Dps := preload("res://tests/tools/class_dps_probe.gd")

var main: Node
var falls := {}
var sampling := false
## kind -> [blows on world players, blows on the hero's side (its summons and pet too), falls of people].
var struck := {}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	ZoneData.ensure()
	match args[0] if args.size() > 0 else "attend":
		"attend":
			attend(int(args[1]) if args.size() > 1 else 16)
			get_tree().quit()
		"fight", "sample":
			sampling = args[0] == "sample"
			await fight(int(args[1]), StringName(args[2]) if args.size() > 2 else &"warrior", int(args[3]) if args.size() > 3 else 500, float(args[4]) if args.size() > 4 else (14.0 if sampling else 1260.0), args[5] if args.size() > 5 else "auto")
			get_tree().quit()


## The map's floor, when its art brings none (the frame's stub): a flat one, to stand on.
static func floor_under(zone: Zone) -> void:
	await zone.get_tree().physics_frame
	var space := zone.hero.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(Vector3(3, 6, 20), Vector3(3, -6, 20), 1)
	if not space.intersect_ray(ray).is_empty():
		return
	print("NO FLOOR in this map: a plain one is laid for the probe")
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	shape.shape = WorldBoundaryShape3D.new()
	body.add_child(shape)
	zone.add_child(body)
	var disc := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = FoxShrineArt.RADIUS
	mesh.bottom_radius = FoxShrineArt.RADIUS
	mesh.height = 0.02
	disc.mesh = mesh
	disc.position.y = -0.012
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("4a4470")
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disc.material_override = mat
	zone.add_child(disc)
	for who in [zone.hero] + zone.get_tree().get_nodes_in_group("companions") + zone.get_tree().get_nodes_in_group("world_players"):
		(who as Node3D).global_position.y = 0.1
		who.set("velocity", Vector3.ZERO)


func attend(windows: int) -> void:
	var t := WorldPlayers.now()
	var sums := {}
	for k in windows:
		var w := FoxShrineData.window_at(t)
		var rows := []
		for moment in [-60.0, 120.0, 600.0]:
			var here := []
			for i in WorldPlayers.size():
				var s := WorldPlayers.state(i, float(w.from) + float(moment))
				if bool(s.online) and String(s.place) == String(FoxShrineData.ID):
					here.append(s)
			rows.append(here)
		var stars := 0.0
		for s in rows[1]:
			stars += float(s.stars)
		var hour := int(fposmod(float(w.from) + float(WorldPlayers.TZ), 86400.0) / 3600.0)
		print("WINDOW %d %02d:00 gathering %d, at +2 min %d, at +10 min %d, mean stars %.0f" % [int(w.window), hour, rows[0].size(), rows[1].size(), rows[2].size(), stars / maxf(1.0, rows[1].size())])
		sums[hour] = int(sums.get(hour, 0)) + rows[1].size()
		t = float(w.until) + 1.0
	print("BY HOUR ", sums)


func fight(people: int, cls: StringName, stars: int, seconds: float, how: String) -> void:
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.show_world_players = true
	# The lightest picture: the fight must keep up with the wall clock (locks run on it).
	GameSettings.quality = 0
	Engine.physics_ticks_per_second = 30
	Engine.max_fps = 30
	WorldPresence.enabled = true
	WorldPresence.fox_crowd = people
	# The next window with that many attendees, three seconds before its hour.
	var t := WorldPlayers.now()
	for k in 40:
		var w := FoxShrineData.window_at(t)
		var n := 0
		for i in WorldPlayers.size():
			var s := WorldPlayers.state(i, float(w.from) + 60.0)
			n += 1 if bool(s.online) and String(s.place) == String(FoxShrineData.ID) else 0
		if n >= people:
			WorldPresence.clock_offset = float(w.from) - 6.0 - WorldPlayers.now()
			break
		t = float(w.until) + 1.0
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	Dps.build(cls, 100, stars)
	Game.profile.loadout = Dps.ascended_bar(cls, "single") if Game.is_ascended() else Dps.best_bar(cls, "single")
	Game.profile.hp = 1 << 30
	await main.go(FoxShrineData.ID, true)
	var zone: Zone = main.zone
	await floor_under(zone)
	await get_tree().create_timer(0.2).timeout
	var hero := zone.hero
	Game.profile.hp = hero.stats.max_hp
	Game.profile.mp = hero.stats.max_mp
	var raid := FoxRaid.of(zone)
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(0, 0.2, 7.5) if how != "none" else zone.entrance()
	while not raid.alive():
		await get_tree().create_timer(0.25).timeout
	var fox := raid.mob
	print("FIGHT %d world players, hero %s ★%d (%s): fox hp %d def %d" % [raid.gang.people().size(), cls, stars, how, fox.max_hp, int(fox.stats.def)])
	if how == "auto":
		hero.set_auto(true)
	raid.struck.connect(func(victim: Node3D, kind: String):
		var row: Array = struck.get(kind, [0, 0, 0])
		row[0 if victim is FieldPlayer else 1] += 1
		if victim.call("is_dead") and (victim is FieldPlayer or victim is Hero):
			row[2] += 1
		struck[kind] = row)
	var from := GameClock.now()
	var wall := Time.get_ticks_msec()
	var said := 0.0
	var down := {}
	var hero_falls := 0
	var was_dead := false
	if sampling:
		await _sample(raid, hero, how, seconds)
		return
	while is_instance_valid(fox) and not fox.is_dead() and GameClock.now() - from < seconds:
		await get_tree().create_timer(0.25).timeout
		if not is_instance_valid(fox):
			break
		var up := 0
		for p in raid.gang.people():
			if p._dead and not bool(down.get(p, false)):
				falls[p.member.name] = int(falls.get(p.member.name, 0)) + 1
			down[p] = p._dead
			up += 0 if p._dead else 1
		if how == "auto":
			if hero.is_dead() and not was_dead:
				hero_falls += 1
			was_dead = hero.is_dead()
			if not hero.is_dead():
				# A player's hands: potions, back into the fight after a fall, out of the warnings.
				if Game.profile.hp < int(hero.stats.max_hp) * 0.4:
					Game.profile.hp = mini(hero.stats.max_hp, Game.profile.hp + int(hero.stats.max_hp * 0.4 * 0.07))
				Game.profile.mp = hero.stats.max_mp
				_hands(hero, raid)
		if GameClock.now() - from >= said:
			print("  t %4d s  hp %5.1f%%  phase %d  up %d/%d  casts %d spirits %d" % [int(GameClock.now() - from), 100.0 * fox.hp / fox.max_hp, fox.phase, up, down.size(), raid._ids, raid.spirits.size()])
			said += 15.0
	var took := GameClock.now() - from
	var left := 100.0 * fox.hp / fox.max_hp if is_instance_valid(fox) and not fox.is_dead() else 0.0
	print("RESULT people %d hero %s: %s after %d s (%.1f min), hp left %.1f%%, hero fell %d, falls %s" % [people, how, "DOWN" if left <= 0.0 else "still up", int(took), took / 60.0, left, hero_falls, str(falls)])
	print("BLOWS (world players, hero's side, falls) %s; wall clock %d s for %d s of game" % [str(struck), (Time.get_ticks_msec() - wall) / 1000, int(took)])
	var rows := raid.ranking()
	for r in rows.slice(0, 24):
		print("  %2d. %-22s %12d  %.1f%%  %.0f/s" % [r.rank, r.name, r.dealt, 100.0 * r.dealt / fox.max_hp if is_instance_valid(fox) else 0.0, float(r.dealt) / maxf(1.0, took)])
	print("PAID ", raid.paid)
	Engine.time_scale = 1.0


## `seconds` of each phase: the fox put at its start, 4 s for everyone to be back at it, then
## what it loses. The blood moon opens the second and the third.
func _sample(raid: FoxRaid, hero: Hero, how: String, seconds: float) -> void:
	var fox := raid.mob
	var steps := [1.0] + FoxMoves.PHASES + [0.0]
	var total := 0.0
	var fallen := [0, 0]
	raid.struck.connect(func(v: Node3D, _k: String): 
		if v.call("is_dead") and (v is FieldPlayer or v is Hero):
			fallen[0 if v is FieldPlayer else 1] += 1)
	var wall := Time.get_ticks_msec()
	var game := GameClock.now()
	for p in 4:
		if p > 0:
			fox.hp = int(fox.max_hp * (float(steps[p]) - 0.002))
			fox._check_phase()
		var lost := 0.0
		var from := GameClock.now() + 4.0
		var before := fox.hp
		while GameClock.now() - from < seconds:
			await get_tree().create_timer(0.25).timeout
			if GameClock.now() < from:
				before = fox.hp
			lost = float(before - fox.hp)
			# Never out of the phase that is measured.
			if float(fox.hp) / fox.max_hp < float(steps[p + 1]) + 0.01:
				fox.hp += int(fox.max_hp * 0.03)
				before += int(fox.max_hp * 0.03)
			if how == "auto" and not hero.is_dead():
				if Game.profile.hp < int(hero.stats.max_hp) * 0.4:
					Game.profile.hp = mini(hero.stats.max_hp, Game.profile.hp + int(hero.stats.max_hp * 0.4 * 0.07))
				Game.profile.mp = hero.stats.max_mp
				_hands(hero, raid)
			elif hero.is_dead() and Game.profile.hp <= 0:
				Game.profile.hp = hero.stats.max_hp
				hero.revive()
				hero.set_auto(how == "auto")
		var rate := lost / (GameClock.now() - from)
		var span := fox.max_hp * (float(steps[p]) - float(steps[p + 1])) / maxf(1.0, rate)
		total += span
		print("  phase %d: %.2f M/s, %.0f s for its %.0f%%" % [p, rate / 1.0e6, span, 100.0 * (float(steps[p]) - float(steps[p + 1]))])
	var took := GameClock.now() - game
	print("SAMPLE people %d hero %s: %.1f min for %d M health; falls %d world players, %d the hero; clocks %.0f s game, %.0f s wall; blows %s" % [raid.gang.people().size(), how, total / 60.0, fox.max_hp / 1000000, fallen[0], fallen[1], took, (Time.get_ticks_msec() - wall) / 1000.0, str(struck)])


## The hero steps out of a warning like a fair player: seen after half a second.
var _to := Vector3.INF
var _seen := -1


func _hands(hero: Hero, raid: FoxRaid) -> void:
	var c := raid.gang._pending()
	if c.is_empty() or float(c.t) < 0.5:
		if c.is_empty() and _to.is_finite():
			_to = Vector3.INF
			hero.set_auto(true)
			hero.move_input = Vector2.ZERO
		return
	if _seen != int(c.id):
		_seen = int(c.id)
		_to = Vector3.INF
		if FoxGang.danger(c, hero.global_position, 0.6):
			for step in [2.0, 4.0, 6.0, 9.0, 12.0, 16.0]:
				for k in 16:
					var p := hero.global_position + Vector3.BACK.rotated(Vector3.UP, TAU * k / 16.0) * float(step)
					if not FoxGang.danger(c, p, 0.8) and Vector2(p.x - raid.mob.global_position.x, p.z - raid.mob.global_position.z).length() > 5.4:
						_to = p
						break
				if _to.is_finite():
					break
	if _to.is_finite():
		# Moved at its own pace: 0.25 s a look.
		var d := _to - hero.global_position
		d.y = 0.0
		var pace := float(hero.stats.speed) * 0.25
		hero.global_position += d.normalized() * minf(pace, d.length())
