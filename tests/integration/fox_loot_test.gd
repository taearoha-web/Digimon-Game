extends Node
## The nine-tailed fox's prizes (FoxLoot): what every fighter and the first three of the damage
## board get, by class and stars; the lucky pieces' odds measured over many seeded kills and
## beside an underworld boss's; a Santa box's boosts; everything fits the bag and survives a
## save; the sign, the bag's help, the mount's card and the chat say the very numbers; the
## world players are paid the same for the windows they took part in and nothing before
## OPEN_UNIX, the same however they are asked.
##   godot --headless --path . res://tests/integration/fox_loot_test.tscn
var checks := 0
var failures := 0

const KILLS := 40000


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	await get_tree().process_frame
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	Game.new_profile(&"darklord", "Fox QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.hp = 99999
	_counts()
	_cores()
	_odds()
	_boost()
	_bag()
	_mount()
	_texts()
	_chat()
	_windows()
	_world()
	print("FOX LOOT: %d checks, %d failures" % [checks, failures])
	if failures == 0:
		print("PASS")
	get_tree().quit(1 if failures > 0 else 0)


func dice(s: int) -> RandomNumberGenerator:
	var out := RandomNumberGenerator.new()
	out.seed = s
	return out


func jewels(got: Dictionary) -> Dictionary:
	var out := {}
	for item in got.items:
		if String(item.kind) == "jewel":
			out[String(item.id)] = int(out.get(String(item.id), 0)) + int(item.count)
	return out


## The owner's rule: an orb for everyone, 3 / 2 / 1 more for the first three.
func _counts() -> void:
	var want := {0: 1, 1: 4, 2: 3, 3: 2, 4: 1, 17: 1, -1: 1}
	for cls in ClassData.IDS:
		for rank: int in want:
			var got := FoxLoot.rewards(cls, 420, rank, dice(rank + 7))
			var j := jewels(got)
			check(int(j.get(FoxLoot.ORB, 0)) == int(want[rank]), "%s at place %d gets %d orbs (%s)" % [cls, rank, want[rank], j])
			check(int(j.get("purple", 0)) == 25 and int(j.get("pink", 0)) == 12 and int(j.get("chaos", 0)) == 25, "25 / 12 / 25 forge jewels (%s)" % j)
			check(int(got.gold) == FoxLoot.GOLD and int(got.ep) == RewardShop.BOSS_EP, "gold and event points")
			for item in got.items:
				check(Game._valid_item(item), "%s is a valid save item" % str(item))
	for id in FoxLoot.DIAMONDS:
		check(int(FoxLoot.DIAMONDS[id]) > int(UnderworldData.BOSS_DIAMONDS[id]), "more %s than an underworld boss gives" % id)
	var again := [FoxLoot.rewards(&"mage", 520, 1, dice(99)), FoxLoot.rewards(&"mage", 520, 1, dice(99))]
	check(jewels(again[0]) == jewels(again[1]) and again[0].items.size() == again[1].items.size(), "the same dice, the same prize")


func _cores() -> void:
	for row: Array in [[0, SetGearData.CORE], [300, SetGearData.CORE], [349, SetGearData.CORE], [350, Star500Gear.CORE], [499, Star500Gear.CORE], [500, ChaturGear.CORE], [620, ChaturGear.CORE]]:
		check(FoxLoot.core(int(row[0])) == String(row[1]), "★%d gets %s" % row)
		var j := jewels(FoxLoot.rewards(&"warrior", int(row[0]), 0, dice(3)))
		check(int(j.get(String(row[1]), 0)) == 3 and j.size() == 5, "three of them, and of no other core (%s)" % j)


## [kills with a ★500 piece of the own class, with an own-class จตุรเทพ ring / amulet, any other].
func _lucky(items: Array, cls: String, into: Array) -> void:
	for item in items:
		if String(item.kind) == "jewel":
			continue
		if Star500Gear.is_item(item):
			into[0 if String(item.get("class", "")) == cls else 2] += 1
		elif ChaturGear.is_item(item):
			into[1 if String(item.get("class", "")) == cls else 2] += 1


func _odds() -> void:
	var fox := [0, 0, 0]
	var under := [0, 0, 0]
	var slots := {}
	var a := dice(11)
	var b := dice(12)
	# The plain rates, then the New Year festival's x3.
	WorldEvents.festival_enabled = false
	for i in KILLS:
		var got := FoxLoot.rewards(&"archer", 510, 0, a)
		_lucky(got.items, "archer", fox)
		for item in got.items:
			if String(item.kind) != "jewel":
				slots[String(item.slot)] = int(slots.get(String(item.slot), 0)) + 1
		_lucky(UnderworldData.kill_drops(&"archer", true, 0.0, 1.0, b), "archer", under)
	var share := func(row: Array, k: int) -> float: return float(row[k]) / KILLS
	check(absf(share.call(fox, 0) - FoxLoot.PIECE_CHANCE) < 0.01, "a ★500 piece at %.1f%% (%.2f%%)" % [FoxLoot.PIECE_CHANCE * 100.0, share.call(fox, 0) * 100.0])
	check(absf(share.call(fox, 1) - FoxLoot.JEWELRY_CHANCE) < 0.006, "a ring or an amulet at %.1f%% (%.2f%%)" % [FoxLoot.JEWELRY_CHANCE * 100.0, share.call(fox, 1) * 100.0])
	check(int(fox[2]) == 0, "all of the own class (%d others)" % fox[2])
	WorldEvents.festival_enabled = true
	var had := WorldPresence.clock_offset
	WorldPresence.clock_offset = float(WorldEvents.FESTIVAL3_START) + 86400.0 - WorldPlayers.now()
	var fest := [0, 0, 0]
	for i in KILLS:
		_lucky(FoxLoot.rewards(&"archer", 510, 0, a).items, "archer", fest)
	WorldPresence.clock_offset = had
	check(absf(share.call(fest, 0) - FoxLoot.PIECE_CHANCE * 3.0) < 0.015 and absf(share.call(fest, 1) - FoxLoot.JEWELRY_CHANCE * 3.0) < 0.012, "x3 in the New Year festival (%.2f%%, %.2f%%)" % [share.call(fest, 0) * 100.0, share.call(fest, 1) * 100.0])
	check(share.call(fox, 0) > share.call(under, 0) * 1.15 and share.call(fox, 1) > share.call(under, 1) * 5.0, "better than an underworld boss")
	for slot in Star500Gear.SLOTS:
		check(int(slots.get(slot, 0)) > 0, "a %s among them" % slot)
	check(int(slots.get("ring", 0)) > 0 and int(slots.get("amulet", 0)) > 0, "rings and amulets")
	print("own-class odds: ★500 piece fox %.2f%% / underworld boss %.2f%%; ring or amulet fox %.2f%% / underworld boss %.2f%%" % [
		share.call(fox, 0) * 100.0, share.call(under, 0) * 100.0, share.call(fox, 1) * 100.0, share.call(under, 1) * 100.0])


## A Santa box running: the jewels, the cores and the ★500 piece ×N, the orbs as ever.
func _boost() -> void:
	Game.profile.flags[SantaBox.UNTIL] = int(WorldPresence.clock()) + 600
	Game.profile.flags[SantaBox.KIND] = SantaBox.ALL
	Game.profile.flags[SantaBox.MULT] = 3
	check(SantaBox.mult_of("jewel") == 3.0, "a box runs")
	var j := jewels(FoxLoot.rewards(&"warrior", 500, 1, dice(5)))
	check(j == {FoxLoot.ORB: 4, "purple": 75, "pink": 36, "chaos": 75, ChaturGear.CORE: 9}, "×3 jewels and cores, never the orb (%s)" % j)
	var pieces := 0
	var roll := dice(6)
	for i in 4000:
		for item in FoxLoot.rewards(&"warrior", 500, 0, roll).items:
			pieces += 1 if Star500Gear.is_item(item) else 0
	check(absf(pieces / 4000.0 - SantaBox.gear(FoxLoot.PIECE_CHANCE)) < 0.03, "and the piece's chance (%.1f%%)" % (pieces / 40.0))
	for flag in [SantaBox.UNTIL, SantaBox.KIND, SantaBox.MULT]:
		Game.profile.flags.erase(flag)


## Everything goes into the bag and comes back from a save.
func _bag() -> void:
	Game.profile.inv = []
	var orbs := 0
	for rank in 4:
		for item in FoxLoot.rewards(Game.class_id(), 500, rank, dice(40 + rank)).items:
			check(Game.add_item(item), "%s goes into the bag" % ItemData.name_of(item))
		orbs += FoxLoot.orbs(rank)
	check(Game.jewel_count(FoxLoot.ORB) == orbs and orbs == 10, "the orbs stack (%d)" % Game.jewel_count(FoxLoot.ORB))
	Game.profile["mounts"] = {FoxLoot.MOUNT: 2, "thunder_wolf": 1}
	Game.profile["mount"] = FoxLoot.MOUNT
	var saved: Dictionary = Game.profile.duplicate(true)
	check(Game._valid_profile(saved.duplicate(true)), "a profile with them is a valid save")
	var parsed: Variant = JSON.parse_string(JSON.stringify(saved))
	check(parsed is Dictionary and Game._valid_profile((parsed as Dictionary).duplicate(true)), "the JSON round trip too")
	if parsed is Dictionary:
		var back := Game._repair(parsed)
		var count := 0
		for item in back.inv:
			count += int(item.count) if String(item.get("id", "")) == FoxLoot.ORB else 0
		check(count == orbs and back.inv.size() == Game.profile.inv.size(), "the bag comes back whole (%d orbs)" % count)
		check(back.mounts == {FoxLoot.MOUNT: 2, "thunder_wolf": 1} and back.mount == FoxLoot.MOUNT, "and the fox, ridden (%s)" % str(back.mounts))


## The mount takes the orb and a chaos jewel a try, like the others.
func _mount() -> void:
	Game.profile["mounts"] = {}
	Game.profile["mount"] = ""
	Game.profile.inv = [ItemData.jewel(FoxLoot.ORB, 2), ItemData.jewel("chaos", 2)]
	Game.craft_mount(FoxLoot.MOUNT, 0.999)
	check(Game.mount_level(FoxLoot.MOUNT) == 0 and Game.jewel_count(FoxLoot.ORB) == 1 and Game.jewel_count("chaos") == 1, "a miss takes one orb and one chaos jewel")
	Game.craft_mount(FoxLoot.MOUNT, 0.0)
	check(Game.mount_level(FoxLoot.MOUNT) == 1 and Game.active_mount() == FoxLoot.MOUNT and Game.jewel_count(FoxLoot.ORB) == 0, "a hit makes the fox Lv.1")


func _texts() -> void:
	var tells := FoxLoot.drop_text()
	for part: String in [FoxLoot.orb_name() + " 1 ลูกแน่นอน", "4/3/2", "เพชรม่วง 25", "ชมพู 12", "ชาออส 25", "แก่นตามดาว 3 ชิ้น", "500,000", "%s %d" % [RewardShop.POINT_NAME, RewardShop.BOSS_EP], "ชุดดาว 500 25%", ChaturGear.TAG + " 5%"]:
		check(tells.contains(part), "the sign says %s (%s)" % [part, tells])
	for line in FoxShrineData.sign_board().split("\n"):
		check(line.length() <= 105, "a line of the sign stays short (%d: %s)" % [line.length(), line])
	check(FoxShrineData.sign_board().contains(tells), "the shrine's sign carries it")
	var help := FoxLoot.help(FoxLoot.ORB)
	for part: String in [FoxShrineData.TITLE, FoxShrineData.BOSS_NAME, "1%", "4/3/2", "แน่นอน"]:
		check(help.contains(part), "the bag's help says %s (%s)" % [part, help])
	check(FoxLoot.help("wolf_fang") == "", "only the orb's")
	check(FoxLoot.core_text().contains("500+") and FoxLoot.core_text().contains("350+"), "which core at which stars (%s)" % FoxLoot.core_text())


func _player(s: Dictionary) -> Dictionary:
	var place := String(s.place)
	return {"index": int(s.index), "name": String(s.name), "class": String(ClassData.get_class_data(StringName(s["class"])).get("name", "")),
		"level": int(s.level), "stars": int(s.stars), "style": String(WorldPlayers.STYLES.get(String(s.get("voice", s.style)), {}).get("label", "")),
		"doing": String(s.doing), "place": "หมู่บ้าน" if place == "town" else String(ZoneData.get_zone(StringName(place)).get("name", "")) if place != "" else "",
		"guild": WorldPlayers.guild_name(int(s.guild)), "gender": int(s.gender), "inParty": false, "online": true}


## Asked about the fox, world players say its hours, its prizes and its mount, and every
## claim holds (ChatTruth).
func _chat() -> void:
	var asks := {
		"จิ้งจอกเก้าหางเกิดกี่โมง": ["01:00", "22:00"],
		"จิ้งจอกเก้าหางดรอปอะไร": [FoxLoot.orb_name(), "%s%%" % ChatFacts.pct(minf(0.95, 0.25 * WorldEvents.drop_multiplier(WorldPresence.clock()))), "%s%%" % ChatFacts.pct(0.05 * WorldEvents.drop_multiplier(WorldPresence.clock()))],
		"ลูกแก้วจิ้งจอกหาจากไหน": [FoxShrineData.TITLE],
		"จิ้งจอกเก้าหางอยู่ที่ไหน": [FoxShrineData.TITLE],
	}
	var t := maxf(float(FoxLoot.OPEN_UNIX), float(WorldPlayers.START_UNIX)) + 40000.0
	var said := 0
	for i in range(0, WorldPlayers.size()):
		if said >= 12:
			break
		var s := WorldPlayers.state(i, t)
		if not bool(s.online):
			continue
		said += 1
		for text: String in asks:
			var body := {"text": text, "player": _player(s), "hero": {"name": "Fox QA", "class": "darklord", "level": 100, "stars": 420, "guild": ""},
				"history": [], "t": t, "channel": "direct", "hour": WorldEvents.time_of_day(t) / 3600}
			var reply := String(ChatBrain.reply(body).get("reply", ""))
			for part: String in asks[text]:
				check(reply.contains(part), "%s to '%s' says %s (%s)" % [s.name, text, part, reply])
			check(reply.length() <= 160, "it fits the bubble (%d: %s)" % [reply.length(), reply])
			var bad := ChatTruth.verify(reply, {"index": i, "t": t, "hero": body.hero, "place": String(s.place), "online": 1, "said": text})
			check(bad.is_empty(), "'%s' is true: %s" % [reply, bad])
	check(said >= 5, "players to ask (%d)" % said)
	check(ChatFacts.fox_when(t).length() <= ChatFacts.MAX and ChatFacts.fox_loot().length() <= ChatFacts.MAX and ChatFacts.fox_about(t).length() <= ChatFacts.MAX, "the answers fit")
	var open := FoxShrineData.window_at(t)
	check(ChatFacts.fox_next(float(open.from) + 60.0).contains("ตื่นอยู่"), "awake: they say so")
	check(ChatFacts.fox_next(float(open.until) + 60.0).contains("รอบหน้า"), "asleep: the next hour")


func _windows() -> void:
	var n := FoxLoot.first_window()
	check(FoxLoot.opens_at(n) >= float(FoxLoot.OPEN_UNIX) and FoxLoot.opens_at(n - 1) < float(FoxLoot.OPEN_UNIX), "the first window paid is the first to open after the release")
	for k in 9:
		var w := FoxShrineData.window_at(FoxLoot.opens_at(n + k) + 5.0)
		check(int(w.window) == n + k and is_equal_approx(float(w.from), FoxLoot.opens_at(n + k)) and is_equal_approx(float(w.until), FoxLoot.ends_at(n + k)), "window %d is FoxShrineData's" % (n + k))


## The world players: nothing of the fox before OPEN_UNIX; after it an orb for every window
## they took part in, spent a try at a time; the wallet's event points by the same windows.
func _world() -> void:
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	var before := float(FoxLoot.OPEN_UNIX) - 60.0
	var after := float(FoxLoot.OPEN_UNIX) + 5.0 * 86400.0
	WorldPresence.clock_offset = after - WorldPlayers.now()
	WorldPlayers.ensure_until(after)
	WorldGear.clear()
	var strong: Array[int] = []
	for i in WorldPlayers.size():
		var p := WorldPlayers.progress_at(i, after)
		if int(p.stars) >= FoxShrineData.ENTRY_STAR and int(p.level) >= Game.MAX_LEVEL and strong.size() < 60:
			strong.append(i)
	check(strong.size() >= 20, "players strong enough (%d)" % strong.size())
	var last := int(FoxShrineData.window_at(after).window)
	last -= 1 if FoxLoot.ends_at(last) > after else 0
	var windows := 0
	var tries := 0
	var paid := 0
	var first := {}
	for i in strong:
		check(FoxLoot.windows_by(i, before) == 0, "%s was paid for nothing before the map opened" % WorldPlayers.entry(i).name)
		check(not WorldGear.state_at_work(i, WorldPlayers.work_at(i, before)).mounts.has(FoxLoot.MOUNT), "and has no fox")
		var mine := 0
		for n in range(FoxLoot.first_window(), last + 1):
			mine += 1 if FoxLoot.attends(i, n) else 0
		var told := FoxLoot.windows_by(i, after)
		if WorldPlayers.work_at(i, FoxLoot.opens_at(FoxLoot.first_window())) >= WorldGear.work_of_point(Game.MAX_LEVEL + FoxShrineData.ENTRY_STAR):
			check(told == mine, "%s: the windows it took part in (%d, %d)" % [WorldPlayers.entry(i).name, told, mine])
		windows += told
		var sim := WorldGear._sim(i, WorldPlayers.work_at(i, after))
		var used := 0
		for e in sim.events():
			if String(e.get("id", "")) == FoxLoot.MOUNT:
				used += 1
				check(float(e.w) >= WorldPlayers.work_at(i, FoxLoot.ends_at(FoxLoot.first_window())), "no try before the first orb")
		check(int(sim.mats[WorldGear.FOX_SLOT]) >= 0, "never an orb it does not have")
		tries += used
		paid += used + int(sim.mats[WorldGear.FOX_SLOT])
		first[i] = [WorldGear.gear(i, after), sim.live.mounts.duplicate(), told]
		var day := float(WorldEvents.day_of(after)) * 86400.0 - float(WorldPlayers.TZ)
		if WorldPlayers.guild_at(i, Game.MAX_LEVEL) > 0:
			check(int(RewardShop.world_wallet(i, after).ep) % RewardShop.WORLD_EP == (FoxLoot.windows_by(i, day) * FoxLoot.EP) % RewardShop.WORLD_EP, "%s's event points count its windows" % WorldPlayers.entry(i).name)
	check(windows > strong.size() * 3, "they take part (%d windows of %d players)" % [windows, strong.size()])
	check(tries > 0 and paid > 0, "and try for the mount (%d tries of %d orbs)" % [tries, paid])
	print("world: %d players, %d windows, %d orbs earned by their last trip, %d tries" % [strong.size(), windows, paid, tries])
	_away(strong, before, after)
	# From nothing and in another order: the same.
	WorldGear.clear()
	strong.reverse()
	for i in strong:
		var sim := WorldGear._sim(i, WorldPlayers.work_at(i, after))
		check(str([WorldGear.gear(i, after), sim.live.mounts, FoxLoot.windows_by(i, after)]) == str(first[i]), "%s: the same on another device" % WorldPlayers.entry(i).name)
	WorldPresence.clock_offset = 0.0


## A player at the stone hunts nothing: the work it stood there (from when it came till the
## fox slept) is what its stretches leave out, and none before the release.
func _away(strong: Array[int], before: float, after: float) -> void:
	var stood := 0.0
	var played := 0.0
	for i in strong:
		var sim := WorldGear._new_sim(i)
		var early := WorldPlayers.work_at(i, before)
		var upto := WorldPlayers.work_at(i, after)
		var out := 0.0
		var c := 0
		while WorldGear._edge(c + 1) <= upto:
			var w0 := WorldGear._edge(c)
			var w1 := WorldGear._edge(c + 1)
			var share := WorldGear._fox_away(i, sim, w0, w1)
			check(share >= 0.0 and share <= 1.0 and (share == 0.0 or w0 > early), "a share, and none before the release (%.3f)" % share)
			out += share * (w1 - w0)
			c += 1
		var end := WorldGear._edge(c)
		var want := 0.0
		var n := FoxLoot.first_window()
		while WorldPlayers.work_at(i, FoxLoot.comes_at(i, n)) < end and FoxLoot.opens_at(n) < after + 7.0 * 86400.0:
			if FoxLoot.attends(i, n):
				var came := FoxLoot.comes_at(i, n)
				check(came >= FoxLoot.opens_at(n) - FoxShrineData.GATHER and came < FoxLoot.opens_at(n), "it comes while they gather")
				want += maxf(0.0, minf(end, WorldPlayers.work_at(i, FoxLoot.ends_at(n))) - WorldPlayers.work_at(i, maxf(came, float(FoxLoot.OPEN_UNIX))))
			n += 1
		out += sim.away_owed
		check(absf(out - want) < 0.01 * maxf(want, 1.0), "%s: the work it stood at the stone (%.2f, %.2f)" % [WorldPlayers.entry(i).name, out, want])
		stood += out
		played += end - WorldPlayers.work_at(i, float(FoxLoot.OPEN_UNIX))
	check(stood > 0.0, "they do stand there")
	print("away: %.1f%% of their hunting since the release" % (100.0 * stood / played))
