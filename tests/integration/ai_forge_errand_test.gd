extends Node
## Every world player does its enhancing at the village's blacksmith, like a real player
## (WorldGear's forge trips, WorldPlayers.forge_errand): a + only ever rises while it stands
## at the blacksmith on an "enhance" errand (a stall keeper too), the chat's forge news
## tells of what happened there, the pace of its gear stays what it was before the trips
## (within REL of the reference the forge reached when it forged anywhere), and a member of
## the hero's party whose trip comes due says so in the party chat, goes to the village
## (seen at the blacksmith), and then by a roll of its own comes back or says goodbye.
##   godot --headless --path . res://tests/integration/ai_forge_errand_test.tscn
var failures := 0
var checks := 0
var failed: PackedStringArray = []
var main: Node
const DAY := 86400.0
## How far the gear's pace may stray from the reference.
const REL := 0.1
## The forge's kinds (all done at the blacksmith; the 100★ wings' craft is a wings_up with
## the key "sw", a drop's wings_up has another).
const FORGE_KINDS := ["enhance_ok", "enhance_fail", "set_piece", "set_fail", "divine_fail", "tier_up", "tier_fail", "wings_fail", "mount_up", "mount_fail"]
## The forge's pace before the trips (WorldGear forging every stretch wherever it was):
## the mean over the players of _work_sample of the + of the five enhanced slots, the set
## pieces, the mount (its place in MountData.ORDER x10 + its level) and the wings tier, at
## these works (probe minutes).
## Read again for the 5 Dec 2026 reopening (WorldPlayers.START_UNIX): the first reference
## (the 22 Nov opening) had the third festival's x3 in the world's days 2-9 (fewer kills a
## probe minute, quicker days), which the new world opens after; from the old opening the
## same code still reads within REL of it (+ 65.96 / mount 12.09 at work 150, set 2.70 on
## day 5, 5.90 on day 10).
## Read again for the blacksmith's tier upgrade resetting the + (GearUpgrade.upgraded: the
## new piece starts at +0; 5 Dec 2026): the mid-ladder + falls while upgraded pieces are
## enhanced anew (work 1000: 71.43 → 63.92, work 2500: 73.40 → 56.78, day 5: 72.52 → 66.35,
## day 10: 70.12 → 50.23) and the set pieces of day 10 come later (4.60 → 3.08: a divine
## piece upgraded from ★200 starts at +0 and needs its +10 first); the early and late
## readings did not move.
## Read again on 24 Dec 2026, for the opening of 25 Dec:
## - the mounts: all six are equal in odds (1%) since 22 Dec, so the best in ORDER says less
##   than it did (20.83 → 12.78 at work 1000);
## - the days: a hardcore player works at twice the pace it did when they were read (STYLES
##   eff 0.23 → 0.46, in the live build of 22 Dec). At half of today's work days 5, 10 and 20
##   still read + 67.62 / 48.80 / 72.37 and 0 / 2.75 / 6.00 pieces, as the old table did: the dip
##   where the + starts anew on the upgraded pieces is on day 5 now, not on day 10;
## - the + at work 2500, the bottom of that dip (56.78 → 50.53): it already read 49.84 in the
##   live build of 22 Dec; what moved it was not traced.
## Read again on 27 Dec 2026 (the live build of 26 Dec read the same):
## - the mounts (12.78 → 10.68 at work 1000): of equally strong ones a world player rides the
##   one it likes, no longer the last in ORDER (WorldGear._best_mount);
## - the days: EXP and drops are x3 from the opening until New Year (WorldEvents), so the
##   dip of the upgraded pieces falls on day 2 and all six pieces are there by day 5.
## The set slots from work 12000 on read as before once a จตุรเทพ piece counts (_filled).
const BY_WORK := {
	150.0: [65.49, 0.0, 9.59, 0.64],
	400.0: [65.61, 0.0, 9.93, 1.00],
	1000.0: [66.89, 0.0, 10.68, 2.00],
	2500.0: [51.29, 5.37, 10.95, 2.11],
	6000.0: [74.86, 6.00, 11.30, 3.40],
	12000.0: [75.00, 6.00, 11.63, 4.00],
	25000.0: [75.00, 6.00, 12.00, 4.00],
}
## The same for the first 60 hardcore roster players by real days: [+, set pieces].
const BY_DAY := {1.0: [72.68, 0.0], 2.0: [58.60, 5.08], 5.0: [75.00, 6.00], 10.0: [74.95, 6.00], 20.0: [75.00, 6.00]}


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		failed.append(message)
		printerr("FAIL: ", message)


