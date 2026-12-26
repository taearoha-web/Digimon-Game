extends Node
## A world player in the hero's party gains level and stars from the party's kills by the
## same rule as a human of its level and stars (the owner's standing rule: the AI plays by
## the human standard). The owner, Lv.100 ★500, took a Lv.100 ★74 member to farm
## ดินแดนเทวาลัย and its stars did not move: its forge trips held its party EXP (WorldPlayers.
## add_exp held everything past its next trip's start, and in the party that trip waits
## PARTY_FORGE_EVERY real minutes), so after a minute or two of the field's EXP it gained
## nothing for over an hour. Now the EXP counts for its level and stars right away (only its
## gear waits for the blacksmith), so over a few real minutes in the top field it climbs
## like a human at ★74 would, and its party card shows it.

var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


## Stars (with the fraction) a human at Lv.100 ★s0 reaches with `exp` EXP (HeroStats.star_need).
static func human_stars(s0: float, exp: float) -> float:
	var s := int(s0)
	var left := exp + (s0 - float(s)) * float(HeroStats.star_need(s))
	while s < Game.PARAGON_MAX and left >= float(HeroStats.star_need(s)):
		left -= float(HeroStats.star_need(s))
		s += 1
	return float(s) + (left / float(HeroStats.star_need(s)) if s < Game.PARAGON_MAX else 0.0)


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	WorldPresence.enabled = true
	Game.new_profile(&"warrior", "ตี้เทวาลัย", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.paragon()["level"] = Game.PARAGON_MAX
	# A Lv.100 player with a few dozen stars, online for the next few hours.
	var who := -1
	var t0 := 0.0
	for day in [1.0, 0.5, 1.5, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0]: # (EXP x3 at the opening: most pass these stars early)
		t0 = float(WorldPlayers.START_UNIX) + day * 86400.0 + 20.0 * 3600.0
		WorldPresence.clock_offset = t0 - WorldPlayers.now()
		for i in WorldPlayers.size():
			var s := WorldPlayers.state(i, t0)
			if bool(s.online) and int(s.level) == Game.MAX_LEVEL and int(s.stars) >= 40 and int(s.stars) <= 120 \
					and WorldPlayers.played_minutes(i, t0 + 9000.0) >= WorldPlayers.played_minutes(i, t0) + 149.0 \
					and String(s.doing) != "errand" and String(s.doing) != "war":
				who = i
				break
		if who >= 0:
			break
	check(who >= 0, "a Lv.100 player of a few dozen stars is online")
	if who < 0:
		_finish()
		return
	check(Game.party_invite(who, true) == "", "it joins the hero's party")
	var name := String(WorldPlayers.entry(who).name)
	var s0 := WorldPlayers.state(who, t0)
	var star0 := float(s0.stars) + float(s0.frac)
	# ดินแดนเทวาลัย: a camp monster of the middle camp (Lv.255), the field's EXP boost
	# (Zone._on_mob_died), and a kill every 3 s (20 a minute) for the ★500 hero.
	var mob_level := 255
	var zone := HeavenRealmData.zone()
	var base := float(MonsterData.stats_for(HeavenMonsters.NORMALS[2], mob_level).exp) * (1.0 + float(zone.gear_star) / 25.0)
	var per_min := 20
	# The member's part of each kill, as a human in its place would get it.
	var part := base * (1.0 + Game.PARTY_EXP_BONUS) / 2.0 * Game.exp_gap_scale(Game.MAX_LEVEL, mob_level)
	print("PACE %s Lv.%d ★%d (frac %.2f) | kill %.0f EXP, member's part %.0f, star_need(%d) %d" % [name, int(s0.level), int(s0.stars), float(s0.frac), base, part, int(s0.stars), HeroStats.star_need(int(s0.stars))])
	var human_exp := 0.0
	var at := {}
	var shown := {}
	var away_minutes := 0
	var trips := 0
	var was_away := false
	var forged_here := 0
	var sig := ""
	var caught_up := true
	for minute in range(1, 151):
		var t := t0 + float(minute) * 60.0
		WorldPresence.clock_offset = t - WorldPlayers.now()
		if Game.party_with_hero(who):
			for k in per_min:
				Game.share_party_exp(base, mob_level)
				human_exp += part
		else:
			away_minutes += 1
		# The world's check (WorldPresence.CHECK, every few seconds) syncs the party.
		Game.party_refresh(t)
		if not Game.in_party(who):
			print("PACE minute %d: %s left the party" % [minute, name])
			break
		var away := Game.party_away(who)
		if away:
			# (It comes back to keep hunting with us, whatever its own roll: FORGE_BACK.)
			Game.party_forge[who]["back"] = true
			if not was_away:
				trips += 1
		var m: Dictionary = Game.party()[Game.world_party.find(who)]
		var now_sig := WorldPlayers.gear_signature(m)
		# Its + rises only at the blacksmith: no new gear while it hunts with us.
		if not away and not was_away and sig != "" and now_sig != sig:
			forged_here += 1
		if was_away and not away:
			# Back from the blacksmith: its gear caught up with its party EXP there.
			caught_up = caught_up and WorldPlayers.held_work(who) == 0.0 and not m.has("gear_work")
			print("PACE minute %3d: back from the blacksmith, held %.1f, work %.1f" % [minute, WorldPlayers.held_work(who), WorldPlayers.work_at(who, t)])
		sig = now_sig
		was_away = away
		if minute in [1, 2, 3, 5, 10, 20, 30, 60, 75, 90, 120, 150]:
			var s := WorldPlayers.state(who, t)
			at[minute] = float(s.stars) + float(s.frac)
			shown[minute] = int(m.get("stars", 0))
			print("PACE minute %3d: member ★%.2f (card ★%d, %s) | human ★%.2f | held %.1f, away %d min" % [minute, float(at[minute]), int(shown[minute]),
				"away" if away else "here", human_stars(star0, human_exp), WorldPlayers.held_work(who), away_minutes])
	# Within a few real minutes it gains stars at the human rate (from its own part of the
	# same kills; the human reading is of the same EXP).
	if at.has(5):
		var human5 := human_stars(star0, part * float(per_min) * 5.0)
		var gained := float(at[5]) - star0
		check(gained > 1.0 and absf(float(at[5]) - human5) <= 0.05 * (human5 - star0) + 0.05, "in 5 minutes it gains ★%.2f, a human ★%.2f" % [gained, human5 - star0])
		check(int(shown[5]) == int(floor(float(at[5]))), "its party card shows ★%d (★%d)" % [int(shown[5]), int(floor(float(at[5])))])
	check(forged_here == 0, "its gear moved only at the blacksmith (%d changes while hunting)" % forged_here)
	check(trips >= 1 and caught_up, "its forge trip still comes on its spacing (%d trips, %d min away) and catches its gear up (%s)" % [trips, away_minutes, caught_up])
	check(at.has(150), "it stays in the party the whole run")
	if at.has(150):
		check(float(at[150]) > float(at[90]) + 1.0 and float(at[60]) > float(at[30]) + 1.0 and float(at[30]) > float(at[10]) + 1.0, "it keeps climbing, trips and all (★%.1f at 10 min, ★%.1f at 30, ★%.1f at 60, ★%.1f at 90, ★%.1f at 150)" % [float(at[10]), float(at[30]), float(at[60]), float(at[90]), float(at[150])])
	Game.dismiss_party()
	WorldPresence.clock_offset = 0.0
	_finish()


func _finish() -> void:
	print("PARTY STAR PACE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)
