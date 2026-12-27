extends Node
## เขาวงกตหนึ่งในใต้หล้า, the owner's two rules for its AI players (MazeFighter):
## - one that sees a foe (the hero, a real player, another AI) in its sight goes for it at
##   once and fights, whoever is stronger (a much stronger hero is no reason to walk past),
##   unless the foe is protected (shrine, spawn or leaving guard); a foe behind the walls
##   far round the maze's ways is not "seen";
## - hits are real: the same attack-against-defence numbers as the guild war (no per-hit or
##   burst cap shrinking blows to 1), AI -> hero, hero -> AI and AI -> AI, and the number
##   shown is what was taken;
## and it measures how long fights last (equal fighters; a Lv.100 ★500 hero against a
## Lv.100 ★150 world player).
##   godot --headless --path . res://tests/integration/maze_engage_test.tscn
var failures := 0
var checks := 0
var main: Node
var m: MazeMatch
var hero: Hero
const T_OFFSET := 2.5 * 86400.0 + 8.0 * 3600.0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)
	else:
		print("ok: ", message)


func _ready() -> void:
	Announcer.ticking = false
	WorldPlayers.persist = false
	MazeWar.reset()
	MazeWar.ai_mode = 1
	WorldPresence.clock_offset = float(MazeWar.OPEN_UNIX) + T_OFFSET - WorldPlayers.now()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().process_frame
	Game.delete_save()
	_make_hero()
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	await main.go(MazeWar.ID, true)
	var zone: Zone = main.zone
	check(zone != null and zone.maze_match != null, "the maze is built with its match")
	if zone == null or zone.maze_match == null:
		get_tree().quit(1)
		return
	m = zone.maze_match
	hero = zone.hero
	# Only the fighters this test puts in: no roster coming and going.
	MazeWar.ai_mode = 0
	m._free_all()
	await get_tree().physics_frame
	print("hero: power %.0f, stats %s" % [GuildWarData.hero_power(), _brief(hero.stats)])
	await _engage()
	await _damage()
	await _ttk_equal()
	await _ttk_hero()
	MazeWar.ai_mode = -1
	MazeWar.reset()
	WorldPresence.clock_offset = 0.0
	print("MAZE ENGAGE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


## A Lv.100 ★500 warrior: the ★500 set, every stat point and star point spent.
func _make_hero() -> void:
	Game.new_profile(&"warrior", "MazeQA", FaceKit.default_look())
	Game.profile.level = 100
	Game.paragon().level = 500
	Game.profile.adv = JobData.adv_for(100, 500)
	for slot in ItemData.SLOTS:
		Game.profile.equip[slot] = StarProgression.item(&"warrior", 200, slot, Game.rng)
	for slot in Star500Gear.SLOTS:
		Game.profile.equip[slot] = Star500Gear.item("warrior", slot)
	Game.profile.attrs = StatBuild.ai_attrs(StatBuild.points_for(100, 500), "warrior", int(Game.profile.adv), Game.profile.equip, "สมดุล", 100)
	Game.paragon().merge(StarTree.auto_all(500, "สมดุล", "warrior"), true)
	# Every book read and its skills as used as a world player's at Lv.100 ★500.
	var books := {}
	for skill in ClassData.pool(&"warrior"):
		if SkillBook.is_book(skill):
			books[String(skill.id)] = 1
	Game.profile["books"] = books
	Game.profile["skills"] = WorldPlayers.skill_ranks(&"warrior", 100, 500, false)
	Game.fill_loadout()
	Game.profile.hp = Game.stats_now().max_hp
	Game.profile.mp = Game.stats_now().max_mp


func _brief(s: Dictionary) -> String:
	return "atk %d def %d hp %d crit %.2f dodge %.2f" % [int(s.atk), int(s.def), int(s.max_hp), float(s.crit), float(s.get("dodge", 0.0))]


## World players by stars (Lv.100 ones), closest first to `stars`.
func _by_stars(stars: int, t: float) -> Array:
	var out: Array = []
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if int(s.level) < 100:
			continue
		out.append([absi(int(s.stars) - stars), i, int(s.stars)])
	out.sort()
	return out


func _spawn(i: int, at: Vector3) -> MazeFighter:
	var f := m.spawn_world_player(i, MazeWar.now())
	f.global_position = at + Vector3(0, 0.3, 0)
	f._guard_until = 0
	f._leave_until = 0
	return f


func _clear() -> void:
	m._free_all()
	BurstGuard.clear()
	await get_tree().physics_frame
	await get_tree().physics_frame


## Two cells side by side, open between them, neither a shrine nor near one, nor a plaza.
func _open_pair(skip := 0) -> Array:
	var found := 0
	for c in MazeLayout.cell_count():
		if MazeLayout.is_safe_cell(c) or MazeLayout.plaza_of[c] >= 0:
			continue
		var near_safe := false
		for k in MazeLayout.safe_count():
			if MazeLayout.center(c).distance_to(MazeLayout.safe_center(k)) < MazeLayout.CELL * 2.5:
				near_safe = true
		if near_safe:
			continue
		for nb in MazeLayout.exits(c):
			if MazeLayout.is_safe_cell(nb) or MazeLayout.plaza_of[nb] >= 0:
				continue
			if found == skip:
				return [c, nb]
			found += 1
	return []


## A straight corridor of three cells (a, b, c in a line, open), none special.
func _straight_three() -> Array:
	for a in MazeLayout.cell_count():
		if MazeLayout.is_safe_cell(a) or MazeLayout.plaza_of[a] >= 0:
			continue
		var pa := MazeLayout.cell_xy(a)
		for b in MazeLayout.exits(a):
			var pb := MazeLayout.cell_xy(b)
			var d := pb - pa
			var cxy := pb + d
			if cxy.x < 0 or cxy.y < 0 or cxy.x >= MazeLayout.CELLS or cxy.y >= MazeLayout.CELLS:
				continue
			var c := cxy.y * MazeLayout.CELLS + cxy.x
			if not MazeLayout.is_open(b, c):
				continue
			var bad := false
			for x in [b, c]:
				if MazeLayout.is_safe_cell(x) or MazeLayout.plaza_of[x] >= 0:
					bad = true
			for k in MazeLayout.safe_count():
				for x in [a, b, c]:
					if MazeLayout.center(x).distance_to(MazeLayout.safe_center(k)) < MazeLayout.CELL * 2.0:
						bad = true
			if not bad:
				return [a, b, c]
	return []


func _place_hero(at: Vector3) -> void:
	if hero.is_dead():
		m._respawn_hero()
	hero.global_position = at + Vector3(0, 0.3, 0)
	hero.velocity = Vector3.ZERO
	hero.set_auto(false)
	hero.set_target(null)
	m._guard_until = 0
	m._leave_until = 0
	m.shrine = -1
	m.shrine_time = 0.0
	hero._invulnerable_until = 0
	m._update_hero_shrine(0.0)
	Game.profile.hp = int(hero.stats.max_hp)
	Game.profile.mp = float(hero.stats.max_mp)
	BurstGuard.forget(hero.get_instance_id())


## Game seconds until cond() holds (physics frames; limit in game seconds), -1 never.
func _until(cond: Callable, limit: float) -> float:
	var secs := 0.0
	while true:
		await get_tree().physics_frame
		# The step's game time (Engine.time_scale speeds the run, not the game's clock).
		secs += get_physics_process_delta_time()
		if cond.call():
			return secs
		if secs > limit:
			return -1.0
	return -1.0


# --- 1. It goes for a foe it sees ----------------------------------------------------------

func _engage() -> void:
	print("== _engage()")
	var t := MazeWar.now()
	var weak: Array = _by_stars(150, t)
	var pair := _open_pair()
	check(not pair.is_empty(), "a corridor to test in")
	if pair.is_empty():
		return
	# A ★150 world player one cell from a ★500 hero standing still (it sees the hero).
	var wi := int(weak[0][1])
	print("AI ★%d (world %d)" % [int(weak[0][2]), wi])
	_place_hero(MazeLayout.center(pair[0]))
	var f := _spawn(wi, MazeLayout.center(pair[1]))
	print("AI power %.0f vs hero %.0f, stats %s" % [f.power, GuildWarData.hero_power(), _brief(f.rstats)])
	var hp0 := int(Game.profile.hp)
	Engine.time_scale = 2.0
	var picked := await _until(func(): return f._victim == hero, 6.0)
	var struck := await _until(func(): return int(Game.profile.hp) < hp0, 12.0)
	Engine.time_scale = 1.0
	print("engage: picked the hero after %.2f s, first blow landed %.2f s later" % [picked, struck])
	check(picked >= 0.0 and picked <= 2.0, "a weaker AI that sees a much stronger hero goes for it at once (%.2f s)" % picked)
	check(struck >= 0.0 and picked + struck <= 6.0, "and its blows land on the hero within seconds (%.2f s)" % (picked + struck))
	await _clear()
	# Two cells down a straight corridor (24 m): in sight, it comes.
	var line := _straight_three()
	check(not line.is_empty(), "a straight corridor of three cells")
	if not line.is_empty():
		_place_hero(MazeLayout.center(line[0]))
		f = _spawn(wi, MazeLayout.center(line[2]))
		var far_pick := await _until(func(): return f._victim == hero, 6.0)
		print("engage down a corridor (%.0f m): %.2f s" % [MazeLayout.center(line[0]).distance_to(MazeLayout.center(line[2])), far_pick])
		check(far_pick >= 0.0 and far_pick <= 2.0, "one two cells down a straight corridor sees the hero and comes (%.2f s)" % far_pick)
		await _clear()
	# Behind a wall, a long way round: not seen.
	var hidden := _walled_pair()
	if not hidden.is_empty():
		_place_hero(MazeLayout.center(hidden[0]))
		f = _spawn(wi, MazeLayout.center(hidden[1]))
		await _until(func(): return false, 1.5)
		check(f._victim != hero, "one behind the walls, far round the maze's ways, does not see the hero")
		await _clear()
	# The hero in a shrine: it is left alone (protected), and goes for it once out.
	_place_hero(MazeLayout.safe_center(0) + Vector3(0.5, 0, 0.5))
	var by_shrine := MazeLayout.safe_center(0) + Vector3(MazeLayout.SAFE_RADIUS + 2.5, 0, 0)
	if MazeLayout.in_wall(by_shrine, 0.5):
		by_shrine = MazeLayout.safe_center(0) + Vector3(0, 0, MazeLayout.SAFE_RADIUS + 2.5)
	f = _spawn(wi, by_shrine)
	m._update_hero_shrine(0.1)
	var shp := int(Game.profile.hp)
	await _until(func(): return false, 1.5)
	check(m.hero_sheltered() and int(Game.profile.hp) == shp, "a hero in a shrine takes nothing (protected)")
	await _clear()
	# Another AI it sees: it fights it too (the stronger one as well).
	var strong: Array = _by_stars(300, t)
	_place_hero(MazeLayout.safe_center(1) + Vector3(0.3, 0, 0.3))
	var a := _spawn(wi, MazeLayout.center(pair[0]))
	var b := _spawn(int(strong[0][1]), MazeLayout.center(pair[1]))
	var ab := await _until(func(): return a._victim == b and b._victim == a, 6.0)
	check(ab >= 0.0 and ab <= 2.5, "two AIs that see each other (★%d, ★%d) both go for the other (%.2f s)" % [int(weak[0][2]), int(strong[0][2]), ab])
	await _clear()


## Two cells next to each other with a wall between and a long way round.
func _walled_pair() -> Array:
	for c in MazeLayout.cell_count():
		if MazeLayout.is_safe_cell(c) or MazeLayout.plaza_of[c] >= 0:
			continue
		var xy := MazeLayout.cell_xy(c)
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			var o: Vector2i = xy + d
			if o.x >= MazeLayout.CELLS or o.y >= MazeLayout.CELLS:
				continue
			var nb := o.y * MazeLayout.CELLS + o.x
			if MazeLayout.is_safe_cell(nb) or MazeLayout.plaza_of[nb] >= 0 or MazeLayout.is_open(c, nb):
				continue
			if MazeLayout.steps(c, nb) >= 8:
				return [c, nb]
	return []


# --- 2. Real damage ----------------------------------------------------------------------

func _damage() -> void:
	print("== _damage()")
	var t := MazeWar.now()
	var pair := _open_pair()
	var wi := int(_by_stars(150, t)[0][1])
	_place_hero(MazeLayout.center(pair[0]))
	hero.stats["dodge"] = 0.0
	var f := _spawn(wi, MazeLayout.center(pair[0]) + Vector3(1.5, 0, 0))
	f._dodge = 0.0
	f.process_mode = Node.PROCESS_MODE_DISABLED
	# AI -> hero: ten basic blows in a row (inside a burst window): each the formula's.
	var crit_mult := HeroStats.CRIT_DAMAGE
	# (What the hero's own guard - gear, star tree - takes off comes on top of its defence.)
	var base := BuffBook.absorb([], HeroStats.mitigate(float(f.rstats.atk) * f.war_scale, hero.effective_def()), float(hero.stats.get("guard", 0.0)))
	var hits: Array[int] = []
	for n in 10:
		var before := int(Game.profile.hp)
		f._hit(hero, 1.0, Color.WHITE)
		hits.append(before - int(Game.profile.hp))
	var ok := true
	for h in hits:
		if h <= 1 or float(h) < base * 0.8 or float(h) > base * 1.1 * crit_mult * 1.3:
			ok = false
	print("AI -> hero: %s (formula %.0f, hero max %d)" % [str(hits), base, int(hero.stats.max_hp)])
	check(ok, "AI -> hero: ten blows in a row each take the real attack-vs-defence amount, none shrunk to 1 (%s, formula ~%.0f)" % [str(hits), base])
	# Hero -> AI: the hero's basic blows (what the AI's number shows is what it lost).
	Game.profile.hp = int(hero.stats.max_hp)
	f.hp = f.max_hp
	var raw_in := HeroStats.mitigate(float(hero.stats.atk), float(f.stats.def)) * f.war_scale
	var taken: Array[int] = []
	for n in 10:
		var before := f.hp
		hero._deal(f, 1.0, Color.WHITE, &"", false)
		if f.is_dead():
			break  # (The felling blow takes only the life that was left.)
		taken.append(before - f.hp)
	ok = not taken.is_empty()
	for h in taken:
		if h <= 1 or float(h) < raw_in * 0.85 * 0.5:
			ok = false
	print("hero -> AI: %s (formula %.0f, AI max %d)" % [str(taken), raw_in, f.max_hp])
	check(ok, "hero -> AI: every blow the real amount, none shrunk to 1 (%s, formula ~%.0f)" % [str(taken), raw_in])
	# AI -> AI.
	var g := _spawn(int(_by_stars(150, t)[1][1]), MazeLayout.center(pair[0]) + Vector3(-1.5, 0, 0))
	g._dodge = 0.0
	g.process_mode = Node.PROCESS_MODE_DISABLED
	var ai_base := HeroStats.mitigate(float(f.rstats.atk) * f.war_scale, float(g.stats.def))
	var ai_hits: Array[int] = []
	for n in 10:
		var before := g.hp
		f._hit(g, 1.0, Color.WHITE)
		ai_hits.append(before - g.hp)
		if g.is_dead():
			break
	ok = true
	for h in ai_hits:
		if h <= 1 or float(h) < ai_base * 0.85:
			ok = false
	print("AI -> AI: %s (formula %.0f, max %d)" % [str(ai_hits), ai_base, g.max_hp])
	check(ok, "AI -> AI: every blow the real amount (%s, formula ~%.0f)" % [str(ai_hits), ai_base])
	await _clear()


# --- 3. How long a fight lasts -----------------------------------------------------------

func _ttk_equal() -> void:
	print("== _ttk_equal()")
	var t := MazeWar.now()
	# Two world players of about the same power (★~200).
	var pool: Array = _by_stars(200, t).slice(0, 40)
	var by_power: Array = []
	for e in pool:
		by_power.append([GuildWarData.power_of(HeroStats.compute(WorldPlayers.fighter(int(e[1]), t).profile)), int(e[1]), int(e[2])])
	by_power.sort()
	var best := 0
	for k in range(1, by_power.size() - 1):
		if absf(by_power[k + 1][0] - by_power[k][0]) < absf(by_power[best + 1][0] - by_power[best][0]):
			best = k
	var times: Array = []
	_place_hero(MazeLayout.safe_center(2) + Vector3(0.3, 0, 0.3))
	for r in 3:
		var pair := _open_pair(r * 7)
		var a := _spawn(int(by_power[best][1]), MazeLayout.center(pair[0]))
		var b := _spawn(int(by_power[best + 1][1]), MazeLayout.center(pair[1]))
		# The fall itself: neither runs for a shrine to heal (a hurt one would, as a person
		# does; that is no part of how long a blow-for-blow fight takes).
		a.flee_below = 0.0
		b.flee_below = 0.0
		if r == 0:
			print("equal pair: ★%d power %.0f %s | ★%d power %.0f %s" % [by_power[best][2], a.power, _brief(a.rstats), by_power[best + 1][2], b.power, _brief(b.rstats)])
		Engine.time_scale = 4.0
		var secs := await _until(func(): return a.is_dead() or b.is_dead(), 180.0)
		Engine.time_scale = 1.0
		print("equal pair round %d: a fall after %.1f s (dealt %d / %d)" % [r, secs, a.dealt, b.dealt])
		times.append(secs)
		await _clear()
	var ok := true
	for s in times:
		if s < 0.0:
			ok = false
	times.sort()
	check(ok and float(times[1]) >= 4.0 and float(times[1]) <= 90.0, "between equals a fall takes seconds to tens of seconds, not one blow nor forever (%s s)" % str(times))


func _ttk_hero() -> void:
	print("== _ttk_hero()")
	var t := MazeWar.now()
	var wi := int(_by_stars(150, t)[0][1])
	var pair := _open_pair(3)
	# The hero (auto on, the AI its target) against the ★150: how long the AI lasts.
	var wins := 0
	var times: Array = []
	for r in 3:
		_place_hero(MazeLayout.center(pair[0]))
		var f := _spawn(wi, MazeLayout.center(pair[1]))
		f.flee_below = 0.0
		hero.set_target(f)
		hero.set_auto(true)
		var hp0 := int(Game.profile.hp)
		Engine.time_scale = 4.0
		var secs := await _until(func(): return f.is_dead() or hero.is_dead(), 120.0)
		Engine.time_scale = 1.0
		hero.set_auto(false)
		print("★500 hero vs ★150 AI round %d: %s after %.1f s (hero lost %d of %d)" % [r, "the AI falls" if f.is_dead() else "the hero falls" if hero.is_dead() else "nobody fell", secs, hp0 - int(Game.profile.hp), int(hero.stats.max_hp)])
		if f.is_dead():
			wins += 1
			times.append(secs)
		await _clear()
	times.sort()
	check(wins >= 2 and float(times[0]) >= 1.0, "the ★500 hero takes the ★150 down in seconds, not one blow (%d of 3, %s s)" % [wins, str(times)])
	# The ★150 alone on the ★500 hero standing still: how long the hero lasts.
	_place_hero(MazeLayout.center(pair[0]))
	var f := _spawn(wi, MazeLayout.center(pair[1]))
	Engine.time_scale = 4.0
	var down := await _until(func(): return hero.is_dead(), 240.0)
	Engine.time_scale = 1.0
	print("★150 AI on an idle ★500 hero: %s (hero %d/%d left)" % [("down after %.1f s" % down) if down >= 0.0 else "still up after 240 s", int(Game.profile.hp), int(hero.stats.max_hp)])
	check(int(Game.profile.hp) < int(hero.stats.max_hp), "the ★150 still hurts the ★500 hero (real numbers)")
	await _clear()
