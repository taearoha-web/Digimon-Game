extends Node3D
## The nine-tailed fox of ศาลเจ้าจิ้งจอกเก้าหาง (FoxShrineData, FoxRaid, FoxMoves, FoxGang;
## headless, the fight stepped by hand):
## - the hours: eight windows a Thai day, 20 minutes each, the gathering 5 minutes before;
## - the hour strikes: the fox stands at its stone, rooted (never walks, stunned, frozen or
##   healed by a leash), turning to its victim; banner, announcement, events line;
## - every move: hits who stands in it for its share after the warning, spares who does not;
## - its phases: roar and blood moon at 66% and 33%, the last rage under 15%, each faster;
## - the spirits heal it 1% each unless killed, and drop nothing;
## - the gang: the attendees of real windows, gathering round the stone, fighting, dodging,
##   falling and coming back; a healer reaches them;
## - the prize: once a window, to who fought; it stays down; sealed when the time runs out;
##   a fight walked out of goes on;
## - online: a mirror shows the host's moves and is hit by its own game, reads the host's
##   board, is paid by its own game; the host's leaving hands the fox over.
## godot --headless --path . res://tests/integration/fox_raid_test.tscn
const Probe := preload("res://tests/tools/fox_probe.gd")

var failures := 0
var checks := 0
var hour := 0.0
var toasts: Array[String] = []


class FakeLink:
	extends RefCounted
	var sent: Array = []
	func send_text(text: String) -> void:
		sent.append(JSON.parse_string(text))
	func poll() -> Array:
		return []
	func fox() -> Array:
		return sent.filter(func(f): return f is Dictionary and String(f.get("t", "")) == "ent_event" and String(f.get("ev", "")) == "fox")


