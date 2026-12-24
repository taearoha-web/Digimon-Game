extends Node
## The world players grow their characters like keen players do, truly and the same on
## every device (WorldGear, WorldPlayers.skill_ranks; headless):
## - enhancing: the + of what they wear follows the forge's own odds
##   (ItemData.enhance_chance) on the jewels their kills dropped; +15 is for the long-time
##   top players, nobody early, never everyone;
## - skills: their ranks grow by use over their play (WorldPlayers.skill_ranks, SkillBook),
##   ★1..★5, and only ever go up;
## - no gems: the gem system is gone, so no piece they wear carries gems or sockets, and
##   neither their card nor their chat speaks of any;
## - it all reaches their power (the guild war's fighter sheet), their card and their chat.
##   godot --headless --path . res://tests/integration/world_growth_test.tscn
var failures := 0
var checks := 0
const DAYS := [6.0, 15.0, 30.0, 60.0, 120.0, 200.0]


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _t(day: float) -> float:
	return float(WorldPlayers.START_UNIX) + day * 86400.0


func _power(i: int, t: float) -> float:
	return GuildWarData.power_of(HeroStats.compute(WorldPlayers.profile(WorldPlayers.member(i, t))))


func _ready() -> void:
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	WorldGear.clear()
	# The clock on the world's fourth day, whatever the real date: the roster then holds the
	# founders and the first newcomers (it grows by a dozen a day, and every one more is
	# another 200 days of forging to work out).
	WorldPresence.clock_offset = _t(3.0) - WorldPlayers.now()
	Game.new_profile(&"warrior", "Growth QA")
	var sample: Array[int] = []
	for i in range(0, WorldPlayers.size(), 6):
		if _t(3.0) >= WorldPlayers.joined_at(i):
			sample.append(i)
	_growth(sample)
	_odds(sample)
	_reach()
	_determinism(sample)
	print("WORLD GROWTH: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


func _growth(sample: Array[int]) -> void:
	var no_gems := true
	var skill_up := true
	var skill_true := true
	var power_up := true
	var grew := 0
	var plus15_early := 0
	var plus15_late := 0
	var late_n := 0
	for i in sample:
		var job := String(WorldPlayers.entry(i)["class"])
		var last_stars := -1
		var last_power := 0.0
		var first_power := 0.0
		for d in DAYS:
			var t := _t(d)
			var s := WorldPlayers.state(i, t)
			var equip := WorldPlayers.equip(WorldPlayers.member(i, t))
			var gear := WorldGear.gear(i, t)
			for slot in equip:
				var item: Dictionary = equip[slot]
				no_gems = no_gems and not item.has("gems") and not item.has("sockets")
			# Skills: use ranks (no skill points any more), ★1..★5 each.
			var cls := StringName(String(s["class"]))
			# (The Ascension's skills and points once it has won the trial, ascended_at.)
			var won := WorldPlayers.ascended_at(i, t)
			var ranks := WorldPlayers.skill_ranks(cls, int(s.level), int(s.stars), won, float(s.get("frac", 0.0)))
			var stars := 0
			for id in ranks:
				stars += int(ranks[id])
				skill_true = skill_true and int(ranks[id]) >= 1 and int(ranks[id]) <= SkillRank.MAX
			var sum := WorldPlayers.skill_summary(i, t)
			skill_true = skill_true and int(sum.stars) == stars and int(sum.skills) == ranks.size()
			if String(s["class"]) == job:
				skill_up = skill_up and stars >= last_stars
				last_stars = stars
			var power := _power(i, t)
			power_up = power_up and power >= last_power * 0.93
			last_power = maxf(last_power, power)
			if first_power <= 0.0:
				first_power = power
			if is_equal_approx(d, DAYS[1]) and int(gear.weapon.plus) >= ItemData.MAX_PLUS:
				plus15_early += 1
			if is_equal_approx(d, DAYS[-1]):
				late_n += 1
				plus15_late += 1 if int(gear.weapon.plus) >= ItemData.MAX_PLUS else 0
		grew += 1 if last_power > first_power * 1.5 else 0
	print("world_growth_test: %d players; weapon +15 at day %d: %d, at day %d: %d of %d" % [sample.size(),
		int(DAYS[1]), plus15_early, int(DAYS[-1]), plus15_late, late_n])
	check(sample.size() >= 15, "a sample of players (%d)" % sample.size())
	check(no_gems, "no piece a world player wears carries gems or sockets (the gem system is gone)")
	check(skill_true, "skill stars: 1 to 5 each, from use, as the card shows them")
	check(skill_up, "skill stars only go up")
	check(power_up and grew >= sample.size() * 2 / 3, "their power grows with time (%d of %d grew by half or more)" % [grew, sample.size()])
	# The race for the top (WorldGear.ZEAL): the keen forgers reach +15 within weeks.
	check(plus15_late > 0 and plus15_late >= plus15_early, "the long-time players forge their weapons to +15 (%d of %d; %d by day %d)" % [plus15_late, late_n, plus15_early, int(DAYS[1])])


## The forge's odds, counted over the sample's life so far.
func _odds(sample: Array[int]) -> void:
	var tries := {}
	var made := {}
	var jumps := true
	for i in sample:
		for e in WorldGear.events(i, WorldPlayers.joined_at(i) - 1.0, _t(DAYS[-1])):
			var kind := String(e.kind)
			if kind == "enhance_ok" or kind == "enhance_fail":
				var from := int(e.from)
				tries[from] = int(tries.get(from, 0)) + 1
				if kind == "enhance_ok":
					made[from] = int(made.get(from, 0)) + 1
					jumps = jumps and int(e.to) == from + 1 and int(e.to) <= ItemData.MAX_PLUS
	var ok := true
	var line := ""
	for from in range(0, ItemData.MAX_PLUS):
		var n := int(tries.get(from, 0))
		if n < 400:
			continue
		var rate := float(int(made.get(from, 0))) / float(n)
		var want := ItemData.enhance_chance(from)
		line += " +%d %.2f/%.2f(%d)" % [from, rate, want, n]
		ok = ok and absf(rate - want) < 0.05
	print("world_growth_test: enhance success / the forge's odds (tries):%s" % line)
	check(ok and line != "", "enhancing succeeds at the forge's own odds")
	check(jumps, "a success is one + at a time, up to +%d" % ItemData.MAX_PLUS)


## It reaches the fighter sheet, the card and the chat, none of which speaks of gems.
func _reach() -> void:
	var t := _t(120.0)
	var who := -1
	for i in WorldPlayers.size():
		if t >= WorldPlayers.joined_at(i) and int(WorldPlayers.state(i, t).level) >= Game.MAX_LEVEL:
			who = i
			break
	check(who >= 0, "someone is at Lv.100 by day 120")
	if who < 0:
		return
	var card := PlayerCard.gear_lines(who, t)
	check(not card.replace("สร้อยอัญมณี", "").contains("อัญมณี"), "the card shows no gems (%s)" % card)
	check(card.contains("สกิล: "), "the card shows its skill stars (%s)" % card)
	var fighter := WorldPlayers.fighter(who, t)
	var clean := true
	for slot in fighter.profile.equip:
		clean = clean and not (fighter.profile.equip[slot] as Dictionary).has("gems") and not (fighter.profile.equip[slot] as Dictionary).has("sockets")
	check(clean, "its guild war fighter wears no gems or sockets")
	var s := WorldPlayers.state(who, t)
	var player := {"index": who, "name": String(s.name), "class": "", "level": int(s.level), "stars": int(s.stars), "style": "", "doing": "hunt", "place": "", "guild": "", "gender": 0, "inParty": false}
	var said := String(ChatBrain.reply({"text": "ฝังอัญมณีอะไรไว้บ้าง", "player": player, "hero": {"name": "x", "level": 60, "stars": 0}, "history": [], "t": t, "channel": "direct"}).reply)
	check(not said.contains("เม็ด") and not said.contains("ฝัง"), "asked about gems, it claims none (%s)" % said)
	var sig := WorldGear.signature_at_work(who, WorldPlayers.work_at(who, t))
	var no_gem_part := true
	for part in sig.split(","):
		no_gem_part = no_gem_part and not part.begins_with("g:")
	check(no_gem_part, "its gear signature carries no gems (%s)" % sig)


## The same on every device: worked out again from nothing, and whatever was read first.
func _determinism(sample: Array[int]) -> void:
	var t := _t(90.0)
	var before := {}
	for i in sample:
		before[i] = [WorldGear.signature_at_work(i, WorldPlayers.work_at(i, t)), JSON.stringify(WorldGear.gear(i, t))]
	WorldGear.clear()
	var same := true
	for k in range(sample.size() - 1, -1, -1):
		var i := sample[k]
		# Another device read a later day first.
		WorldGear.gear(i, _t(150.0))
		same = same and before[i][0] == WorldGear.signature_at_work(i, WorldPlayers.work_at(i, t)) and before[i][1] == JSON.stringify(WorldGear.gear(i, t))
	check(same, "gear and + are the same worked out again, in another order")
	var names := {}
	for kind in WorldGear.KINDS:
		names[kind] = true
	var known := true
	for i in sample:
		for e in WorldGear.events(i, _t(80.0), _t(90.0)):
			known = known and names.has(String(e.kind))
	check(known, "every event is of a known kind")
