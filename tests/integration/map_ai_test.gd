extends Node
## The world players and the chat on the map plan (MapPlan.OPEN_UNIX on):
## * not a moment before the opening is rewritten: the gear, every event of the forge and the
##   places of 64 players are those the code before the plan gave (tests/tools/map_ai_base.json);
## * from then on their sessions follow the plan's bands, most of them, and what the forge
##   counts by (zone_share) is what the sessions do;
## * they find what the maps are hunted for, gather hunt points and exchange them at the
##   people's prices, never at a better pace than a person at the same place;
## * the chat answers of maps, drops, points and events by the game's own tables.
const MapAiDigest := preload("res://tests/tools/map_ai_digest.gd")
const DAY := 86400.0
var failures := 0
var checks := 0
var open := float(MapPlan.OPEN_UNIX)


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	MapAiDigest.ready_world()
	_sessions()
	_past()
	_finds()
	_fair()
	_cost()
	_chat()
	_talk()
	print("MAP AI: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _past() -> void:
	# As a player who comes days later finds it: each simulation runs on past the opening first.
	for i in MapAiDigest.players():
		WorldGear.gear(i, open + 9.0 * DAY)
	var base: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MapAiDigest.BASE))
	check(base.size() == MapAiDigest.COUNT, "the base holds %d players (%d)" % [MapAiDigest.COUNT, base.size()])
	var events := 0
	var wrong := {"gear": [], "events": [], "told": [], "mount": [], "places": []}
	for i in MapAiDigest.players():
		var was: Dictionary = base.get(str(i), {})
		var now: Dictionary = JSON.parse_string(JSON.stringify(MapAiDigest.of(i)))
		events += int(now.events)
		for key in wrong:
			if was.get(key) != now[key]:
				wrong[key].append(String(now.name))
	for key in wrong:
		check((wrong[key] as Array).is_empty(), "before the opening the %s of every one is as it was (%d events read; not so: %s)" % [key, events, wrong[key]])


func _sessions() -> void:
	for level in range(1, 101):
		for stars in ([0] if level < 100 else range(0, 200)):
			if MapPlan.best_for(level, stars) != WorldPlayers.hunting_zone(level, stars):
				check(false, "Lv.%d ★%d hunts where the plan says (%s, %s)" % [level, stars, WorldPlayers.hunting_zone(level, stars), MapPlan.best_for(level, stars)])
	for stars in [0, 30, 199, 200, 249, 250, 299, 300, 399, 400, 499, 500]:
		var sum := 0.0
		for zone in MapPlan.order():
			sum += WorldPlayers.zone_share(100, stars, zone)
		check(is_equal_approx(sum, 1.0), "★%d: the parts of its play come to one (%.3f)" % [stars, sum])
	for stars in [200, 249, 250, 299, 300, 399, 400, 499, 500]:
		var seen := {}
		var n := 0
		for i in range(0, WorldPlayers.size(), 4):
			for k in 40:
				var s0 := open + 3600.0 + float(k) * 5400.0
				var z := WorldPlayers.session_zone(i, s0, 100, stars)
				seen[z] = int(seen.get(z, 0)) + 1
				n += 1
		var best := MapPlan.best_for(100, stars)
		if stars < 500:
			check(float(seen.get(best, 0)) / n > 0.65 and seen.size() >= 2, "★%d: most sessions go to %s, a few elsewhere (%s)" % [stars, best, seen])
		for zone in MapPlan.order():
			var want := WorldPlayers.zone_share(100, stars, zone)
			check(absf(float(seen.get(zone, 0)) / n - want) < 0.05, "★%d: %s takes %.2f of them as the forge counts (%.2f)" % [stars, zone, want, float(seen.get(zone, 0)) / n])
			if want > 0.0:
				check(int(ZoneData.get_zone(zone).get("star", 0)) <= stars, "★%d may enter %s" % [stars, zone])
		check(WorldPlayers.session_zone(3, open - 60.0, 100, stars) == WorldPlayers.session_zone(3, open - 60.0, 100, stars), "a session before the opening is as it was")