class RemoteDouble:
	extends Node3D
	func _init(id: String) -> void:
		set_meta("online_id", id)
		add_to_group("remote_players")
		Online._remotes[id] = self


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func at(from_hour: float) -> void:
	WorldPresence.clock_offset = hour + from_hour - WorldPlayers.now()


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func seconds(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _ready() -> void:
	await get_tree().process_frame
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	GameSettings.show_world_players = true
	GameSettings.quality = 2
	WorldPlayers.persist = false
	WorldPresence.enabled = false
	Announcer.ticking = false
	new_hero()
	Game.toast.connect(func(text: String, _k: StringName): toasts.append(text))
	ZoneData.ensure()
	# Ten days into the world: its players have the stars the stone asks for.
	var w := FoxShrineData.window_at(float(WorldPlayers.START_UNIX) + 10.0 * 86400.0)
	hour = float(FoxShrineData.window_at(float(w.until) + 1.0).from)
	# "-- gang mirror": only those parts.
	var only := OS.get_cmdline_user_args()
	for part in ["hours", "attendance", "shapes", "hero_fight", "sealed", "gang", "gate", "mirror", "handover"]:
		if only.is_empty() or only.has(part):
			await call("_" + part)
	Online.use_transport(null)
	WorldPresence.clock_offset = 0.0
	print("FOX RAID: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func new_hero() -> void:
	Game.new_profile(&"warrior", "Fox QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.party = []
	Game.paragon().level = 500
	Game.profile.hp = Game.stats_now().max_hp


# --- The clock --------------------------------------------------------------------------------

func _hours() -> void:
	var day := floorf((hour + WorldPlayers.TZ) / 86400.0) * 86400.0 - WorldPlayers.TZ
	var seen := {}
	var open := 0
	var calling := 0
	for m in 1440:
		var t := day + m * 60.0 + 1.0
		var now := FoxShrineData.now(t)
		if not now.is_empty():
			open += 1
			seen[int(now.window)] = int((float(now.from) - day) / 3600.0)
		elif FoxShrineData.gathering(t):
			calling += 1
	check(seen.values() == [1, 4, 7, 10, 13, 16, 19, 22], "eight hours a Thai day, from 01:00 every three (%s)" % str(seen.values()))
	check(open == 8 * 20 and calling == 8 * 5, "20 minutes each, 5 minutes of gathering before (%d, %d)" % [open, calling])
	Announcer.reset()
	Announcer.ticking = true
	FoxRaid._fallen = -1
	for s in [-400.0, -290.0, -200.0, 2.0, 60.0]:
		Announcer._tell_fox(hour + s)
	Announcer.ticking = false
	var told := Announcer.history.filter(func(e): return String(e.kind) == "fox").map(func(e): return String(e.text))
	check(told.size() == 2 and told[0].contains("5 นาที") and told[1].contains("ตื่นแล้ว") and told[1].contains("20 นาที"), "told once when they gather, once when it wakes (%s)" % str(told))
	check(WorldEvents.fox_text(hour - 400.0) == "" and WorldEvents.fox_text(hour - 200.0).contains("ตื่นใน") and WorldEvents.fox_text(hour + 60.0).contains("เหลือ 19 นาที"), "its line among the events")
	check(WorldEvents.current(hour + 60.0).any(func(e): return String(e.id) == "fox") and not WorldEvents.current(hour - 60.0).any(func(e): return String(e.id) == "fox"), "it is an event while it is awake")


## Six windows in a row: who comes, and nobody outside the minutes.
func _attendance() -> void:
	var t := hour
	var least := 1 << 30
	var ok := true
	var same := true
	for k in 6:
		var w := FoxShrineData.window_at(t)
		var n := 0
		for i in WorldPlayers.size():
			var s := WorldPlayers.state(i, float(w.from) + 120.0)
			if bool(s.online) and String(s.place) == String(FoxShrineData.ID):
				n += 1
				ok = ok and int(s.level) >= 100 and int(s.stars) >= FoxShrineData.ENTRY_STAR and String(s.doing) == "fox"
				same = same and WorldPlayers.state(i, float(w.from) + 120.0) == s
			var before := WorldPlayers.state(i, float(w.from) - FoxShrineData.GATHER - 60.0)
			ok = ok and String(before.place) != String(FoxShrineData.ID)
		least = mini(least, n)
		t = float(w.until) + 1.0
	check(least >= 10, "at least 10 world players come in each of six windows (%d)" % least)
	check(ok, "only Lv.100 with the stars, only in its minutes")
	check(same, "who comes is read off the clock: asked twice, the same")
	var zone := Zone.new()
	zone.zone_id = FoxShrineData.ID
	zone.data = ZoneData.get_zone(FoxShrineData.ID)
	var limits: Array[int] = []
	for q in 3:
		GameSettings.quality = q
		limits.append(WorldPresence.limit_for(zone))
	check(limits == [12, 16, 20], "the crowd shown by quality (%s)" % str(limits))
	zone.free()


## The shapes over the wire are the same shapes.
func _shapes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var same := true
	var apart := 0
	for kind in FoxMoves.MOVES:
		var shapes := FoxMoves.plan(kind, FoxShrineArt.BOSS_POS, Vector3(0.6, 0, 0.8), [Vector3(3, 0, 2)], rng)
		var sent: Variant = JSON.parse_string(JSON.stringify(FoxRaid.pack(shapes)))
		var back := FoxRaid.unpack(sent)
		same = same and back.size() == shapes.size()
		for k in 400:
			var p := FoxShrineArt.BOSS_POS + Vector3(rng.randf_range(-40, 40), 0, rng.randf_range(-40, 40))
			for j in mini(back.size(), shapes.size()):
				apart += 1 if FoxMoves.hits(shapes[j], p) != FoxMoves.hits(back[j], p) else 0
	check(same and apart < 60, "a move told to another game is the same move there (%d of 23000 points at an edge differ)" % apart)
	check(FoxRaid.unpack("x").is_empty() and FoxRaid.unpack([["q", 1, 2, 3, 4], [1], 5]).is_empty(), "nonsense from the wire is no move")


# --- The hero against it ----------------------------------------------------------------------

func make_zone() -> Zone:
	Game.current_zone = FoxShrineData.ID
	Game.profile.hp = Game.stats_now().max_hp
	var zone := Zone.new()
	zone.zone_id = FoxShrineData.ID
	zone.layout_seed = 777
	add_child(zone)
	while not zone.is_built:
		await get_tree().process_frame
	await frames(3)
	await Probe.floor_under(zone)
	zone.hero.set_physics_process(false)
	zone.hero.stats["dodge"] = 0.0
	return zone


func drop_zone(zone: Zone) -> void:
	zone.queue_free()
	await frames(4)


## A point inside (or outside, by `margin`) the first blow of the shapes, near the fox.
func spot(shapes: Array, inside: bool) -> Vector3:
	for k in 4000:
		var a := float(k) * 2.399963
		var p := FoxShrineArt.BOSS_POS + Vector3(cos(a), 0, sin(a)) * (6.5 + 24.0 * float(k % 97) / 97.0)
		p.y = 0.05
		if inside and shapes.any(func(s): return FoxMoves.near(s, p, -0.6)):
			return p
		if not inside and not shapes.any(func(s): return FoxMoves.near(s, p, 0.6)):
			return p
	return Vector3.INF


## One move with the hero standing in it or out of it: [HP before the blow, share lost].
func suffer(raid: FoxRaid, kind: String, inside: bool) -> Array:
	var hero := raid.zone.hero
	raid._drop_casts()
	Game.profile.hp = hero.stats.max_hp
	hero._buffs.clear()
	hero._invulnerable_until = 0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var shapes := FoxMoves.plan(kind, raid.mob.global_position, Vector3.BACK, [Vector3(4, 0, 0)], rng)
	hero.global_position = spot(shapes, inside)
	raid.begin(kind, shapes, 1.0, Vector3.BACK)
	raid._run_casts(0.95)
	var early := 1.0 - float(Game.profile.hp) / float(hero.stats.max_hp)
	for k in 60:
		raid._run_casts(0.1)
	var lost := 1.0 - float(Game.profile.hp) / float(hero.stats.max_hp)
	var dead := hero.is_dead()
	if dead:
		hero.revive()
		Game.profile.hp = hero.stats.max_hp
	return [early, lost, dead]


func _hero_fight() -> void:
	at(-30.0)
	FoxRaid._fallen = -1
	FoxRaid._left = {}
	Game.profile.flags.erase(FoxShrineData.DOWN)
	Game.profile.flags.erase(FoxShrineData.FLAG)
	var zone: Zone = await make_zone()
	var raid := FoxRaid.of(zone)
	check(raid != null and FoxRaid.active == raid, "the map has its raid")
	raid.set_process(false)
	raid.set_physics_process(false)
	raid.tick()
	check(not raid.alive() and raid._awake == 0, "before the hour the map is calm")
	var banners: Array[String] = []
	zone.banner_requested.connect(func(text: String): banners.append(text))
	at(1.0)
	raid.tick()
	check(raid.alive() and raid.leads() and raid._awake == 1, "at the hour it stands there")
	var fox := raid.mob
	check(fox.has_meta(FoxShrineData.META) and int(fox.get_meta(FoxShrineData.META)) == int(FoxShrineData.now(hour + 1.0).window), "it knows its window")
	check(Vector2(fox.global_position.x - FoxShrineArt.BOSS_POS.x, fox.global_position.z - FoxShrineArt.BOSS_POS.z).length() < 0.1, "at its stone")
	check(banners.has(FoxRaid.WAKE_TEXT), "with a banner")
	raid.tick()
	check(raid.mob == fox and get_tree().get_nodes_in_group("mobs").filter(func(m): return m.has_meta(FoxShrineData.META)).size() == 1, "one fox only")

	# Rooted: it turns, nothing else.
	var hero := zone.hero
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(6.5, 0.05, 6.5)
	fox.hostile = true
	fox.hp = fox.max_hp - 1000
	fox.apply_stun(5.0)
	fox.apply_slow(5.0)
	fox.apply_freeze(5.0)
	var yaw := fox._yaw
	var biggest := 0.0
	for k in 180:
		await get_tree().physics_frame
		biggest = maxf(biggest, absf(angle_difference(yaw, fox._yaw)))
		yaw = fox._yaw
	check(Vector2(fox.global_position.x - FoxShrineArt.BOSS_POS.x, fox.global_position.z - FoxShrineArt.BOSS_POS.z).length() < 0.1, "it never leaves its place")
	check(absf(angle_difference(fox._yaw, PI * 0.25)) < 0.15 and biggest < 0.12, "it turns to its victim smoothly (%.2f off, at most %.3f a step)" % [angle_difference(fox._yaw, PI * 0.25), biggest])
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(9, 0.05, 1.0)
	await seconds(2.5)
	check(absf(fox._yaw) <= FoxRaid.LOOK + 0.01 and fox._yaw > 1.1, "but only so far from the gate's side (%.2f)" % fox._yaw)
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(1.0, 0.05, -9)
	await seconds(3.5)
	check(absf(angle_difference(fox._yaw, PI)) < 0.5, "unless the hero goes behind it (%.2f)" % fox._yaw)
	check(fox._stun <= 0.0 and fox._slow <= 0.0, "nothing stuns, slows or freezes it")
	hero.global_position = zone.entrance()
	for k in 60:
		await get_tree().physics_frame
	check(fox.hp == fox.max_hp - 1000 and not fox._returning, "nobody near: it does not go home or heal")

	# In reach: the hero's hands find its flank, the number is on the body.
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(0, 0.05, 7.0)
	check(hero.mobs_in_range(3.4).has(fox), "a melee hero at its flank reaches it")
	check(fox.top_point().y < 7.0, "damage numbers appear at %.1f m, not over its head" % fox.top_point().y)

	# The landing at the gate is quiet ground; a step on it is not.
	for step in [0.0, FoxRaid.GATE_PEACE + 2.0]:
		raid._drop_casts()
		hero._invulnerable_until = 0
		hero.global_position = zone.entrance() + Vector3(0, 0.05, -step)
		Game.profile.hp = hero.stats.max_hp
		check(raid._places("rain").any(func(at): return FoxRaidTestTools.flat(at - hero.global_position) < 0.5) == (step > 0.0), "the rain %s at the gate (%.0f m in)" % ["passes over who stands" if step == 0.0 else "seeks who left the landing", step])
		var whole := [{"type": "outside", "c": FoxShrineArt.BOSS_POS, "r": FoxMoves.MOON_R, "safe": [], "at": 0.0}]
		raid.begin("moon", whole, 1.0, Vector3.BACK)
		for k in 30:
			raid._run_casts(0.1)
		check((int(Game.profile.hp) == int(hero.stats.max_hp)) == (step == 0.0), "the moon %s at the gate (%.0f m in)" % ["spares who stands" if step == 0.0 else "strikes who left the landing", step])
		if hero.is_dead():
			hero.revive()
	Game.profile.hp = hero.stats.max_hp

	# Every move.
	for kind in FoxMoves.MOVES:
		if kind == "spirits":
			continue
		var fair := FoxMoves.share(kind)
		var hit := suffer(raid, kind, true)
		check(hit[0] == 0.0, "%s: nothing lands before its warning is over" % kind)
		if fair >= 1.0:
			check(hit[2], "%s: whoever is caught falls" % kind)
		else:
			# A warrior's guard may take its part of it; the rain may fall twice on one body.
			check(hit[1] > fair * 0.45 and hit[1] <= minf(1.0, fair * FoxMoves.most_hits(kind) * 1.02), "%s: takes about %.0f%% of the hero's health (%.0f%%)" % [kind, fair * 100.0, float(hit[1]) * 100.0])
		var miss := suffer(raid, kind, false)
		check(miss[1] == 0.0, "%s: who stands out of it is spared" % kind)
	raid._drop_casts()

	# The spirits.
	fox.hp = fox.max_hp / 2
	var hp := fox.hp
	raid.start("spirits")
	check(raid.casts.size() == 1, "the call of the spirits is a move like the others")
	for k in 40:
		raid._run_casts(0.1)
	check(raid.living_spirits().size() == FoxMoves.SPIRITS, "six spirits (%d)" % raid.living_spirits().size())
	var quick := raid.living_spirits()
	var loot := zone.get_children().filter(func(c): return c is LootDrop).size()
	for k in 4:
		quick[k].take_hit(quick[k].max_hp * 100, false, Color.WHITE, hero)
	check(raid.living_spirits().size() == 2, "killed ones are gone")
	var far := raid.living_spirits()[0]._flat_distance(fox.global_position)
	for k in 45:
		await get_tree().physics_frame
	check(raid.living_spirits()[0]._flat_distance(fox.global_position) < far - 0.5, "the others walk to the fox")
	check(zone.get_children().filter(func(c): return c is LootDrop).size() == loot, "a spirit drops nothing")
	for s in raid.living_spirits():
		s.global_position = fox.global_position + Vector3(5.2, 0.2, 0)
	raid._run_spirits()
	check(raid.living_spirits().is_empty() and absi(fox.hp - hp - 2 * int(fox.max_hp * FoxShrineData.SPIRIT_HEAL)) <= 2, "two that arrive heal it 1%% each (%d)" % (fox.hp - hp))

	# The phases.
	fox.hp = int(fox.max_hp * 0.665)
	fox.phase = 0
	raid._first.clear()
	raid.board.clear()
	banners.clear()
	fox.take_hit(int(fox.max_hp * 0.01), false, Color.WHITE, hero)
	check(fox.phase == 1 and raid._first == ["moon"] and banners.has(FoxRaid.PHASE_TEXT[1]), "at 66% it roars and calls the blood moon")
	raid._grace = 0.0
	raid._rest = 0.0
	fox._victim = hero
	raid._physics_process(0.02)
	check(raid.casts.size() == 1 and String(raid.casts[0].kind) == "moon", "the moon is its next move")
	raid._drop_casts()
	fox.hp = int(fox.max_hp * 0.335)
	fox.take_hit(int(fox.max_hp * 0.01), false, Color.WHITE, hero)
	check(fox.phase == 2 and raid._first == ["moon"], "again at 33%")
	raid._first.clear()
	fox.hp = int(fox.max_hp * 0.155)
	fox.take_hit(int(fox.max_hp * 0.01), false, Color.WHITE, hero)
	check(fox.phase == 3 and raid._first.is_empty(), "under 15% the last rage")
	var faster := true
	for p in range(1, 4):
		faster = faster and FoxMoves.REST[p] < FoxMoves.REST[p - 1] and FoxMoves.HASTE[p] < FoxMoves.HASTE[p - 1] and FoxMoves.FURY[p] > FoxMoves.FURY[p - 1]
	check(faster, "each phase is faster and harder than the last")
	check(raid.my_rank() == 1 and is_equal_approx(raid.my_share(), 1.0), "the board has the hero's blows")

	# The panel.
	var panel := FoxRaidPanel.new()
	add_child(panel)
	panel.bind(raid)
	check(panel.fighting() and panel._bar.visible and panel._bar.texts[1].ends_with("%") and panel.board.visible, "the panel shows its health and the board")

	# It falls: paid once.
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(0, 0.05, 8.0)
	raid._drop_casts()
	fox.hp = 1
	var gold := int(Game.profile.gold)
	fox.take_hit(10, false, Color.WHITE, hero)
	await frames(2)
	var window := int(FoxShrineData.now(hour + 60.0).window)
	check(not raid.alive() and FoxShrineData.done(window) and FoxRaid.is_down(window), "it falls, the prize is this window's")
	check(not raid.paid.is_empty() and int(raid.paid.rank) == 1 and int(Game.profile.gold) - gold >= int(raid.paid.gold), "the hero is paid as the first")
	var given: Array = raid.paid.get("items", [])
	check(given.all(func(it): return it is Dictionary and not it.is_empty()), "what it gives are real things (%d)" % given.size())
	var once := raid.paid.duplicate()
	raid.paid = {}
	raid._pay(fox)
	check(raid.paid.is_empty() and not once.is_empty(), "never twice in a window")
	raid.tick()
	check(not raid.alive(), "it stays down for the rest of the window")
	panel.refresh()
	check(not panel.fighting() and panel._title.text.contains("ปราบ") and not panel._bar.visible, "the panel says it is down")
	panel.queue_free()
	Announcer.reset()
	Announcer._tell_fox(hour + 60.0)
	check(Announcer.history.is_empty(), "nobody is called to a fox that fell")
	FoxRaid._fallen = -1
	raid.tick()
	check(not raid.alive(), "a game opened again remembers it")
	await drop_zone(zone)


# --- The time runs out -----------------------------------------------------------------------------

func _sealed() -> void:
	hour += FoxShrineData.PERIOD
	at(300.0)
	var zone: Zone = await make_zone()
	var raid := FoxRaid.of(zone)
	raid.set_process(false)
	raid.set_physics_process(false)
	raid.tick()
	check(raid.alive() and raid.mob.hp == raid.mob.max_hp, "the next window has a fox again; alone, nobody fought it before")
	raid.mob.take_hit(raid.mob.max_hp / 4, false, Color.WHITE, zone.hero)
	var ratio := float(raid.mob.hp) / float(raid.mob.max_hp)
	await drop_zone(zone)
	at(330.0)
	zone = await make_zone()
	raid = FoxRaid.of(zone)
	raid.set_process(false)
	raid.set_physics_process(false)
	raid.tick()
	check(raid.alive() and absf(float(raid.mob.hp) / float(raid.mob.max_hp) - ratio) < 0.01 and raid.dealt_of("me") > 0, "a fight walked out of goes on where it was")
	at(FoxShrineData.LENGTH + 1.0)
	toasts.clear()
	var flag := int(Game.profile.flags.get(FoxShrineData.FLAG, -1))
	raid.tick()
	check(not raid.alive() and raid._awake == 0 and absf(raid.last_left - ratio) < 0.01, "the time is up: back in its stone")
	check(toasts.has(FoxRaid.SEAL_TEXT) and toasts.any(func(t): return String(t).contains("ไม่มีรางวัล")), "who fought is told, and that there is no prize")
	check(int(Game.profile.flags.get(FoxShrineData.FLAG, -1)) == flag and raid.paid.is_empty(), "nothing is paid")
	await seconds(1.6)
	check(raid._find() == null, "nothing of it is left")
	await drop_zone(zone)


# --- The crowd ---------------------------------------------------------------------------------------

func _gang() -> void:
	hour += FoxShrineData.PERIOD
	at(-20.0)
	WorldPresence.enabled = true
	WorldPresence.fox_crowd = 12
	var zone: Zone = await make_zone()
	var hero := zone.hero
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(0, 0.05, 30.0)
	hero.grace(1000.0)
	var raid := FoxRaid.of(zone)
	await seconds(2.0)
	var people := raid.gang.people()
	check(people.size() == 12, "twelve are there before the hour (%d)" % people.size())
	var ring := 0
	for p in people:
		var d := FoxRaidTestTools.flat(p.global_position - FoxShrineArt.BOSS_POS)
		ring += 1 if d > 6.0 and d < 24.0 else 0
	if ring < 10:
		print("RING ", people.map(func(p): return [p.member.name, snappedf(FoxRaidTestTools.flat(p.global_position - FoxShrineArt.BOSS_POS), 0.1), p.visible]))
	check(ring >= 10, "standing round the stone (%d in the ring)" % ring)
	at(1.0)
	await seconds(1.5)
	check(raid.alive(), "the hour strikes with them there")
	raid._grace = 999.0
	var hp := raid.mob.max_hp
	raid.mob.hp = hp
	await seconds(7.0)
	var angles := {}
	var reach := 0
	var behind := 0
	for p in people:
		if not is_instance_valid(p) or p._dead:
			continue
		var off := p.global_position - raid.mob.global_position
		reach += 1 if FoxRaidTestTools.flat(off) < 26.0 else 0
		angles[int(fposmod(atan2(off.x, off.z), TAU) / (TAU / 8.0))] = true
		behind += 1 if absf(atan2(off.x, off.z)) > FoxGang.ARC + 0.4 else 0
	check(raid.mob.hp < hp and raid.board.size() >= 8, "they fight it (%d of them on the board)" % raid.board.size())
	check(reach >= 10 and angles.size() >= 4, "round it (%d close, %d of 8 sides)" % [reach, angles.size()])
	check(behind <= 1, "and none behind its tails (%d)" % behind)
	check(absf(raid.mob._yaw) <= FoxRaid.LOOK + 0.02, "it shows them its face (%.2f)" % raid.mob._yaw)
	var small := FoxRaid.loudness(people[0])
	check(FoxRaid.loudness(zone.hero) == 1.0 and FoxRaid.loudness(null) == 1.0 and small < 0.5 and FoxRaid.loudness(people[1]) == 0.0, "their numbers are small and few, the hero's are not")
	# Dodging: a claw at a full crowd, over and over; some are caught, most are not.
	var caught := [0]
	var stood := [0]
	raid.struck.connect(func(v: Node3D, _k: String): caught[0] += 1 if v is FieldPlayer else 0)
	for k in 4:
		raid.mob.hp = hp
		for p in people:
			if is_instance_valid(p) and not p._dead:
				p.hp = p.max_hp
		var shapes := FoxMoves.plan("beam" if k % 2 == 0 else "claw", raid.mob.global_position, raid._aim("tails"), [], raid._rng)
		raid.begin("beam" if k % 2 == 0 else "claw", shapes, 2.0, raid._aim("tails"))
		for p in people:
			if is_instance_valid(p) and not p._dead and shapes.any(func(s): return FoxMoves.hits(s, p.global_position)):
				stood[0] += 1
		await seconds(3.0)
	check(stood[0] >= 6 and caught[0] < stood[0] * 0.6, "most get out of a warning (%d stood in it, %d were caught)" % [stood[0], caught[0]])
	# The blood moon: they run into the light.
	raid.mob.hp = hp
	var moon := raid.start("moon")
	await seconds(float(moon.lead) - 0.1)
	var lit := 0
	var up := 0
	for p in people:
		if is_instance_valid(p) and not p._dead:
			up += 1
			lit += 0 if FoxMoves.hits(moon.shapes[0], p.global_position) else 1
	check(up >= 6 and lit >= up * 0.6, "for the blood moon most reach a circle of light (%d of %d)" % [lit, up])
	await seconds(1.0)
	# Some go for the spirits.
	raid.mob.hp = hp
	raid.start("spirits")
	await seconds(4.0)
	check(raid.gang._hunts.size() > 0 or raid.living_spirits().is_empty(), "a few go for the spirits (%d)" % raid.gang._hunts.size())
	# One falls and comes back from the gate.
	raid._drop_casts()
	raid.mob.hp = hp
	var one: FieldPlayer = null
	for p in people:
		if is_instance_valid(p) and not p._dead:
			one = p
			break
	if one != null:
		# Without what would save it (an undying halo, a shield).
		one._invulnerable_until = 0
		one._book.buffs.clear()
		one.stats["dodge"] = 0.0
		for k in 4:
			if not one._dead:
				raid.blow(one, 3.0)
		if not one._dead:
			print("STANDS ", one.member.name, " ", one.member.get("cls", ""), " hp ", one.hp, "/", one.max_hp, " buffs ", one._book.buffs)
		check(one._dead, "a player falls")
		var fell := Time.get_ticks_msec()
		var gate := INF
		while one._dead and Time.get_ticks_msec() - fell < 20000:
			await get_tree().physics_frame
		gate = one.global_position.distance_to(zone.entrance())
		var took := (Time.get_ticks_msec() - fell) / 1000.0
		check(not one._dead and gate < 6.0 and took > 8.0, "and gets up at the gate after a while (%.1f m from it, %.0f s)" % [gate, took])
	check(raid.ranking().size() >= 8 and raid.ranking()[0].dealt >= raid.ranking()[1].dealt, "the board ranks them")
	# It falls to them alone: the hero who did not fight gets nothing.
	raid.fought = false
	raid.board.erase("me")
	raid.mob.hp = 1
	var hitter: FieldPlayer = people.filter(func(p): return is_instance_valid(p) and not p._dead)[0]
	raid.mob.take_hit(5, false, Color.WHITE, hitter)
	await frames(2)
	check(raid.paid.is_empty() and FoxRaid.is_down(raid.window) and not FoxShrineData.done(raid.window), "who did not fight is not paid")
	WorldPresence.fox_crowd = -1
	WorldPresence.enabled = false
	await drop_zone(zone)


# --- Falling here: up at the gate, no gold lost ------------------------------------------------------

func _gate() -> void:
	hour += FoxShrineData.PERIOD
	at(-1800.0)
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await seconds(0.3)
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	Game.playing = true
	Game.profile.hp = Game.stats_now().max_hp
	await main.go(FoxShrineData.ID, true)
	var zone: Zone = main.zone
	await Probe.floor_under(zone)
	var strip: FoxRaidPanel = main.hud.fox_panel
	check(strip != null and not strip.fighting() and strip._clock.text != "", "the HUD has the fox's strip in this map (%s, %s)" % [strip, main.zone.zone_id])
	Game.profile.gold = 5000
	zone.hero._invulnerable_until = 0
	zone.hero.global_position = Vector3(10, 0.1, 0)
	zone.hero.stats["dodge"] = 0.0
	zone.hero.set_auto(true)
	zone.hero.take_damage(1.0e12)
	check(zone.hero.is_dead() and not zone.hero.auto, "the hero falls")
	await seconds(float(main.GATE_COUNT) + 1.2)
	check(main.zone == zone and not zone.hero.is_dead() and Game.profile.hp > 0, "and gets up in the same map")
	check(FoxRaidTestTools.flat(zone.hero.global_position - zone.entrance()) < 3.0, "at its entrance")
	check(int(Game.profile.gold) == 5000, "with all its gold")
	check(zone.hero.auto, "and its auto goes on")
	check(not String(zone.hero.visual.anim.current_animation).begins_with("Death"), "standing up (%s)" % zone.hero.visual.anim.current_animation)
	main.queue_free()
	await frames(4)
	# The main scene closes its profile when it goes.
	new_hero()


# --- Online -------------------------------------------------------------------------------------------

func player(id: String) -> Dictionary:
	return {"id": id, "name": id.to_upper(), "user": id, "zone": String(FoxShrineData.ID), "pos": [0, 0, 0], "hp": 500, "max_hp": 500, "anim": "idle"}


func connect_as(players: Array, host: String) -> FakeLink:
	var link := FakeLink.new()
	Online.use_transport(link)
	Online._dispatch({"t": "welcome", "you": {"id": "me", "user": "me"}, "players": players, "party": null})
	Online._dispatch({"t": "host", "zone": String(FoxShrineData.ID), "id": host})
	return link


func tell(from: String, data: Dictionary, eid := 5, ev := "fox") -> void:
	Online._dispatch({"t": "ent_event", "zone": String(FoxShrineData.ID), "eid": eid, "ev": ev, "from": from, "data": JSON.parse_string(JSON.stringify(data))})


func mirror_fox(raid: FoxRaid, hp: int, most: int, phase := 0) -> Mob:
	var window := int(FoxShrineData.now(WorldPresence.clock()).window)
	tell("p2", {"m": String(FoxShrineData.BOSS), "lv": FoxShrineData.BOSS_LEVEL, "x": 0.0, "z": -12.0, "y": 0.0, "hp": hp, "mhp": most, "k": "fox", "win": window, "w": window, "p": phase, "h": 1}, 5, "spawn")
	await frames(2)
	raid.tick()
	if raid.mob == null:
		print("NO MIRROR of ", zone_mobs(raid.zone), ", profile ", Game.has_profile)
	return raid.mob


func zone_mobs(zone: Zone) -> Array:
	return zone.get_children().filter(func(c): return c is Mob)


func _mirror() -> void:
	at(60.0)
	connect_as([player("p2")], "p2")
	var zone: Zone = await make_zone()
	zone.sync.update_mode()
	var raid := FoxRaid.of(zone)
	raid.set_process(false)
	raid.set_physics_process(false)
	raid.tick()
	check(raid.served() and not raid.alive(), "a mirror makes no fox of its own")
	var fox: Mob = await mirror_fox(raid, 9000000, 10000000)
	check(fox is MirrorMob and raid.alive() and not raid.leads() and raid._awake == 1, "the host's fox stands here as a mirror, the map awake")
	if fox == null:
		return
	# The host's move: shown here, judged here.
	var hero := zone.hero
	hero._buffs.clear()
	hero._invulnerable_until = 0
	Game.profile.hp = hero.stats.max_hp
	var shapes := FoxMoves.plan("beam", FoxShrineArt.BOSS_POS, Vector3.BACK, [], raid._rng)
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(0, 0.05, 12)
	tell("p2", {"k": "beam", "s": FoxRaid.pack(shapes), "l": 1.5, "x": 0.0, "z": 1.0})
	check(raid.casts.size() == 1 and String(raid.casts[0].kind) == "beam", "the host's move is shown here")
	for k in 30:
		raid._run_casts(0.1)
	var lost := 1.0 - float(Game.profile.hp) / float(hero.stats.max_hp)
	check(lost > 0.3 and raid.fought, "this game's hero is hit by it (%.0f%%)" % (lost * 100.0))
	Game.profile.hp = hero.stats.max_hp
	hero.revive() if hero.is_dead() else null
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(14, 0.05, 0)
	tell("p2", {"k": "beam", "s": FoxRaid.pack(shapes), "l": 1.5, "x": 0.0, "z": 1.0})
	for k in 30:
		raid._run_casts(0.1)
	check(Game.profile.hp == hero.stats.max_hp, "or spared when it stands aside")
	raid._run_casts(0.1)
	check(raid.living_spirits().is_empty(), "a mirror calls no spirits of its own")
	fox.take_hit(1000, false, Color.WHITE, hero)
	check(raid.dealt_of("me") > 0, "its hero's blows are counted")
	tell("p2", {"b": [["w:Nong", "Nong", 500000, 1], ["o:me", "Fox QA", 300000, 2], ["o:p2", "P2", 200000, 3]], "r": 100000, "n": 14, "win": raid.window})
	check(raid.my_rank() == 2 and raid.fighters() == 14 and raid.total_dealt() == 1100000 and String(raid.ranking()[0].name) == "Nong", "the host's board is read here (%d, %d)" % [raid.my_rank(), raid.total_dealt()])
	raid.from_host({"k": "nonsense", "s": 5})
	raid.from_host({"b": "x"})
	check(raid.casts.is_empty(), "nonsense does nothing")
	tell("p2", {"b": [["w:Nong", "Nong", 500000, 1], ["o:me", "Fox QA", 300000, 2]], "r": 0, "n": 14, "win": raid.window})
	# It falls on the host: this game pays its own hero.
	tell("p2", {"killer": "p2", "share": {"p2": 7000000, "me": 300000}}, 5, "dead")
	await frames(3)
	check(not raid.alive() and FoxShrineData.done(raid.window) and int(raid.paid.get("rank", 0)) == 2, "it falls: this game pays its hero for its place (%s)" % str(raid.paid.get("rank", "none")))
	Online.use_transport(null)
	await drop_zone(zone)


func _handover() -> void:
	hour += FoxShrineData.PERIOD
	at(60.0)
	var link := connect_as([player("p2"), player("p3")], "p2")
	var zone: Zone = await make_zone()
	zone.sync.update_mode()
	var raid := FoxRaid.of(zone)
	raid.set_process(false)
	raid.set_physics_process(false)
	var fox: Mob = await mirror_fox(raid, 2900000, 10000000, 2)
	check(fox is MirrorMob and fox.phase == 2, "hand-over: a mirror in its second phase")
	fox.take_hit(1000, false, Color.WHITE, zone.hero)
	tell("p2", {"m": String(FoxShrineData.SPIRIT), "lv": FoxShrineData.BOSS_LEVEL, "x": 20.0, "z": -12.0, "y": 0.0, "hp": 900, "mhp": 1000, "h": 1}, 6, "spawn")
	await frames(1)
	tell("p2", {"b": [["w:Nong", "Nong", 500000, 1], ["o:me", "Fox QA", 300000, 2], ["o:p2", "P2", 200000, 3]], "r": 0, "n": 14, "win": raid.window})
	Online._dispatch({"t": "leave", "id": "p2"})
	Online._dispatch({"t": "host", "zone": String(FoxShrineData.ID), "id": "me"})
	zone.sync.update_mode()
	await frames(2)
	raid.tick()
	check(raid.alive() and raid.leads() and not (raid.mob is MirrorMob), "hand-over: the fox is this game's now")
	if not raid.leads():
		return
	check(raid.mob.phase == 2 and absi(raid.mob.hp - 2900000) < 5000 and raid.mob.max_hp == 10000000, "hand-over: with its health and phase (%d, %d)" % [raid.mob.phase, raid.mob.hp])
	check(raid.dealt_of("w:Nong") == 500000 and raid.dealt_of("me") >= 300000 and raid.my_rank() == 2, "hand-over: the board goes on")
	check(Vector2(raid.mob.global_position.x, raid.mob.global_position.z + 12.0).length() < 0.3, "hand-over: where it stood")
	check(raid.spirits.size() == 1 and is_instance_valid(raid.spirits[0]) and raid.spirits[0].walk_to.is_finite(), "hand-over: a spirit on its way walks on (%d)" % raid.spirits.size())
	var other := RemoteDouble.new("p3")
	zone.add_child(other)
	other.global_position = zone.entrance()
	link.sent.clear()
	await seconds(0.8)
	var eid := int(raid.mob.get_meta("eid", -1))
	check(link.sent.any(func(f): return String(f.get("t", "")) == "ent_snap" and (f.ents as Array).any(func(r): return int(r[0]) == eid)), "a player at the gate hears of the fox, however far")
	other.global_position = FoxShrineArt.BOSS_POS + Vector3(8, 0, 0)
	zone.hero.global_position = FoxShrineArt.BOSS_POS + Vector3(0, 0.05, 9)
	raid.mob._victim = zone.hero
	link.sent.clear()
	for k in 40:
		raid._physics_process(0.05)
		if not raid.casts.is_empty():
			break
	check(raid.casts.size() == 1, "hand-over: it goes on with its moves")
	await seconds(0.5)
	check(link.fox().any(func(f): return FoxMoves.MOVES.has(String(f.data.get("k", ""))) and (f.data.s as Array).size() > 0), "hand-over: and tells the others")
	raid._tell(false)
	await seconds(0.4)
	check(link.fox().any(func(f): return f.data.has("b")), "hand-over: with the board")
	check(not raid.victims().has(other), "another real player's game judges its own hero")
	other.queue_free()
	Online.use_transport(null)
	await drop_zone(zone)


class FoxRaidTestTools:
	static func flat(v: Vector3) -> float:
		return Vector2(v.x, v.z).length()