func _ready() -> void:
	WorldEvents.festival_enabled = false
	WorldPlayers.clear_bonus()
	WorldPlayers.reset_roster()
	WorldGear.clear()
	_trips()
	_only_at_forge()
	_sampled()
	_chat()
	_pace()
	await _party()
	for message in failed:
		print("FAILED: ", message)
	print("AI FORGE ERRAND: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


static func _t(days: float) -> float:
	return float(WorldPlayers.START_UNIX) + days * DAY


## A sample of the world: hardcore roster players, a stall keeper or two, and newcomers.
func _sample() -> Array[int]:
	WorldPlayers.ensure_until(_t(6.0))
	var out: Array[int] = []
	var afk := 0
	for i in WorldPlayers.size():
		var style := String(WorldPlayers.entry(i).style)
		if style == "afk" and afk < 2:
			afk += 1
			out.append(i)
		elif i % 9 == 0:
			out.append(i)
	return out


## The trips: one in each cell of a player's work, inside it, ERRAND_MIN..ERRAND_MAX real
## minutes long at its pace, the same however they are read.
func _trips() -> void:
	# Laid out at the plain pace, where the pace is the work (festival off, no Santa box and
	# no candy: WorldGear.forge_pace), so a trip's work over the player's rate is its minutes.
	Candy.ai_on = false
	WorldGear.clear()
	var ok := true
	var hold_ok := true
	for i in [0, 3, 7]:
		var every := WorldGear.forge_every(i)
		var rate := WorldPlayers.efficiency(i) * (1.0 + WorldParties.taste(i) * WorldParties.EXP_BONUS)
		for k in 20:
			var win := WorldGear.forge_window(i, k)
			var a := float(win[0])
			var b := float(win[1])
			var cell := WorldGear.forge_cell(i, k)
			var minutes := (b - a) / rate
			ok = ok and a > float(cell[0]) and b < float(cell[0]) + float(cell[1]) and minutes >= WorldPlayers.ERRAND_MIN - 0.01 and minutes <= WorldPlayers.ERRAND_MAX + 0.01
			ok = ok and WorldGear.forge_cell_of(i, (a + b) * 0.5) == k and int(WorldGear.forge_trip_at(i, (a + b) * 0.5)[0]) == k
			ok = ok and int(WorldGear.forge_trip_at(i, a - 0.001 * every)[0]) == -1 and int(WorldGear.forge_trip_at(i, b)[0]) == -1
			# The party EXP stops at the trip's start, and goes on once it is behind it.
			hold_ok = hold_ok and is_equal_approx(WorldGear.forge_hold(i, a - 0.5 * (a - float(cell[0]))), a)
			hold_ok = hold_ok and is_equal_approx(WorldGear.forge_hold(i, (a + b) * 0.5), (a + b) * 0.5)
			hold_ok = hold_ok and WorldGear.forge_hold(i, b + 0.0001) > b
		check(is_equal_approx(float(WorldGear.forge_cell(i, WorldGear.FORGE_EARLY)[1]), every) and is_equal_approx(float(WorldGear.forge_cell(i, 0)[1]), every * 0.5), "a new player's first trips come twice as often")
	check(ok, "each trip lies inside its cell, %.1f-%.1f real minutes long at the player's pace" % [WorldPlayers.ERRAND_MIN, WorldPlayers.ERRAND_MAX])
	check(hold_ok, "party EXP is held at a trip's start and goes on after it")
	# Under the candies (every minute played from the first one found, x Candy.EXP the work:
	# WorldPlayers.candy_work) a trip is as many real minutes: twice the work, not half the
	# time (the pace table counts them as it does the Santa boxes' hours).
	Candy.ai_on = true
	WorldGear.clear()
	var real_ok := true
	var lengths: Array[String] = []
	for i in [0, 3, 7]:
		var speed := WorldPlayers.efficiency(i) * (1.0 + WorldParties.taste(i) * WorldParties.EXP_BONUS) * Candy.EXP
		var from := WorldPlayers.candy_from_work(i)
		for k in 20:
			var win := WorldGear.forge_window(i, k)
			if float(win[0]) < from:
				continue
			var minutes := (float(win[1]) - float(win[0])) / speed
			real_ok = real_ok and minutes >= WorldPlayers.ERRAND_MIN - 0.01 and minutes <= WorldPlayers.ERRAND_MAX + 0.01
			if lengths.size() < 4:
				lengths.append("%.1f" % minutes)
	check(real_ok, "under the candies a trip is still %.1f-%.1f real minutes long (%s)" % [WorldPlayers.ERRAND_MIN, WorldPlayers.ERRAND_MAX, ", ".join(lengths)])


## Every forge event (the +, the set pieces, the 100★ wings' craft, the mount) of the sample
## over six days falls while its player stands at the blacksmith on an "enhance" errand.
func _only_at_forge() -> void:
	var forged := 0
	var away := 0
	var keepers := 0
	var rose := 0
	var first_bad := ""
	for i in _sample():
		for d in 6:
			for e in WorldGear.events(i, _t(float(d)), _t(float(d + 1))):
				var kind := String(e.kind)
				# (A divine piece upgraded from the worn ★200 piece is forged there too: "up".)
				if kind not in FORGE_KINDS and not (kind == "wings_up" and String(e.get("key", "")) == "sw") and not (kind == "divine_piece" and bool(e.get("up", false))):
					continue
				forged += 1
				rose += 1 if kind == "enhance_ok" else 0
				# (The event's moment is read to the second: one at the very end of a session
				# may fall a second after it.)
				var at := float(e.at)
				var here := _at_forge(i, at) or _at_forge(i, at - 1.0)
				if not here:
					away += 1
					if first_bad == "":
						var st := WorldPlayers.state(i, at)
						first_bad = "%s %s at %.0f: %s %s" % [WorldPlayers.entry(i).name, kind, at, st.doing, st.errand]
				elif WorldPlayers.in_town_style(i):
					keepers += 1
	print("ai_forge_errand_test: %d forge events (%d +1), %d away from the blacksmith, %d of stall keepers" % [forged, rose, away, keepers])
	check(forged > 2000 and rose > 500, "the sample forges a lot in six days (%d events, %d +1)" % [forged, rose])
	check(away == 0, "every forging happens at the blacksmith on an enhance errand (%d away: %s)" % [away, first_bad])
	check(keepers > 0, "stall keepers leave their stall to forge at the blacksmith too (%d)" % keepers)


func _at_forge(i: int, at: float) -> bool:
	var s := WorldPlayers.state(i, at)
	if not (String(s.doing) == "errand" and String(s.errand) == "enhance" and String(s.place) == "town"):
		return false
	var sess := WorldPlayers.session_at(i, at)
	var run := WorldPlayers.errand_at(i, float(sess[0]), float(sess[1]), at) if not sess.is_empty() else {}
	return not run.is_empty() and float(run.from) <= at and at < float(run.until)


## The + read off the clock every few seconds: whenever it rose, the player was at the
## blacksmith (the gear a card or a fight reads, not only the events).
func _sampled() -> void:
	var rises := 0
	var away := 0
	var seen := 0
	for i in [0, 9, 18]:
		var t := _t(0.0) + 600.0
		var last := -1
		var last_t := t
		while t < _t(0.0) + 8.0 * 3600.0:
			if WorldPlayers.session_at(i, t).is_empty():
				t += 60.0
				last = -1
				continue
			var g := WorldGear.gear(i, t)
			var sum := 0
			for slot in WorldGear.ENHANCE_SLOTS:
				sum += int((g[slot] as Dictionary).get("plus", 0))
			if last >= 0 and sum > last:
				rises += 1
				var a := WorldPlayers.state(i, last_t)
				var b := WorldPlayers.state(i, t)
				var at_forge := func(s: Dictionary) -> bool: return String(s.doing) == "errand" and String(s.errand) == "enhance"
				if not (at_forge.call(a) or at_forge.call(b)):
					away += 1
			seen += 1 if String(WorldPlayers.state(i, t).errand) == "enhance" else 0
			last = sum
			last_t = t
			t += 5.0
	check(rises > 3 and away == 0, "the worn + read every 5 s only rises at the blacksmith (%d rises, %d away)" % [rises, away])
	check(seen > 0, "the players are seen on their enhance errands (%d samples)" % seen)


## The world chat's forge news (ChatThreads.news: the latest enhance) tells of a + made at
## the blacksmith.
func _chat() -> void:
	var told := 0
	var right := 0
	for i in _sample().slice(0, 30):
		for k in 40:
			var t := _t(0.5 + float(k) * 0.1)
			var ok: Dictionary = ChatThreads.news(i, t).get("enhance_ok", {})
			if ok.is_empty():
				continue
			told += 1
			# (The chat's news comes without the second it happened: the same event, timed.)
			var ev := WorldGear.last_event(i, t, "enhance_ok", ChatThreads.window())
			var same: bool = String(ev.get("slot", "")) == String(ok.slot) and int(ev.get("to", -1)) == int(ok.to)
			right += 1 if same and (_at_forge(i, float(ev.at)) or _at_forge(i, float(ev.at) - 1.0)) else 0
	check(told > 5 and right == told, "the chat's enhance news is of a + made at the blacksmith (%d / %d)" % [right, told])


## The gear's pace by work (the trips only move when the forging happens) and by real days.
func _pace() -> void:
	# As the reference was read: the world as it runs (the festival on, though since the
	# 5 Dec reopening the third festival lies before the world), without the world players'
	# Santa boxes (their boosts move the pace by design: an EXP hour is more work on the
	# same kills; santa_box_test checks them).
	WorldEvents.festival_enabled = true
	SantaBox.ai_on = false
	SantaBox.ai_reset()
	# (Nor the candies and the map plan's finds, which came after the reference too: Candy.ai_on,
	# WorldGear.plan_on; map_ai_test holds those to a person's.)
	Candy.ai_on = false
	WorldGear.plan_on = false
	WorldGear.clear()
	WorldPlayers.ensure_until(_t(20.0))
	var ps: Array[int] = []
	var n_all := WorldPlayers.size()
	for i in range(0, n_all, maxi(1, n_all / 80)):
		ps.append(i)
	for w: float in BY_WORK:
		var got := _work_sample(ps, w)
		var want: Array = BY_WORK[w]
		print("ai_forge_errand_test pace at work %.0f: + %.2f (was %.2f), set %.2f (%.2f), mount %.2f (%.2f), wings %.2f (%.2f)" % [w, got[0], want[0], got[1], want[1], got[2], want[2], got[3], want[3]])
		for k in 4:
			if float(want[k]) > 0.5:
				check(absf(float(got[k]) - float(want[k])) <= REL * float(want[k]), "the forge's pace at work %.0f stays near what it was (%s: %.2f, was %.2f)" % [w, ["+", "set", "mount", "wings"][k], got[k], want[k]])
	var hard: Array[int] = []
	for i in WorldPlayers.ROSTER.size():
		if String(WorldPlayers.entry(i).style) == "hardcore" and not WorldPlayers.entry(i).has("join"):
			hard.append(i)
		if hard.size() >= 60:
			break
	for d: float in BY_DAY:
		var plus := 0.0
		var sets := 0.0
		for i in hard:
			var g := WorldGear.gear(i, _t(d))
			for slot in WorldGear.ENHANCE_SLOTS:
				plus += float(int((g[slot] as Dictionary).get("plus", 0)))
			sets += float(_filled(g))
		plus /= float(hard.size())
		sets /= float(hard.size())
		var want: Array = BY_DAY[d]
		print("ai_forge_errand_test pace on day %.0f: + %.2f (was %.2f), set %.2f (%.2f)" % [d, plus, want[0], sets, want[1]])
		check(absf(plus - float(want[0])) <= REL * float(want[0]), "the + on day %.0f stays near what it was (%.2f, was %.2f)" % [d, plus, want[0]])
		# (The set pieces on their steep climb, days 5-10, a little more: one find made
		# between two trips is forged on the next stretch's.)
		if float(want[1]) > 0.5:
			check(absf(sets - float(want[1])) <= 1.5 * REL * float(want[1]), "the set pieces on day %.0f stay near what they were (%.2f, was %.2f)" % [d, sets, want[1]])
	SantaBox.ai_on = true
	SantaBox.ai_reset()
	Candy.ai_on = true
	WorldGear.plan_on = true
	WorldEvents.festival_enabled = false
	WorldGear.clear()


## The slots with a 250★ set piece or what takes one over: a ชุดมังกรฟ้า (★350), a ชุดเทวาลัย
## or a จตุรเทพ (★500) piece.
static func _filled(g: Dictionary) -> int:
	return mini(int(g.set_pieces) + int(g.get("sky_pieces", 0)) + int(g.heaven_pieces) + int(g.get("chatur_pieces", 0)), SetGearData.SLOTS.size())


static func _work_sample(ps: Array[int], w: float) -> Array:
	var out := [0.0, 0.0, 0.0, 0.0]
	for i in ps:
		var g := WorldGear.gear_at_work(i, w)
		for slot in WorldGear.ENHANCE_SLOTS:
			out[0] += float(int((g[slot] as Dictionary).get("plus", 0)))
		out[1] += float(_filled(g))
		# (The field mounts' craft: the best of MountData.ORDER it has, whichever it rides;
		# มังกรฟ้าเทพ's egg comes from the isle alone.)
		var owned: Dictionary = WorldGear.state_at_work(i, w).get("mounts", {})
		for m in range(MountData.ORDER.size() - 1, -1, -1):
			if int(owned.get(MountData.ORDER[m], 0)) > 0:
				out[2] += float(m * 10 + int(owned[MountData.ORDER[m]]))
				break
		out[3] += float(mini(int(g.wings.tier), WorldGear.WTIER_DRAGON))
	for k in 4:
		out[k] /= float(ps.size())
	return out


# --- The hero's party ---------------------------------------------------------------

var _party_lines: Array = []


func _on_chat(channel: String, speaker: String, text: String, _color: Color) -> void:
	if channel == "party":
		_party_lines.append([speaker, text])


## Two members whose trips come due soon, one that will come back and one that will not
## (Game.FORGE_BACK's roll), each online for a while yet: [[i, t], [i, t]] or [].
func _members_due() -> Array:
	var t := _t(1.0)
	while t < _t(5.0):
		var found := {}
		# (The fixed roster: the newcomers come and go with the roster read.)
		for i in WorldPlayers.ROSTER.size():
			if WorldPlayers.in_town_style(i) or not WorldParties.party_of(i, t).is_empty():
				continue
			var s := WorldPlayers.session_at(i, t)
			if s.is_empty() or float(s[1]) - t < 3600.0 or WorldPlayers.on_forge_trip(i, t):
				continue
			var w := WorldPlayers.work_at(i, t)
			var start := WorldGear.forge_hold(i, w)
			if start - w > 2.0 or start - w < 0.01:
				continue
			var trip := int(WorldGear.forge_trip_at(i, start)[0])
			var back := hash("forge_back|%s|%d" % [WorldPlayers.entry(i).name, trip]) % 100 < Game.FORGE_BACK
			if not found.has(back):
				found[back] = [i, t]
			if found.size() == 2:
				return [found[true], found[false]]
		t += 1800.0
	return []


func _party() -> void:
	var due := _members_due()
	check(due.size() == 2, "two world players' forge trips come due while they are online")
	if due.size() < 2:
		return
	var back_i: int = due[0][0]
	var bye_i: int = due[1][0]
	var t0: float = due[0][1]
	WorldPresence.enabled = true
	GameSettings.show_world_players = true
	GameSettings.quality = 2
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	GameSettings.quality = 2
	Game.channel_chat.connect(_on_chat)
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	# (The title screen puts any hero aside: the test's own hero is made once it is gone.)
	Game.new_profile(&"warrior", "ForgeQA", FaceKit.default_look())
	Game.profile.level = 30
	Game.profile.party = []
	Game.playing = true
	WorldPresence.clock_offset = t0 - WorldPlayers.now()
	await main.go(&"meadow", true)
	await get_tree().create_timer(0.5).timeout
	var ja := Game.party_invite(back_i, true)
	var jb := Game.party_invite(bye_i, true)
	check(ja == "" and jb == "", "both join the hero's party (%s %s)" % [ja, jb])
	await get_tree().create_timer(0.5).timeout
	var zone: Zone = main.zone
	check(_companion(zone, back_i) != null and _companion(zone, bye_i) != null, "both walk with the hero in the field")
	# The party's kills: its EXP carries each up to its trip's start and no further (the
	# rest is held), and no + comes of it in the party.
	var t := WorldPresence.clock()
	var before := {}
	# Just joined: however much the party's kills give, its trip waits for its real spacing
	# (WorldPlayers.PARTY_FORGE_EVERY minutes of play in the party), it keeps hunting with us.
	for i in [back_i, bye_i]:
		var s0 := WorldPlayers.state(i, t)
		for k in 60:
			WorldPlayers.add_exp(i, 50000.0, int(s0.level), int(s0.stars))
		check(not WorldPlayers.on_forge_trip(i, t) and WorldPlayers.held_work(i) > 0.0, "%s, just in the party, does not go forging minutes after joining (EXP held %.1f)" % [WorldPlayers.entry(i).name, WorldPlayers.held_work(i)])
	Game.party_refresh(t)
	check(not Game.party_forge.has(back_i) and not Game.party_forge.has(bye_i), "both stay hunting with the hero")
	# Its usual cadence of play in the party later: the trip comes due.
	for i in [back_i, bye_i]:
		var key := String(WorldPlayers.entry(i).name)
		WorldPlayers.paused[key] = float(WorldPlayers.paused[key]) - WorldPlayers.PARTY_FORGE_EVERY
	for i in [back_i, bye_i]:
		before[i] = WorldPlayers.gear_signature(WorldPlayers.member(i, t))
		var s := WorldPlayers.state(i, t)
		for k in 60:
			WorldPlayers.add_exp(i, 50000.0, int(s.level), int(s.stars))
		check(WorldPlayers.on_forge_trip(i, t) and WorldPlayers.held_work(i) > 0.0, "%s's party EXP stops at its forge trip (the rest held: %.1f)" % [WorldPlayers.entry(i).name, WorldPlayers.held_work(i)])
		check(String(WorldPlayers.gear_signature(WorldPlayers.member(i, t))) == String(before[i]), "%s forged nothing in the party" % WorldPlayers.entry(i).name)
	_party_lines.clear()
	Game.party_refresh(t)
	await get_tree().create_timer(0.5).timeout
	# (Its schedule resumed as it left: read from then on.)
	t = WorldPresence.clock()
	for i in [back_i, bye_i]:
		var name := String(WorldPlayers.entry(i).name)
		var s := WorldPlayers.state(i, t)
		check(Game.in_party(i) and Game.party_away(i) and Game.party_forge.has(i), "%s goes on its forge trip and stays in the party" % name)
		check(Game.party_dimmed(i), "%s's party card is dimmed while it is not in the hero's map" % name)
		check(_said(name, PartyTalk.FORGE_GO_LINES), "%s says in the party chat it goes to forge (%s)" % [name, _party_lines])
		check(String(s.doing) == "errand" and String(s.errand) == "enhance" and String(s.place) == "town", "%s is on its way to the blacksmith (%s %s)" % [name, s.doing, s.errand])
		check(_companion(zone, i) == null and not _shown(i), "%s is gone from the field" % name)
	check(Game.party_invite(back_i) != "", "asked again while at the blacksmith it is in the party already")
	# The party's kills while they are away: no part of the EXP for them.
	var w_away := {}
	for i in [back_i, bye_i]:
		w_away[i] = WorldPlayers.work_at(i, t)
	var alone := Game.share_party_exp(1000.0, 30)
	check(alone == int(round(1000.0 * Game.exp_gap_scale(30, 30))), "the hero alone takes the whole kill while they are away (%d)" % alone)
	for i in [back_i, bye_i]:
		check(is_equal_approx(WorldPlayers.work_at(i, t), float(w_away[i])), "%s gets no party EXP while away" % WorldPlayers.entry(i).name)
	# The village while they forge: each stands at the blacksmith.
	var run_a := WorldPlayers.errand_at(back_i, float(WorldPlayers.session_at(back_i, t)[0]), float(WorldPlayers.session_at(back_i, t)[1]), t)
	var run_b := WorldPlayers.errand_at(bye_i, float(WorldPlayers.session_at(bye_i, t)[0]), float(WorldPlayers.session_at(bye_i, t)[1]), t)
	check(not run_a.is_empty() and not run_b.is_empty() and float(run_a.until) > t + 60.0 and float(run_b.until) > t + 60.0, "the trips run for some minutes of its own play")
	if run_a.is_empty() or run_b.is_empty():
		return
	var mid := t + 50.0
	WorldPresence.clock_offset = mid - WorldPlayers.now()
	await main.go(&"town", true)
	await get_tree().create_timer(1.5).timeout
	zone = main.zone
	var forge_at := Vector3.INF
	for npc in zone.npcs:
		if "role" in npc and String(npc.role) == "forge":
			forge_at = (npc as Node3D).global_position
	for i in [back_i, bye_i]:
		var p := _runner(i)
		var name := String(WorldPlayers.entry(i).name)
		check(Game.in_party(i) and not Game.party_dimmed(i), "%s's card is not dimmed in the village it is in" % name)
		check(p != null and p.on_errand() and p.errand == "enhance", "%s is seen in the village on its forge errand" % name)
		if p != null:
			var d := Vector2(p.global_position.x - forge_at.x, p.global_position.z - forge_at.z).length()
			check(d < 6.0, "%s stands at the blacksmith (%.1f m)" % [name, d])
	# What it forged there: the + rises between the trip's start and its end, not before.
	for i in [back_i, bye_i]:
		var run := run_a if i == back_i else run_b
		var ev := WorldGear.events(i, t - 3600.0, float(run.until) + 5.0)
		var outside := ev.filter(func(e): return String(e.kind) in FORGE_KINDS and (float(e.at) < float(run.from) or float(e.at) >= float(run.until)))
		# (The trip before may lie in that hour too: the first ones come twice as often.)
		var stray := outside.filter(func(e): return not (_at_forge(i, float(e.at)) or _at_forge(i, float(e.at) - 1.0)))
		check(stray.is_empty(), "%s's forging all falls inside a trip (%d outside)" % [WorldPlayers.entry(i).name, stray.size()])
	# Done: one comes back to keep levelling, the other says goodbye (its own roll).
	var done := maxf(float(run_a.until), float(run_b.until)) + 5.0
	WorldPresence.clock_offset = done - WorldPlayers.now()
	# (What the party's kills gave past the trip's start: its level and stars have it already,
	# its gear waited for the blacksmith.)
	var held_before := {}
	var stand_before := {}
	for i in [back_i, bye_i]:
		held_before[i] = WorldPlayers.held_work(i)
		var sb := WorldPlayers.state(i, done)
		stand_before[i] = [int(sb.level), int(sb.stars), WorldPlayers.work_at(i, done)]
	_party_lines.clear()
	Game.party_refresh(done)
	await get_tree().create_timer(0.5).timeout
	var back_name := String(WorldPlayers.entry(back_i).name)
	var bye_name := String(WorldPlayers.entry(bye_i).name)
	check(Game.in_party(back_i) and _said(back_name, PartyTalk.FORGE_BACK_LINES), "%s comes back to the party and says so (%s)" % [back_name, _party_lines])
	check(not Game.in_party(bye_i) and _said(bye_name, PartyTalk.FORGE_BYE_LINES), "%s says goodbye and goes its own way (%s)" % [bye_name, _party_lines])
	check(Game.party_forge.is_empty(), "nobody is left waiting on a forge trip")
	check(_companion(main.zone, back_i) != null and not _shown(back_i), "%s walks with the hero again (%s)" % [back_name, _companion(main.zone, back_i)])
	# Its trip done, the EXP its gear waited on is let go there at once (WorldPlayers.
	# release_held: the forging it missed caught up at the blacksmith); its level and stars,
	# which counted it all along, stay where they were. (It used to be let go a trip's
	# stretch at a time on the next kills, so a member in a quick field fell ever further
	# behind and its stars stood still for a trip's spacing: party_star_pace_test.)
	for i in [back_i, bye_i]:
		var s2 := WorldPlayers.state(i, done)
		var was: Array = stand_before[i]
		check(float(held_before[i]) > 0.0 and WorldPlayers.held_work(i) == 0.0 and WorldPlayers.work_at(i, done) >= float(was[2]) + float(held_before[i]) - 0.01,
			"%s's held EXP (%.1f) is its own after the trip (held %.1f, work %.1f -> %.1f)" % [WorldPlayers.entry(i).name, float(held_before[i]), WorldPlayers.held_work(i), float(was[2]), WorldPlayers.work_at(i, done)])
		check(int(s2.level) == int(was[0]) and int(s2.stars) == int(was[1]), "%s's level and stars do not move with it (Lv.%d ★%d -> Lv.%d ★%d)" % [WorldPlayers.entry(i).name, int(was[0]), int(was[1]), int(s2.level), int(s2.stars)])
	Game.dismiss_party()
	WorldPresence.clock_offset = 0.0


func _said(name: String, pool: Array) -> bool:
	for line in _party_lines:
		if String(line[0]) == name and pool.has(String(line[1])):
			return true
	return false


func _companion(zone: Zone, i: int) -> FieldPlayer:
	for c in zone.companions:
		var p := c as FieldPlayer
		if p != null and is_instance_valid(p) and p.world_index == i and not p.is_queued_for_deletion():
			return p
	return null


func _shown(i: int) -> bool:
	return _runner(i) != null


func _runner(i: int) -> FieldPlayer:
	for node in get_tree().get_nodes_in_group("world_players"):
		var p := node as FieldPlayer
		if p != null and is_instance_valid(p) and p.world_index == i and not p.is_queued_for_deletion() and not p._leaving:
			return p
	return null