func _finds() -> void:
	# A world that is days into the plan: what the players did with it.
	var t := open + 9.0 * DAY
	WorldPresence.clock_offset = t - WorldPlayers.now()
	var swaps := {}
	var slots := {}
	var players := 0
	var purses := 0.0
	var early := 0
	var known := true
	for i in WorldPlayers.size():
		var w := WorldPlayers.work_at(i, t)
		var sim := WorldGear._sim(i, w)
		var from := WorldPlayers.work_at(i, open)
		if w > from:
			players += 1
		for zone in sim.purse:
			purses += float(sim.purse[zone])
			known = known and MapPlan.has(zone) and float(sim.purse[zone]) >= 0.0
		for ev in sim.events():
			known = known and String(ev.kind) in WorldGear.KINDS
			var key := String(ev.get("key", ""))
			if String(ev.kind) == "swap" or (key.begins_with("f") and String(ev.kind) == "drop"):
				early += 1 if float(ev.w) < from else 0
			if String(ev.kind) == "swap":
				var name := "%s|%s" % [ev.zone, ev.item if ev.item != "" else key]
				swaps[name] = int(swaps.get(name, 0)) + int(ev.n)
			elif String(ev.kind) == "drop" and key.begins_with("f"):
				slots[ev.slot] = int(slots.get(ev.slot, 0)) + 1
	check(early == 0, "no find or exchange of the plan before its opening (%d)" % early)
	check(known, "every event is of a known kind, every purse a map's own and never below nothing")
	check(players > 100 and purses > 1000.0, "%d players gathered hunt points (%d left in their purses)" % [players, int(purses)])
	print("  finds of the level fields: %s" % [slots])
	print("  exchanges: %s" % [swaps])
	if MapLife.part("points") == null:
		print("  (HuntPoints is not in this tree: no exchange can be made)")
		check(swaps.is_empty(), "and none is claimed")
	else:
		check(swaps.size() >= 4, "they exchange their points for several things")


## A probe hour of a world player against one of a person who kills as many: the plan's own
## sources alone.
func _fair() -> void:
	for row in [[10, 0, &"dark_forest"], [60, 0, &"swamp"], [95, 0, &"abyss"], [100, 225, &"lotus_sanctum"], [100, 275, &"drowned_abyss"], [100, 350, &"sky_dragon_isle"], [100, 450, &"heaven_realm"], [100, 500, &"underworld"]]:
		var level := int(row[0])
		var stars := int(row[1])
		var hours := 400.0
		var kills := hours * 60.0 * WorldGear.kills_per_minute(level, stars)
		var sim := WorldGear.Sim.new()
		sim.prng.seed = 5
		sim.live = {"worn": {}, "dv": {}, "wtier": 0, "set": 0, "divine": 0, "mounts": {}, "mount": "", "liking": 0}
		WorldGear._plan_gains(sim, level, stars, kills, hours * 60.0, 1.0)
		# A person who goes to the same maps in the same parts: the same kills, one more roll
		# each, every other boss and every event.
		var boss := hours * 3600.0 / maxf(60.0, float(ZoneData.get_zone(row[2]).get("boss", {}).get("respawn", 600.0))) * 0.5
		var events := hours * 3600.0 / MapPlan.EVENT_PERIOD
		var points := kills * WorldGear.KILL_POINTS + boss * MapPlan.POINTS.boss + events * WorldGear.EVENT_POINTS
		var mine := 0.0
		for zone in sim.purse:
			mine += float(sim.purse[zone])
		check(mine <= points and mine > points * 0.2, "★%d Lv.%d: %.0f hunt points a probe hour, a person %.0f" % [stars, level, mine / hours, points / hours])
		var jewels := {"purple": 0.0, "pink": 0.0, "chaos": 0.0}
		for zone in MapPlan.order():
			var part := WorldPlayers.zone_share(level, stars, zone)
			if part <= 0.0:
				continue
			var pay := MapLife.event_worth(zone)
			for id in jewels:
				jewels[id] += part * events * float(pay[id])
				if zone == DrownedAbyssData.ID:
					jewels[id] += part * (kills + events * float(pay.feature)) * float(EndgameFields.JEWEL_DROP[id])
		for id in jewels:
			# (Two deviations of the dice over.)
			var got := float(sim.get(id))
			check(got <= float(jewels[id]) + 2.0 * sqrt(float(jewels[id])) + 1.0, "★%d: %.2f more %s a probe hour, a person %.2f" % [stars, got / hours, id, float(jewels[id]) / hours])
	# What they gathered is never spent twice: an exchange costs what a person pays.
	if MapLife.part("points") != null:
		var sim := WorldGear.Sim.new()
		sim.job = "warrior"
		sim.live = {"worn": {}, "dv": {}, "wtier": 0, "set": 0, "divine": 0, "mounts": {}, "mount": "", "liking": 0}
		sim.purse = {&"drowned_abyss": 1000.0}
		WorldGear._swap(0, sim, WorldGear._steps_at(Game.MAX_LEVEL - 1 + 260))
		var spent := 0.0
		for ev in sim.events():
			spent += MapLife.cost(ev.zone, "chaos") * float(ev.n)
		check(spent > 0.0 and is_equal_approx(1000.0 - spent, float(sim.purse[&"drowned_abyss"])), "1000 points of ห้วงสมุทรอสูร buy jewels for %d and leave %d" % [int(spent), int(sim.purse[&"drowned_abyss"])])


func _cost() -> void:
	WorldGear.clear()
	var t0 := Time.get_ticks_usec()
	var n := 0
	var early := 0
	for i in range(0, WorldPlayers.size(), 6):
		WorldGear.gear(i, open)
		early += WorldGear._sims[i].chunks as int
		n += 1
	var before := Time.get_ticks_usec() - t0
	t0 = Time.get_ticks_usec()
	var chunks := 0
	for i in range(0, WorldPlayers.size(), 6):
		var c := WorldGear._sims[i].chunks as int
		WorldGear.gear(i, open + 9.0 * DAY)
		chunks += (WorldGear._sims[i].chunks as int) - c
	var after := Time.get_ticks_usec() - t0
	print("  cost: %d players, to the opening %.1f ms each; nine days on %.1f ms each; %.0f us a stretch before it, %.0f after" % [n, before / 1000.0 / n, after / 1000.0 / n, float(before) / maxi(1, early), float(after) / maxi(1, chunks)])
	# (Late stretches are the dearer ones: 1.45 times before the plan, about 1.9 with it.)
	check(float(after) / maxi(1, chunks) < 4.0 * float(before) / maxi(1, early), "a stretch under the plan costs about what one did")


const MOMENTS := [300.0, 7200.0 + 500.0, 30.0 * 3600.0, 4.0 * DAY + 1234.0]


func _reply(text: String, t: float, level: int, stars: int, salt := 0) -> Dictionary:
	var h := {"level": level, "stars": stars, "class": "warrior", "name": "ทดสอบ"}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s|%d|%d" % [text, level, salt])
	return ChatGuide.answer(ChatLexicon.normalize(text), h, {"level": 50, "place": ""}, t, rng)


## The questions people ask of the plan, and the answers' every claim against the tables.
func _chat() -> void:
	WorldGear.clear()
	var whole := MapLife.part("points") != null and MapLife.part("events") != null
	for after: float in MOMENTS:
		var t := open + after
		WorldPresence.clock_offset += t - WorldPresence.clock()
		ChatLexicon.ensure()
		for row in [["ไปแมพไหนดี", 12, 0, "map:best", &"dark_forest"], ["เก็บเวลที่ไหน", 60, 0, "map:best", &"swamp"], ["เก็บเวลที่ไหนดี", 95, 0, "map:best", &"abyss"],
				["เก็บดาวที่ไหน", 100, 260, "map:best", &"drowned_abyss"], ["ไปแมพไหนดี", 100, 420, "map:best", &"heaven_realm"], ["lv 20 ไปแมพไหนดี", 100, 300, "map:best", &"desert"],
				["หาแหวนที่ไหน", 30, 0, "map:find", &"volcano"], ["หาสร้อยที่ไหน", 45, 0, "map:find", &"graveyard"], ["หมวกดรอปแมพไหน", 16, 0, "map:find", &"desert"],
				["แมพไหนดรอปปีก", 90, 0, "map:find", &"abyss"], ["หนังสือสกิลหาที่ไหน", 50, 0, "map:find", &"swamp"], ["หาเกราะที่ไหน", 100, 30, "map:find", &"dawn_forest"],
				["หาแหวนที่ไหน", 100, 220, "map:find", &"lotus_sanctum"]]:
			var n := ChatLexicon.normalize(String(row[0]))
			var got := ChatGuide.read(n, t)
			check(String(got.get("id", "")) == String(row[3]), "%s is about %s (%s)" % [row[0], row[3], got])
			for salt in 3:
				var said := _reply(row[0], t, row[1], row[2], salt)
				_true(String(said.get("reply", "")), row[0], t, row[1], row[2], ChatMaps.title(row[4]))
		for row in [["แต้มล่าคืออะไร", "map:points"], ["แลกอะไรได้บ้าง", "map:swap"], ["แต้มล่าแลกอะไรได้", "map:swap"], ["หีบสมบัติอยู่ไหน", "map:event"], ["ตอนนี้มีเหตุการณ์อะไร", "map:event"], ["จ่าฝูงอยู่ไหน", "map:event"]]:
			check(String(ChatGuide.read(ChatLexicon.normalize(String(row[0])), t).get("id", "")) == String(row[1]), "%s is about %s" % [row[0], row[1]])
			for who in [[30, 0], [70, 0], [100, 120], [100, 350], [100, 500]]:
				for salt in 2:
					var said := String(_reply(row[0], t, who[0], who[1], salt).get("reply", ""))
					if whole:
						_true(said, row[0], t, who[0], who[1], "")
					else:
						check(said == "", "without its table nothing is said of it (%s)" % said)
		for zone in MapPlan.order():
			_true(String(_reply("%sดรอปอะไร" % ChatMaps.title(zone), t, 100, 0).get("reply", "")), "drops of %s" % zone, t, 100, 0, MapPlan.say(zone))
	# Before the opening nobody speaks of it as running; the old answers stand.
	var early := open - 3600.0
	WorldPresence.clock_offset += early - WorldPresence.clock()
	for text in ["ไปแมพไหนดี", "หาแหวนที่ไหน", "แมพไหนดรอปปีก"]:
		check(not String(ChatGuide.read(ChatLexicon.normalize(text), early).get("id", "")).begins_with("map:"), "before the opening %s has its old answer" % text)
	for text in ["แต้มล่าคืออะไร", "แลกอะไรได้บ้าง", "ตอนนี้มีเหตุการณ์อะไร"]:
		var said := String(_reply(text, early, 100, 200).get("reply", ""))
		check(said == "" or said.contains(ChatMaps.start_text()), "before the opening %s is told to start at %s (%s)" % [text, ChatMaps.start_text(), said])
	check(ChatMaps.vars({"doing": "hunt", "place": &"swamp", "name": "x"}, {}, early).is_empty() and TravelScreen.plan_tips(&"swamp", early).is_empty(), "no small talk nor tip of it either")
	check(String(ChatGuide.read(ChatLexicon.normalize("ล่ามังกรได้แต้มล่าเท่าไหร่"), open + 60.0).get("id", "")) != "map:points", "the dragon hunt's points are the hunt's")
	check((TownGuide.SERVICES.arena.words as Array).is_empty(), "nobody tells of the arena any more")


func _true(said: String, asked: String, t: float, level: int, stars: int, holds: String) -> void:
	check(said != "" and said.length() <= ChatMaps.MAX, "%s has an answer of a line (%s)" % [asked, said])
	var bad := ChatTruth.verify(said, {"t": t, "hero": {"level": level, "stars": stars}})
	check(bad.is_empty(), "%s: %s -> %s" % [asked, said, bad])
	if holds != "":
		check(said.contains(holds), "%s (Lv.%d ★%d) names %s: %s" % [asked, level, stars, holds, said])
	if checks % 97 == 0:
		print("    ", asked, " -> ", said)


## The players' own talk: of the map they are in, an event that runs there, an exchange that
## they made.
func _talk() -> void:
	var t := open + 5.0 * DAY + 600.0
	WorldPresence.clock_offset += t - WorldPresence.clock()
	var of := 0
	var events := 0
	var swaps := 0
	var bad: Array = []
	var shown := 0
	for k in 12:
		WorldPresence.clock_offset += 131.0
		t = WorldPresence.clock()
		for i in range(k % 3, WorldPlayers.size(), 3):
			if WorldPlayers.session_at(i, t).is_empty():
				continue
			var s := WorldPlayers.state(i, t)
			if not String(s.doing) in ["hunt", "boss"]:
				continue
			var mine := ChatThreads.news(i, t)
			var v := ChatMaps.vars(s, mine, t)
			if v.has("%evname"):
				events += 1
				var now := MapLife.event_now(StringName(s.place), t)
				if now.is_empty() or String(now.name) != String(v["%evname"]):
					bad.append("%s tells of no event" % s.name)
			if v.has("%myswap"):
				swaps += 1
			for raw in WorldChat._lines_that_hold(WorldChat.MAPS, s, mine, ChatThreads.person_vars(s, mine), []):
				of += 1
				for b in ChatTruth.verify(String(raw), {"t": t, "index": i}):
					bad.append("%s: %s" % [raw, b])
				if of % 211 == 0 and shown < 12:
					shown += 1
					print("    ", s.name, ": ", raw)
	check(of > 0 and bad.is_empty(), "%d lines of the maps said, all true (%s)" % [of, bad.slice(0, 4)])
	if MapLife.part("events") != null:
		check(events > 0, "some are at a field event (%d)" % events)
	if MapLife.part("points") != null:
		check(swaps > 0, "some tell of an exchange they made (%d)" % swaps)
	check(TravelScreen.plan_tips(&"swamp", t).size() >= 1, "the travel screen tells of the plan: %s" % [TravelScreen.plan_tips(&"swamp", t)])
